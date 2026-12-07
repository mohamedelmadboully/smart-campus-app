import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/campus_model.dart';

abstract class CampusRemoteDataSource {
  Future<List<CampusModel>> fetchCampuses();
}

class CampusRemoteDataSourceImpl implements CampusRemoteDataSource {
  final ApiClient apiClient;

  CampusRemoteDataSourceImpl({ApiClient? apiClient})
    : apiClient = apiClient ?? ApiClient();

  @override
  Future<List<CampusModel>> fetchCampuses() async {
    final decoded = await apiClient.get(ApiEndpoints.egyptUniversities);
    if (decoded is! List) {
      throw const ApiException(
        'The campus service returned an unexpected data format.',
      );
    }

    return decoded
        .whereType<Map>()
        .map((item) => CampusModel.fromJson(Map<String, dynamic>.from(item)))
        .where((campus) => campus.name.isNotEmpty)
        .toList();
  }
}
