enum ScanActivity {
  onsiteRegistration('onsite_registration', 'On-site registration'),
  day0('day0', 'Day 0'),
  day1('day1', 'Day 1'),
  day2('day2', 'Day 2'),
  day3('day3', 'Day 3');

  const ScanActivity(this.storageValue, this.label);

  final String storageValue;
  final String label;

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

/// Symposium days in Asia/Kolkata: 9–12 December 2026 (Day 0 through Day 3).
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

  static bool isEnabled(ScanActivity activity, DateTime instant, {required bool preview}) {
    if (preview) return true;
    final date = kolkataDate(instant);
    switch (activity) {
      case ScanActivity.onsiteRegistration:
        return isConferenceDay(date);
      case ScanActivity.day0:
        return _sameDay(date, day0);
      case ScanActivity.day1:
        return _sameDay(date, day1);
      case ScanActivity.day2:
        return _sameDay(date, day2);
      case ScanActivity.day3:
        return _sameDay(date, day3);
    }
  }

  static bool _sameDay(DateTime left, DateTime right) {
    return left.year == right.year && left.month == right.month && left.day == right.day;
  }
}
