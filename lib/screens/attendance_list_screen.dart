import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../services/attendance_service.dart';
import '../widgets/attendance_tile.dart';

/// Shows who is present, late, and absent for ONE session.
class AttendanceListScreen extends StatelessWidget {
  final String sessionId;

  const AttendanceListScreen({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context) {
    final service = AttendanceService.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance List')),
      body: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final session = service.sessionById(sessionId);
          if (session == null) {
            return const Center(child: Text('Session not found.'));
          }

          final records = service.recordsForSession(sessionId);
          final absent = service.absentStudentIds(sessionId);
          final lateCount = records.where((r) => r.status == 'Late').length;
          final presentCount = records.length - lateCount;

          return ListView(
            children: [
              ListTile(
                title: Text('${session.className} - ${session.section}'),
                subtitle: Text(
                  'Session ${session.sessionId}  |  ${session.statusLabel}',
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Present: $presentCount   Late: $lateCount   '
                  'Absent: ${absent.length}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const Divider(),
              _SectionHeader('Checked in (${records.length})'),
              if (records.isEmpty)
                const ListTile(title: Text('No one has checked in yet.')),
              for (final record in records) AttendanceTile(record: record),
              const Divider(),
              _SectionHeader('Absent (${absent.length})'),
              if (absent.isEmpty)
                const ListTile(title: Text('Everyone is accounted for.')),
              for (final id in absent)
                ListTile(
                  leading: const Icon(Icons.person_off),
                  title: Text(id),
                  subtitle: Text(DummyData.roster[id] ?? ''),
                  trailing: const Chip(label: Text('Absent')),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;

  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}