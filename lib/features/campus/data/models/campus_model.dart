import '../../domain/entities/campus_entity.dart';

class CampusModel extends CampusEntity {
  const CampusModel({
    required super.name,
    required super.country,
    required super.stateProvince,
    required super.domains,
    required super.webPages,
  });

  factory CampusModel.fromJson(Map<String, dynamic> json) {
    return CampusModel(
      name: (json['name'] as String?)?.trim() ?? '',
      country: (json['country'] as String?)?.trim() ?? '',
      stateProvince:
          (json['state-province'] as String?)?.trim() ?? 'Not specified',
      domains:
          (json['domains'] as List<dynamic>?)
              ?.whereType<String>()
              .where((value) => value.trim().isNotEmpty)
              .toList() ??
          const [],
      webPages:
          (json['web_pages'] as List<dynamic>?)
              ?.whereType<String>()
              .where((value) => value.trim().isNotEmpty)
              .toList() ??
          const [],
    );
  }
}
