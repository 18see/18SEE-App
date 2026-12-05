import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../domain/attendance_csv.dart';
import '../domain/conference_calendar.dart';
import '../domain/post_id.dart';
import '../domain/records.dart';

class ConferenceRepository {
  ConferenceRepository(this._client);

  final SupabaseClient _client;

  static const _registrationColumns =
      'id, participant_code, full_name, badge_name, email, mobile, designation, affiliation, department, country, category, food_preference, registering_for_paper, paper_id, paper_title, bringing_companion, companion_name, companion_remarks, photo_path, spouse_photo_path, details_verified';

  Future<RegistrationProfile?> registrationForCurrentUser(String? registrationId) async {
    if (registrationId == null || registrationId.isEmpty) return null;
    final data = await _client
        .from('registrations')
        .select(_registrationColumns)
        .eq('id', registrationId)
        .maybeSingle();
    if (data == null) return null;
    return RegistrationProfile.fromJson(data);
  }

  Future<RegistrationProfile?> registrationByCode(String code) async {
    final data = await _client
        .from('registrations')
        .select(_registrationColumns)
        .eq('participant_code', code)
        .maybeSingle();
    if (data == null) return null;
    return RegistrationProfile.fromJson(data);
  }

  Future<String?> signedPhotoUrl(String? path) async {
    if (path == null || path.isEmpty) return null;
    return _client.storage.from('attendee-photos').createSignedUrl(path, 60 * 60);
  }

  Future<void> uploadPhoto({
    required String registrationId,
    required bool spouse,
    required Uint8List bytes,
    required String contentType,
  }) async {
    final extension = contentType.contains('png') ? 'png' : 'jpg';
    final path = '$registrationId/${spouse ? 'spouse' : 'participant'}.$extension';
    await _client.storage.from('attendee-photos').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(upsert: true, contentType: contentType),
        );
    await _client.from('registrations').update({
      spouse ? 'spouse_photo_path' : 'photo_path': path,
    }).eq('id', registrationId);
  }

  Future<String?> signedPostUrl(String? path) async {
    if (path == null || path.isEmpty) return null;
    return _client.storage.from('post-media').createSignedUrl(path, 60 * 60);
  }

  Future<Map<String, String>> signedPostUrls(Iterable<String?> paths) async {
    final urls = <String, String>{};
    for (final path in paths) {
      if (path == null || path.isEmpty || urls.containsKey(path)) continue;
      try {
        final url = await signedPostUrl(path);
        if (url != null) urls[path] = url;
      } catch (_) {
        // A missing photo should not hide the rest of the post.
      }
    }
    return urls;
  }

  Future<void> uploadPostPhoto({
    required String path,
    required Uint8List bytes,
    bool replace = false,
  }) async {
    await _client.storage.from('post-media').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: 'image/jpeg', upsert: replace),
        );
  }

  Future<void> deletePostPhotos(List<String> paths) async {
    if (paths.isEmpty) return;
    await _client.storage.from('post-media').remove(paths);
  }

  Future<List<Announcement>> announcements({required bool includeUnpublished}) async {
    var query = _client.from('announcements').select('id, title, body, image_paths, published, created_at');
    if (!includeUnpublished) query = query.eq('published', true);
    final rows = await query.order('created_at', ascending: false);
    return [for (final row in rows) Announcement.fromJson(row)];
  }

  RealtimeChannel watchAnnouncements(void Function() onChange) {
    return _client
        .channel('announcements-feed')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'announcements',
          callback: (_) => onChange(),
        )
        .subscribe();
  }

  Future<void> removeChannel(RealtimeChannel channel) {
    return _client.removeChannel(channel);
  }

  Future<void> saveAnnouncement({
    String? id,
    required String title,
    required String body,
    required bool published,
    required String authorId,
    required List<String> imagePaths,
    required List<Uint8List> newPhotos,
    required List<String> removedPaths,
  }) async {
    final trimmedTitle = title.trim();
    final trimmedBody = body.trim();
    if (trimmedTitle.isEmpty) throw AppFailure('Write a title.');
    if (trimmedTitle.length > 140) throw AppFailure('Keep the title within 140 characters.');
    if (trimmedBody.length > 4000) throw AppFailure('Keep the message within 4000 characters.');
    if (trimmedBody.isEmpty && imagePaths.isEmpty && newPhotos.isEmpty) {
      throw AppFailure('Write a message or add a photo.');
    }
    if (imagePaths.length + newPhotos.length > 4) {
      throw AppFailure('An announcement can have up to 4 photos.');
    }

    final announcementId = id ?? newPostId();
    final uploaded = <String>[];
    for (final photo in newPhotos) {
      final path = 'announcements/$announcementId/${newPostId()}.jpg';
      await uploadPostPhoto(path: path, bytes: photo);
      uploaded.add(path);
    }
    final payload = {
      'title': trimmedTitle,
      'body': trimmedBody,
      'image_paths': [...imagePaths, ...uploaded],
      'published': published,
    };
    if (id == null) {
      await _client.from('announcements').insert({
        ...payload,
        'id': announcementId,
        'author_id': authorId,
      });
    } else {
      await _client.from('announcements').update(payload).eq('id', id);
    }
    await deletePostPhotos(removedPaths);
  }

  Future<List<TeamMessage>> messagesFor(String? registrationId, {required bool all}) async {
    var query = _client.from('team_messages').select(
          'id, registration_id, category, body, image_path, response, response_image_path, created_at, registrations(participant_code, full_name, badge_name)',
        );
    if (!all) {
      if (registrationId == null) return const [];
      query = query.eq('registration_id', registrationId);
    }
    final rows = await query.order('created_at', ascending: false);
    return [for (final row in rows) TeamMessage.fromJson(row)];
  }

  Future<void> sendMessage({
    required String registrationId,
    required String category,
    required String body,
    Uint8List? photo,
  }) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty && photo == null) throw AppFailure('Write a message or add a photo.');
    if (trimmed.length > 1000) throw AppFailure('Keep the message within 1000 characters.');
    final id = newPostId();
    String? imagePath;
    if (photo != null) {
      imagePath = 'messages/$registrationId/$id.jpg';
      await uploadPostPhoto(path: imagePath, bytes: photo);
    }
    await _client.from('team_messages').insert({
      'id': id,
      'registration_id': registrationId,
      'category': category,
      'body': trimmed,
      'image_path': imagePath,
    });
  }

  Future<void> replyToMessage({
    required String messageId,
    required String registrationId,
    required String response,
    required String organiserId,
    Uint8List? photo,
    String? keptPhotoPath,
    String? removedPhotoPath,
  }) async {
    final trimmed = response.trim();
    final keeping = keptPhotoPath != null && keptPhotoPath.isNotEmpty;
    if (trimmed.isEmpty && photo == null && !keeping) {
      throw AppFailure('Write a reply or add a photo.');
    }
    if (trimmed.length > 4000) throw AppFailure('Keep the reply within 4000 characters.');

    String? imagePath = keeping ? keptPhotoPath : null;
    if (photo != null) {
      imagePath = 'messages/$registrationId/reply-$messageId.jpg';
      await uploadPostPhoto(path: imagePath, bytes: photo, replace: true);
    }
    await _client.from('team_messages').update({
      'response': trimmed.isEmpty ? null : trimmed,
      'response_image_path': imagePath,
      'responded_at': DateTime.now().toUtc().toIso8601String(),
      'responded_by': organiserId,
    }).eq('id', messageId);
    if (removedPhotoPath != null && removedPhotoPath.isNotEmpty && removedPhotoPath != imagePath) {
      await deletePostPhotos([removedPhotoPath]);
    }
  }

  Future<List<AttendanceScan>> scans() async {
    final rows = await _client
        .from('attendance_scans')
        .select('id, registration_id, person, activity, scanned_at, scanned_by')
        .order('scanned_at', ascending: false);
    return [for (final row in rows) AttendanceScan.fromJson(row)];
  }

  /// Records one scan. Returns the existing row when this person was already
  /// marked for the activity, so the caller can show the duplicate alert.
  Future<ScanWriteResult> recordScan({
    required String registrationId,
    required ScanPerson person,
    required ScanActivity activity,
    required String organiserId,
  }) async {
    try {
      final inserted = await _client
          .from('attendance_scans')
          .insert({
            'registration_id': registrationId,
            'person': person.storageValue,
            'activity': activity.storageValue,
            'scanned_by': organiserId,
          })
          .select('id, registration_id, person, activity, scanned_at, scanned_by')
          .single();
      return ScanWriteResult(scan: AttendanceScan.fromJson(inserted), alreadyRecorded: false);
    } on PostgrestException catch (error) {
      if (error.code != '23505') rethrow;
      final existing = await _client
          .from('attendance_scans')
          .select('id, registration_id, person, activity, scanned_at, scanned_by')
          .eq('registration_id', registrationId)
          .eq('person', person.storageValue)
          .eq('activity', activity.storageValue)
          .single();
      return ScanWriteResult(scan: AttendanceScan.fromJson(existing), alreadyRecorded: true);
    }
  }

  Future<bool> attendancePreview() async {
    final row = await _client.from('app_settings').select('value').eq('key', 'attendance_preview').maybeSingle();
    final value = row?['value'];
    return value == true || value == 'true';
  }

  Future<void> setAttendancePreview(bool enabled) async {
    await _client.from('app_settings').update({'value': enabled}).eq('key', 'attendance_preview');
  }

  Future<List<OrganiserProfile>> organisers() async {
    final rows = await _client
        .from('organiser_profiles')
        .select('user_id, email, full_name, can_manage_admins')
        .order('full_name');
    return [for (final row in rows) OrganiserProfile.fromJson(row)];
  }

  Future<void> createOrganiser({
    required String fullName,
    required String email,
    required String password,
    required bool canManageAdmins,
  }) async {
    await _invokeAdmin({
      'action': 'create',
      'full_name': fullName.trim(),
      'email': email.trim(),
      'password': password,
      'can_manage_admins': canManageAdmins,
    });
  }

  Future<void> setOrganiserPassword({
    required String userId,
    required String password,
    required bool canManageAdmins,
  }) async {
    await _invokeAdmin({
      'action': 'set_password',
      'user_id': userId,
      'password': password,
      'can_manage_admins': canManageAdmins,
    });
  }

  Future<String> exportCsv(List<AttendanceScan> scans, Map<String, RegistrationProfile> people, Map<String, String> organiserNames) {
    final rows = <AttendanceExportRow>[];
    for (final scan in scans) {
      final person = people[scan.registrationId];
      if (person == null) continue;
      rows.add(
        AttendanceExportRow(
          activity: scan.activity,
          person: scan.person,
          name: person.displayName(scan.person),
          participantCode: person.participantCode,
          badgeName: person.badgeName,
          affiliation: person.affiliation,
          category: person.category,
          scannedAt: scan.scannedAt,
          scannedBy: organiserNames[scan.scannedBy] ?? 'Organiser',
        ),
      );
    }
    return Future.value(attendanceCsv(rows));
  }

  Future<Map<String, RegistrationProfile>> registrationsByIds(Iterable<String> ids) async {
    final unique = ids.toSet().toList();
    if (unique.isEmpty) return const {};
    final rows = await _client.from('registrations').select(_registrationColumns).inFilter('id', unique);
    return {for (final row in rows) row['id'] as String: RegistrationProfile.fromJson(row)};
  }

  Future<void> _invokeAdmin(Map<String, dynamic> body) async {
    try {
      await _client.functions.invoke('admin-manage', body: body);
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['error'] is String) {
        throw AppFailure(details['error'] as String);
      }
      throw AppFailure('The organiser change could not be saved.');
    }
  }
}

class ScanWriteResult {
  const ScanWriteResult({required this.scan, required this.alreadyRecorded});

  final AttendanceScan scan;
  final bool alreadyRecorded;
}
