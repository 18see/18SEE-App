import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../domain/attendance_csv.dart';
import '../domain/conference_calendar.dart';
import '../domain/content.dart';
import '../domain/device_token_policy.dart';
import '../domain/post_id.dart';
import '../domain/programme.dart';
import '../domain/records.dart';

class ConferenceRepository {
  ConferenceRepository(this._client);

  final SupabaseClient _client;

  static const _registrationColumns =
      'id, participant_code, full_name, badge_name, email, mobile, designation, affiliation, department, country, category, food_preference, registering_for_paper, paper_id, paper_title, photo_path, details_verified';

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

  /// Resolves camera/typed text on the server (18SEE-XXXX or bare XXXX).
  Future<({RegistrationProfile profile, String code})> lookupScanRaw(String raw) async {
    try {
      final data = await _client.rpc('lookup_registration_scan', params: {'p_raw': raw});
      if (data is Map && data['registration'] is Map) {
        final profile = RegistrationProfile.fromJson(Map<String, dynamic>.from(data['registration'] as Map));
        final code = data['code'] is String && (data['code'] as String).isNotEmpty
            ? data['code'] as String
            : profile.participantCode;
        return (profile: profile, code: code);
      }
    } on PostgrestException catch (error) {
      if (error.message.isNotEmpty) throw AppFailure(error.message);
      throw AppFailure('The registration could not be opened.');
    }
    throw AppFailure('That registration number was not recognised.');
  }

  /// Checks a meal coupon without redeeming it.
  Future<CouponRedemptionResult> lookupCoupon({
    required String code,
    required ScanActivity activity,
  }) {
    return _invokeCoupon(code: code, activity: activity, action: 'lookup');
  }

  /// Atomically redeems a single-use meal coupon QR via `coupon-redeem`.
  Future<CouponRedemptionResult> redeemCoupon({
    required String code,
    required ScanActivity activity,
  }) {
    return _invokeCoupon(code: code, activity: activity, action: 'redeem');
  }

  Future<CouponRedemptionResult> _invokeCoupon({
    required String code,
    required ScanActivity activity,
    required String action,
  }) async {
    try {
      final response = await _client.functions.invoke(
        'coupon-redeem',
        body: {'code': code, 'activity': activity.storageValue, 'action': action},
      );
      final data = response.data;
      if (data is Map) {
        final rawStatus = data['status'] as String?;
        final status = switch (rawStatus) {
          'valid' => CouponStatus.valid,
          'already_used' => CouponStatus.alreadyUsed,
          _ => CouponStatus.redeemed,
        };
        final coupon = data['coupon'] is Map
            ? Map<String, dynamic>.from(data['coupon'] as Map)
            : <String, dynamic>{};
        final redeemedAtRaw = coupon['redeemed_at'] as String?;
        final redeemedAt = redeemedAtRaw == null ? null : DateTime.tryParse(redeemedAtRaw)?.toLocal();
        final resolvedActivity = ScanActivity.fromStorage((coupon['activity'] as String?) ?? '') ?? activity;
        return CouponRedemptionResult(
          code: (coupon['code'] as String?) ?? code,
          activity: resolvedActivity,
          status: status,
          redeemedAt: redeemedAt,
          redeemedByName: coupon['redeemed_by_name'] as String?,
        );
      }
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['error'] is String) throw AppFailure(details['error'] as String);
      throw AppFailure('The meal coupon could not be checked.');
    }
    throw AppFailure('The meal coupon could not be checked.');
  }

  /// Desk search by name, phone, email, code, or institution.
  Future<List<RegistrationProfile>> searchRegistrations(String q) async {
    try {
      final response = await _client.functions.invoke('registration-search', body: {'q': q});
      final data = response.data;
      if (data is Map && data['results'] is List) {
        return [
          for (final row in data['results'] as List)
            if (row is Map) RegistrationProfile.fromJson(Map<String, dynamic>.from(row)),
        ];
      }
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['error'] is String) throw AppFailure(details['error'] as String);
      throw AppFailure('Registrations could not be searched.');
    }
    throw AppFailure('Registrations could not be searched.');
  }

  Future<String?> signedPhotoUrl(String? path) async {
    if (path == null || path.isEmpty) return null;
    return _client.storage.from('attendee-photos').createSignedUrl(path, 60 * 60);
  }

  Future<void> uploadPhoto({
    required String registrationId,
    required Uint8List bytes,
    required String contentType,
  }) async {
    final extension = contentType.contains('png') ? 'png' : 'jpg';
    final path = '$registrationId/participant.$extension';
    await _client.storage.from('attendee-photos').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(upsert: true, contentType: contentType),
        );
    await _client.from('registrations').update({'photo_path': path}).eq('id', registrationId);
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
          'id, registration_id, category, body, image_path, response, response_image_path, status, resolved_at, resolved_by_name, created_at, registrations(participant_code, full_name, badge_name), team_message_replies(id, message_id, author_id, author_name, body, image_path, created_at)',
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

  Future<void> addMessageReply({
    required String messageId,
    required String registrationId,
    required String body,
    Uint8List? photo,
  }) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty && photo == null) {
      throw AppFailure('Write a reply or add a photo.');
    }
    if (trimmed.length > 4000) {
      throw AppFailure('Keep the reply within 4000 characters.');
    }
    final replyId = newPostId();
    String? imagePath;
    if (photo != null) {
      imagePath = 'messages/$registrationId/reply-$replyId.jpg';
      await uploadPostPhoto(path: imagePath, bytes: photo);
    }
    await _client.from('team_message_replies').insert({
      'id': replyId,
      'message_id': messageId,
      'registration_id': registrationId,
      'body': trimmed,
      'image_path': imagePath,
    });
  }

  Future<void> setMessageStatus({
    required String messageId,
    required bool resolved,
  }) async {
    await _client
        .from('team_messages')
        .update({'status': resolved ? 'resolved' : 'open'})
        .eq('id', messageId);
  }

  Future<List<AttendanceScan>> scans() async {
    const pageSize = 1000;
    final all = <AttendanceScan>[];
    var from = 0;
    while (true) {
      final rows = await _client
          .from('attendance_scans')
          .select('id, registration_id, person, activity, scanned_at, scanned_by')
          .order('scanned_at', ascending: false)
          .range(from, from + pageSize - 1);
      final page = [for (final row in rows) AttendanceScan.fromJson(row)];
      all.addAll(page);
      if (page.length < pageSize) break;
      from += pageSize;
    }
    return all;
  }

  /// Records one scan through the attendance-record function. Falls back to a
  /// direct insert when that function is not deployed yet.
  Future<ScanWriteResult> recordScan({
    required String registrationId,
    required ScanPerson person,
    required ScanActivity activity,
    required String organiserId,
  }) async {
    try {
      final data = await _client.rpc(
        'record_attendance_scan',
        params: {
          'p_registration_id': registrationId,
          'p_activity': activity.storageValue,
        },
      );
      if (data is Map && data['scan'] is Map) {
        return ScanWriteResult(
          scan: AttendanceScan.fromJson(Map<String, dynamic>.from(data['scan'] as Map)),
          alreadyRecorded: data['alreadyRecorded'] == true,
          counts: _countMap(data['countsByActivity']),
        );
      }
    } on PostgrestException catch (error) {
      if (error.message.isNotEmpty) {
        throw AppFailure(error.message);
      }
      throw AppFailure('The scan could not be saved.');
    }
    throw AppFailure('The scan could not be saved.');
  }

  Future<Map<String, int>> attendanceCounts() async {
    final rows = await _client.rpc('attendance_counts');
    final counts = <String, int>{};
    if (rows is List) {
      for (final row in rows) {
        if (row is Map && row['activity'] is String && row['scan_count'] is num) {
          counts[row['activity'] as String] = (row['scan_count'] as num).toInt();
        }
      }
    }
    return counts;
  }

  RealtimeChannel watchAttendance(void Function() onChange) {
    return _client
        .channel('attendance-counts')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'attendance_scans',
          callback: (_) => onChange(),
        )
        .subscribe();
  }

  Future<List<ProgrammeSession>> publishedSessions() async {
    final rows = await _client
        .from('sessions')
        .select('id, title, track, room, starts_at, ends_at, day_key, sort_order, published, description')
        .eq('published', true)
        .order('starts_at');
    return [for (final row in rows) ProgrammeSession.fromJson(row)];
  }

  Future<Set<String>> starredSessionIds(String? registrationId) async {
    if (registrationId == null || registrationId.isEmpty) return {};
    final rows = await _client.from('session_stars').select('session_id').eq('registration_id', registrationId);
    return {for (final row in rows) row['session_id'] as String};
  }

  Future<void> setSessionStar({
    required String? registrationId,
    required String sessionId,
    required bool starred,
  }) async {
    if (registrationId == null || registrationId.isEmpty) return;
    if (starred) {
      await _client.from('session_stars').upsert(
        {
          'registration_id': registrationId,
          'session_id': sessionId,
        },
        onConflict: 'registration_id,session_id',
        ignoreDuplicates: true,
      );
    } else {
      await _client.from('session_stars').delete().eq('registration_id', registrationId).eq('session_id', sessionId);
    }
  }

  Future<List<FaqItem>> faqs() async {
    final rows = await _client
        .from('faq_items')
        .select('id, question, answer_md, sort_order')
        .eq('published', true)
        .order('sort_order');
    return [for (final row in rows) FaqItem.fromJson(row)];
  }

  Future<List<CampusPlace>> campusPlaces({String? category}) async {
    var query = _client
        .from('campus_places')
        .select('id, name, category, description, phone, maps_url, sort_order, published')
        .eq('published', true);
    if (category != null) query = query.eq('category', category);
    final rows = await query.order('sort_order');
    return [for (final row in rows) CampusPlace.fromJson(row)];
  }

  Future<List<CapacityRow>> capacityBoard() async {
    final rows = await _client.rpc('registration_capacity_board');
    if (rows is! List) return const [];
    return [for (final row in rows) CapacityRow.fromJson(Map<String, dynamic>.from(row as Map))];
  }

  Future<List<TechnicalSession>> technicalSessions({bool includeMobile = false}) async {
    final sessionRows = await _client
        .from('technical_sessions')
        .select('id, session_code, day_label, session_date, weekday, time_slot, venue, theme, chair, sort_order')
        .order('sort_order', ascending: true);
    final paperColumns = includeMobile
        ? 'id, session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, author_mobile, sort_order'
        : 'id, session_id, sl_no, paper_id, paper_title, author_name, author_affiliation, sort_order';
    final paperRows = await _client
        .from('technical_session_papers')
        .select(paperColumns)
        .order('sort_order', ascending: true)
        .order('sl_no', ascending: true);

    final bySession = <String, List<TechnicalSessionPaper>>{};
    for (final raw in paperRows) {
      final paper = TechnicalSessionPaper.fromJson(Map<String, dynamic>.from(raw));
      bySession.putIfAbsent(paper.sessionId, () => []).add(paper);
    }
    return [
      for (final raw in sessionRows)
        TechnicalSession.fromJson(
          Map<String, dynamic>.from(raw),
          bySession[raw['id'] as String] ?? const [],
        ),
    ];
  }

  Future<void> updateTechnicalSession({
    required String id,
    required String venue,
    required String timeSlot,
    required String theme,
    required String chair,
  }) async {
    await _client.from('technical_sessions').update({
      'venue': venue.trim(),
      'time_slot': timeSlot.trim(),
      'theme': theme.trim(),
      'chair': chair.trim(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', id);
  }

  Future<void> upsertTechnicalSessionPaper({
    String? id,
    required String sessionId,
    required int slNo,
    required String paperId,
    required String paperTitle,
    required String authorName,
    required String authorAffiliation,
  }) async {
    final payload = {
      'session_id': sessionId,
      'sl_no': slNo,
      'paper_id': paperId.trim(),
      'paper_title': paperTitle.trim(),
      'author_name': authorName.trim(),
      'author_affiliation': authorAffiliation.trim(),
      'sort_order': slNo,
    };
    if (id == null || id.isEmpty) {
      await _client.from('technical_session_papers').insert(payload);
    } else {
      await _client.from('technical_session_papers').update(payload).eq('id', id);
    }
  }

  Future<void> deleteTechnicalSessionPaper(String id) async {
    await _client.from('technical_session_papers').delete().eq('id', id);
  }

  Future<CertificateAvailability> certificateAvailability() async {
    try {
      final response = await _client.functions.invoke(
        'certificate-download',
        body: {'availabilityOnly': true},
      );
      final data = response.data;
      if (data is Map && data['available'] is Map) {
        final available = Map<String, dynamic>.from(data['available'] as Map);
        return CertificateAvailability(
          participation: available['participation'] == true,
          bestPresentation: available['bestPresentation'] == true,
          presentation: available['presentation'] == true,
        );
      }
    } on FunctionException {
      // Fall through to empty availability.
    }
    return const CertificateAvailability();
  }

  Future<CertificateResult> downloadCertificate({CertificateKind kind = CertificateKind.participation}) async {
    try {
      final response = await _client.functions.invoke(
        'certificate-download',
        body: {'kind': kind.apiValue},
      );
      final data = response.data;
      if (data is Map && data['url'] is String) {
        return CertificateResult(
          url: data['url'] as String,
          message: '',
          available: _certificateAvailabilityFrom(data['available']),
        );
      }
    } on FunctionException catch (error) {
      final details = error.details;
      final message = details is Map && details['error'] is String
          ? details['error'] as String
          : 'The certificate could not be prepared.';
      return CertificateResult(
        url: null,
        message: message,
        available: details is Map ? _certificateAvailabilityFrom(details['available']) : null,
      );
    }
    return const CertificateResult(url: null, message: 'The certificate could not be prepared.');
  }

  CertificateAvailability? _certificateAvailabilityFrom(Object? raw) {
    if (raw is! Map) return null;
    return CertificateAvailability(
      participation: raw['participation'] == true,
      bestPresentation: raw['bestPresentation'] == true,
      presentation: raw['presentation'] == true,
    );
  }

  Future<OtpLookupResult> lookupLatestOtp(String participantCode) async {
    try {
      final response = await _client.functions.invoke('otp-lookup', body: {'code': participantCode});
      final data = response.data;
      if (data is Map && data['otp'] is String && (data['otp'] as String).isNotEmpty) {
        final expiresRaw = data['expires_at'];
        return OtpLookupResult(
          otp: data['otp'] as String,
          emailHint: data['email_hint'] is String ? data['email_hint'] as String : '',
          expiresAt: expiresRaw is String ? DateTime.tryParse(expiresRaw)?.toLocal() : null,
        );
      }
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['error'] is String) throw AppFailure(details['error'] as String);
    }
    throw AppFailure('No active sign-in code. Ask them to tap Continue again.');
  }

  Future<void> saveDeviceToken({required String? userId, required String token, required String platform}) async {
    if (!shouldStoreDeviceToken(signedIn: userId != null && userId.isNotEmpty, token: token)) return;
    await _client.from('device_tokens').upsert({
      'user_id': userId,
      'token': token.trim(),
      'platform': platform,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'user_id,token');
  }

  Map<String, int> _countMap(Object? raw) {
    if (raw is! Map) return const {};
    return {
      for (final entry in raw.entries)
        if (entry.key is String && entry.value is num) entry.key as String: (entry.value as num).toInt(),
    };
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

  Future<List<AppOrganiser>> organiserAllowlist() async {
    final rows = await _client.from('app_organisers').select('participant_code, email, can_manage_admins').order('participant_code');
    return [for (final row in rows) AppOrganiser.fromJson(row)];
  }

  /// Sets email only when the registration has none (desk form).
  /// Pass [replace] for organiser-grant so an existing matching address is kept.
  Future<void> setSignInEmail({
    required String participantCode,
    required String email,
    bool replace = false,
  }) async {
    try {
      final response = await _client.functions.invoke('set-signin-email', body: {
        'code': participantCode,
        'email': email.trim().toLowerCase(),
        'replace': replace,
      });
      final data = response.data;
      if (data is Map && data['ok'] == true) return;
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['error'] is String) throw AppFailure(details['error'] as String);
      throw AppFailure('The sign-in email could not be saved.');
    }
    throw AppFailure('The sign-in email could not be saved.');
  }

  Future<void> grantOrganiser({
    required String participantCode,
    required String email,
    required bool canManageAdmins,
  }) async {
    try {
      final response = await _client.functions.invoke('grant-organiser', body: {
        'code': participantCode,
        'email': email.trim().toLowerCase(),
        'can_manage_admins': canManageAdmins,
      });
      final data = response.data;
      if (data is Map && data['ok'] == true) return;
    } on FunctionException catch (error) {
      final details = error.details;
      if (details is Map && details['error'] is String) throw AppFailure(details['error'] as String);
      throw AppFailure('Organiser access could not be saved.');
    }
    throw AppFailure('Organiser access could not be saved.');
  }

  Future<void> revokeOrganiser(String participantCode) async {
    await _client.from('app_organisers').delete().eq('participant_code', participantCode);
  }

  Future<void> attachCertificate({required String participantCode, required Uint8List bytes}) async {
    if (bytes.length < 5 || bytes.length > 10 * 1024 * 1024 || String.fromCharCodes(bytes.take(5)) != '%PDF-') {
      throw AppFailure('Choose a PDF up to 10 MB.');
    }
    final person = await registrationByCode(participantCode);
    if (person == null) throw AppFailure('That registration number was not recognised.');
    if (!person.registeringForPaper) throw AppFailure('Certificates are available to presenting authors.');
    final path = '${person.id}/certificate.pdf';
    await _client.storage.from('certificates').uploadBinary(
          path,
          bytes,
          fileOptions: const FileOptions(upsert: true, contentType: 'application/pdf'),
        );
    // Only replace the participation certificate — keep best-presentation awards.
    await _client.from('author_certificates').delete().eq('registration_id', person.id).eq('storage_path', path);
    await _client.from('author_certificates').insert({
      'registration_id': person.id,
      'storage_path': path,
      'paper_id': person.paperId.trim().isEmpty ? null : person.paperId.trim(),
    });
  }

  Future<List<AttendanceCsvFile>> exportCsv(
    List<AttendanceScan> scans,
    Map<String, RegistrationProfile> people,
    Map<String, String> organiserNames,
  ) {
    final rows = <AttendanceExportRow>[];
    for (final scan in scans) {
      final person = people[scan.registrationId];
      if (person == null) continue;
      rows.add(
        AttendanceExportRow(
          activity: scan.activity,
          person: scan.person,
          name: person.displayName,
          participantCode: person.participantCode,
          badgeName: person.badgeName,
          affiliation: person.affiliation,
          category: person.category,
          scannedAt: scan.scannedAt,
          scannedBy: organiserNames[scan.scannedBy] ?? 'Organiser',
        ),
      );
    }
    return Future.value(attendanceCsvFiles(rows));
  }

  Future<Map<String, RegistrationProfile>> registrationsByIds(Iterable<String> ids) async {
    final unique = ids.toSet().toList();
    if (unique.isEmpty) return const {};
    const chunkSize = 200;
    final result = <String, RegistrationProfile>{};
    for (var i = 0; i < unique.length; i += chunkSize) {
      final end = i + chunkSize > unique.length ? unique.length : i + chunkSize;
      final chunk = unique.sublist(i, end);
      final rows = await _client.from('registrations').select(_registrationColumns).inFilter('id', chunk);
      for (final row in rows) {
        result[row['id'] as String] = RegistrationProfile.fromJson(row);
      }
    }
    return result;
  }

  Future<List<ExtraBadgeRequest>> extraBadgeRequests() async {
    final rows = await _client
        .from('extra_badge_requests')
        .select(
          'id, full_name, badge_name, email, mobile, designation, department, affiliation, country, food_preference, status, assigned_registration_id, assigned_participant_code, assigned_at, created_at',
        )
        .order('created_at', ascending: false);
    return [for (final row in rows) ExtraBadgeRequest.fromJson(row)];
  }

  Future<List<AvailableExtraBadge>> availableExtraBadges() async {
    final rows = await _client
        .from('registrations')
        .select('id, participant_code, category')
        .eq('affiliation', 'Extra')
        .eq('details_verified', false)
        .or('email.is.null,email.eq.')
        .order('participant_code', ascending: true);
    return [for (final row in rows) AvailableExtraBadge.fromJson(row)];
  }

  Future<AssignedExtraBadgeResult> assignExtraBadge({
    required String requestId,
    required String registrationId,
  }) async {
    try {
      final data = await _client.rpc(
        'assign_extra_badge',
        params: {
          'p_request_id': requestId,
          'p_registration_id': registrationId,
        },
      );
      if (data is Map) {
        return AssignedExtraBadgeResult(
          participantCode: (data['participant_code'] as String?)?.trim() ?? '',
          fullName: (data['full_name'] as String?)?.trim() ?? '',
          category: (data['category'] as String?)?.trim() ?? '',
        );
      }
    } on PostgrestException catch (error) {
      throw AppFailure(error.message.isNotEmpty ? error.message : 'Could not assign the extra badge.');
    }
    throw AppFailure('Could not assign the extra badge.');
  }
}

class ExtraBadgeRequest {
  const ExtraBadgeRequest({
    required this.id,
    required this.fullName,
    required this.badgeName,
    required this.email,
    required this.mobile,
    required this.designation,
    required this.department,
    required this.affiliation,
    required this.country,
    required this.foodPreference,
    required this.status,
    required this.createdAt,
    this.assignedRegistrationId,
    this.assignedParticipantCode,
    this.assignedAt,
  });

  final String id;
  final String fullName;
  final String badgeName;
  final String email;
  final String mobile;
  final String designation;
  final String department;
  final String affiliation;
  final String country;
  final String foodPreference;
  final String status;
  final DateTime createdAt;
  final String? assignedRegistrationId;
  final String? assignedParticipantCode;
  final DateTime? assignedAt;

  bool get isAssigned => status == 'assigned';

  factory ExtraBadgeRequest.fromJson(Map<String, dynamic> json) {
    return ExtraBadgeRequest(
      id: json['id'] as String,
      fullName: (json['full_name'] as String?)?.trim() ?? '',
      badgeName: (json['badge_name'] as String?)?.trim() ?? '',
      email: (json['email'] as String?)?.trim() ?? '',
      mobile: (json['mobile'] as String?)?.trim() ?? '',
      designation: (json['designation'] as String?)?.trim() ?? '',
      department: (json['department'] as String?)?.trim() ?? '',
      affiliation: (json['affiliation'] as String?)?.trim() ?? '',
      country: (json['country'] as String?)?.trim() ?? '',
      foodPreference: (json['food_preference'] as String?)?.trim() ?? '',
      status: (json['status'] as String?)?.trim() ?? 'pending',
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ?? DateTime.now(),
      assignedRegistrationId: json['assigned_registration_id'] as String?,
      assignedParticipantCode: (json['assigned_participant_code'] as String?)?.trim(),
      assignedAt: DateTime.tryParse(json['assigned_at'] as String? ?? ''),
    );
  }
}

class AvailableExtraBadge {
  const AvailableExtraBadge({
    required this.id,
    required this.participantCode,
    required this.category,
  });

  final String id;
  final String participantCode;
  final String category;

  factory AvailableExtraBadge.fromJson(Map<String, dynamic> json) {
    return AvailableExtraBadge(
      id: json['id'] as String,
      participantCode: (json['participant_code'] as String?)?.trim() ?? '',
      category: (json['category'] as String?)?.trim() ?? '',
    );
  }
}

class AssignedExtraBadgeResult {
  const AssignedExtraBadgeResult({
    required this.participantCode,
    required this.fullName,
    required this.category,
  });

  final String participantCode;
  final String fullName;
  final String category;
}

class ScanWriteResult {
  const ScanWriteResult({required this.scan, required this.alreadyRecorded, this.counts = const {}});

  final AttendanceScan scan;
  final bool alreadyRecorded;
  final Map<String, int> counts;
}

enum CertificateKind {
  participation('participation'),
  bestPresentation('best_presentation'),
  presentation('presentation');

  const CertificateKind(this.apiValue);
  final String apiValue;
}

class CertificateAvailability {
  const CertificateAvailability({
    this.participation = false,
    this.bestPresentation = false,
    this.presentation = false,
  });

  final bool participation;
  final bool bestPresentation;
  final bool presentation;
}

class CertificateResult {
  const CertificateResult({required this.url, required this.message, this.available});

  final String? url;
  final String message;
  final CertificateAvailability? available;
}

class OtpLookupResult {
  const OtpLookupResult({required this.otp, required this.emailHint, this.expiresAt});

  final String otp;
  final String emailHint;
  final DateTime? expiresAt;
}

enum CouponStatus { valid, redeemed, alreadyUsed }

class CouponRedemptionResult {
  const CouponRedemptionResult({
    required this.code,
    required this.activity,
    required this.status,
    this.redeemedAt,
    this.redeemedByName,
  });

  final String code;
  final ScanActivity activity;
  final CouponStatus status;
  final DateTime? redeemedAt;
  final String? redeemedByName;

  bool get alreadyUsed => status == CouponStatus.alreadyUsed;
}
