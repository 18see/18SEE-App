import 'conference_calendar.dart';

class RegistrationProfile {
  const RegistrationProfile({
    required this.id,
    required this.participantCode,
    required this.fullName,
    required this.badgeName,
    required this.email,
    required this.mobile,
    required this.designation,
    required this.affiliation,
    required this.department,
    required this.country,
    required this.category,
    required this.foodPreference,
    required this.registeringForPaper,
    required this.paperId,
    required this.paperTitle,
    required this.bringingCompanion,
    required this.companionName,
    required this.companionRemarks,
    required this.photoPath,
    required this.spousePhotoPath,
    required this.detailsVerified,
  });

  final String id;
  final String participantCode;
  final String fullName;
  final String badgeName;
  final String email;
  final String mobile;
  final String designation;
  final String affiliation;
  final String department;
  final String country;
  final String category;
  final String foodPreference;
  final bool registeringForPaper;
  final String paperId;
  final String paperTitle;
  final bool bringingCompanion;
  final String companionName;
  final String companionRemarks;
  final String? photoPath;
  final String? spousePhotoPath;
  final bool detailsVerified;

  bool get hasSpouse => bringingCompanion && companionName.trim().isNotEmpty;

  String displayName(ScanPerson person) {
    if (person == ScanPerson.spouse) return companionName.trim();
    final badge = badgeName.trim();
    if (badge.isNotEmpty) return badge;
    return fullName.trim();
  }

  factory RegistrationProfile.fromJson(Map<String, dynamic> json) {
    return RegistrationProfile(
      id: json['id'] as String,
      participantCode: (json['participant_code'] as String?)?.trim() ?? '',
      fullName: (json['full_name'] as String?)?.trim() ?? '',
      badgeName: (json['badge_name'] as String?)?.trim() ?? '',
      email: (json['email'] as String?)?.trim() ?? '',
      mobile: (json['mobile'] as String?)?.trim() ?? '',
      designation: (json['designation'] as String?)?.trim() ?? '',
      affiliation: (json['affiliation'] as String?)?.trim() ?? '',
      department: (json['department'] as String?)?.trim() ?? '',
      country: (json['country'] as String?)?.trim() ?? '',
      category: (json['category'] as String?)?.trim() ?? '',
      foodPreference: (json['food_preference'] as String?)?.trim() ?? '',
      registeringForPaper: json['registering_for_paper'] == true,
      paperId: (json['paper_id'] as String?)?.trim() ?? '',
      paperTitle: (json['paper_title'] as String?)?.trim() ?? '',
      bringingCompanion: json['bringing_companion'] == true,
      companionName: (json['companion_name'] as String?)?.trim() ?? '',
      companionRemarks: (json['companion_remarks'] as String?)?.trim() ?? '',
      photoPath: _blankToNull(json['photo_path'] as String?),
      spousePhotoPath: _blankToNull(json['spouse_photo_path'] as String?),
      detailsVerified: json['details_verified'] == true,
    );
  }
}

class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.imagePaths,
    required this.published,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final List<String> imagePaths;
  final bool published;
  final DateTime createdAt;

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['id'] as String,
      title: (json['title'] as String?)?.trim() ?? '',
      body: (json['body'] as String?)?.trim() ?? '',
      imagePaths: _stringList(json['image_paths']),
      published: json['published'] == true,
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }
}

class TeamMessage {
  const TeamMessage({
    required this.id,
    required this.registrationId,
    required this.category,
    required this.body,
    required this.imagePath,
    required this.response,
    required this.responseImagePath,
    required this.createdAt,
    required this.participantCode,
    required this.participantName,
  });

  final String id;
  final String registrationId;
  final String category;
  final String body;
  final String? imagePath;
  final String? response;
  final String? responseImagePath;
  final DateTime createdAt;
  final String participantCode;
  final String participantName;

  static const categories = <String, String>{
    'registration': 'Registration',
    'travel': 'Travel',
    'accommodation': 'Accommodation',
    'food': 'Food',
    'general': 'General query',
  };

  String get categoryLabel => categories[category] ?? category;

  factory TeamMessage.fromJson(Map<String, dynamic> json) {
    final registration = json['registrations'];
    final profile = registration is Map<String, dynamic> ? registration : const <String, dynamic>{};
    return TeamMessage(
      id: json['id'] as String,
      registrationId: json['registration_id'] as String,
      category: (json['category'] as String?) ?? 'general',
      body: (json['body'] as String?)?.trim() ?? '',
      imagePath: _blankToNull(json['image_path'] as String?),
      response: _blankToNull(json['response'] as String?),
      responseImagePath: _blankToNull(json['response_image_path'] as String?),
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      participantCode: (profile['participant_code'] as String?)?.trim() ?? '',
      participantName: (profile['badge_name'] as String?)?.trim().isNotEmpty == true
          ? (profile['badge_name'] as String).trim()
          : ((profile['full_name'] as String?)?.trim() ?? ''),
    );
  }
}

class AttendanceScan {
  const AttendanceScan({
    required this.id,
    required this.registrationId,
    required this.person,
    required this.activity,
    required this.scannedAt,
    required this.scannedBy,
  });

  final String id;
  final String registrationId;
  final ScanPerson person;
  final ScanActivity activity;
  final DateTime scannedAt;
  final String scannedBy;

  factory AttendanceScan.fromJson(Map<String, dynamic> json) {
    return AttendanceScan(
      id: json['id'] as String,
      registrationId: json['registration_id'] as String,
      person: ScanPerson.fromStorage(json['person'] as String) ?? ScanPerson.participant,
      activity: ScanActivity.fromStorage(json['activity'] as String) ?? ScanActivity.onsiteRegistration,
      scannedAt: DateTime.parse(json['scanned_at'] as String).toLocal(),
      scannedBy: json['scanned_by'] as String,
    );
  }
}

class OrganiserProfile {
  const OrganiserProfile({
    required this.userId,
    required this.email,
    required this.fullName,
    required this.canManageAdmins,
  });

  final String userId;
  final String email;
  final String fullName;
  final bool canManageAdmins;

  factory OrganiserProfile.fromJson(Map<String, dynamic> json) {
    return OrganiserProfile(
      userId: json['user_id'] as String,
      email: (json['email'] as String?)?.trim() ?? '',
      fullName: (json['full_name'] as String?)?.trim() ?? '',
      canManageAdmins: json['can_manage_admins'] == true,
    );
  }
}

String? _blankToNull(String? value) {
  final trimmed = value?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

List<String> _stringList(Object? value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is String && item.trim().isNotEmpty) item,
  ];
}
