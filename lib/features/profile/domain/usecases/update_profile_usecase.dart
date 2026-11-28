import '../entities/user_profile_entity.dart';
import '../repositories/profile_repository.dart';

class UpdateProfileUseCase {
  final ProfileRepository repository;

  const UpdateProfileUseCase(this.repository);

  Future<UserProfileEntity> call({
    required String fullName,
    required String photoUrl,
  }) {
    return repository.updateProfile(
      fullName: fullName,
      photoUrl: photoUrl,
    );
  }
}
