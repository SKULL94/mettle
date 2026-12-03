import '../../domain/entities/share_link.dart';

sealed class ShareState {
  const ShareState();
}

final class ShareLoading extends ShareState {
  const ShareLoading();
}

final class ShareReady extends ShareState {
  const ShareReady(this.link);

  final ShareLink link;
}

final class ShareError extends ShareState {
  const ShareError(this.message);

  final String message;
}

final class ShareRevoked extends ShareState {
  const ShareRevoked();
}
