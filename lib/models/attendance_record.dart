class AttendanceRecord {
  final String attendanceId;
  final String sessionId;
  final String studentId;
  final String status;
  final DateTime timestamp;

  const AttendanceRecord({
    required this.attendanceId,
    required this.sessionId,
    required this.studentId,
    required this.status,
    required this.timestamp,
  });
}