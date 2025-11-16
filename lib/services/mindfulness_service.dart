import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'persona_service.dart';

class MindfulnessService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final PersonaService _personaService = PersonaService();

  /// Save a mindfulness meditation session to Firebase
  Future<void> saveMindfulnessSession({
    required String techniqueUsed,
    required DateTime startTime,
    required DateTime endTime,
    required int durationMinutes,
    required int actualDurationSeconds,
    required bool customDurationSet,
    String? backgroundSound,
    required String moodBefore,
    required String moodAfter,
    String? reflectionNote,
    required bool completed,
    required int pauseCount,
    required List<String> guidanceStepsCompleted,
    required int currentStepReached,
    required int totalSteps,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final sessionData = {
        // User identification
        'userId': user.uid,
        'userEmail': user.email,

        // Session details
        'techniqueUsed': techniqueUsed,
        'startTime': Timestamp.fromDate(startTime),
        'endTime': Timestamp.fromDate(endTime),
        'durationMinutes': durationMinutes,
        'actualDurationSeconds': actualDurationSeconds,
        'actualDurationMinutes': (actualDurationSeconds / 60).round(),
        'customDurationSet': customDurationSet,
        
        // Audio/Background
        'backgroundSound': backgroundSound ?? 'none',
        'voiceGuidanceEnabled': true, // Always true for these meditations
        
        // Mood tracking
        'moodBefore': moodBefore,
        'moodAfter': moodAfter,
        'moodImprovement': _calculateMoodImprovement(moodBefore, moodAfter),
        
        // Reflection
        'reflectionNote': reflectionNote ?? '',
        'hasReflection': reflectionNote != null && reflectionNote.isNotEmpty,
        
        // Completion tracking
        'completed': completed,
        'completionRate': completed ? 100.0 : (actualDurationSeconds / (durationMinutes * 60) * 100).clamp(0, 100),
        'pauseCount': pauseCount,
        'interrupted': pauseCount > 0,
        
        // Progress tracking
        'guidanceStepsCompleted': guidanceStepsCompleted,
        'currentStepReached': currentStepReached,
        'totalSteps': totalSteps,
        'progressPercentage': (currentStepReached / totalSteps * 100).round(),
        
        // Session quality
        'sessionQuality': _calculateSessionQuality(
          completed: completed,
          actualDurationSeconds: actualDurationSeconds,
          durationMinutes: durationMinutes,
          pauseCount: pauseCount,
          moodImprovement: _calculateMoodImprovement(moodBefore, moodAfter),
        ),
        
        // Metadata
        'timestamp': FieldValue.serverTimestamp(),
        'sessionDate': _formatDate(startTime),
        'dayOfWeek': _getDayOfWeek(startTime),
        'timeOfDay': _getTimeOfDay(startTime),
        'deviceType': 'mobile', // or 'web' based on platform
        'appVersion': '1.0.0',
      };

      // Save to both global collection and user subcollection
      await _firestore.collection('mindfulnessSessions').add(sessionData);
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('mindfulnessSessions')
          .add(sessionData);

      print('Mindfulness session saved successfully');
      
      // Update user state in backend - match exact backend structure
      final moodImprovementValue = _calculateMoodImprovement(moodBefore, moodAfter);
      await _personaService.updateUserState({
        'type': 'mindfulness_meditation',
        'content': {
          'techniqueUsed': techniqueUsed,
          'moodAfter': moodAfter,
          'moodImprovement': moodImprovementValue,
          'sessionQuality': _calculateSessionQuality(
            completed: completed,
            actualDurationSeconds: actualDurationSeconds,
            durationMinutes: durationMinutes,
            pauseCount: pauseCount,
            moodImprovement: moodImprovementValue,
          ),
          'completed': completed,
          'pauseCount': pauseCount,
          'completionRate': completed ? 100.0 : (actualDurationSeconds / (durationMinutes * 60) * 100).clamp(0, 100),
        }
      });
      
    } catch (e) {
      print('Error saving mindfulness session: $e');
      rethrow;
    }
  }

  /// Calculate mood improvement based on mood ranking
  String _calculateMoodImprovement(String beforeMood, String afterMood) {
    final moodRanking = {
      'Peaceful': 1,
      'Calm': 2,
      'Happy': 3,
      'Focused': 4,
      'Energized': 5,
      'Neutral': 6,
      'Tired': 7,
      'Sad': 8,
      'Anxious': 9,
      'Stressed': 10,
      'Overwhelmed': 11,
    };

    final beforeRank = moodRanking[beforeMood] ?? 6;
    final afterRank = moodRanking[afterMood] ?? 6;

    if (afterRank < beforeRank) {
      return 'Improved';
    } else if (afterRank > beforeRank) {
      return 'Declined';
    } else {
      return 'Unchanged';
    }
  }

  /// Calculate session quality based on multiple factors
  String _calculateSessionQuality({
    required bool completed,
    required int actualDurationSeconds,
    required int durationMinutes,
    required int pauseCount,
    required String moodImprovement,
  }) {
    int qualityScore = 0;

    // Completion (40 points)
    if (completed) {
      qualityScore += 40;
    } else {
      final completionRate = actualDurationSeconds / (durationMinutes * 60);
      qualityScore += (completionRate * 40).round();
    }

    // Duration (20 points)
    if (actualDurationSeconds >= durationMinutes * 60 * 0.9) {
      qualityScore += 20;
    } else if (actualDurationSeconds >= durationMinutes * 60 * 0.7) {
      qualityScore += 15;
    } else if (actualDurationSeconds >= durationMinutes * 60 * 0.5) {
      qualityScore += 10;
    }

    // Minimal interruptions (20 points)
    if (pauseCount == 0) {
      qualityScore += 20;
    } else if (pauseCount <= 2) {
      qualityScore += 10;
    } else if (pauseCount <= 4) {
      qualityScore += 5;
    }

    // Mood improvement (20 points)
    if (moodImprovement == 'Improved') {
      qualityScore += 20;
    } else if (moodImprovement == 'Unchanged') {
      qualityScore += 10;
    }

    // Determine quality rating
    if (qualityScore >= 85) {
      return 'Excellent';
    } else if (qualityScore >= 70) {
      return 'Good';
    } else if (qualityScore >= 50) {
      return 'Fair';
    } else {
      return 'Needs Improvement';
    }
  }

  /// Get time of day from DateTime
  String _getTimeOfDay(DateTime time) {
    final hour = time.hour;
    if (hour >= 5 && hour < 12) {
      return 'morning';
    } else if (hour >= 12 && hour < 17) {
      return 'afternoon';
    } else if (hour >= 17 && hour < 21) {
      return 'evening';
    } else {
      return 'night';
    }
  }

  /// Format date as YYYY-MM-DD
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Get day of week
  String _getDayOfWeek(DateTime date) {
    final days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[date.weekday - 1];
  }

  /// Get user's meditation history
  Future<List<Map<String, dynamic>>> getUserMeditationHistory({
    int? limit,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      Query query = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('mindfulnessSessions')
          .orderBy('timestamp', descending: true);

      if (startDate != null) {
        query = query.where('startTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate));
      }

      if (endDate != null) {
        query = query.where('startTime', isLessThanOrEqualTo: Timestamp.fromDate(endDate));
      }

      if (limit != null) {
        query = query.limit(limit);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => {...doc.data() as Map<String, dynamic>, 'id': doc.id}).toList();
    } catch (e) {
      print('Error getting meditation history: $e');
      return [];
    }
  }

  /// Get user's meditation statistics
  Future<Map<String, dynamic>> getUserMeditationStats() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('mindfulnessSessions')
          .get();

      if (snapshot.docs.isEmpty) {
        return {
          'totalSessions': 0,
          'totalMinutes': 0,
          'averageSessionMinutes': 0,
          'completionRate': 0.0,
          'moodImprovementRate': 0.0,
          'favoritetechnique': 'None',
          'currentStreak': 0,
          'longestStreak': 0,
          'reflectionRate': 0.0,
        };
      }

      final sessions = snapshot.docs.map((doc) => doc.data()).toList();
      
      // Calculate statistics
      final totalSessions = sessions.length;
      final totalMinutes = sessions.fold<int>(0, (sum, session) => sum + (session['actualDurationMinutes'] as int? ?? 0));
      final completedSessions = sessions.where((s) => s['completed'] == true).length;
      final moodImprovedSessions = sessions.where((s) => s['moodImprovement'] == 'Improved').length;
      final reflectionSessions = sessions.where((s) => s['hasReflection'] == true).length;
      
      // Count techniques
      final techniqueCount = <String, int>{};
      for (var session in sessions) {
        final technique = session['techniqueUsed'] as String;
        techniqueCount[technique] = (techniqueCount[technique] ?? 0) + 1;
      }
      final favoriteTehnique = techniqueCount.entries.reduce((a, b) => a.value > b.value ? a : b).key;

      // Calculate streaks
      final streaks = _calculateMeditationStreaks(sessions);

      return {
        'totalSessions': totalSessions,
        'totalMinutes': totalMinutes,
        'averageSessionMinutes': (totalMinutes / totalSessions).round(),
        'completionRate': (completedSessions / totalSessions * 100).round(),
        'moodImprovementRate': (moodImprovedSessions / totalSessions * 100).round(),
        'favoriteTehnique': favoriteTehnique,
        'currentStreak': streaks['current'],
        'longestStreak': streaks['longest'],
        'reflectionRate': (reflectionSessions / totalSessions * 100).round(),
        'totalReflections': reflectionSessions,
      };
    } catch (e) {
      print('Error getting meditation stats: $e');
      return {};
    }
  }

  /// Calculate meditation streaks
  Map<String, int> _calculateMeditationStreaks(List<Map<String, dynamic>> sessions) {
    if (sessions.isEmpty) return {'current': 0, 'longest': 0};

    final sortedSessions = sessions.toList()
      ..sort((a, b) {
        final aDate = (a['sessionDate'] as String?) ?? '';
        final bDate = (b['sessionDate'] as String?) ?? '';
        return bDate.compareTo(aDate);
      });

    final uniqueDates = sortedSessions.map((s) => s['sessionDate'] as String).toSet().toList();
    
    int currentStreak = 0;
    int longestStreak = 0;
    int tempStreak = 1;

    final today = DateTime.now();
    final todayStr = _formatDate(today);
    final yesterdayStr = _formatDate(today.subtract(const Duration(days: 1)));

    // Check current streak
    if (uniqueDates.isNotEmpty && (uniqueDates.first == todayStr || uniqueDates.first == yesterdayStr)) {
      currentStreak = 1;
      for (int i = 1; i < uniqueDates.length; i++) {
        final prevDate = DateTime.parse(uniqueDates[i - 1]);
        final currDate = DateTime.parse(uniqueDates[i]);
        if (prevDate.difference(currDate).inDays == 1) {
          currentStreak++;
        } else {
          break;
        }
      }
    }

    // Calculate longest streak
    for (int i = 1; i < uniqueDates.length; i++) {
      final prevDate = DateTime.parse(uniqueDates[i - 1]);
      final currDate = DateTime.parse(uniqueDates[i]);
      if (prevDate.difference(currDate).inDays == 1) {
        tempStreak++;
      } else {
        longestStreak = tempStreak > longestStreak ? tempStreak : longestStreak;
        tempStreak = 1;
      }
    }
    longestStreak = tempStreak > longestStreak ? tempStreak : longestStreak;

    return {'current': currentStreak, 'longest': longestStreak};
  }

  /// Get today's meditation sessions
  Future<List<Map<String, dynamic>>> getTodaySessions() async {
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    
    return getUserMeditationHistory(
      startDate: startOfDay,
      endDate: endOfDay,
    );
  }

  /// Get weekly meditation summary
  Future<Map<String, dynamic>> getWeeklySummary() async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final sessions = await getUserMeditationHistory(
      startDate: startOfWeek,
      endDate: now,
    );

    return {
      'sessionCount': sessions.length,
      'totalMinutes': sessions.fold<int>(0, (sum, s) => sum + (s['actualDurationMinutes'] as int? ?? 0)),
      'techniques': sessions.map((s) => s['techniqueUsed']).toSet().toList(),
      'averageMoodImprovement': sessions.where((s) => s['moodImprovement'] == 'Improved').length / sessions.length,
    };
  }
}
