import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../services/attendance_service.dart';
import '../utils/format.dart';
import 'attendance_list_screen.dart';

/// Lists every session, newest first.
class SessionHistoryScreen extends StatelessWidget {
  const SessionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = AttendanceService.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Session History')),
      body: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final sessions = service.sessions;

          if (sessions.isEmpty) {
            return const Center(child: Text('No sessions yet.'));
          }

          return ListView.separated(
            itemCount: sessions.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final session = sessions[index];
              final checkedIn =
                  service.recordsForSession(session.sessionId).length;

              return ListTile(
                leading: const Icon(Icons.event),
                title: Text(formatDateTime(session.createdAt)),
                subtitle: Text(
                  '${session.sessionId}  |  ${session.statusLabel}',
                ),
                trailing: Text('$checkedIn / ${DummyData.roster.length}'),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          AttendanceListScreen(sessionId: session.sessionId),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}