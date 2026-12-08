/// Text stored in a symposium QR code.
///
/// Each person has a registration number `18SEE-` plus four digits. New badges
/// may encode only the four digits; those are normalised to `18SEE-XXXX`.
/// Legacy badges that append `#spouse` are rejected.
class QrPayload {
  const QrPayload({required this.code});

  final String code;

  String get text => code;

  static final RegExp _exact = RegExp(r'^18SEE-\d{4}$');
  static final RegExp _embedded = RegExp(r'18SEE-\d{4}');
  static final RegExp _bareExact = RegExp(r'^\d{4}$');
  static final RegExp _legacySpouse = RegExp(r'18SEE-\d{4}#SPOUSE');

  /// True when the scan is an old accompanying-person marker on a shared code.
  static bool isLegacySpouseMarker(String raw) {
    return _legacySpouse.hasMatch(raw.trim().toUpperCase());
  }

  static QrPayload? tryParse(String raw) {
    final normalised = raw.trim().toUpperCase();
    if (normalised.isEmpty) return null;
    if (isLegacySpouseMarker(normalised)) return null;

    final exact = _exact.firstMatch(normalised);
    if (exact != null) return QrPayload(code: exact.group(0)!);

    if (_bareExact.hasMatch(normalised)) {
      return QrPayload(code: '18SEE-$normalised');
    }

    // Camera reads from a phone screen sometimes add noise around the code.
    final embedded = _embedded.firstMatch(normalised);
    if (embedded != null) {
      final token = embedded.group(0)!;
      final end = embedded.end;
      if (normalised.length >= end + 7 && normalised.substring(end, end + 7) == '#SPOUSE') {
        return null;
      }
      return QrPayload(code: token);
    }

    // Bare four digits embedded in noise (prefer an isolated 4-digit token).
    final bareEmbedded = RegExp(r'(?<!\d)(\d{4})(?!\d)').firstMatch(normalised);
    if (bareEmbedded != null) {
      return QrPayload(code: '18SEE-${bareEmbedded.group(1)!}');
    }
    return null;
  }

  /// Login accepts a plain registration number or bare four digits.
  static String? participantCode(String raw) => tryParse(raw)?.code;

  /// Short sample of what the camera read, for organiser error hints.
  static String clipRaw(String raw, {int max = 40}) {
    final cleaned = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (cleaned.length <= max) return cleaned;
    return '${cleaned.substring(0, max)}…';
  }
}
