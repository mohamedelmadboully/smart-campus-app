import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../../core/config/app_config.dart';
import '../models/user_profile_model.dart';

abstract class ProfileRemoteDataSource {
  Future<UserProfileModel> fetchProfile();
  Future<UserProfileModel> updateProfile({
    required String fullName,
    required String photoUrl,
  });
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  UserProfileModel _demoProfile = UserProfileModel(
    uid: 'demo_uid_1842',
    fullName: 'Mohamed Yahia',
    email: 'student@alexu.eg',
    photoUrl: '',
    createdAt: DateTime(2024, 9, 15),
    statusLabel: 'Active student',
    studentId: AppConfig.studentIdForUid('demo_uid_1842'),
    faculty: AppConfig.facultyName,
    currentGpa: 3.68,
    creditsCompleted: 110,
    totalCredits: 140,
  );

  bool get _hasFirebaseUser =>
      Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null;

  @override
  Future<UserProfileModel> fetchProfile() async {
    if (!_hasFirebaseUser) {
      await Future.delayed(const Duration(milliseconds: 150));
      return _demoProfile;
    }

    final user = FirebaseAuth.instance.currentUser!;
    final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final snapshot = await docRef.get();

    final email = user.email ?? '';
    final fallbackName = (user.displayName?.trim().isNotEmpty ?? false)
        ? user.displayName!.trim()
        : (email.contains('@') ? email.split('@').first : 'Student');
    final generatedId = AppConfig.studentIdForUid(user.uid);

    if (!snapshot.exists || snapshot.data() == null) {
      final initialData = <String, dynamic>{
        'name': fallbackName,
        'email': email,
        'photoUrl': user.photoURL ?? '',
        'role': email.trim().toLowerCase() == AppConfig.adminEmail
            ? 'admin'
            : 'student',
        'student_id': generatedId,
        'faculty': AppConfig.facultyName,
        'status_label': 'Active student',
        'isDisabled': false,
        'current_gpa': 0.0,
        'credits_completed': 0,
        'total_credits': 140,
        'createdAt': FieldValue.serverTimestamp(),
      };
      await docRef.set(initialData, SetOptions(merge: true));
      return UserProfileModel.fromJson({
        ...initialData,
        'uid': user.uid,
        'createdAt': user.metadata.creationTime ?? DateTime.now(),
      });
    }

    final data = Map<String, dynamic>.from(snapshot.data()!);
    data['uid'] = user.uid;
    data['email'] ??= email;

    // Backfill any missing academic/metadata fields into Firestore so every
    // student document has the complete schema for both Profile & Admin screens.
    final missingFields = <String, dynamic>{};
    if (data['student_id'] == null && data['studentId'] == null) {
      missingFields['student_id'] = generatedId;
      data['student_id'] = generatedId;
    }
    if (data['faculty'] == null) {
      missingFields['faculty'] = AppConfig.facultyName;
      data['faculty'] = AppConfig.facultyName;
    }
    if (data['status_label'] == null && data['statusLabel'] == null) {
      missingFields['status_label'] = data['isDisabled'] == true
          ? 'Disabled'
          : 'Active student';
      data['status_label'] = missingFields['status_label'];
    }
    if (data['isDisabled'] == null) {
      missingFields['isDisabled'] = false;
      data['isDisabled'] = false;
    }
    if (data['current_gpa'] == null &&
        data['currentGpa'] == null &&
        data['gpa'] == null) {
      missingFields['current_gpa'] = 0.0;
      data['current_gpa'] = 0.0;
    }
    if (data['credits_completed'] == null &&
        data['creditsCompleted'] == null &&
        data['credits'] == null) {
      missingFields['credits_completed'] = 0;
      data['credits_completed'] = 0;
    }
    if (data['total_credits'] == null && data['totalCredits'] == null) {
      missingFields['total_credits'] = 140;
      data['total_credits'] = 140;
    }
    if (missingFields.isNotEmpty) {
      await docRef.set(missingFields, SetOptions(merge: true));
    }

    return UserProfileModel.fromJson(data);
  }

  @override
  Future<UserProfileModel> updateProfile({
    required String fullName,
    required String photoUrl,
  }) async {
    final cleanName = fullName.trim();
    final cleanPhotoUrl = photoUrl.trim();

    if (!_hasFirebaseUser) {
      await Future.delayed(const Duration(milliseconds: 150));
      _demoProfile = UserProfileModel(
        uid: _demoProfile.uid,
        fullName: cleanName,
        email: _demoProfile.email,
        photoUrl: cleanPhotoUrl,
        createdAt: _demoProfile.createdAt,
        statusLabel: _demoProfile.statusLabel,
        studentId: _demoProfile.studentId,
        faculty: _demoProfile.faculty,
        currentGpa: _demoProfile.currentGpa,
        creditsCompleted: _demoProfile.creditsCompleted,
        totalCredits: _demoProfile.totalCredits,
      );
      return _demoProfile;
    }

    final user = FirebaseAuth.instance.currentUser!;
    final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);

    await docRef.set({
      'name': cleanName,
      'email': user.email ?? '',
      'photoUrl': cleanPhotoUrl,
    }, SetOptions(merge: true));

    if (user.displayName != cleanName) {
      await user.updateDisplayName(cleanName);
    }

    return fetchProfile();
  }
}
