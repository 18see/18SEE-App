import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../config.dart';
import '../../../../data/auth_repository.dart';
import '../../../../data/conference_repository.dart';
import '../../../../domain/records.dart';

class AccountViewModel extends ChangeNotifier {
  AccountViewModel({
    required ConferenceRepository repository,
    required AuthRepository auth,
    required this.registrationId,
    ImagePicker? picker,
  })  : _repository = repository,
        _auth = auth,
        _picker = picker ?? ImagePicker();

  final ConferenceRepository _repository;
  final AuthRepository _auth;
  final ImagePicker _picker;
  final String? registrationId;

  RegistrationProfile? profile;
  String? photoUrl;
  String? spousePhotoUrl;
  bool loading = true;
  bool uploading = false;
  String? error;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      profile = await _repository.registrationForCurrentUser(registrationId);
      photoUrl = await _repository.signedPhotoUrl(profile?.photoPath);
      spousePhotoUrl = await _repository.signedPhotoUrl(profile?.spousePhotoPath);
      error = profile == null ? 'Your registration could not be opened.' : null;
    } catch (_) {
      error = 'Your registration could not be opened.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> pickPhoto({required bool spouse, required ImageSource source}) async {
    final current = profile;
    if (current == null || uploading) return;
    if (spouse && !current.hasSpouse) return;
    final file = await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 82);
    if (file == null) return;
    uploading = true;
    error = null;
    notifyListeners();
    try {
      final bytes = await file.readAsBytes();
      await _save(current.id, spouse: spouse, bytes: bytes, contentType: _contentType(file.name));
      await load();
    } on AppFailure catch (failure) {
      error = failure.message;
    } catch (_) {
      error = 'The photo could not be saved.';
    } finally {
      uploading = false;
      notifyListeners();
    }
  }

  Future<void> _save(String id, {required bool spouse, required Uint8List bytes, required String contentType}) {
    return _repository.uploadPhoto(
      registrationId: id,
      spouse: spouse,
      bytes: bytes,
      contentType: contentType,
    );
  }

  Future<void> signOut() => _auth.signOut();

  String _contentType(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }
}
