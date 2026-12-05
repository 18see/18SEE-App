import 'package:flutter/foundation.dart';

import '../../../../config.dart';
import '../../../../data/conference_repository.dart';
import '../../../../domain/records.dart';

class AdminAnnouncementsViewModel extends ChangeNotifier {
  AdminAnnouncementsViewModel(this._repository, {required this.authorId});

  final ConferenceRepository _repository;
  final String? authorId;

  List<Announcement> items = const [];
  Announcement? editing;
  Map<String, String> photoUrls = const {};
  bool published = true;
  bool loading = true;
  bool saving = false;
  String? error;

  Future<void> load() async {
    try {
      items = await _repository.announcements(includeUnpublished: true);
      photoUrls = await _repository.signedPostUrls([for (final item in items) ...item.imagePaths]);
      error = null;
    } catch (_) {
      error = 'Announcements could not be loaded.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void beginEdit(Announcement? item) {
    editing = item;
    published = item?.published ?? true;
    notifyListeners();
  }

  void setPublished(bool value) {
    published = value;
    notifyListeners();
  }

  Future<bool> save({
    required String title,
    required String body,
    required List<String> imagePaths,
    required List<Uint8List> newPhotos,
    required List<String> removedPaths,
  }) async {
    final author = authorId;
    if (author == null) {
      error = 'Sign in again before posting.';
      notifyListeners();
      return false;
    }
    saving = true;
    error = null;
    notifyListeners();
    try {
      await _repository.saveAnnouncement(
        id: editing?.id,
        title: title,
        body: body,
        published: published,
        authorId: author,
        imagePaths: imagePaths,
        newPhotos: newPhotos,
        removedPaths: removedPaths,
      );
      editing = null;
      await load();
      return true;
    } on AppFailure catch (failure) {
      error = failure.message;
      return false;
    } catch (_) {
      error = 'The announcement could not be saved.';
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
