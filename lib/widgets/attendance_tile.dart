import 'package:flutter/material.dart';

import '../models/attendance_record.dart';

/// One row in the attendance list.
class AttendanceTile extends StatelessWidget {
  final AttendanceRecord record;

  const AttendanceTile({super.key, required this.record});

  String _formatTime(DateTime t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${t.year}-${two(t.month)}-${two(t.day)} '
        '${two(t.hour)}:${two(t.minute)}:${two(t.second)}';
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.person),
      title: Text(record.studentId),
      subtitle: Text(_formatTime(record.timestamp)),
      trailing: Chip(label: Text(record.status)),
    );
  }
}