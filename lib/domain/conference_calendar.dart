enum ScanDayGroup {
  physical('physical', 'Physical registration'),
  pendrive('pendrive', 'Pendrive'),
  certificate('certificate', 'Certificate'),
  day1('day1', 'Day 1'),
  day2('day2', 'Day 2'),
  day3('day3', 'Day 3');

  const ScanDayGroup(this.key, this.label);

  final String key;
  final String label;

  List<ScanActivity> get activities => [
        for (final activity in ScanActivity.values)
          if (activity.dayGroup == this) activity,
      ];
}

enum ScanActivity {
  onsiteRegistration(
    'onsite_registration',
    'Physical registration',
    shortLabel: 'Physical registration',
    dayGroup: ScanDayGroup.physical,
    timeWindow: 'Anytime',
  ),
  pendrive(
    'pendrive',
    'Pendrive',
    shortLabel: 'Pendrive',
    dayGroup: ScanDayGroup.pendrive,
    timeWindow: 'Anytime',
  ),
  certificate(
    'certificate',
    'Certificate',
    shortLabel: 'Certificate',
    dayGroup: ScanDayGroup.certificate,
    timeWindow: 'Anytime',
  ),
  day1Breakfast(
    'day1_breakfast',
    'Day 1 · Breakfast',
    shortLabel: 'Breakfast',
    dayGroup: ScanDayGroup.day1,
    timeWindow: '7:30–9:00 AM',
  ),
  day1Lunch(
    'day1_lunch',
    'Day 1 · Lunch',
    shortLabel: 'Lunch',
    dayGroup: ScanDayGroup.day1,
    timeWindow: '1:45–2:45 PM',
  ),
  day1Dinner(
    'day1_dinner',
    'Day 1 · Dinner',
    shortLabel: 'Dinner',
    dayGroup: ScanDayGroup.day1,
    timeWindow: '8:00–10:00 PM',
  ),
  day2Breakfast(
    'day2_breakfast',
    'Day 2 · Breakfast',
    shortLabel: 'Breakfast',
    dayGroup: ScanDayGroup.day2,
    timeWindow: '8:00–8:45 AM',
  ),
  day2Lunch(
    'day2_lunch',
    'Day 2 · Lunch',
    shortLabel: 'Lunch',
    dayGroup: ScanDayGroup.day2,
    timeWindow: '1:00–2:00 PM',
  ),
  day2Dinner(
    'day2_dinner',
    'Day 2 · Banquet Dinner',
    shortLabel: 'Banquet Dinner',
    dayGroup: ScanDayGroup.day2,
    timeWindow: '8:00–10:00 PM',
  ),
  day3Breakfast(
    'day3_breakfast',
    'Day 3 · Breakfast',
    shortLabel: 'Breakfast',
    dayGroup: ScanDayGroup.day3,
    timeWindow: '8:00–8:45 AM',
  ),
  day3Lunch(
    'day3_lunch',
    'Day 3 · Lunch',
    shortLabel: 'Lunch',
    dayGroup: ScanDayGroup.day3,
    timeWindow: '1:00–2:00 PM',
  );

  const ScanActivity(
    this.storageValue,
    this.label, {
    required this.shortLabel,
    required this.dayGroup,
    required this.timeWindow,
  });

  final String storageValue;
  final String label;
  final String shortLabel;
  final ScanDayGroup dayGroup;
  final String timeWindow;

  bool get isMeal =>
      dayGroup != ScanDayGroup.physical &&
      dayGroup != ScanDayGroup.pendrive &&
      dayGroup != ScanDayGroup.certificate;

  static ScanActivity? fromStorage(String value) {
    for (final activity in ScanActivity.values) {
      if (activity.storageValue == value) return activity;
    }
    return null;
  }
}

enum ScanPerson {
  participant('participant', 'Participant');

  const ScanPerson(this.storageValue, this.label);

  final String storageValue;
  final String label;

  static ScanPerson? fromStorage(String value) {
    for (final person in ScanPerson.values) {
      if (person.storageValue == value) return person;
    }
    return null;
  }
}

/// Symposium days in Asia/Kolkata: 10–12 December 2026 (Day 1 through Day 3).
/// Physical registration is open anytime.
class ConferenceCalendar {
  static const kolkataOffset = Duration(hours: 5, minutes: 30);
  static final day0 = DateTime(2026, 12, 9);
  static final day1 = DateTime(2026, 12, 10);
  static final day2 = DateTime(2026, 12, 11);
  static final day3 = DateTime(2026, 12, 12);

  static DateTime kolkataDate(DateTime instant) {
    final shifted = instant.toUtc().add(kolkataOffset);
    return DateTime(shifted.year, shifted.month, shifted.day);
  }

  static bool isConferenceDay(DateTime date) {
    return _sameDay(date, day0) ||
        _sameDay(date, day1) ||
        _sameDay(date, day2) ||
        _sameDay(date, day3);
  }

  static bool isDayGroupEnabled(ScanDayGroup group, DateTime instant, {required bool preview}) {
    if (group == ScanDayGroup.physical ||
        group == ScanDayGroup.pendrive ||
        group == ScanDayGroup.certificate) {
      return true;
    }
    if (preview) return true;
    final date = kolkataDate(instant);
    switch (group) {
      case ScanDayGroup.physical:
      case ScanDayGroup.pendrive:
      case ScanDayGroup.certificate:
        return true;
      case ScanDayGroup.day1:
        return _sameDay(date, day1);
      case ScanDayGroup.day2:
        return _sameDay(date, day2);
      case ScanDayGroup.day3:
        return _sameDay(date, day3);
    }
  }

  static bool isEnabled(ScanActivity activity, DateTime instant, {required bool preview}) {
    return isDayGroupEnabled(activity.dayGroup, instant, preview: preview);
  }

  static bool _sameDay(DateTime left, DateTime right) {
    return left.year == right.year && left.month == right.month && left.day == right.day;
  }
}
