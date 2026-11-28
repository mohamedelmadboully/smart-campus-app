import '../entities/home_item_entity.dart';
import '../repositories/home_repository.dart';

class GetHomeDataUseCase {
  final HomeRepository repository;

  const GetHomeDataUseCase(this.repository);

  Future<HomeDataEntity> call() {
    return repository.getHomeData();
  }
}