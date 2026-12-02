class ClassSession {
  final String sessionId;
  final String className;
  final String section;
  final DateTime createdAt;
  final DateTime expiresAt;
  final bool isActive;

  const ClassSession({
    required this.sessionId,
    required this.className,
    required this.section,
    required this.createdAt,
    required this.expiresAt,
    required this.isActive,
  });

  /// True while the session is not closed and has not expired.
  bool get isOpen => isActive && DateTime.now().isBefore(expiresAt);

  String get statusLabel {
    if (!isActive) return 'Closed';
    if (!DateTime.now().isBefore(expiresAt)) return 'Expired';
    return 'Open';
  }

  ClassSession copyWith({bool? isActive}) {
    return ClassSession(
      sessionId: sessionId,
      className: className,
      section: section,
      createdAt: createdAt,
      expiresAt: expiresAt,
      isActive: isActive ?? this.isActive,
    );
  }
}