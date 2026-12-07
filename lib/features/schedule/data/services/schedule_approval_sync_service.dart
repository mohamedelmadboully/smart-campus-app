import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/schedule_models.dart';

class StudentCourseApprovalItem {
  final String code;
  final String name;
  final int creditHours;
  final String status; // 'pending' | 'accepted' | 'rejected'

  const StudentCourseApprovalItem({
    required this.code,
    required this.name,
    required this.creditHours,
    required this.status,
  });

  factory StudentCourseApprovalItem.fromMap(Map<dynamic, dynamic> map) {
    return StudentCourseApprovalItem(
      code: (map['code'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      creditHours: (map['creditHours'] as num?)?.toInt() ?? 3,
      status: (map['status'] ?? 'pending').toString(),
    );
  }

  Map<String, dynamic> toMap() => {
    'code': code,
    'name': name,
    'creditHours': creditHours,
    'status': status,
  };
}

class StudentScheduleRequest {
  final String uid;
  final String studentName;
  final String studentEmail;
  final List<StudentCourseApprovalItem> courses;
  final DateTime? updatedAt;

  const StudentScheduleRequest({
    required this.uid,
    required this.studentName,
    required this.studentEmail,
    required this.courses,
    this.updatedAt,
  });

  factory StudentScheduleRequest.fromDoc(
    String uid,
    Map<String, dynamic> data,
  ) {
    final rawCourses = data['courses'];
    final items = <StudentCourseApprovalItem>[];
    if (rawCourses is Map) {
      for (final entry in rawCourses.entries) {
        if (entry.value is Map) {
          final map = Map<dynamic, dynamic>.from(entry.value as Map);
          map['code'] ??= entry.key.toString();
          items.add(StudentCourseApprovalItem.fromMap(map));
        }
      }
    }
    items.sort((a, b) => a.code.compareTo(b.code));

    DateTime? updated;
    final rawUpdated = data['updatedAt'];
    if (rawUpdated is Timestamp) {
      updated = rawUpdated.toDate();
    } else if (rawUpdated is String) {
      updated = DateTime.tryParse(rawUpdated);
    }

    return StudentScheduleRequest(
      uid: uid,
      studentName: (data['studentName'] ?? 'Student').toString(),
      studentEmail: (data['studentEmail'] ?? '').toString(),
      courses: items,
      updatedAt: updated,
    );
  }
}

/// Syncs student course registrations and Admin approval decisions across devices
/// via Cloud Firestore (`schedule_requests/{uid}`), while staying 100% offline-safe.
class ScheduleApprovalSyncService {
  static const String _collection = 'schedule_requests';

  bool get isFirebaseEnabled => Firebase.apps.isNotEmpty;

  CollectionReference<Map<String, dynamic>>? get _ref => isFirebaseEnabled
      ? FirebaseFirestore.instance.collection(_collection)
      : null;

  /// Pushes the signed-in student's registered courses to Firestore so Admin
  /// on another device can see and review them in real time.
  Future<void> syncStudentCourses({
    required List<ScheduleCourse> courses,
    required String Function(String courseCode) statusForCode,
    String? studentNameOverride,
    String? studentEmailOverride,
  }) async {
    final ref = _ref;
    if (ref == null) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final docRef = ref.doc(user.uid);
      final existingSnap = await docRef.get();
      final existingCourses = <String, Map<String, dynamic>>{};
      final rawExisting = existingSnap.data()?['courses'];
      if (rawExisting is Map) {
        for (final entry in rawExisting.entries) {
          if (entry.value is Map) {
            existingCourses[entry.key.toString()] = Map<String, dynamic>.from(
              entry.value as Map,
            );
          }
        }
      }

      final coursesMap = <String, dynamic>{};
      for (final course in courses) {
        // Preserve Admin's 'accepted' status if already accepted in Firestore.
        final remoteStatus =
            existingCourses[course.code]?['status']?.toString();
        final resolvedStatus = remoteStatus == 'accepted'
            ? 'accepted'
            : statusForCode(course.code);
        coursesMap[course.code] = StudentCourseApprovalItem(
          code: course.code,
          name: course.name,
          creditHours: course.creditHours,
          status: resolvedStatus,
        ).toMap();
      }

      final email = studentEmailOverride ?? user.email ?? '';
      final name = (studentNameOverride?.trim().isNotEmpty ?? false)
          ? studentNameOverride!.trim()
          : ((user.displayName?.trim().isNotEmpty ?? false)
                ? user.displayName!.trim()
                : (email.contains('@') ? email.split('@').first : 'Student'));

      await docRef.set({
        'uid': user.uid,
        'studentName': name,
        'studentEmail': email,
        'courses': coursesMap,
        'removedCodes': FieldValue.arrayRemove(
          courses.map((c) => c.code).toList(),
        ),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      // Offline / Airplane mode: local Hive remains source of truth.
    }
  }

  /// Live stream of course statuses (`{courseCode: 'pending'|'accepted'|'removed'}`)
  /// for the currently signed-in student.
  Stream<Map<String, String>> watchCurrentStudentStatuses() {
    final ref = _ref;
    if (ref == null) return const Stream.empty();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Stream.empty();

    return ref.doc(user.uid).snapshots().map((snapshot) {
      final result = <String, String>{};
      final data = snapshot.data();
      final rawRemoved = data?['removedCodes'];
      if (rawRemoved is List) {
        for (final code in rawRemoved) {
          result[code.toString()] = 'removed';
        }
      }
      final rawCourses = data?['courses'];
      if (rawCourses is Map) {
        for (final entry in rawCourses.entries) {
          if (entry.value is Map) {
            final status = (entry.value as Map)['status']?.toString();
            if (status != null && status.isNotEmpty) {
              result[entry.key.toString()] = status;
            }
          }
        }
      }
      return result;
    });
  }

  /// Live stream of ALL student schedule requests for the Admin console.
  Stream<List<StudentScheduleRequest>> watchAllStudentRequests() {
    final ref = _ref;
    if (ref == null) return Stream.value(const []);

    return ref.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => StudentScheduleRequest.fromDoc(doc.id, doc.data()))
          .where((req) => req.courses.isNotEmpty)
          .toList();
      list.sort((a, b) {
        final aTime = a.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = b.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime);
      });
      return list;
    });
  }

  /// Admin action: Accept & Lock, Reject, or Unlock a specific student's course.
  Future<void> setStudentCourseStatus({
    required String studentUid,
    required String courseCode,
    required String status,
  }) async {
    final ref = _ref;
    if (ref == null) return;
    await ref.doc(studentUid).set({
      'courses': {
        courseCode: {'status': status},
      },
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Admin action: Remove a course completely from a student's submission so
  /// it disappears from Admin's list and is unregistered on the student's phone.
  Future<void> removeCourseForStudent({
    required String studentUid,
    required String courseCode,
  }) async {
    final ref = _ref;
    if (ref == null) return;
    await ref.doc(studentUid).update({
      'courses.$courseCode': FieldValue.delete(),
      'removedCodes': FieldValue.arrayUnion([courseCode]),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Admin action: Accept & Lock all courses for a student in one tap.
  Future<void> acceptAllCoursesForStudent({
    required String studentUid,
    required List<String> courseCodes,
  }) async {
    final ref = _ref;
    if (ref == null || courseCodes.isEmpty) return;
    final updates = <String, dynamic>{};
    for (final code in courseCodes) {
      updates[code] = {'status': 'accepted'};
    }
    await ref.doc(studentUid).set({
      'courses': updates,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
