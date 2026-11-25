import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../services/attendance_service.dart';
import '../widgets/class_info_card.dart';
import 'attendance_list_screen.dart';

class TeacherScreen extends StatelessWidget {
  const TeacherScreen({super.key});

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
                if (session != null) ...[
                  Center(
                    child: QrImageView(
                      data: service.buildQrPayload(session),
                      version: QrVersions.auto,
                      size: 240,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Session ID: ${session.sessionId}',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AttendanceListScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.list_alt),
                    label: const Text('View Attendance List'),
                  ),
                ] else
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