import 'conference_calendar.dart';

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

/// Single-use paper meal coupon QR payload, e.g. `Day1_Breakfast_001`.
class CouponPayload {
  const CouponPayload({
    required this.code,
    required this.activity,
    required this.number,
  });

  final String code;
  final ScanActivity activity;
  final int number;

  static final RegExp _pattern = RegExp(
    r'^DAY([1-3])_(BREAKFAST|LUNCH|DINNER|BANQUETDINNER|BANQUET_DINNER|GALADINNER|GALA_DINNER)_(\d+)$',
    caseSensitive: false,
  );

  static CouponPayload? tryParse(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    final match = _pattern.firstMatch(trimmed);
    if (match == null) return null;

    final day = match.group(1)!;
    final mealRaw = match.group(2)!.toUpperCase();
    final digits = match.group(3)!;
    final number = int.tryParse(digits);
    if (number == null || number <= 0) return null;

    final ({ScanActivity activity, String canonicalMeal})? mapped = switch ((day, mealRaw)) {
      ('1', 'BREAKFAST') => (activity: ScanActivity.day1Breakfast, canonicalMeal: 'Breakfast'),
      ('1', 'LUNCH') => (activity: ScanActivity.day1Lunch, canonicalMeal: 'Lunch'),
      ('1', 'DINNER') => (activity: ScanActivity.day1Dinner, canonicalMeal: 'Dinner'),
      ('2', 'BREAKFAST') => (activity: ScanActivity.day2Breakfast, canonicalMeal: 'Breakfast'),
      ('2', 'LUNCH') => (activity: ScanActivity.day2Lunch, canonicalMeal: 'Lunch'),
      ('2', 'DINNER' || 'BANQUETDINNER' || 'BANQUET_DINNER' || 'GALADINNER' || 'GALA_DINNER') => (
        activity: ScanActivity.day2Dinner,
        canonicalMeal: 'BanquetDinner',
      ),
      ('3', 'BREAKFAST') => (activity: ScanActivity.day3Breakfast, canonicalMeal: 'Breakfast'),
      ('3', 'LUNCH') => (activity: ScanActivity.day3Lunch, canonicalMeal: 'Lunch'),
      _ => null,
    };

    if (mapped == null) return null;
    return CouponPayload(
      code: 'Day${day}_${mapped.canonicalMeal}_$digits',
      activity: mapped.activity,
      number: number,
    );
  }
}
