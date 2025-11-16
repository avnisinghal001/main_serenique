import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ActivityService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get recent activity summary for the past week
  Future<Map<String, int>> getWeeklyActivitySummary() async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      print('🔍 ActivityService: Fetching weekly activity for user: $userId');

      // Calculate date 7 days ago
      final oneWeekAgo = DateTime.now().subtract(const Duration(days: 7));
      print('📅 Date range: ${oneWeekAgo} to ${DateTime.now()}');

      // Initialize counters
      final activityCount = <String, int>{
        'Breathing Exercises': 0,
        'Body Relaxation': 0,
        'Grounding Techniques': 0,
        'Mindfulness Meditation': 0,
      };

      // Fetch breathing exercises (filter completed in code)
      final breathingSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('breathingExercises')
          .where('timestamp', isGreaterThanOrEqualTo: oneWeekAgo)
          .get();
      
      print('🫁 Total breathing exercises found: ${breathingSnapshot.docs.length}');
      
      for (var doc in breathingSnapshot.docs) {
        final data = doc.data();
        print('   - Exercise: ${data['technique']}, Completed: ${data['completed']}, Timestamp: ${data['timestamp']}');
      }
      
      activityCount['Breathing Exercises'] = breathingSnapshot.docs
          .where((doc) => doc.data()['completed'] == true)
          .length;
      
      print('✅ Completed breathing exercises: ${activityCount['Breathing Exercises']}');

      // Fetch body relaxation sessions (filter completed in code)
      final bodyRelaxationSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('bodyRelaxationSessions')
          .where('timestamp', isGreaterThanOrEqualTo: oneWeekAgo)
          .get();
      
      print('🧘 Total body relaxation sessions found: ${bodyRelaxationSnapshot.docs.length}');
      
      activityCount['Body Relaxation'] = bodyRelaxationSnapshot.docs
          .where((doc) => doc.data()['completed'] == true)
          .length;

      // Fetch grounding techniques (filter completed in code)
      final groundingSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('groundingTechniques')
          .where('timestamp', isGreaterThanOrEqualTo: oneWeekAgo)
          .get();
      
      print('🌍 Total grounding techniques found: ${groundingSnapshot.docs.length}');
      
      activityCount['Grounding Techniques'] = groundingSnapshot.docs
          .where((doc) => doc.data()['completed'] == true)
          .length;

      // Fetch mindfulness meditation (filter completed in code)
      final mindfulnessSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('mindfulnessSessions')
          .where('timestamp', isGreaterThanOrEqualTo: oneWeekAgo)
          .get();
      
      print('🧠 Total mindfulness sessions found: ${mindfulnessSnapshot.docs.length}');
      
      activityCount['Mindfulness Meditation'] = mindfulnessSnapshot.docs
          .where((doc) => doc.data()['completed'] == true)
          .length;

      // Filter out activities with 0 count
      activityCount.removeWhere((key, value) => value == 0);

      print('📊 Final activity count: $activityCount');

      return activityCount;
    } catch (e) {
      print('❌ Error fetching weekly activity: $e');
      return {};
    }
  }

  /// Get total completed exercises this week
  Future<int> getTotalWeeklyExercises() async {
    final summary = await getWeeklyActivitySummary();
    return summary.values.fold<int>(0, (sum, count) => sum + count);
  }
}
