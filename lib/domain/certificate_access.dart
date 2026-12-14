class CertificateDecision {
  const CertificateDecision({required this.allowed, required this.status, required this.message});

  final bool allowed;
  final int status;
  final String message;
}

/// Keep aligned with supabase/functions/certificate-download (signed-in only).
CertificateDecision decideCertificate({required bool signedIn}) {
  if (!signedIn) {
    return const CertificateDecision(allowed: false, status: 401, message: 'Sign in to download your certificate.');
  }
  return const CertificateDecision(allowed: true, status: 200, message: '');
}
