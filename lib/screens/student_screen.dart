import 'package:flutter/material.dart';

import '../data/dummy_data.dart';
import '../models/qr_payload.dart';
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

    final payload = QrPayload.tryParse(scanned);
    if (payload == null) {
      setState(() {
        _resultIsSuccess = false;
        _resultMessage = 'Invalid QR code. Please scan the teacher\'s QR code.';
      });
      return;
    }

    final MarkResult result;
    try {
      result = await _service.markAttendance(
        payload: payload,
        studentId: studentId,
      );
    } catch (e) {
      debugPrint('Mark attendance error: $e');
      if (!mounted) return;
      setState(() {
        _resultIsSuccess = false;
        _resultMessage = 'Could not save. Check your internet and try again.';
      });
      return;
    }
    if (!mounted) return;

    final (isSuccess, message) = switch (result) {
      MarkResult.present => (
          true,
          'Attendance recorded for $studentId. Status: Present.',
        ),
      MarkResult.late => (
          true,
          'Attendance recorded for $studentId. Status: Late.',
        ),
      MarkResult.duplicate => (
          false,
          'Attendance for $studentId was already recorded for this session.',
        ),
      MarkResult.notEnrolled => (
          false,
          'Student ID $studentId is not on the class roster.',
        ),
      MarkResult.expired => (false, 'This QR code has expired.'),
      MarkResult.closed => (false, 'This session is closed.'),
    };

    setState(() {
      _resultIsSuccess = isSuccess;
      _resultMessage = message;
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
                  helperText:
                      'Sample IDs: ${DummyData.sampleStudentIds.join(', ')}',
                  helperMaxLines: 2,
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