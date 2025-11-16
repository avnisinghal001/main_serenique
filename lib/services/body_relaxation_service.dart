import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'persona_service.dart';

class BodyRelaxationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final PersonaService _personaService = PersonaService();

  /// Save a body relaxation session to Firebase
  Future<void> saveBodyRelaxationSession({
    required String toolUsed, // 'Body Mapping', 'Wave Breathing', or 'Self-Hug'
    required DateTime startTime,
    required DateTime endTime,
    required int durationSeconds,
    required String moodBefore,
    required String moodAfter,
    Map<String, String>? bodyTensionMap, // For Body Mapping tool
    int? breathingCycles, // For Wave Breathing tool
    bool? completed, // For Self-Hug tool (did user complete all steps?)
    String? reflectionNote,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      // Calculate duration in minutes
      final durationMinutes = (durationSeconds / 60).round();

      final sessionData = {
        // User identification
        'userId': user.uid,
        'userEmail': user.email,

        // Session details
        'toolUsed': toolUsed,
        'startTime': Timestamp.fromDate(startTime),
        'endTime': Timestamp.fromDate(endTime),
        'durationSeconds': durationSeconds,
        'durationMinutes': durationMinutes,
        
        // Mood tracking
        'moodBefore': moodBefore,
        'moodAfter': moodAfter,
        'moodImprovement': _calculateMoodImprovement(moodBefore, moodAfter),
        
        // Tool-specific data
        if (toolUsed == 'Body Mapping') ...{
          'bodyTensionMap': bodyTensionMap ?? {},
          'tensionAreasCount': bodyTensionMap?.length ?? 0,
          'hasTenseTensionAreas': bodyTensionMap?.values.contains('tense') ?? false,
          'hasVeryTenseTensionAreas': bodyTensionMap?.values.contains('veryTense') ?? false,
          'relaxedAreasCount': bodyTensionMap?.values.where((v) => v == 'relaxed').length ?? 0,
        },
        if (toolUsed == 'Wave Breathing') ...{
          'breathingCycles': breathingCycles ?? 0,
          'averageCycleLength': breathingCycles != null && breathingCycles > 0 
              ? (durationSeconds / breathingCycles).round() 
              : 0,
        },
        if (toolUsed == 'Self-Hug') ...{
          'completed': completed ?? false,
          'sessionCompleted': completed ?? false,
        },
        
        // Reflection
        'reflectionNote': reflectionNote ?? '',
        'hasReflection': reflectionNote != null && reflectionNote.isNotEmpty,
        
        // Session quality
        'sessionQuality': _calculateSessionQuality(
          toolUsed: toolUsed,
          durationSeconds: durationSeconds,
          moodImprovement: _calculateMoodImprovement(moodBefore, moodAfter),
          completed: completed ?? true,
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
      await _firestore.collection('bodyRelaxationSessions').add(sessionData);
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('bodyRelaxationSessions')
          .add(sessionData);

      print('Body relaxation session saved successfully');
      
      // Update user state in backend - match exact backend structure
      await _personaService.updateUserState({
        'type': 'body_relaxation',
        'content': {
          'toolUsed': toolUsed,
          'moodAfter': moodAfter,
          'moodImprovement': _calculateMoodImprovement(moodBefore, moodAfter),
          'sessionQuality': _calculateSessionQuality(
            toolUsed: toolUsed,
            durationSeconds: durationSeconds,
            moodImprovement: _calculateMoodImprovement(moodBefore, moodAfter),
            completed: completed ?? true,
          ),
          'hasVeryTenseTensionAreas': toolUsed == 'Body Mapping' 
              ? (bodyTensionMap?.values.contains('veryTense') ?? false)
              : false,
        }
      });
      
    } catch (e) {
      print('Error saving body relaxation session: $e');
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
    required String toolUsed,
    required int durationSeconds,
    required String moodImprovement,
    required bool completed,
  }) {
    int qualityScore = 0;

    // Duration (30 points)
    if (toolUsed == 'Body Mapping') {
      // Body Mapping: Ideal 2-5 minutes
      if (durationSeconds >= 120 && durationSeconds <= 300) {
        qualityScore += 30;
      } else if (durationSeconds >= 60 && durationSeconds <= 600) {
        qualityScore += 20;
      } else {
        qualityScore += 10;
      }
    } else if (toolUsed == 'Wave Breathing') {
      // Wave Breathing: Ideal 3-10 minutes
      if (durationSeconds >= 180 && durationSeconds <= 600) {
        qualityScore += 30;
      } else if (durationSeconds >= 60 && durationSeconds <= 900) {
        qualityScore += 20;
      } else {
        qualityScore += 10;
      }
    } else if (toolUsed == 'Self-Hug') {
      // Self-Hug: Ideal 2-5 minutes
      if (durationSeconds >= 120 && durationSeconds <= 300) {
        qualityScore += 30;
      } else if (durationSeconds >= 60 && durationSeconds <= 600) {
        qualityScore += 20;
      } else {
        qualityScore += 10;
      }
    }

    // Completion (30 points)
    if (completed) {
      qualityScore += 30;
    } else {
      qualityScore += 15;
    }

    // Mood improvement (40 points)
    if (moodImprovement == 'Improved') {
      qualityScore += 40;
    } else if (moodImprovement == 'Unchanged') {
      qualityScore += 20;
    } else {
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
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[date.weekday - 1];
  }

  /// Get user's body relaxation history
  Future<List<Map<String, dynamic>>> getUserRelaxationHistory({
    int limit = 50,
    String? toolFilter,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      Query query = _firestore
          .collection('users')
          .doc(user.uid)
          .collection('bodyRelaxationSessions')
          .orderBy('startTime', descending: true)
          .limit(limit);

      if (toolFilter != null) {
        query = query.where('toolUsed', isEqualTo: toolFilter);
      }

      final snapshot = await query.get();
      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      print('Error fetching body relaxation history: $e');
      rethrow;
    }
  }

  /// Get user's body relaxation statistics
  Future<Map<String, dynamic>> getUserRelaxationStats() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('bodyRelaxationSessions')
          .get();

      if (snapshot.docs.isEmpty) {
        return {
          'totalSessions': 0,
          'totalMinutes': 0,
          'averageSessionMinutes': 0,
          'moodImprovementRate': 0.0,
          'favoriteTools': <String, int>{},
          'currentStreak': 0,
          'longestStreak': 0,
        };
      }

      final sessions = snapshot.docs.map((doc) => doc.data()).toList();

      // Calculate stats
      final totalSessions = sessions.length;
      final totalMinutes = sessions.fold<int>(
        0,
        (sum, session) => sum + ((session['durationMinutes'] as int?) ?? 0),
      );
      final avgMinutes = totalSessions > 0 ? (totalMinutes / totalSessions).round() : 0;

      // Mood improvement rate
      final improvedCount = sessions.where((s) => s['moodImprovement'] == 'Improved').length;
      final improvementRate = totalSessions > 0 ? (improvedCount / totalSessions * 100) : 0.0;

      // Favorite tools
      final toolCounts = <String, int>{};
      for (var session in sessions) {
        final tool = session['toolUsed'] as String?;
        if (tool != null) {
          toolCounts[tool] = (toolCounts[tool] ?? 0) + 1;
        }
      }

      // Calculate streaks
      final streakData = _calculateStreaks(sessions);

      return {
        'totalSessions': totalSessions,
        'totalMinutes': totalMinutes,
        'averageSessionMinutes': avgMinutes,
        'moodImprovementRate': improvementRate,
        'favoriteTools': toolCounts,
        'currentStreak': streakData['currentStreak'],
        'longestStreak': streakData['longestStreak'],
      };
    } catch (e) {
      print('Error fetching body relaxation stats: $e');
      rethrow;
    }
  }

  /// Calculate current and longest streaks
  Map<String, int> _calculateStreaks(List<Map<String, dynamic>> sessions) {
    if (sessions.isEmpty) {
      return {'currentStreak': 0, 'longestStreak': 0};
    }

    // Sort sessions by date
    final sortedSessions = sessions.toList()
      ..sort((a, b) {
        final aDate = (a['startTime'] as Timestamp).toDate();
        final bDate = (b['startTime'] as Timestamp).toDate();
        return bDate.compareTo(aDate);
      });

    // Get unique dates
    final uniqueDates = <String>{};
    for (var session in sortedSessions) {
      final date = (session['startTime'] as Timestamp).toDate();
      uniqueDates.add(_formatDate(date));
    }

    final sortedDates = uniqueDates.toList()..sort((a, b) => b.compareTo(a));

    // Calculate current streak
    int currentStreak = 0;
    final today = DateTime.now();
    var checkDate = today;

    for (var i = 0; i < sortedDates.length; i++) {
      final sessionDate = DateTime.parse(sortedDates[i]);
      final daysDiff = checkDate.difference(sessionDate).inDays;

      if (daysDiff == 0 || (daysDiff == 1 && i > 0)) {
        currentStreak++;
        checkDate = sessionDate;
      } else {
        break;
      }
    }

    // Calculate longest streak
    int longestStreak = 1;
    int tempStreak = 1;

    for (var i = 1; i < sortedDates.length; i++) {
      final currentDate = DateTime.parse(sortedDates[i]);
      final previousDate = DateTime.parse(sortedDates[i - 1]);
      final daysDiff = previousDate.difference(currentDate).inDays;

      if (daysDiff == 1) {
        tempStreak++;
        if (tempStreak > longestStreak) {
          longestStreak = tempStreak;
        }
      } else {
        tempStreak = 1;
      }
    }

    return {
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
    };
  }

  /// Get today's sessions
  Future<List<Map<String, dynamic>>> getTodaySessions() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('bodyRelaxationSessions')
          .where('startTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('startTime', isLessThan: Timestamp.fromDate(endOfDay))
          .orderBy('startTime', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      print('Error fetching today\'s sessions: $e');
      rethrow;
    }
  }

  /// Get weekly summary
  Future<Map<String, dynamic>> getWeeklySummary() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }

      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 7));

      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('bodyRelaxationSessions')
          .where('startTime', isGreaterThanOrEqualTo: Timestamp.fromDate(weekAgo))
          .get();

      final sessions = snapshot.docs.map((doc) => doc.data()).toList();

      if (sessions.isEmpty) {
        return {
          'weeklySessionCount': 0,
          'weeklyTotalMinutes': 0,
          'weeklyMoodImprovementRate': 0.0,
          'mostUsedTool': 'None',
        };
      }

      final weeklyCount = sessions.length;
      final weeklyMinutes = sessions.fold<int>(
        0,
        (sum, session) => sum + ((session['durationMinutes'] as int?) ?? 0),
      );

      final improvedCount = sessions.where((s) => s['moodImprovement'] == 'Improved').length;
      final improvementRate = (improvedCount / weeklyCount * 100);

      // Most used tool
      final toolCounts = <String, int>{};
      for (var session in sessions) {
        final tool = session['toolUsed'] as String?;
        if (tool != null) {
          toolCounts[tool] = (toolCounts[tool] ?? 0) + 1;
        }
      }

      String mostUsedTool = 'None';
      int maxCount = 0;
      toolCounts.forEach((tool, count) {
        if (count > maxCount) {
          maxCount = count;
          mostUsedTool = tool;
        }
      });

      return {
        'weeklySessionCount': weeklyCount,
        'weeklyTotalMinutes': weeklyMinutes,
        'weeklyMoodImprovementRate': improvementRate,
        'mostUsedTool': mostUsedTool,
      };
    } catch (e) {
      print('Error fetching weekly summary: $e');
      rethrow;
    }
  }
}
