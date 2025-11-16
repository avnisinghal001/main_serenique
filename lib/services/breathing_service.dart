import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'persona_service.dart';

/// Service for managing breathing exercise sessions in Firebase
class BreathingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final PersonaService _personaService = PersonaService();

  /// Save a breathing exercise session
  Future<void> saveBreathingExercise({
    required String technique, // "Diaphragmatic", "Box", "4-7-8", "Pursed-Lip"
    required String beforeMood,
    required String afterMood,
    required DateTime startTime,
    required DateTime endTime,
    required int roundsCompleted,
    required int totalRounds,
    bool voiceGuidanceEnabled = false,
    String? backgroundSound,
    int pausedTimes = 0,
    bool completed = true,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final durationSeconds = endTime.difference(startTime).inSeconds;
      final durationMinutes = (durationSeconds / 60).toStringAsFixed(2);

      final exerciseData = {
        'userId': userId,
        'technique': technique,
        'beforeMood': beforeMood,
        'afterMood': afterMood,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'durationSeconds': durationSeconds,
        'durationMinutes': double.parse(durationMinutes),
        'roundsCompleted': roundsCompleted,
        'totalRounds': totalRounds,
        'completionRate': totalRounds > 0 
            ? (roundsCompleted / totalRounds * 100).toStringAsFixed(1) 
            : '0.0',
        'voiceGuidanceEnabled': voiceGuidanceEnabled,
        'backgroundSound': backgroundSound,
        'pausedTimes': pausedTimes,
        'completed': completed,
        'timestamp': FieldValue.serverTimestamp(),
        'exerciseDate': DateTime.now().toIso8601String(),
        'deviceType': 'mobile', // or 'web' based on platform
        'moodImprovement': _calculateMoodImprovement(beforeMood, afterMood),
        'sessionQuality': _calculateSessionQuality(
          roundsCompleted,
          totalRounds,
          pausedTimes,
        ),
        ...?additionalData,
      };

      // Store in user's subcollection for better organization
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('breathingExercises')
          .add(exerciseData);

      // Also store in global collection for analytics
      await _firestore
          .collection('breathingExercises')
          .add(exerciseData);

      print('✅ Breathing exercise saved successfully');
      
      // Update user state in backend - match the exact data structure backend expects
      await _personaService.updateUserState({
        'type': 'breathing_exercise',
        'content': {
          'technique': technique,
          'afterMood': afterMood,
          'moodImprovement': _calculateMoodImprovement(beforeMood, afterMood),
          'sessionQuality': _calculateSessionQuality(roundsCompleted, totalRounds, pausedTimes),
          'completed': completed,
          'pausedTimes': pausedTimes,
        }
      });
      
    } catch (e) {
      print('❌ Error saving breathing exercise: $e');
      rethrow;
    }
  }

  /// Calculate mood improvement score
  String _calculateMoodImprovement(String beforeMood, String afterMood) {
    // Mood ranking: lower is better
    const moodRanking = {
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

    final beforeScore = moodRanking[beforeMood] ?? 6;
    final afterScore = moodRanking[afterMood] ?? 6;
    final improvement = beforeScore - afterScore;

    if (improvement > 0) return 'Improved';
    if (improvement < 0) return 'Declined';
    return 'Unchanged';
  }

  /// Calculate session quality based on completion and pauses
  String _calculateSessionQuality(
    int roundsCompleted,
    int totalRounds,
    int pausedTimes,
  ) {
    final completionRate = totalRounds > 0 ? roundsCompleted / totalRounds : 0;
    
    if (completionRate == 1.0 && pausedTimes == 0) return 'Excellent';
    if (completionRate >= 0.8 && pausedTimes <= 1) return 'Good';
    if (completionRate >= 0.6 && pausedTimes <= 3) return 'Fair';
    return 'Needs Improvement';
  }

  /// Get user's breathing exercise history
  Future<List<Map<String, dynamic>>> getUserExerciseHistory({
    int limit = 20,
    String? technique,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      var query = _firestore
          .collection('users')
          .doc(userId)
          .collection('breathingExercises')
          .orderBy('timestamp', descending: true)
          .limit(limit);

      if (technique != null) {
        query = query.where('technique', isEqualTo: technique);
      }

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();
    } catch (e) {
      print('❌ Error fetching exercise history: $e');
      return [];
    }
  }

  /// Get exercise statistics for a user
  Future<Map<String, dynamic>> getUserExerciseStats() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('breathingExercises')
          .get();

      final exercises = querySnapshot.docs.map((doc) => doc.data()).toList();

      // Calculate statistics
      final total = exercises.length;
      final completed = exercises.where((e) => e['completed'] == true).length;
      final totalDurationSeconds = exercises.fold<int>(
        0,
        (sum, e) => sum + ((e['durationSeconds'] as int?) ?? 0),
      );
      final totalRounds = exercises.fold<int>(
        0,
        (sum, e) => sum + ((e['roundsCompleted'] as int?) ?? 0),
      );

      // Count by technique
      final techniqueCount = <String, int>{};
      final techniqueRounds = <String, int>{};
      for (var exercise in exercises) {
        final technique = exercise['technique'] as String;
        techniqueCount[technique] = (techniqueCount[technique] ?? 0) + 1;
        techniqueRounds[technique] = 
            (techniqueRounds[technique] ?? 0) + ((exercise['roundsCompleted'] as int?) ?? 0);
      }

      // Mood improvement tracking
      final moodImprovements = exercises
          .where((e) => e['moodImprovement'] == 'Improved')
          .length;

      // Calculate streak (consecutive days with exercises)
      final streak = _calculateStreak(exercises);

      return {
        'totalExercises': total,
        'completedExercises': completed,
        'totalDurationSeconds': totalDurationSeconds,
        'totalDurationMinutes': (totalDurationSeconds / 60).toStringAsFixed(1),
        'averageDurationSeconds': total > 0 ? totalDurationSeconds ~/ total : 0,
        'totalRoundsCompleted': totalRounds,
        'averageRoundsPerSession': total > 0 ? (totalRounds / total).toStringAsFixed(1) : '0',
        'techniqueCount': techniqueCount,
        'techniqueRounds': techniqueRounds,
        'completionRate': total > 0 ? (completed / total * 100).toStringAsFixed(1) : '0.0',
        'moodImprovementRate': total > 0 
            ? (moodImprovements / total * 100).toStringAsFixed(1) 
            : '0.0',
        'currentStreak': streak,
        'favoriteTechnique': _getFavoriteTechnique(techniqueCount),
      };
    } catch (e) {
      print('❌ Error fetching exercise stats: $e');
      return {};
    }
  }

  /// Calculate consecutive days streak
  int _calculateStreak(List<Map<String, dynamic>> exercises) {
    if (exercises.isEmpty) return 0;

    final exerciseDates = exercises
        .map((e) => e['exerciseDate'] as String?)
        .where((date) => date != null)
        .map((date) => DateTime.parse(date!))
        .map((date) => DateTime(date.year, date.month, date.day))
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a)); // Sort descending

    if (exerciseDates.isEmpty) return 0;

    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    
    // Check if there's an exercise today or yesterday
    if (exerciseDates.first.difference(todayDate).inDays > 1) {
      return 0; // Streak broken
    }

    int streak = 1;
    for (int i = 0; i < exerciseDates.length - 1; i++) {
      final diff = exerciseDates[i].difference(exerciseDates[i + 1]).inDays;
      if (diff == 1) {
        streak++;
      } else {
        break;
      }
    }

    return streak;
  }

  /// Get favorite technique (most used)
  String _getFavoriteTechnique(Map<String, int> techniqueCount) {
    if (techniqueCount.isEmpty) return 'None';
    
    var maxCount = 0;
    var favorite = 'None';
    
    techniqueCount.forEach((technique, count) {
      if (count > maxCount) {
        maxCount = count;
        favorite = technique;
      }
    });
    
    return favorite;
  }

  /// Get today's exercises
  Future<List<Map<String, dynamic>>> getTodayExercises() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('breathingExercises')
          .where('exerciseDate', 
              isGreaterThanOrEqualTo: startOfDay.toIso8601String())
          .where('exerciseDate', 
              isLessThan: endOfDay.toIso8601String())
          .orderBy('exerciseDate', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();
    } catch (e) {
      print('❌ Error fetching today\'s exercises: $e');
      return [];
    }
  }

  /// Get weekly summary
  Future<Map<String, dynamic>> getWeeklySummary() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: 7));

      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('breathingExercises')
          .where('exerciseDate', 
              isGreaterThanOrEqualTo: startOfWeek.toIso8601String())
          .get();

      final exercises = querySnapshot.docs.map((doc) => doc.data()).toList();

      final totalExercises = exercises.length;
      final totalMinutes = exercises.fold<int>(
        0,
        (sum, e) => sum + ((e['durationSeconds'] as int?) ?? 0),
      ) / 60;
      final totalRounds = exercises.fold<int>(
        0,
        (sum, e) => sum + ((e['roundsCompleted'] as int?) ?? 0),
      );

      return {
        'totalExercises': totalExercises,
        'totalMinutes': totalMinutes.toStringAsFixed(1),
        'totalRounds': totalRounds,
        'averagePerDay': (totalExercises / 7).toStringAsFixed(1),
      };
    } catch (e) {
      print('❌ Error fetching weekly summary: $e');
      return {};
    }
  }

  /// Delete an exercise by ID
  Future<void> deleteExercise(String exerciseId) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      await _firestore
          .collection('users')
          .doc(userId)
          .collection('breathingExercises')
          .doc(exerciseId)
          .delete();

      print('✅ Exercise deleted successfully');
    } catch (e) {
      print('❌ Error deleting exercise: $e');
      rethrow;
    }
  }
}
