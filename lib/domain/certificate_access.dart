const certificateWifiMessage = 'Connect to IIT Roorkee Wi‑Fi to download.';
const certificateAuthorMessage = 'Certificates are available to presenting authors.';

class CertificateDecision {
  const CertificateDecision({required this.allowed, required this.status, required this.message});

  final bool allowed;
  final int status;
  final String message;
}

int? ipv4ToInt(String value) {
  final parts = value.trim().split('.');
  if (parts.length != 4) return null;
  var result = 0;
  for (final part in parts) {
    final octet = int.tryParse(part);
    if (octet == null || octet < 0 || octet > 255) return null;
    result = (result << 8) | octet;
  }
  return result;
}

bool ipv4InCidr(String ip, String cidr) {
  final pieces = cidr.split('/');
  if (pieces.length != 2) return false;
  final base = ipv4ToInt(pieces[0]);
  final addr = ipv4ToInt(ip);
  final bits = int.tryParse(pieces[1].trim());
  if (base == null || addr == null || bits == null || bits < 0 || bits > 32) return false;
  if (bits == 0) return true;
  final mask = (0xFFFFFFFF << (32 - bits)) & 0xFFFFFFFF;
  return (base & mask) == (addr & mask);
}

/// [allowlist] entries are exact IPs or IPv4 CIDR blocks, usually from `IITR_CIDRS`.
bool ipAllowed(String ip, List<String> allowlist) {
  final trimmed = ip.trim();
  if (trimmed.isEmpty) return false;
  for (final rule in allowlist) {
    final item = rule.trim();
    if (item.isEmpty) continue;
    if (item.contains('/')) {
      if (ipv4InCidr(trimmed, item)) return true;
    } else if (item == trimmed) {
      return true;
    }
  }
  return false;
}

List<String> parseAllowlist(String raw) {
  return [
    for (final part in raw.split(','))
      if (part.trim().isNotEmpty) part.trim(),
  ];
}

/// The client IP is the one the Edge Function sees. The app must not decide this.
CertificateDecision decideCertificate({
  required bool signedIn,
  required bool presentingAuthor,
  required String clientIp,
  required List<String> allowlist,
}) {
  if (!signedIn) {
    return const CertificateDecision(allowed: false, status: 401, message: 'Sign in to download your certificate.');
  }
  if (!presentingAuthor) {
    return const CertificateDecision(allowed: false, status: 403, message: certificateAuthorMessage);
  }
  if (!ipAllowed(clientIp, allowlist)) {
    return const CertificateDecision(allowed: false, status: 403, message: certificateWifiMessage);
  }
  return const CertificateDecision(allowed: true, status: 200, message: '');
}
