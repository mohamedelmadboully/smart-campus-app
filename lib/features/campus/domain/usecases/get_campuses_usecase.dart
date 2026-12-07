import '../entities/campus_entity.dart';
import '../repositories/campus_repository.dart';

class GetCampusesUseCase {
  final CampusRepository repository;

  const GetCampusesUseCase(this.repository);

  Future<List<CampusEntity>> call() => repository.getCampuses();
}
