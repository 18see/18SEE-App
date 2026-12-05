import 'package:flutter/foundation.dart';

import '../../../../config.dart';
import '../../../../data/conference_repository.dart';
import '../../../../domain/records.dart';

class OrganisersViewModel extends ChangeNotifier {
  OrganisersViewModel(this._repository);

  final ConferenceRepository _repository;

  List<OrganiserProfile> people = const [];
  bool loading = true;
  bool saving = false;
  String? error;
  String? notice;

  Future<void> load() async {
    try {
      people = await _repository.organisers();
      error = null;
    } catch (_) {
      error = 'Organisers could not be loaded.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> create({
    required String fullName,
    required String email,
    required String password,
    required bool canManageAdmins,
  }) async {
    return _save(() async {
      await _repository.createOrganiser(
        fullName: fullName,
        email: email,
        password: password,
        canManageAdmins: canManageAdmins,
      );
      notice = 'Organiser added.';
    });
  }

  Future<bool> setPassword({
    required OrganiserProfile person,
    required String password,
    required bool canManageAdmins,
  }) {
    return _save(() async {
      await _repository.setOrganiserPassword(
        userId: person.userId,
        password: password,
        canManageAdmins: canManageAdmins,
      );
      notice = 'Password updated for ${person.fullName}.';
    });
  }

  Future<bool> _save(Future<void> Function() action) async {
    saving = true;
    error = null;
    notice = null;
    notifyListeners();
    try {
      await action();
      await load();
      return true;
    } on AppFailure catch (failure) {
      error = failure.message;
      return false;
    } catch (_) {
      error = 'The change could not be saved.';
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
