import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:smart_campus_app/features/schedule/data/datasources/schedule_local_datasource.dart';

void main() {
  late Directory hiveDirectory;
  late ScheduleLocalDataSourceImpl dataSource;

  setUpAll(() async {
    hiveDirectory = await Directory.systemTemp.createTemp('schedule-test-');
    Hive.init(hiveDirectory.path);
    await Hive.openBox<Map>('registered_classes');
    await Hive.openBox<Map>('schedule_classes');
    dataSource = ScheduleLocalDataSourceImpl();
  });

  tearDownAll(() async {
    await Hive.close();
    await hiveDirectory.delete(recursive: true);
  });

  test('catalog prerequisites are from the opposite semester and classes '
      'create their lecture and lab when registered', () async {
    final catalog = dataSource.getCatalog();
    final coursesByCode = {for (final course in catalog) course.code: course};
    expect(coursesByCode, hasLength(catalog.length));

    for (final course in catalog) {
      for (final prerequisiteCode in course.prerequisites) {
        expect(coursesByCode[prerequisiteCode], isNotNull);
        expect(
          coursesByCode[prerequisiteCode]!.semester,
          isNot(course.semester),
        );
      }
    }

    final course = catalog.firstWhere((course) => course.creditHours == 3);
    await dataSource.registerCourse(course);

    expect(dataSource.getCompletedCourseCodes(), contains(course.code));
    expect(
      dataSource
          .getRegisteredSessions()
          .where((session) => session.courseCode == course.code)
          .map((session) => session.type)
          .toSet(),
      {'Lecture', 'Lab'},
    );
  });
}
