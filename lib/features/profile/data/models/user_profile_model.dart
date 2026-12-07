import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/config/app_config.dart';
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

  static DateTime _parseCreatedAt(dynamic raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    if (raw != null) {
      return DateTime.tryParse(raw.toString()) ?? DateTime.now();
    }
    return DateTime.now();
  }

  static double _parseDouble(dynamic raw, {double fallback = 0.0}) {
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw.trim()) ?? fallback;
    return fallback;
  }

  static int _parseInt(dynamic raw, {int fallback = 0}) {
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw.trim()) ?? fallback;
    return fallback;
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    final uid = (json['uid'] ?? '').toString();
    final email = (json['email'] ?? '').toString();
    final fallbackName = email.contains('@') ? email.split('@').first : 'Student';
    final rawName = (json['name'] ?? json['full_name'] ?? json['fullName'])
        ?.toString()
        .trim();
    final rawStudentId = (json['student_id'] ?? json['studentId'])
        ?.toString()
        .trim();
    final rawFaculty = json['faculty']?.toString().trim();
    final isDisabled = json['isDisabled'] == true;
    final rawStatus = (json['status_label'] ?? json['statusLabel'])
        ?.toString()
        .trim();

    return UserProfileModel(
      uid: uid,
      fullName: (rawName != null && rawName.isNotEmpty) ? rawName : fallbackName,
      email: email,
      photoUrl: (json['photoUrl'] ?? json['photo_url'] ?? '').toString(),
      createdAt: _parseCreatedAt(json['createdAt'] ?? json['created_at']),
      statusLabel: isDisabled
          ? 'Disabled'
          : ((rawStatus != null && rawStatus.isNotEmpty)
                ? rawStatus
                : 'Active student'),
      studentId: (rawStudentId != null && rawStudentId.isNotEmpty)
          ? rawStudentId
          : AppConfig.studentIdForUid(uid),
      faculty: (rawFaculty != null && rawFaculty.isNotEmpty)
          ? rawFaculty
          : AppConfig.facultyName,
      currentGpa: _parseDouble(
        json['current_gpa'] ?? json['currentGpa'] ?? json['gpa'],
        fallback: 0.0,
      ),
      creditsCompleted: _parseInt(
        json['credits_completed'] ??
            json['creditsCompleted'] ??
            json['credits'],
        fallback: 0,
      ),
      totalCredits: _parseInt(
        json['total_credits'] ?? json['totalCredits'],
        fallback: 140,
      ),
    );
  }

  /// Matches the Firestore `users/{uid}` document schema.
  Map<String, dynamic> toFirestoreMap() {
    return {
      'name': fullName,
      'email': email,
      'photoUrl': photoUrl,
      'student_id': studentId,
      'faculty': faculty,
      'status_label': statusLabel,
      'current_gpa': currentGpa,
      'credits_completed': creditsCompleted,
      'total_credits': totalCredits,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
