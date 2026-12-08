class DeviceSession {
  const DeviceSession({required this.id, required this.startedAt});

  final String id;
  final DateTime startedAt;
}

class SessionCapResult {
  const SessionCapResult({required this.accepted, required this.revokeIds});

  final bool accepted;
  final List<String> revokeIds;
}

/// Keeps at most [limit] signed-in devices. The oldest sessions are revoked
/// so the device that just signed in can stay. [active] does not include it yet.
SessionCapResult admitDevice(List<DeviceSession> active, {int limit = 2}) {
  if (limit < 1) return const SessionCapResult(accepted: false, revokeIds: []);
  if (active.length < limit) {
    return const SessionCapResult(accepted: true, revokeIds: []);
  }
  final sorted = [...active]..sort((a, b) => a.startedAt.compareTo(b.startedAt));
  final overflow = active.length - limit + 1;
  return SessionCapResult(
    accepted: true,
    revokeIds: [for (final session in sorted.take(overflow)) session.id],
  );
}
