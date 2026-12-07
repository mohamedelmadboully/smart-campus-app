import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:smart_campus_app/features/auth/data/services/auth_validators.dart';
import 'package:smart_campus_app/features/schedule/data/datasources/schedule_local_datasource.dart';

void main() {
  late Directory hiveDirectory;
  late ScheduleLocalDataSourceImpl dataSource;

  setUpAll(() async {
    hiveDirectory = await Directory.systemTemp.createTemp('schedule-test-');
    Hive.init(hiveDirectory.path);
    await Hive.openBox<Map>('registered_classes');
    await Hive.openBox<Map>('schedule_classes');
    await Hive.openBox<String>('schedule_settings');
    dataSource = ScheduleLocalDataSourceImpl();
  });

  tearDownAll(() async {
    await Hive.close();
    await hiveDirectory.delete(recursive: true);
  });

  test(
    'catalog prerequisites come from the same semester in the previous year '
    'and classes create lecture, lab, and pending approval when registered',
    () async {
      final catalog = dataSource.getCatalog();
      final coursesByCode = {for (final course in catalog) course.code: course};
      expect(coursesByCode, hasLength(catalog.length));

      for (final course in catalog) {
        for (final prerequisiteCode in course.prerequisites) {
          final prereq = coursesByCode[prerequisiteCode];
          expect(prereq, isNotNull);
          expect(prereq!.semester, equals(course.semester));
          expect(prereq.year, isNot(course.year));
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

      // Admin approval lock workflow
      expect(dataSource.getCourseApprovalStatus(course.code), 'pending');
      expect(dataSource.isCourseLocked(course.code), isFalse);

      await dataSource.setCourseApprovalStatus(course.code, 'accepted');
      expect(dataSource.getCourseApprovalStatus(course.code), 'accepted');
      expect(dataSource.isCourseLocked(course.code), isTrue);
    },
  );

  test('AuthValidators enforces @alexu.eg domain and password complexity', () {
    expect(AuthValidators.validateEmail('student@gmail.com'), isNotNull);
    expect(AuthValidators.validateEmail('student@alexu.edu.eg'), isNotNull);
    expect(AuthValidators.validateEmail('student@alexu.eg'), isNull);
    expect(AuthValidators.validateEmail('admin@alexu.eg'), isNull);
    expect(AuthValidators.isAdminEmail('admin@alexu.eg'), isTrue);
    expect(AuthValidators.isAdminEmail('student@alexu.eg'), isFalse);

    expect(
      AuthValidators.validatePassword('short1A', isRegister: true),
      isNotNull,
    );
    expect(
      AuthValidators.validatePassword('lowercase123', isRegister: true),
      isNotNull,
    );
    expect(
      AuthValidators.validatePassword('UPPERCASE123', isRegister: true),
      isNotNull,
    );
    expect(
      AuthValidators.validatePassword('NoNumbersHere', isRegister: true),
      isNotNull,
    );
    expect(
      AuthValidators.validatePassword('Campus2026', isRegister: true),
      isNull,
    );
  });
}
