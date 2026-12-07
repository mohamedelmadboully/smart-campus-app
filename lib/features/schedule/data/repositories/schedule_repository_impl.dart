import '../datasources/schedule_local_datasource.dart';
import '../models/schedule_models.dart';

class ScheduleRepositoryImpl {
  final ScheduleLocalDataSource dataSource;

  ScheduleRepositoryImpl(this.dataSource);

  List<ScheduleCourse> getCatalog() => dataSource.getCatalog();
  List<ScheduleSession> getSessions() => dataSource.getRegisteredSessions();
  List<String> getCompletedCourseCodes() =>
      dataSource.getCompletedCourseCodes();
  List<ScheduleSession> getCourseSessions(ScheduleCourse course) =>
      dataSource.getCourseSessions(course);

  Future<void> registerCourse(ScheduleCourse course) =>
      dataSource.registerCourse(course);
  Future<void> unregisterCourse(String code) =>
      dataSource.unregisterCourse(code);
  Future<void> updateSession(ScheduleSession session) =>
      dataSource.updateSession(session);
  Future<void> addSession(ScheduleSession session) =>
      dataSource.addSession(session);
  Future<void> deleteSession(String id) => dataSource.deleteSession(id);
  String getCourseApprovalStatus(String courseCode) =>
      dataSource.getCourseApprovalStatus(courseCode);
  bool isCourseLocked(String courseCode) =>
      dataSource.isCourseLocked(courseCode);
  Future<void> setCourseApprovalStatus(String courseCode, String status) =>
      dataSource.setCourseApprovalStatus(courseCode, status);
}
