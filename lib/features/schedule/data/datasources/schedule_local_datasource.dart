import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/schedule_models.dart';

abstract class ScheduleLocalDataSource {
  List<ScheduleCourse> getCatalog();
  List<ScheduleSession> getRegisteredSessions();
  List<String> getCompletedCourseCodes();
  List<ScheduleSession> getCourseSessions(ScheduleCourse course);
  Future<void> registerCourse(ScheduleCourse course);
  Future<void> unregisterCourse(String courseCode);
  Future<void> updateSession(ScheduleSession session);
  Future<void> addSession(ScheduleSession session);
  Future<void> deleteSession(String sessionId);
  String getCourseApprovalStatus(String courseCode);
  bool isCourseLocked(String courseCode);
  Future<void> setCourseApprovalStatus(String courseCode, String status);
}

class ScheduleLocalDataSourceImpl implements ScheduleLocalDataSource {
  Box<Map>? get registeredBox => Hive.isBoxOpen('registered_classes')
      ? Hive.box<Map>('registered_classes')
      : null;
  Box<Map>? get scheduleBox => Hive.isBoxOpen('schedule_classes')
      ? Hive.box<Map>('schedule_classes')
      : null;
  Box<String>? get settingsBox => Hive.isBoxOpen('schedule_settings')
      ? Hive.box<String>('schedule_settings')
      : null;

  static const days = [
    'Saturday',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
  ];

  @override
  List<ScheduleCourse> getCatalog() {
    const names = [
      'Programming Fundamentals',
      'Discrete Mathematics',
      'Data Structures',
      'Computer Organization',
      'Object-Oriented Programming',
      'Database Systems',
      'Operating Systems',
      'Algorithms',
      'Computer Networks',
      'Software Engineering',
      'Artificial Intelligence',
      'Web Development',
      'Digital Logic Design',
      'Calculus for Computing',
      'Linear Algebra',
      'Data Communications',
      'Formal Languages',
      'Human-Computer Interaction',
      'Compiler Design',
      'Machine Learning',
      'Cyber Security',
      'Mobile Computing',
      'Cloud Computing',
      'Distributed Systems',
      'Computer Graphics',
      'Information Retrieval',
      'Data Mining',
      'Parallel Computing',
      'Wireless Networks',
      'Game Development',
      'Software Testing',
      'Advanced Databases',
      'Big Data Analytics',
      'Natural Language Processing',
      'Blockchain Fundamentals',
      'Internet of Things',
      'Computer Vision',
      'Bioinformatics',
      'Digital Forensics',
      'Quantum Computing',
      'Robotics',
      'Graduation Project',
    ];
    final courses = <ScheduleCourse>[];
    for (var i = 0; i < names.length; i++) {
      final year = 'Year ${(i ~/ 10) + 1}';
      final semester = i.isEven ? 'Spring' : 'Fall';
      // Each semester's prerequisites come from the same semester in the
      // previous academic year. Never point at a course in the same semester.
      final prerequisites = i < 10 ? <String>[] : <String>[courses[i - 10].code];
      courses.add(
        ScheduleCourse(
          code: 'CS${100 + i * 10}',
          name: names[i],
          creditHours: 3,
          year: year,
          semester: semester,
          prerequisites: prerequisites,
        ),
      );
    }
    const twoCreditNames = [
      'Academic Writing',
      'CS Ethics',
      'Technical Communication',
      'Entrepreneurship',
      'Research Methods',
      'Career Development',
      'Seminar on Innovation',
      'Open Source Practices',
      'Professional Development',
      'Presentation Skills',
      'Science of Computing',
      'Independent Study',
    ];
    for (var i = 0; i < twoCreditNames.length; i++) {
      courses.add(
        ScheduleCourse(
          code: 'CS2-${i < 10 ? '0$i' : i}',
          name: twoCreditNames[i],
          creditHours: 2,
          year: 'Year ${((i ~/ 3) + 1)}',
          semester: i.isEven ? 'Spring' : 'Fall',
          prerequisites: const [],
        ),
      );
    }
    return courses;
  }

  @override
  List<ScheduleSession> getRegisteredSessions() {
    final box = scheduleBox;
    if (box == null) return [];
    final now = DateTime.now();
    final sessions = box.values
        .map((value) => ScheduleSession.fromMap(value))
        .toList();
    for (var index = 0; index < sessions.length; index++) {
      final session = sessions[index];
      final expiry = session.temporaryUntil;
      if (expiry == null || expiry.isAfter(now)) continue;

      final restored = session.copyWith(
        day: session.originalDay,
        period: session.originalPeriod,
        clearTemporaryChange: true,
      );
      unawaited(box.put(restored.id, restored.toMap()));
      sessions[index] = restored;
    }
    return sessions;
  }

  @override
  List<String> getCompletedCourseCodes() =>
      registeredBox?.values
          .map((value) => value['code'] ?? value['courseCode'])
          .whereType<String>()
          .toList() ??
      [];

  @override
  List<ScheduleSession> getCourseSessions(ScheduleCourse course) {
    final courseIndex = getCatalog().indexWhere(
      (item) => item.code == course.code,
    );
    if (courseIndex < 0) {
      throw StateError('Course ${course.code} is not in the catalog.');
    }
    final day = days[courseIndex % days.length];
    final lecturePeriod = (courseIndex ~/ days.length) % 6;
    return [
      ScheduleSession(
        id: '${course.code}-lecture',
        courseCode: course.code,
        courseName: course.name,
        type: 'Lecture',
        day: day,
        period: lecturePeriod,
        location: 'Lecture Hall ${(courseIndex % 6) + 1}',
      ),
      if (course.creditHours == 3)
        ScheduleSession(
          id: '${course.code}-lab',
          courseCode: course.code,
          courseName: course.name,
          type: 'Lab',
          day: days[(courseIndex + 2) % days.length],
          period: (lecturePeriod + 2) % 6,
          location: 'Lab ${(courseIndex % 8) + 1}',
        ),
    ];
  }

  @override
  Future<void> registerCourse(ScheduleCourse course) async {
    await registeredBox?.put(course.code, course.toMap());
    await settingsBox?.put('approval_${course.code}', 'pending');
    for (final session in getCourseSessions(course)) {
      await scheduleBox?.put(session.id, session.toMap());
    }
  }

  @override
  Future<void> unregisterCourse(String courseCode) async {
    await registeredBox?.delete(courseCode);
    await settingsBox?.delete('approval_$courseCode');
    final ids =
        scheduleBox?.values
            .map((value) => ScheduleSession.fromMap(value))
            .where((session) => session.courseCode == courseCode)
            .map((session) => session.id)
            .toList() ??
        [];
    for (final id in ids) {
      await scheduleBox?.delete(id);
    }
  }

  @override
  Future<void> updateSession(ScheduleSession session) =>
      scheduleBox?.put(session.id, session.toMap()) ?? Future.value();

  @override
  Future<void> addSession(ScheduleSession session) =>
      scheduleBox?.put(session.id, session.toMap()) ?? Future.value();

  @override
  Future<void> deleteSession(String sessionId) =>
      scheduleBox?.delete(sessionId) ?? Future.value();

  @override
  String getCourseApprovalStatus(String courseCode) =>
      settingsBox?.get('approval_$courseCode') ?? 'pending';

  @override
  bool isCourseLocked(String courseCode) =>
      getCourseApprovalStatus(courseCode) == 'accepted';

  @override
  Future<void> setCourseApprovalStatus(String courseCode, String status) =>
      settingsBox?.put('approval_$courseCode', status) ?? Future.value();
}



