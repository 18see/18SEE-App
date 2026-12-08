import 'dart:async';

import 'package:flutter/foundation.dart';

class AttendanceCountBoard extends ChangeNotifier {
  AttendanceCountBoard({Stream<Map<String, int>>? counts, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now {
    if (counts != null) listen(counts);
  }

  final DateTime Function() _clock;
  StreamSubscription<Map<String, int>>? _subscription;
  Map<String, int> counts = {};
  DateTime? updatedAt;

  void listen(Stream<Map<String, int>> counts) {
    _subscription?.cancel();
    _subscription = counts.listen(apply);
  }

  void apply(Map<String, int> next, [DateTime? at]) {
    counts = next;
    updatedAt = at ?? _clock();
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
