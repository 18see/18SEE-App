import 'package:intl/intl.dart';

import 'conference_calendar.dart';

enum SessionPhase { upcoming, live, done }

class ProgrammeSession {
  const ProgrammeSession({
    required this.id,
    required this.title,
    required this.track,
    required this.room,
    required this.startsAt,
    required this.endsAt,
    required this.dayKey,
    required this.sortOrder,
    required this.published,
    this.description = '',
  });

  final String id;
  final String title;
  final String track;
  final String room;
  final DateTime startsAt;
  final DateTime endsAt;
  final String dayKey;
  final int sortOrder;
  final bool published;
  final String description;

  factory ProgrammeSession.fromJson(Map<String, dynamic> json) {
    return ProgrammeSession(
      id: json['id'] as String,
      title: (json['title'] as String?)?.trim() ?? '',
      track: (json['track'] as String?)?.trim() ?? '',
      room: (json['room'] as String?)?.trim() ?? '',
      startsAt: DateTime.parse(json['starts_at'] as String).toUtc(),
      endsAt: DateTime.parse(json['ends_at'] as String).toUtc(),
      dayKey: (json['day_key'] as String?)?.trim() ?? '',
      sortOrder: json['sort_order'] is num ? (json['sort_order'] as num).toInt() : 0,
      published: json['published'] == true,
      description: (json['description'] as String?)?.trim() ?? '',
    );
  }
}

/// Upcoming before [start], Live from [start] until [end], Done at [end].
SessionPhase sessionPhase(DateTime start, DateTime end, DateTime now) {
  final instant = now.toUtc();
  if (instant.isBefore(start.toUtc())) return SessionPhase.upcoming;
  if (instant.isBefore(end.toUtc())) return SessionPhase.live;
  return SessionPhase.done;
}

/// Wall-clock fields in Asia/Kolkata, for display only.
DateTime kolkataWall(DateTime instant) {
  final shifted = instant.toUtc().add(ConferenceCalendar.kolkataOffset);
  return DateTime(shifted.year, shifted.month, shifted.day, shifted.hour, shifted.minute);
}

String kolkataTimeRange(DateTime start, DateTime end) {
  final format = DateFormat('h:mm a');
  return '${format.format(kolkataWall(start))} – ${format.format(kolkataWall(end))}';
}

String kolkataDayLabel(String dayKey) {
  final parsed = DateTime.tryParse(dayKey);
  if (parsed == null) return dayKey;
  return DateFormat('d MMM').format(parsed);
}
