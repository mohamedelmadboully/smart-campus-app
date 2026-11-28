import '../../domain/entities/user_profile_entity.dart';

class UserProfileModel extends UserProfileEntity {
  const UserProfileModel({
    required super.uid,
    required super.fullName,
    required super.email,
    required super.photoUrl,
    required super.createdAt,
    required super.statusLabel,
    required super.studentId,
    required super.faculty,
    required super.currentGpa,
    required super.creditsCompleted,
    required super.totalCredits,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      uid: (json['uid'] as String?) ?? '',
      fullName: (json['name'] ?? json['full_name']) as String,
      email: json['email'] as String,
      photoUrl: (json['photoUrl'] ?? json['photo_url'] ?? '') as String,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      statusLabel: (json['status_label'] as String?) ?? 'Active student',
      studentId: (json['student_id'] as String?) ?? '',
      faculty: (json['faculty'] as String?) ?? '',
      currentGpa: ((json['current_gpa'] as num?) ?? 0).toDouble(),
      creditsCompleted: (json['credits_completed'] as int?) ?? 0,
      totalCredits: (json['total_credits'] as int?) ?? 120,
    );
  }

  /// Matches the Firestore `users/{uid}` document schema:
  /// `name`, `email`, `photoUrl`, `createdAt`.
  Map<String, dynamic> toFirestoreMap() {
    return {
      'name': fullName,
      'email': email,
      'photoUrl': photoUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
