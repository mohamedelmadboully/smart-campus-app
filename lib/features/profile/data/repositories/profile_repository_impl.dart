import '../../domain/entities/user_profile_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;

  const ProfileRepositoryImpl(this.remoteDataSource);

  @override
  Future<UserProfileEntity> getProfile() {
    return remoteDataSource.fetchProfile();
  }

  @override
  Future<UserProfileEntity> updateProfile({
    required String fullName,
    required String photoUrl,
  }) {
    return remoteDataSource.updateProfile(
      fullName: fullName,
      photoUrl: photoUrl,
    );
  }
}
