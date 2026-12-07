import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/announcement_model.dart';

class AnnouncementsService {
  AnnouncementsService({DatabaseReference? ref})
    : _ref = ref ??
          (Firebase.apps.isNotEmpty
              ? FirebaseDatabase.instance.ref('announcements')
              : null);

  final DatabaseReference? _ref;

  static const String _localLockKey = 'updates_locked';

  DocumentReference<Map<String, dynamic>>? get _lockDoc =>
      Firebase.apps.isNotEmpty
      ? FirebaseFirestore.instance.collection('app_settings').doc('updates')
      : null;

  // Fallback reactive stores when Firebase is not configured (e.g. demo/test mode).
  static final StreamController<List<Announcement>> _demoController =
      StreamController<List<Announcement>>.broadcast();
  static final StreamController<bool> _demoLockController =
      StreamController<bool>.broadcast();
  static bool _demoLocked = false;
  static final List<Announcement> _demoItems = [
    Announcement(
      id: 'demo_1',
      title: 'Midterm examination schedule published',
      body:
          'The Spring 2026 midterm timetable is now live on the student portal. Please verify your assigned halls and bring your university ID to every exam.',
      timestamp: DateTime.now()
          .subtract(const Duration(hours: 2))
          .millisecondsSinceEpoch,
    ),
    Announcement(
      id: 'demo_2',
      title: 'ACM student chapter registration',
      body:
          'Registration for the Alexandria University ACM competitive programming track is open until Thursday. Weekly problem-solving sessions start next week in Lab 1.',
      timestamp: DateTime.now()
          .subtract(const Duration(days: 1))
          .millisecondsSinceEpoch,
    ),
  ];

  bool get isFirebaseEnabled => _ref != null;

  Box<String>? get _settingsBox => Hive.isBoxOpen('schedule_settings')
      ? Hive.box<String>('schedule_settings')
      : null;

  bool get currentUpdatesLocked {
    final stored = _settingsBox?.get(_localLockKey);
    if (stored != null) return stored == 'true';
    return _demoLocked;
  }

  Stream<bool> watchUpdatesLocked() {
    final lockDoc = _lockDoc;
    if (lockDoc == null) {
      return Stream<bool>.multi((controller) {
        controller.add(currentUpdatesLocked);
        final sub = _demoLockController.stream.listen(
          controller.add,
          onError: controller.addError,
          onDone: controller.close,
        );
        controller.onCancel = sub.cancel;
      });
    }

    return lockDoc.snapshots().map((snapshot) {
      final raw = snapshot.data()?['locked'];
      final locked = raw == true || raw == 'true';
      _settingsBox?.put(_localLockKey, locked ? 'true' : 'false');
      return locked;
    });
  }

  Future<void> setUpdatesLocked(bool locked) async {
    _demoLocked = locked;
    await _settingsBox?.put(_localLockKey, locked ? 'true' : 'false');

    final lockDoc = _lockDoc;
    if (lockDoc == null) {
      _demoLockController.add(locked);
      return;
    }

    await lockDoc.set({
      'locked': locked,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<List<Announcement>> watchAnnouncements() {
    final ref = _ref;
    if (ref == null) {
      return Stream<List<Announcement>>.multi((controller) {
        controller.add(List<Announcement>.unmodifiable(_demoItems));
        final sub = _demoController.stream.listen(
          controller.add,
          onError: controller.addError,
          onDone: controller.close,
        );
        controller.onCancel = sub.cancel;
      });
    }

    return ref.onValue.map((event) {
      final items = <Announcement>[];

      for (final child in event.snapshot.children) {
        final raw = child.value;
        if (raw is Map) {
          final item = Announcement.fromMap(child.key ?? '', raw);
          if (item.title.isNotEmpty || item.body.isNotEmpty) {
            items.add(item);
          }
        }
      }

      // Newest announcements first
      items.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return items;
    });
  }

  Future<void> addAnnouncement({
    required String title,
    required String body,
  }) async {
    final ref = _ref;
    if (ref == null) {
      final now = DateTime.now().millisecondsSinceEpoch;
      _demoItems.insert(
        0,
        Announcement(
          id: 'local_$now',
          title: title.trim(),
          body: body.trim(),
          timestamp: now,
        ),
      );
      _demoController.add(List<Announcement>.unmodifiable(_demoItems));
      return;
    }

    final newRef = ref.push();
    await newRef.set({
      'title': title.trim(),
      'body': body.trim(),
      'timestamp': ServerValue.timestamp,
    });
  }

  Future<void> updateAnnouncement({
    required String id,
    required String title,
    required String body,
  }) async {
    final ref = _ref;
    if (ref == null) {
      final index = _demoItems.indexWhere((item) => item.id == id);
      if (index != -1) {
        _demoItems[index] = Announcement(
          id: id,
          title: title.trim(),
          body: body.trim(),
          timestamp: _demoItems[index].timestamp,
        );
        _demoController.add(List<Announcement>.unmodifiable(_demoItems));
      }
      return;
    }

    await ref.child(id).update({
      'title': title.trim(),
      'body': body.trim(),
    });
  }

  Future<void> deleteAnnouncement(String id) async {
    final ref = _ref;
    if (ref == null) {
      _demoItems.removeWhere((item) => item.id == id);
      _demoController.add(List<Announcement>.unmodifiable(_demoItems));
      return;
    }

    await ref.child(id).remove();
  }
}
