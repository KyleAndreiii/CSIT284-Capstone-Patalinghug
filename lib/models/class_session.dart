class ClassSession {
  final String sessionId;
  final String className;
  final String section;
  final DateTime createdAt;
  final bool isActive;

  const ClassSession({
    required this.sessionId,
    required this.className,
    required this.section,
    required this.createdAt,
    required this.isActive,
  });
}