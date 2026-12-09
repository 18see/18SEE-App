import 'package:flutter/foundation.dart';

import '../../../../config.dart';
import '../../../../data/conference_repository.dart';
import '../../../../domain/records.dart';

enum InboxStatusFilter { open, resolved }

class InboxViewModel extends ChangeNotifier {
  InboxViewModel(this._repository, {required this.organiserId});

  final ConferenceRepository _repository;
  final String? organiserId;

  List<TeamMessage> messages = const [];
  Map<String, String> photoUrls = const {};
  InboxStatusFilter statusFilter = InboxStatusFilter.open;
  String category = 'all';
  bool loading = true;
  bool saving = false;
  String? error;

  List<TeamMessage> _byCategory(Iterable<TeamMessage> source) {
    if (category == 'all') return source.toList();
    return [for (final message in source) if (message.category == category) message];
  }

  int get openCount => _byCategory(messages.where((m) => !m.isResolved)).length;
  int get resolvedCount => _byCategory(messages.where((m) => m.isResolved)).length;

  List<TeamMessage> get visible => [
        for (final message in _byCategory(messages))
          if (statusFilter == InboxStatusFilter.open ? !message.isResolved : message.isResolved)
            message,
      ];

  Future<void> load() async {
    try {
      messages = await _repository.messagesFor(null, all: true);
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

  void setStatusFilter(InboxStatusFilter value) {
    if (statusFilter == value) return;
    statusFilter = value;
    notifyListeners();
  }

  void filter(String value) {
    category = value;
    notifyListeners();
  }

  Future<bool> addReply(
    TeamMessage message,
    String body, {
    Uint8List? photo,
    bool resolveAfter = false,
  }) async {
    if (organiserId == null) return false;
    saving = true;
    error = null;
    notifyListeners();
    try {
      await _repository.addMessageReply(
        messageId: message.id,
        registrationId: message.registrationId,
        body: body,
        photo: photo,
      );
      if (resolveAfter && !message.isResolved) {
        await _repository.setMessageStatus(messageId: message.id, resolved: true);
      }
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

  Future<bool> setResolved(TeamMessage message, {required bool resolved}) async {
    saving = true;
    error = null;
    notifyListeners();
    try {
      await _repository.setMessageStatus(messageId: message.id, resolved: resolved);
      await load();
      return true;
    } on AppFailure catch (failure) {
      error = failure.message;
      return false;
    } catch (_) {
      error = resolved ? 'Could not resolve the issue.' : 'Could not reopen the issue.';
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
