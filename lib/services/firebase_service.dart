import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Save a scanned QR attendance record
  Future<void> logAttendance({
    required String studentId,
    required String studentName,
  }) async {
    await _db.collection('attendance').add({
      'studentId': studentId,
      'studentName': studentName,
      'timestamp': FieldValue.serverTimestamp(),
      'status': 'Present',
    });
  }

  // Stream live attendance records ordered by newest first
  Stream<QuerySnapshot> getAttendanceStream() {
    return _db
        .collection('attendance')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}