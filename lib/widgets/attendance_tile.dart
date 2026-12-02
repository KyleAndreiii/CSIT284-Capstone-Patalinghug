import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../models/attendance_record.dart';
import '../utils/format.dart';

/// One row for a student who checked in.
class AttendanceTile extends StatelessWidget {
  final AttendanceRecord record;

  const AttendanceTile({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    final isLate = record.status == 'Late';
    final name = DummyData.roster[record.studentId];

    return ListTile(
      leading: Icon(isLate ? Icons.schedule : Icons.check_circle),
      title: Text(record.studentId),
      subtitle: Text(
        name == null
            ? formatDateTime(record.timestamp)
            : '$name  |  ${formatDateTime(record.timestamp)}',
      ),
      trailing: Chip(label: Text(record.status)),
    );
  }
}