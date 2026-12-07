import '../entities/campus_entity.dart';

abstract class CampusRepository {
  Future<List<CampusEntity>> getCampuses();
}
