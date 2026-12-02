/// Sample data used while the app runs locally.
/// The project supports ONE class/section only.
class DummyData {
  DummyData._();

  static const String className = 'Capstone Project';
  static const String section = 'BSIT-3A';

  /// A QR code stops working this many minutes after it is created.
  static const int sessionDurationMinutes = 30;

  /// A student who scans after this many minutes is marked "Late".
  static const int lateAfterMinutes = 15;

  /// Class roster: student ID -> student name.
  static const Map<String, String> roster = {
    '2023-00101': 'Juan Dela Cruz',
    '2023-00102': 'Maria Santos',
    '2023-00103': 'Pedro Reyes',
    '2023-00104': 'Ana Lopez',
    '2023-00105': 'Jose Garcia',
  };

  static List<String> get sampleStudentIds => roster.keys.toList();
}