// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => '18SEE-2026';

  @override
  String get logOut => 'Log out';

  @override
  String get shellProgramme => 'Programme';

  @override
  String get shellAnnouncements => 'Announcements';

  @override
  String get shellPost => 'Post';

  @override
  String get shellInfo => 'Info';

  @override
  String get shellMedical => 'Medical';

  @override
  String get shellContact => 'Contact Us';

  @override
  String get shellAccount => 'My account';

  @override
  String get accountPill => 'Account';

  @override
  String get shellScan => 'Scan';

  @override
  String get shellFind => 'Find';

  @override
  String get shellExtraBadges => 'Extra badges';

  @override
  String get shellMessages => 'Messages';

  @override
  String get shellOrganisers => 'Organisers';

  @override
  String get findTitle => 'Find registration';

  @override
  String get findHelp =>
      'When someone forgets their registration number, search by name, phone, email, or institution.';

  @override
  String get findQueryLabel => 'Search';

  @override
  String get findQueryHint => 'Name, phone, email, or 18SEE-4821';

  @override
  String get findAction => 'Search';

  @override
  String get findSearching => 'Searching…';

  @override
  String get findEmpty => 'No registrations matched that search.';

  @override
  String get findFieldCode => 'Code';

  @override
  String get findFieldName => 'Name';

  @override
  String get findFieldBadge => 'Badge';

  @override
  String get findFieldMobile => 'Mobile';

  @override
  String get findFieldEmail => 'Email';

  @override
  String get findFieldAffiliation => 'Institution';

  @override
  String get findFieldCategory => 'Category';

  @override
  String get findNotVerified => 'Details are not verified yet.';

  @override
  String get participant => 'Participant';

  @override
  String get organiser => 'Organiser';

  @override
  String get symposiumLine => '18th Symposium on Earthquake Engineering';

  @override
  String get datesLine => '10–12 December 2026 · IIT Roorkee';

  @override
  String get loginHelp =>
      'Enter the registration number from your confirmation, for example 18SEE-4821.';

  @override
  String get registrationNumber => 'Registration number';

  @override
  String get hintCode => '18SEE-4821';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get checking => 'Checking…';

  @override
  String get continueLabel => 'Continue';

  @override
  String get invalidCode => 'Enter your registration number, like 18SEE-4821.';

  @override
  String get signInFailed => 'Sign-in did not complete. Try again.';

  @override
  String otpHelp(String hint) {
    return 'Enter the code sent to $hint';
  }

  @override
  String get otpLabel => 'Email code';

  @override
  String get verify => 'Verify';

  @override
  String get back => 'Back';

  @override
  String get myDay => 'My day';

  @override
  String get allSessions => 'All';

  @override
  String get upcoming => 'Upcoming';

  @override
  String get live => 'Live';

  @override
  String get done => 'Done';

  @override
  String get noSessions => 'No sessions published yet.';

  @override
  String get noStarred => 'Nothing starred yet.';

  @override
  String get couldNotLoad => 'This could not be loaded.';

  @override
  String get roomLabel => 'Room';

  @override
  String get starSession => 'Star';

  @override
  String get unstarSession => 'Remove star';

  @override
  String get faqTitle => 'FAQ';

  @override
  String get noFaqs => 'No questions published yet.';

  @override
  String get infoFaq => 'FAQ';

  @override
  String get infoCampus => 'Campus';

  @override
  String get infoMedical => 'Medical';

  @override
  String get infoCapacity => 'Registration status';

  @override
  String get campusTitle => 'Campus';

  @override
  String get noPlaces => 'No places published yet.';

  @override
  String get medicalTitle => 'Medical';

  @override
  String get noMedical => 'No medical contacts published yet.';

  @override
  String get call => 'Call';

  @override
  String capacityRegistered(int count) {
    return '$count registered';
  }

  @override
  String capacityRemaining(int count) {
    return '$count remaining';
  }

  @override
  String get legendRegistered => 'Registered';

  @override
  String get legendRemaining => 'Remaining';

  @override
  String get fullCategory => 'Full';

  @override
  String get capacityNotSet => 'Capacity not set';

  @override
  String get noCategories => 'No categories published yet.';

  @override
  String get certificate => 'Download Participation Certificate';

  @override
  String get certificateWifiHint =>
      'Download works from any internet connection. Save a copy, this service will not stay online forever.';

  @override
  String get certificateDialogTitle => 'Certificate';

  @override
  String get certificateOk => 'OK';

  @override
  String get otpLookupTitle => 'Last sign-in code';

  @override
  String get otpLookupHelp =>
      'When someone cannot open the email, look up the code that was just sent to their registration.';

  @override
  String get otpLookupAction => 'Show last sign-in code';

  @override
  String get otpLookupLooking => 'Looking up…';

  @override
  String otpLookupSentTo(String hint) {
    return 'Sent to $hint';
  }

  @override
  String otpLookupExpires(String when) {
    return 'Expires $when';
  }
}
