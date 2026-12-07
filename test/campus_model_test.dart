import 'package:flutter_test/flutter_test.dart';
import 'package:smart_campus_app/features/campus/data/models/campus_model.dart';

void main() {
  test('CampusModel parses university JSON', () {
    final campus = CampusModel.fromJson({
      'name': 'Alexandria University',
      'country': 'Egypt',
      'state-province': 'Alexandria',
      'domains': ['alexu.edu.eg'],
      'web_pages': ['http://www.alexu.edu.eg/'],
    });

    expect(campus.name, 'Alexandria University');
    expect(campus.country, 'Egypt');
    expect(campus.stateProvince, 'Alexandria');
    expect(campus.domains, ['alexu.edu.eg']);
    expect(campus.webPages, ['http://www.alexu.edu.eg/']);
  });

  test('CampusModel handles missing optional fields', () {
    final campus = CampusModel.fromJson({
      'name': 'Demo University',
      'country': 'Egypt',
    });

    expect(campus.stateProvince, 'Not specified');
    expect(campus.domains, isEmpty);
    expect(campus.webPages, isEmpty);
  });
}
