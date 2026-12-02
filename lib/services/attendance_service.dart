import 'package:flutter/foundation.dart';

import '../data/dummy_data.dart';
import '../models/attendance_record.dart';
import '../models/class_session.dart';
import '../models/qr_payload.dart';

enum MarkResult { present, late, duplicate, notEnrolled, expired, closed }

/// Holds sessions and attendance records in memory.
/// When Firestore is added, the internals of this class are replaced.
class AttendanceService extends ChangeNotifier {
  AttendanceService._();

  static final AttendanceService instance = AttendanceService._();

  final List<ClassSession> _sessions = [];
  final List<AttendanceRecord> _records = [];
  String? _currentSessionId;

  /// The session the teacher created most recently on this device.
  ClassSession? get currentSession =>
      _currentSessionId == null ? null : sessionById(_currentSessionId!);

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
  ClassSession createSession() {
    for (var i = 0; i < _sessions.length; i++) {
      if (_sessions[i].isActive) {
        _sessions[i] = _sessions[i].copyWith(isActive: false);
      }
    }

    final now = DateTime.now();
    final session = ClassSession(
      sessionId: 'SES-${now.millisecondsSinceEpoch}',
      className: DummyData.className,
      section: DummyData.section,
      createdAt: now,
      expiresAt: now.add(
        const Duration(minutes: DummyData.sessionDurationMinutes),
      ),
      isActive: true,
    );

    _sessions.add(session);
    _currentSessionId = session.sessionId;
    notifyListeners();
    return session;
  }

  /// Closes a session so no more attendance can be recorded.
  void closeSession(String sessionId) {
    final index = _sessions.indexWhere((s) => s.sessionId == sessionId);
    if (index == -1) return;
    _sessions[index] = _sessions[index].copyWith(isActive: false);
    notifyListeners();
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
  MarkResult markAttendance({
    required QrPayload payload,
    required String studentId,
  }) {
    if (!DummyData.roster.containsKey(studentId)) {
      return MarkResult.notEnrolled;
    }

    final localSession = sessionById(payload.sessionId);
    if (localSession != null && !localSession.isActive) {
      return MarkResult.closed;
    }

    final now = DateTime.now();
    if (!now.isBefore(payload.expiresAt)) {
      return MarkResult.expired;
    }

    final alreadyMarked = _records.any(
      (r) => r.sessionId == payload.sessionId && r.studentId == studentId,
    );
    if (alreadyMarked) return MarkResult.duplicate;

    // A student's phone has not seen this session before, so remember it.
    if (localSession == null) {
      _sessions.add(
        ClassSession(
          sessionId: payload.sessionId,
          className: DummyData.className,
          section: DummyData.section,
          createdAt: payload.createdAt,
          expiresAt: payload.expiresAt,
          isActive: true,
        ),
      );
    }

    final isLate = now.difference(payload.createdAt) >
        const Duration(minutes: DummyData.lateAfterMinutes);

    _records.add(
      AttendanceRecord(
        attendanceId: 'ATT-${now.microsecondsSinceEpoch}',
        sessionId: payload.sessionId,
        studentId: studentId,
        status: isLate ? 'Late' : 'Present',
        timestamp: now,
      ),
    );
    notifyListeners();
    return isLate ? MarkResult.late : MarkResult.present;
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