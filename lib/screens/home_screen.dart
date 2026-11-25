import 'package:flutter/material.dart';

import '../widgets/class_info_card.dart';
import 'attendance_list_screen.dart';
import 'student_screen.dart';
import 'teacher_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QR Attendance Checker')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ClassInfoCard(),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _open(context, const TeacherScreen()),
              icon: const Icon(Icons.qr_code),
              label: const Text('Teacher'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _open(context, const StudentScreen()),
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Student'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _open(context, const AttendanceListScreen()),
              icon: const Icon(Icons.list_alt),
              label: const Text('Attendance List'),
            ),
          ],
        ),
      ),
    );
  }
}