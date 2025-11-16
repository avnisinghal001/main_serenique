import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'persona_service.dart';

/// Service for managing grounding technique exercises in Firebase
class GroundingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final PersonaService _personaService = PersonaService();

  /// Save a grounding technique exercise session
  Future<void> saveGroundingExercise({
    required String techniqueUsed,
    required Map<String, dynamic> userInputs,
    required bool completed,
    required int duration, // duration in seconds
    String? beforeMood,
    String? afterMood,
    DateTime? startTime,
    DateTime? endTime,
    int? interruptionsCount,
    String? environmentType, // 'home', 'work', 'outdoor', 'public'
    String? timeOfDay, // 'morning', 'afternoon', 'evening', 'night'
    int? stressLevelBefore, // 1-10 scale
    int? stressLevelAfter, // 1-10 scale
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final now = DateTime.now();
      final exerciseStartTime = startTime ?? now.subtract(Duration(seconds: duration));
      final exerciseEndTime = endTime ?? now;
      final durationMinutes = (duration / 60).toStringAsFixed(2);

      final exerciseData = {
        'userId': userId,
        'techniqueUsed': techniqueUsed, // "5-4-3-2-1", "Texture Focus", "Mental Grounding"
        'userInputs': userInputs,
        'timestamp': FieldValue.serverTimestamp(),
        'completed': completed,
        'duration': duration, // time spent on exercise in seconds
        'durationMinutes': double.parse(durationMinutes),
        'startTime': exerciseStartTime.toIso8601String(),
        'endTime': exerciseEndTime.toIso8601String(),
        'exerciseDate': DateTime.now().toIso8601String(),
        'deviceType': 'mobile', // or 'web' based on platform
        'beforeMood': beforeMood,
        'afterMood': afterMood,
        'moodImprovement': _calculateMoodImprovement(beforeMood, afterMood),
        'interruptionsCount': interruptionsCount ?? 0,
        'environmentType': environmentType ?? 'unknown',
        'timeOfDay': timeOfDay ?? _getTimeOfDay(),
        'stressLevelBefore': stressLevelBefore,
        'stressLevelAfter': stressLevelAfter,
        'stressReduction': _calculateStressReduction(stressLevelBefore, stressLevelAfter),
        'sessionQuality': _calculateSessionQuality(completed, duration, interruptionsCount ?? 0),
        ...?additionalData,
      };

      // Store in user's subcollection for better organization
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('groundingTechniques')
          .add(exerciseData);

      // Also store in global collection for analytics (optional)
      await _firestore
          .collection('groundingTechniques')
          .add(exerciseData);

      print('✅ Grounding exercise saved successfully');
      
      // Update user state in backend - match exact backend structure
      await _personaService.updateUserState({
        'type': 'grounding_technique',
        'content': {
          'techniqueUsed': techniqueUsed,
          'afterMood': afterMood,
          'moodImprovement': _calculateMoodImprovement(beforeMood, afterMood),
          'currentStressLevel': stressLevelAfter != null && stressLevelAfter >= 7 ? 'High' : 'Moderate',
          'environmentType': environmentType ?? 'unknown',
        }
      });
      
    } catch (e) {
      print('❌ Error saving grounding exercise: $e');
      rethrow;
    }
  }

  /// Calculate mood improvement
  String _calculateMoodImprovement(String? beforeMood, String? afterMood) {
    if (beforeMood == null || afterMood == null) return 'Unknown';
    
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

  /// Calculate stress reduction
  int? _calculateStressReduction(int? before, int? after) {
    if (before == null || after == null) return null;
    return before - after;
  }

  /// Calculate session quality
  String _calculateSessionQuality(bool completed, int duration, int interruptions) {
    if (completed && duration >= 300 && interruptions == 0) return 'Excellent';
    if (completed && duration >= 180 && interruptions <= 1) return 'Good';
    if (completed && interruptions <= 3) return 'Fair';
    return 'Needs Improvement';
  }

  /// Get time of day
  String _getTimeOfDay() {
    final hour = DateTime.now().hour;
    if (hour < 6) return 'night';
    if (hour < 12) return 'morning';
    if (hour < 18) return 'afternoon';
    if (hour < 22) return 'evening';
    return 'night';
  }

  /// Save 5-4-3-2-1 Method exercise
  Future<void> save54321Exercise({
    required Map<int, List<String>> sensoryInputs, // category index -> list of inputs
    required int duration,
    String? beforeMood,
    String? afterMood,
  }) async {
    // Format user inputs
    final formattedInputs = {
      'see': sensoryInputs[0] ?? [],
      'feel': sensoryInputs[1] ?? [],
      'hear': sensoryInputs[2] ?? [],
      'smell': sensoryInputs[3] ?? [],
      'taste': sensoryInputs[4] ?? [],
      'totalInputs': sensoryInputs.values.fold(0, (sum, list) => sum + list.length),
    };

    // Check if completed (all categories filled)
    final completed = (sensoryInputs[0]?.length ?? 0) >= 5 &&
        (sensoryInputs[1]?.length ?? 0) >= 4 &&
        (sensoryInputs[2]?.length ?? 0) >= 3 &&
        (sensoryInputs[3]?.length ?? 0) >= 2 &&
        (sensoryInputs[4]?.length ?? 0) >= 1;

    await saveGroundingExercise(
      techniqueUsed: '5-4-3-2-1 Method',
      userInputs: formattedInputs,
      completed: completed,
      duration: duration,
      beforeMood: beforeMood,
      afterMood: afterMood,
    );
  }

  /// Save Texture Focus exercise
  Future<void> saveTextureFocusExercise({
    required String textureDescription,
    required int duration,
    String? beforeMood,
    String? afterMood,
  }) async {
    final formattedInputs = {
      'description': textureDescription,
      'wordCount': textureDescription.split(' ').length,
      'charCount': textureDescription.length,
    };

    final completed = textureDescription.trim().isNotEmpty;

    await saveGroundingExercise(
      techniqueUsed: 'Texture Focus',
      userInputs: formattedInputs,
      completed: completed,
      duration: duration,
      beforeMood: beforeMood,
      afterMood: afterMood,
    );
  }

  /// Save Mental Grounding exercise
  Future<void> saveMentalGroundingExercise({
    required String prompt,
    required int promptsViewed,
    required int duration,
    String? beforeMood,
    String? afterMood,
  }) async {
    final formattedInputs = {
      'lastPrompt': prompt,
      'promptsViewed': promptsViewed,
    };

    final completed = promptsViewed > 0;

    await saveGroundingExercise(
      techniqueUsed: 'Mental Grounding',
      userInputs: formattedInputs,
      completed: completed,
      duration: duration,
      beforeMood: beforeMood,
      afterMood: afterMood,
    );
  }

  /// Get user's grounding exercise history
  Future<List<Map<String, dynamic>>> getUserExerciseHistory({
    int limit = 20,
  }) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final querySnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('groundingTechniques')
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();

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
          .collection('groundingTechniques')
          .get();

      final exercises = querySnapshot.docs.map((doc) => doc.data()).toList();

      // Calculate statistics
      final total = exercises.length;
      final completed = exercises.where((e) => e['completed'] == true).length;
      final totalDuration = exercises.fold<int>(
        0,
        (sum, e) => sum + ((e['duration'] as int?) ?? 0),
      );

      // Count by technique
      final techniqueCount = <String, int>{};
      for (var exercise in exercises) {
        final technique = exercise['techniqueUsed'] as String;
        techniqueCount[technique] = (techniqueCount[technique] ?? 0) + 1;
      }

      return {
        'totalExercises': total,
        'completedExercises': completed,
        'totalDurationSeconds': totalDuration,
        'averageDurationSeconds': total > 0 ? totalDuration ~/ total : 0,
        'techniqueCount': techniqueCount,
        'completionRate': total > 0 ? (completed / total * 100).toStringAsFixed(1) : '0.0',
      };
    } catch (e) {
      print('❌ Error fetching exercise stats: $e');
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
          .collection('groundingTechniques')
          .doc(exerciseId)
          .delete();

      print('✅ Exercise deleted successfully');
    } catch (e) {
      print('❌ Error deleting exercise: $e');
      rethrow;
    }
  }
}
