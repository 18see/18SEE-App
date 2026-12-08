import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import 'package:url_launcher/url_launcher.dart';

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
  bool loading = true;
  bool uploading = false;
  String? error;
  String? notice;
  /// Shown under the download button and in the OK dialog after a failed try.
  String? certificateMessage;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      profile = await _repository.registrationForCurrentUser(registrationId);
      photoUrl = await _repository.signedPhotoUrl(profile?.photoPath);
      error = profile == null ? 'Your registration could not be opened.' : null;
    } catch (_) {
      error = 'Your registration could not be opened.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> pickPhoto({required ImageSource source}) async {
    final current = profile;
    if (current == null || uploading) return;
    final file = await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 82);
    if (file == null) return;
    uploading = true;
    error = null;
    notifyListeners();
    try {
      final bytes = await file.readAsBytes();
      await _repository.uploadPhoto(
        registrationId: current.id,
        bytes: bytes,
        contentType: _contentType(file.name),
      );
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

  Future<void> signOut() => _auth.signOut();

  /// Returns a message when the download did not open a file, so the view can
  /// show an OK dialog next to the button text.
  Future<String?> downloadCertificate() async {
    certificateMessage = null;
    error = null;
    notifyListeners();
    try {
      final result = await _repository.downloadCertificate();
      if (result.url != null) {
        final uri = Uri.tryParse(result.url!);
        if (uri != null) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
        notifyListeners();
        return null;
      }
      certificateMessage = result.message.isEmpty ? 'Your certificate is not ready yet.' : result.message;
    } catch (_) {
      certificateMessage = 'The certificate could not be prepared.';
    }
    notifyListeners();
    return certificateMessage;
  }

  String _contentType(String name) {
    final lower = name.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }
}
