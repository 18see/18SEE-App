import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../data/conference_repository.dart';
import '../../../../domain/records.dart';

class AnnouncementsViewModel extends ChangeNotifier {
  AnnouncementsViewModel(this._repository, {required this.includeUnpublished});

  final ConferenceRepository _repository;
  final bool includeUnpublished;

  List<Announcement> items = const [];
  Map<String, String> photoUrls = const {};
  bool loading = true;
  String? error;
  RealtimeChannel? _channel;

  Future<void> load() async {
    try {
      items = await _repository.announcements(includeUnpublished: includeUnpublished);
      photoUrls = await _repository.signedPostUrls([for (final item in items) ...item.imagePaths]);
      error = null;
    } catch (caught) {
      error = 'Announcements could not be loaded.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void listen() {
    _channel ??= _repository.watchAnnouncements(load);
  }

  @override
  void dispose() {
    final channel = _channel;
    if (channel != null) _repository.removeChannel(channel);
    super.dispose();
  }
}
