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
    email: 'imohvmedd@akexu.edu.eg',
    photoUrl: '',
    createdAt: DateTime(2024, 9, 15),
    statusLabel: 'Active student',
    studentId: 'AU-2024-1842',
    faculty: 'Computers & Data Science',
    currentGpa: 3.68,
    creditsCompleted: 110,
    totalCredits: 140,
  );

  @override
  Future<UserProfileModel> fetchProfile() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _demoProfile;
  }

  @override
  Future<UserProfileModel> updateProfile({
    required String fullName,
    required String photoUrl,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _demoProfile = UserProfileModel(
      uid: _demoProfile.uid,
      fullName: fullName.trim(),
      email: _demoProfile.email,
      photoUrl: photoUrl.trim(),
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
}
