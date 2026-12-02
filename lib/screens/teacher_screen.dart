import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../data/dummy_data.dart';
import '../models/class_session.dart';
import '../services/attendance_service.dart';
import '../utils/format.dart';
import '../widgets/class_info_card.dart';
import 'attendance_list_screen.dart';

class TeacherScreen extends StatelessWidget {
  const TeacherScreen({super.key});

  List<Widget> _sessionSection(
    BuildContext context,
    AttendanceService service,
    ClassSession session,
  ) {
    final checkedIn = service.recordsForSession(session.sessionId).length;

    return [
      if (session.isOpen)
        Center(
          child: QrImageView(
            data: service.buildQrPayload(session),
            version: QrVersions.auto,
            size: 240,
            backgroundColor: Colors.white,
          ),
        )
      else
        Card(
          child: ListTile(
            leading: const Icon(Icons.lock),
            title: Text('Session ${session.statusLabel.toLowerCase()}'),
            subtitle: const Text(
              'Generate a new session to get a new QR code.',
            ),
          ),
        ),
      const SizedBox(height: 16),
      Text('Session ID: ${session.sessionId}', textAlign: TextAlign.center),
      const SizedBox(height: 4),
      Text(
        'Status: ${session.statusLabel}  |  Expires: '
        '${formatClock(session.expiresAt)}',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 4),
      Text(
        'Checked in: $checkedIn / ${DummyData.roster.length}',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 16),
      if (session.isOpen) ...[
        OutlinedButton.icon(
          onPressed: () => service.closeSession(session.sessionId),
          icon: const Icon(Icons.lock),
          label: const Text('Close Session'),
        ),
        const SizedBox(height: 12),
      ],
      OutlinedButton.icon(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) =>
                  AttendanceListScreen(sessionId: session.sessionId),
            ),
          );
        },
        icon: const Icon(Icons.list_alt),
        label: const Text('View Attendance List'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final service = AttendanceService.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Teacher')),
      body: ListenableBuilder(
        listenable: service,
        builder: (context, _) {
          final session = service.currentSession;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ClassInfoCard(),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => service.createSession(),
                  icon: const Icon(Icons.qr_code),
                  label: Text(
                    session == null
                        ? 'Generate QR Code'
                        : 'Generate New Session',
                  ),
                ),
                const SizedBox(height: 24),
                if (session != null)
                  ..._sessionSection(context, service, session)
                else
                  const Text(
                    'No active session. Tap "Generate QR Code" to start.',
                    textAlign: TextAlign.center,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}