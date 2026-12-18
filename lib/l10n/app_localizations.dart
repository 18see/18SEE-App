// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'18SEE-2026'**
  String get appTitle;

  /// No description provided for @logOut.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logOut;

  /// No description provided for @shellProgramme.
  ///
  /// In en, this message translates to:
  /// **'Programme'**
  String get shellProgramme;

  /// No description provided for @shellAnnouncements.
  ///
  /// In en, this message translates to:
  /// **'Announcements'**
  String get shellAnnouncements;

  /// No description provided for @shellPost.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get shellPost;

  /// No description provided for @shellInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get shellInfo;

  /// No description provided for @shellMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get shellMedical;

  /// No description provided for @shellContact.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get shellContact;

  /// No description provided for @shellAccount.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get shellAccount;

  /// No description provided for @accountPill.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountPill;

  /// No description provided for @shellScan.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get shellScan;

  /// No description provided for @shellFind.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get shellFind;

  /// No description provided for @shellExtraBadges.
  ///
  /// In en, this message translates to:
  /// **'Extra badges'**
  String get shellExtraBadges;

  /// No description provided for @shellMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get shellMessages;

  /// No description provided for @shellOrganisers.
  ///
  /// In en, this message translates to:
  /// **'Organisers'**
  String get shellOrganisers;

  /// No description provided for @findTitle.
  ///
  /// In en, this message translates to:
  /// **'Find registration'**
  String get findTitle;

  /// No description provided for @findHelp.
  ///
  /// In en, this message translates to:
  /// **'When someone forgets their registration number, search by name, phone, email, or institution.'**
  String get findHelp;

  /// No description provided for @findQueryLabel.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get findQueryLabel;

  /// No description provided for @findQueryHint.
  ///
  /// In en, this message translates to:
  /// **'Name, phone, email, or 18SEE-4821'**
  String get findQueryHint;

  /// No description provided for @findAction.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get findAction;

  /// No description provided for @findSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching…'**
  String get findSearching;

  /// No description provided for @findEmpty.
  ///
  /// In en, this message translates to:
  /// **'No registrations matched that search.'**
  String get findEmpty;

  /// No description provided for @findFieldCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get findFieldCode;

  /// No description provided for @findFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get findFieldName;

  /// No description provided for @findFieldBadge.
  ///
  /// In en, this message translates to:
  /// **'Badge'**
  String get findFieldBadge;

  /// No description provided for @findFieldMobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get findFieldMobile;

  /// No description provided for @findFieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get findFieldEmail;

  /// No description provided for @findFieldAffiliation.
  ///
  /// In en, this message translates to:
  /// **'Institution'**
  String get findFieldAffiliation;

  /// No description provided for @findFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get findFieldCategory;

  /// No description provided for @findNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Details are not verified yet.'**
  String get findNotVerified;

  /// No description provided for @participant.
  ///
  /// In en, this message translates to:
  /// **'Participant'**
  String get participant;

  /// No description provided for @organiser.
  ///
  /// In en, this message translates to:
  /// **'Organiser'**
  String get organiser;

  /// No description provided for @symposiumLine.
  ///
  /// In en, this message translates to:
  /// **'18th Symposium on Earthquake Engineering'**
  String get symposiumLine;

  /// No description provided for @datesLine.
  ///
  /// In en, this message translates to:
  /// **'10–12 December 2026 · IIT Roorkee'**
  String get datesLine;

  /// No description provided for @loginHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter the registration number from your confirmation, for example 18SEE-4821.'**
  String get loginHelp;

  /// No description provided for @registrationNumber.
  ///
  /// In en, this message translates to:
  /// **'Registration number'**
  String get registrationNumber;

  /// No description provided for @hintCode.
  ///
  /// In en, this message translates to:
  /// **'18SEE-4821'**
  String get hintCode;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get checking;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @invalidCode.
  ///
  /// In en, this message translates to:
  /// **'Enter your registration number, like 18SEE-4821.'**
  String get invalidCode;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Sign-in did not complete. Try again.'**
  String get signInFailed;

  /// No description provided for @otpHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter the code sent to {hint}'**
  String otpHelp(String hint);

  /// No description provided for @otpLabel.
  ///
  /// In en, this message translates to:
  /// **'Email code'**
  String get otpLabel;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @myDay.
  ///
  /// In en, this message translates to:
  /// **'My day'**
  String get myDay;

  /// No description provided for @allSessions.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allSessions;

  /// No description provided for @upcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get upcoming;

  /// No description provided for @live.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get live;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @noSessions.
  ///
  /// In en, this message translates to:
  /// **'No sessions published yet.'**
  String get noSessions;

  /// No description provided for @noStarred.
  ///
  /// In en, this message translates to:
  /// **'Nothing starred yet.'**
  String get noStarred;

  /// No description provided for @couldNotLoad.
  ///
  /// In en, this message translates to:
  /// **'This could not be loaded.'**
  String get couldNotLoad;

  /// No description provided for @roomLabel.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get roomLabel;

  /// No description provided for @starSession.
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get starSession;

  /// No description provided for @unstarSession.
  ///
  /// In en, this message translates to:
  /// **'Remove star'**
  String get unstarSession;

  /// No description provided for @faqTitle.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get faqTitle;

  /// No description provided for @noFaqs.
  ///
  /// In en, this message translates to:
  /// **'No questions published yet.'**
  String get noFaqs;

  /// No description provided for @infoFaq.
  ///
  /// In en, this message translates to:
  /// **'FAQ'**
  String get infoFaq;

  /// No description provided for @infoCampus.
  ///
  /// In en, this message translates to:
  /// **'Campus'**
  String get infoCampus;

  /// No description provided for @infoMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get infoMedical;

  /// No description provided for @infoCapacity.
  ///
  /// In en, this message translates to:
  /// **'Registration status'**
  String get infoCapacity;

  /// No description provided for @campusTitle.
  ///
  /// In en, this message translates to:
  /// **'Campus'**
  String get campusTitle;

  /// No description provided for @noPlaces.
  ///
  /// In en, this message translates to:
  /// **'No places published yet.'**
  String get noPlaces;

  /// No description provided for @medicalTitle.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get medicalTitle;

  /// No description provided for @noMedical.
  ///
  /// In en, this message translates to:
  /// **'No medical contacts published yet.'**
  String get noMedical;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @capacityRegistered.
  ///
  /// In en, this message translates to:
  /// **'{count} registered'**
  String capacityRegistered(int count);

  /// No description provided for @capacityRemaining.
  ///
  /// In en, this message translates to:
  /// **'{count} remaining'**
  String capacityRemaining(int count);

  /// No description provided for @legendRegistered.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get legendRegistered;

  /// No description provided for @legendRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get legendRemaining;

  /// No description provided for @fullCategory.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get fullCategory;

  /// No description provided for @capacityNotSet.
  ///
  /// In en, this message translates to:
  /// **'Capacity not set'**
  String get capacityNotSet;

  /// No description provided for @noCategories.
  ///
  /// In en, this message translates to:
  /// **'No categories published yet.'**
  String get noCategories;

  /// No description provided for @certificate.
  ///
  /// In en, this message translates to:
  /// **'Download Participation Certificate'**
  String get certificate;

  /// No description provided for @certificateWifiHint.
  ///
  /// In en, this message translates to:
  /// **'Download works from any internet connection. Save a copy, this service will not stay online forever.'**
  String get certificateWifiHint;

  /// No description provided for @certificateDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate'**
  String get certificateDialogTitle;

  /// No description provided for @certificateOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get certificateOk;

  /// No description provided for @otpLookupTitle.
  ///
  /// In en, this message translates to:
  /// **'Last sign-in code'**
  String get otpLookupTitle;

  /// No description provided for @otpLookupHelp.
  ///
  /// In en, this message translates to:
  /// **'When someone cannot open the email, look up the code that was just sent to their registration.'**
  String get otpLookupHelp;

  /// No description provided for @otpLookupAction.
  ///
  /// In en, this message translates to:
  /// **'Show last sign-in code'**
  String get otpLookupAction;

  /// No description provided for @otpLookupLooking.
  ///
  /// In en, this message translates to:
  /// **'Looking up…'**
  String get otpLookupLooking;

  /// No description provided for @otpLookupSentTo.
  ///
  /// In en, this message translates to:
  /// **'Sent to {hint}'**
  String otpLookupSentTo(String hint);

  /// No description provided for @otpLookupExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires {when}'**
  String otpLookupExpires(String when);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
