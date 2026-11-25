import 'package:flutter/material.dart';

import '../services/attendance_service.dart';
import '../widgets/attendance_tile.dart';

class AttendanceListScreen extends StatelessWidget {
  const AttendanceListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = AttendanceService.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance List')),
      body: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final records = service.records;

          if (records.isEmpty) {
            return const Center(child: Text('No attendance recorded yet.'));
          }

          return ListView.separated(
            itemCount: records.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) =>
                AttendanceTile(record: records[index]),
          );
        },
      ),
    );
  }
}