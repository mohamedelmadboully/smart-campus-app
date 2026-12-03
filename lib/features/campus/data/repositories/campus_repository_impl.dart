import '../../domain/entities/campus_entity.dart';
import '../../domain/repositories/campus_repository.dart';
import '../datasources/campus_remote_datasource.dart';

class CampusRepositoryImpl implements CampusRepository {
  final CampusRemoteDataSource remoteDataSource;

  const CampusRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<CampusEntity>> getCampuses() {
    return remoteDataSource.fetchCampuses();
  }
}
