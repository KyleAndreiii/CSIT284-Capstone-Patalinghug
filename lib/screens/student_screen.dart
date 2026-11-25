import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../services/attendance_service.dart';
import '../widgets/class_info_card.dart';
import 'scanner_screen.dart';

class StudentScreen extends StatefulWidget {
  const StudentScreen({super.key});

  @override
  State<StudentScreen> createState() => _StudentScreenState();
}

class _StudentScreenState extends State<StudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _studentIdController = TextEditingController();
  final _service = AttendanceService.instance;

  String? _resultMessage;
  bool _resultIsSuccess = false;

  @override
  void dispose() {
    _studentIdController.dispose();
    super.dispose();
  }

  Future<void> _scanAndMarkAttendance() async {
    if (!_formKey.currentState!.validate()) return;

    final studentId = _studentIdController.text.trim();

    final scanned = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ScannerScreen()),
    );

    if (!mounted || scanned == null) return;

    final sessionId = _service.parseQrPayload(scanned);
    if (sessionId == null) {
      setState(() {
        _resultIsSuccess = false;
        _resultMessage = 'Invalid QR code. Please scan the teacher\'s QR code.';
      });
      return;
    }

    final result = _service.markAttendance(
      sessionId: sessionId,
      studentId: studentId,
    );

    setState(() {
      switch (result) {
        case MarkResult.success:
          _resultIsSuccess = true;
          _resultMessage = 'Attendance recorded for $studentId.';
        case MarkResult.duplicate:
          _resultIsSuccess = false;
          _resultMessage =
              'Attendance for $studentId was already recorded for this session.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Student')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const ClassInfoCard(),
              const SizedBox(height: 16),
              TextFormField(
                controller: _studentIdController,
                decoration: InputDecoration(
                  labelText: 'Student ID',
                  hintText: DummyData.sampleStudentIds.first,
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your student ID';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _scanAndMarkAttendance,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('Scan QR Code'),
              ),
              const SizedBox(height: 24),
              if (_resultMessage != null)
                Card(
                  color: _resultIsSuccess
                      ? colorScheme.primaryContainer
                      : colorScheme.errorContainer,
                  child: ListTile(
                    leading: Icon(
                      _resultIsSuccess ? Icons.check_circle : Icons.error,
                    ),
                    title: Text(_resultMessage!),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}