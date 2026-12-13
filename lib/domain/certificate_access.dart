const certificateAuthorMessage = 'Certificates are available to presenting authors.';

class CertificateDecision {
  const CertificateDecision({required this.allowed, required this.status, required this.message});

  final bool allowed;
  final int status;
  final String message;
}

/// Keep aligned with supabase/functions/certificate-download (no campus IP gate).
CertificateDecision decideCertificate({
  required bool signedIn,
  required bool presentingAuthor,
}) {
  if (!signedIn) {
    return const CertificateDecision(allowed: false, status: 401, message: 'Sign in to download your certificate.');
  }
  if (!presentingAuthor) {
    return const CertificateDecision(allowed: false, status: 403, message: certificateAuthorMessage);
  }
  return const CertificateDecision(allowed: true, status: 200, message: '');
}
