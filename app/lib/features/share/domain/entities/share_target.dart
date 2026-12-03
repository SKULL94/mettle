sealed class ShareTarget {
  const ShareTarget();
}

final class SessionShareTarget extends ShareTarget {
  const SessionShareTarget(this.sessionId);

  final String sessionId;
}

final class InviteShareTarget extends ShareTarget {
  const InviteShareTarget();
}
