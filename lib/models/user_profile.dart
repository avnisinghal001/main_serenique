import 'package:cloud_firestore/cloud_firestore.dart';

/// User Profile Model
/// Represents data from the 'users' Firestore collection
class UserProfile {
  final String uid;
  final String email;
  final String fullName;
  final int age;
  final String gender;
  final String profession;
  final String? profileImageUrl;
  final bool quizCompleted;
  final DateTime? quizCompletedAt;
  final DateTime createdAt;
  final String? lastPracticeTechnique;
  final PracticeStats? practiceStats;

  UserProfile({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.age,
    required this.gender,
    required this.profession,
    this.profileImageUrl,
    required this.quizCompleted,
    this.quizCompletedAt,
    required this.createdAt,
    this.lastPracticeTechnique,
    this.practiceStats,
  });

  // Split fullName into first and last name
  String get firstName {
    final parts = fullName.trim().split(' ');
    return parts.first;
  }

  String get lastName {
    final parts = fullName.trim().split(' ');
    return parts.length > 1 ? parts.sublist(1).join(' ') : '';
  }

  /// Create UserProfile from Firestore document
  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      uid: doc.id,
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      age: data['age'] ?? 0,
      gender: data['gender'] ?? '',
      profession: data['profession'] ?? '',
      profileImageUrl: data['profileImageUrl'],
      quizCompleted: data['quizCompleted'] ?? false,
      quizCompletedAt: data['quizCompletedAt'] != null
          ? (data['quizCompletedAt'] as Timestamp).toDate()
          : null,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      lastPracticeTechnique: data['last_practice_technique'],
      practiceStats: data['practice_stats'] != null
          ? PracticeStats.fromMap(
              data['practice_stats'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  /// Convert to map for Firestore update
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'fullName': fullName,
      'age': age,
      'gender': gender,
      'profession': profession,
      'profileImageUrl': profileImageUrl,
      'quizCompleted': quizCompleted,
      'quizCompletedAt': quizCompletedAt,
      'createdAt': Timestamp.fromDate(createdAt),
      'last_practice_technique': lastPracticeTechnique,
      'practice_stats': practiceStats?.toMap(),
    };
  }

  /// Copy with method for updating fields
  UserProfile copyWith({
    String? fullName,
    int? age,
    String? gender,
    String? profession,
    String? profileImageUrl,
  }) {
    return UserProfile(
      uid: uid,
      email: email,
      fullName: fullName ?? this.fullName,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      profession: profession ?? this.profession,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      quizCompleted: quizCompleted,
      quizCompletedAt: quizCompletedAt,
      createdAt: createdAt,
      lastPracticeTechnique: lastPracticeTechnique,
      practiceStats: practiceStats,
    );
  }
}

/// Practice Statistics
class PracticeStats {
  final int boxBreathingCount;
  final int diaphragmaticCount;
  final int totalDurationSeconds;

  PracticeStats({
    this.boxBreathingCount = 0,
    this.diaphragmaticCount = 0,
    this.totalDurationSeconds = 0,
  });

  factory PracticeStats.fromMap(Map<String, dynamic> map) {
    return PracticeStats(
      boxBreathingCount: map['box_breathing_count'] ?? 0,
      diaphragmaticCount: map['diaphragmatic_count'] ?? 0,
      totalDurationSeconds: map['total_duration_seconds'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'box_breathing_count': boxBreathingCount,
      'diaphragmatic_count': diaphragmaticCount,
      'total_duration_seconds': totalDurationSeconds,
    };
  }

  int get totalPracticeCount => boxBreathingCount + diaphragmaticCount;

  String get formattedDuration {
    final minutes = totalDurationSeconds ~/ 60;
    final seconds = totalDurationSeconds % 60;
    return '${minutes}m ${seconds}s';
  }
}
