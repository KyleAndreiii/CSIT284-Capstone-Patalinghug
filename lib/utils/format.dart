String _two(int n) => n.toString().padLeft(2, '0');

/// Example: 2026-12-02 14:05:09
String formatDateTime(DateTime t) {
  return '${t.year}-${_two(t.month)}-${_two(t.day)} '
      '${_two(t.hour)}:${_two(t.minute)}:${_two(t.second)}';
}

/// Example: 14:05
String formatClock(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';