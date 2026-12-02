/// The information stored inside the QR code.
/// Format: ATTENDANCE|sessionId|createdAtMillis|expiresAtMillis
class QrPayload {
  static const String prefix = 'ATTENDANCE';

  final String sessionId;
  final DateTime createdAt;
  final DateTime expiresAt;

  const QrPayload({
    required this.sessionId,
    required this.createdAt,
    required this.expiresAt,
  });

  String encode() {
    return '$prefix|$sessionId|${createdAt.millisecondsSinceEpoch}|'
        '${expiresAt.millisecondsSinceEpoch}';
  }

  /// Returns null if the text was not produced by this app.
  static QrPayload? tryParse(String? raw) {
    if (raw == null) return null;

    final parts = raw.split('|');
    if (parts.length != 4 || parts[0] != prefix || parts[1].isEmpty) {
      return null;
    }

    final created = int.tryParse(parts[2]);
    final expires = int.tryParse(parts[3]);
    if (created == null || expires == null) return null;

    return QrPayload(
      sessionId: parts[1],
      createdAt: DateTime.fromMillisecondsSinceEpoch(created),
      expiresAt: DateTime.fromMillisecondsSinceEpoch(expires),
    );
  }
}