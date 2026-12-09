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

class ProgrammeGroup {
  const ProgrammeGroup({required this.sessions});

  final List<ProgrammeSession> sessions;

  bool get isGroup => sessions.length > 1;
  ProgrammeSession get primary => sessions.first;
  String get title => isGroup ? primary.track : primary.title;
  DateTime get startsAt => primary.startsAt;
  DateTime get endsAt => primary.endsAt;
  String get dayKey => primary.dayKey;

  List<String> get distinctRooms {
    final seen = <String>{};
    final result = <String>[];
    for (final s in sessions) {
      if (s.room.isNotEmpty && seen.add(s.room)) {
        result.add(s.room);
      }
    }
    return result;
  }

  String get roomSummary => distinctRooms.join(' · ');
}

/// Groups consecutive sessions sharing the same (dayKey, startsAt, endsAt, track)
/// when track is non-empty, preserving input order.
List<ProgrammeGroup> groupProgrammeSessions(List<ProgrammeSession> sessions) {
  final groups = <ProgrammeGroup>[];
  var index = 0;
  while (index < sessions.length) {
    final first = sessions[index];
    final bucket = <ProgrammeSession>[first];
    if (first.track.isNotEmpty) {
      while (index + 1 < sessions.length) {
        final next = sessions[index + 1];
        if (next.dayKey == first.dayKey &&
            next.startsAt == first.startsAt &&
            next.endsAt == first.endsAt &&
            next.track == first.track) {
          bucket.add(next);
          index++;
        } else {
          break;
        }
      }
    }
    groups.add(ProgrammeGroup(sessions: bucket));
    index++;
  }
  return groups;
}

/// Splits a prefixed title like `"PL 1 · Seismic Zonation..."` into
/// `(code: "PL 1", title: "Seismic Zonation...")`.
({String? code, String title}) splitSessionCode(String rawTitle) {
  const separator = ' · ';
  final cut = rawTitle.indexOf(separator);
  if (cut <= 0 || cut > 24) {
    return (code: null, title: rawTitle);
  }
  final prefix = rawTitle.substring(0, cut).trim();
  final rest = rawTitle.substring(cut + separator.length).trim();
  if (prefix.isEmpty || rest.isEmpty) {
    return (code: null, title: rawTitle);
  }
  return (code: prefix, title: rest);
}
