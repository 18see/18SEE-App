import 'package:flutter/foundation.dart';

import '../../../../config.dart';
import '../../../../data/conference_repository.dart';

enum ExtraBadgesFilter { pending, assigned }

class ExtraBadgesViewModel extends ChangeNotifier {
  ExtraBadgesViewModel(this._repository) {
    load();
  }

  final ConferenceRepository _repository;

  bool loading = true;
  bool assigning = false;
  String? error;
  ExtraBadgesFilter filter = ExtraBadgesFilter.pending;
  List<ExtraBadgeRequest> requests = const [];
  List<AvailableExtraBadge> availableBadges = const [];

  List<ExtraBadgeRequest> get filteredRequests => [
        for (final r in requests)
          if (filter == ExtraBadgesFilter.pending ? !r.isAssigned : r.isAssigned) r,
      ];

  int get pendingCount => requests.where((r) => !r.isAssigned).length;
  int get assignedCount => requests.where((r) => r.isAssigned).length;

  void setFilter(ExtraBadgesFilter value) {
    if (filter == value) return;
    filter = value;
    notifyListeners();
  }

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _repository.extraBadgeRequests(),
        _repository.availableExtraBadges(),
      ]);
      requests = results[0] as List<ExtraBadgeRequest>;
      availableBadges = results[1] as List<AvailableExtraBadge>;
    } on AppFailure catch (failure) {
      error = failure.message;
    } catch (_) {
      error = 'Extra badge requests could not be loaded.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<AssignedExtraBadgeResult?> assign({
    required String requestId,
    required String registrationId,
  }) async {
    assigning = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repository.assignExtraBadge(
        requestId: requestId,
        registrationId: registrationId,
      );
      await load();
      return result;
    } on AppFailure catch (failure) {
      error = failure.message;
      notifyListeners();
      return null;
    } catch (_) {
      error = 'Could not assign the extra badge.';
      notifyListeners();
      return null;
    } finally {
      assigning = false;
      notifyListeners();
    }
  }
}
