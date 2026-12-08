import 'package:flutter/foundation.dart';

import '../../../../config.dart';
import '../../../../data/conference_repository.dart';
import '../../../../domain/records.dart';

class FindViewModel extends ChangeNotifier {
  FindViewModel(this._repository);

  final ConferenceRepository _repository;

  bool searching = false;
  String? error;
  List<RegistrationProfile> results = const [];
  String? expandedId;
  bool searched = false;

  Future<void> search(String q) async {
    final query = q.trim();
    if (query.length < 2) {
      error = 'Enter at least two characters to search.';
      results = const [];
      searched = false;
      expandedId = null;
      notifyListeners();
      return;
    }
    searching = true;
    error = null;
    notifyListeners();
    try {
      results = await _repository.searchRegistrations(query);
      searched = true;
      expandedId = results.length == 1 ? results.first.id : null;
    } on AppFailure catch (failure) {
      results = const [];
      searched = true;
      expandedId = null;
      error = failure.message;
    } catch (_) {
      results = const [];
      searched = true;
      expandedId = null;
      error = 'Registrations could not be searched.';
    } finally {
      searching = false;
      notifyListeners();
    }
  }

  void toggleExpanded(String id) {
    expandedId = expandedId == id ? null : id;
    notifyListeners();
  }
}
