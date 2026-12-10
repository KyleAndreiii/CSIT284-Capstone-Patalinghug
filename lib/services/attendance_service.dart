import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../data/dummy_data.dart';
import '../models/attendance_record.dart';
import '../models/class_session.dart';
import '../models/qr_payload.dart';

enum MarkResult { present, late, duplicate, notEnrolled, expired, closed }

/// Keeps a live copy of the Firestore data so the screens can read it.
class AttendanceService extends ChangeNotifier {
  AttendanceService._() {
    _db.collection('sessions').snapshots().listen((snapshot) {
      _sessions
        ..clear()
        ..addAll(snapshot.docs.map((doc) {
          final data = doc.data();
          return ClassSession(
            sessionId: doc.id,
            className: data['className'] as String,
            section: data['section'] as String,
            createdAt: (data['createdAt'] as Timestamp).toDate(),
            expiresAt: (data['expiresAt'] as Timestamp).toDate(),
            isActive: data['isActive'] as bool,
          );
        }));
      notifyListeners();
    }, onError: (Object e) => debugPrint('Sessions error: $e'));

    _db.collection('attendance').snapshots().listen((snapshot) {
      _records
        ..clear()
        // Skip documents saved without a session ID (old test data).
        ..addAll(snapshot.docs
            .where((doc) => doc.data()['sessionId'] != null)
            .map((doc) {
          final data = doc.data();
          return AttendanceRecord(
            attendanceId: doc.id,
            sessionId: data['sessionId'] as String,
            studentId: data['studentId'] as String,
            status: data['status'] as String,
            timestamp: (data['timestamp'] as Timestamp).toDate(),
          );
        }))
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
      notifyListeners();
    }, onError: (Object e) => debugPrint('Attendance error: $e'));
  }

  static final AttendanceService instance = AttendanceService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final List<ClassSession> _sessions = [];
  final List<AttendanceRecord> _records = [];

  /// The most recently created session.
  ClassSession? get currentSession {
    final list = sessions;
    return list.isEmpty ? null : list.first;
  }

  /// All known sessions, newest first.
  List<ClassSession> get sessions {
    final list = List<ClassSession>.of(_sessions);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  ClassSession? sessionById(String sessionId) {
    for (final s in _sessions) {
      if (s.sessionId == sessionId) return s;
    }
    return null;
  }

  /// Creates a new session and closes any session that was still active.
  Future<void> createSession() {
    final batch = _db.batch();
    for (final s in _sessions.where((s) => s.isActive)) {
      batch.update(
        _db.collection('sessions').doc(s.sessionId),
        {'isActive': false},
      );
    }

    final now = DateTime.now();
    batch.set(
      _db.collection('sessions').doc('SES-${now.millisecondsSinceEpoch}'),
      {
        'className': DummyData.className,
        'section': DummyData.section,
        'createdAt': Timestamp.fromDate(now),
        'expiresAt': Timestamp.fromDate(
          now.add(const Duration(minutes: DummyData.sessionDurationMinutes)),
        ),
        'isActive': true,
      },
    );
    return batch.commit();
  }

  /// Closes a session so no more attendance can be recorded.
  Future<void> closeSession(String sessionId) {
    return _db
        .collection('sessions')
        .doc(sessionId)
        .update({'isActive': false});
  }

  /// The text that is encoded inside the QR code.
  String buildQrPayload(ClassSession session) {
    return QrPayload(
      sessionId: session.sessionId,
      createdAt: session.createdAt,
      expiresAt: session.expiresAt,
    ).encode();
  }

  /// Validates and records attendance for one student.
  Future<MarkResult> markAttendance({
    required QrPayload payload,
    required String studentId,
  }) async {
    if (!DummyData.roster.containsKey(studentId)) {
      return MarkResult.notEnrolled;
    }

    final sessionRef = _db.collection('sessions').doc(payload.sessionId);
    // One document per student per session, so duplicates are impossible.
    final recordRef =
        _db.collection('attendance').doc('${payload.sessionId}_$studentId');

    return _db.runTransaction<MarkResult>((transaction) async {
      final session = await transaction.get(sessionRef);
      final data = session.data();
      if (data == null || data['isActive'] != true) return MarkResult.closed;

      final now = DateTime.now();
      if (!now.isBefore((data['expiresAt'] as Timestamp).toDate())) {
        return MarkResult.expired;
      }

      final record = await transaction.get(recordRef);
      if (record.exists) return MarkResult.duplicate;

      final isLate =
          now.difference((data['createdAt'] as Timestamp).toDate()) >
              const Duration(minutes: DummyData.lateAfterMinutes);

      transaction.set(recordRef, {
        'sessionId': payload.sessionId,
        'studentId': studentId,
        'status': isLate ? 'Late' : 'Present',
        'timestamp': Timestamp.fromDate(now),
      });
      return isLate ? MarkResult.late : MarkResult.present;
    });
  }

  /// Records for one session, in the order they were saved.
  List<AttendanceRecord> recordsForSession(String sessionId) {
    return _records.where((r) => r.sessionId == sessionId).toList();
  }

  /// Roster students who have no record in the given session.
  List<String> absentStudentIds(String sessionId) {
    final checkedIn =
        recordsForSession(sessionId).map((r) => r.studentId).toSet();
    return DummyData.roster.keys.where((id) => !checkedIn.contains(id)).toList();
  }
}