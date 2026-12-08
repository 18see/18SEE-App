const unrecognisedRegistration = 'That registration number was not recognised.';
const incorrectEmailCode = 'The email code is not correct.';

class LoginStart {
  const LoginStart({required this.otpRequired, this.error});

  final bool otpRequired;
  final String? error;
}

class OtpCheck {
  const OtpCheck({required this.issueTokens, this.error});

  final bool issueTokens;
  final String? error;
}

/// A bad code and a registration with no email share one error. A code that
/// has an email starts the OTP step and does not issue tokens yet.
LoginStart startAttendeeLogin({required bool wellFormed, required bool hasEmail}) {
  if (!wellFormed || !hasEmail) {
    return const LoginStart(otpRequired: false, error: unrecognisedRegistration);
  }
  return const LoginStart(otpRequired: true);
}

class OrganiserGrant {
  const OrganiserGrant({required this.admin, required this.canManageAdmins});

  final bool admin;
  final bool canManageAdmins;
}

/// Admin is granted only when the registration email matches the allowlist
/// row for that same code. Every other sign-in stays an attendee.
OrganiserGrant organiserAccess({
  required String registrationEmail,
  required String? allowlistEmail,
  required bool allowlistCanManage,
}) {
  final mailed = registrationEmail.trim().toLowerCase();
  final listed = allowlistEmail?.trim().toLowerCase() ?? '';
  final match = mailed.contains('@') && listed.isNotEmpty && listed == mailed;
  if (!match) return const OrganiserGrant(admin: false, canManageAdmins: false);
  return OrganiserGrant(admin: true, canManageAdmins: allowlistCanManage);
}

OtpCheck checkEmailOtp({required bool matches, required bool expired}) {
  if (!matches || expired) {
    return const OtpCheck(issueTokens: false, error: incorrectEmailCode);
  }
  return const OtpCheck(issueTokens: true);
}
