import 'package:flutter/foundation.dart';

import '../../../../config.dart';
import '../../../../data/conference_repository.dart';
import '../../../../domain/records.dart';

class ContactViewModel extends ChangeNotifier {
  ContactViewModel(this._repository, {required this.registrationId});

  final ConferenceRepository _repository;
  final String? registrationId;

  List<TeamMessage> messages = const [];
  Map<String, String> photoUrls = const {};
  String category = 'general';
  bool loading = true;
  bool sending = false;
  String? error;
  String? notice;

  Future<void> load() async {
    try {
      messages = await _repository.messagesFor(registrationId, all: false);
      photoUrls = await _repository.signedPostUrls([
        for (final message in messages) ...[
          message.imagePath,
          message.responseImagePath,
          for (final reply in message.replies) reply.imagePath,
        ],
      ]);
      error = null;
    } catch (_) {
      error = 'Messages could not be loaded.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void chooseCategory(String value) {
    category = value;
    notifyListeners();
  }

  Future<bool> send(String body, {Uint8List? photo}) async {
    final id = registrationId;
    if (id == null) {
      error = 'Your registration could not be opened.';
      notifyListeners();
      return false;
    }
    sending = true;
    error = null;
    notice = null;
    notifyListeners();
    try {
      await _repository.sendMessage(registrationId: id, category: category, body: body, photo: photo);
      notice = 'Your message has been sent to the 18SEE team.';
      await load();
      return true;
    } on AppFailure catch (failure) {
      error = failure.message;
      return false;
    } catch (_) {
      error = 'The message could not be sent.';
      return false;
    } finally {
      sending = false;
      notifyListeners();
    }
  }
}
