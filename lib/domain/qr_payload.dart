/// Text stored in a symposium QR code.
///
/// The participant code is `18SEE-` plus four digits. A spouse uses the same
/// code with a `#spouse` marker so the scanner can tell the two people apart.
class QrPayload {
  const QrPayload({required this.code, required this.spouse});

  final String code;
  final bool spouse;

  String get text => spouse ? '$code#spouse' : code;

  static final RegExp _exact = RegExp(r'^(18SEE-\d{4})(#SPOUSE)?$');
  static final RegExp _embedded = RegExp(r'18SEE-\d{4}(?:#SPOUSE)?');

  static QrPayload? tryParse(String raw) {
    final normalised = raw.trim().toUpperCase();
    if (normalised.isEmpty) return null;

    final exact = _exact.firstMatch(normalised);
    if (exact != null) {
      return QrPayload(code: exact.group(1)!, spouse: exact.group(2) != null);
    }

    // Camera reads from a phone screen sometimes add noise around the code.
    final embedded = _embedded.firstMatch(normalised);
    if (embedded == null) return null;
    final token = embedded.group(0)!;
    final spouse = token.endsWith('#SPOUSE');
    final code = spouse ? token.substring(0, token.length - '#SPOUSE'.length) : token;
    return QrPayload(code: code, spouse: spouse);
  }

  /// Login accepts only the participant code, never the spouse marker.
  static String? participantCode(String raw) {
    final payload = tryParse(raw);
    if (payload == null || payload.spouse) return null;
    return payload.code;
  }

  /// Short sample of what the camera read, for organiser error hints.
  static String clipRaw(String raw, {int max = 40}) {
    final cleaned = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleaned.length <= max) return cleaned;
    return '${cleaned.substring(0, max)}…';
  }
}
