import 'package:flutter/foundation.dart';

import '../../../../config.dart';
import '../../../../data/conference_repository.dart';
import '../../../../domain/records.dart';

class InboxViewModel extends ChangeNotifier {
  InboxViewModel(this._repository, {required this.organiserId});

  final ConferenceRepository _repository;
  final String? organiserId;

  List<TeamMessage> messages = const [];
  Map<String, String> photoUrls = const {};
  String category = 'all';
  bool loading = true;
  bool saving = false;
  String? error;

  List<TeamMessage> get visible {
    if (category == 'all') return messages;
    return [for (final message in messages) if (message.category == category) message];
  }

  Future<void> load() async {
    try {
      messages = await _repository.messagesFor(null, all: true);
      photoUrls = await _repository.signedPostUrls([
        for (final message in messages) ...[message.imagePath, message.responseImagePath],
      ]);
      error = null;
    } catch (_) {
      error = 'Messages could not be loaded.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void filter(String value) {
    category = value;
    notifyListeners();
  }

  Future<bool> reply(
    TeamMessage message,
    String response, {
    Uint8List? photo,
    String? keptPhotoPath,
    String? removedPhotoPath,
  }) async {
    final organiser = organiserId;
    if (organiser == null) return false;
    saving = true;
    error = null;
    notifyListeners();
    try {
      await _repository.replyToMessage(
        messageId: message.id,
        registrationId: message.registrationId,
        response: response,
        organiserId: organiser,
        photo: photo,
        keptPhotoPath: keptPhotoPath,
        removedPhotoPath: removedPhotoPath,
      );
      await load();
      return true;
    } on AppFailure catch (failure) {
      error = failure.message;
      return false;
    } catch (_) {
      error = 'The reply could not be saved.';
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
