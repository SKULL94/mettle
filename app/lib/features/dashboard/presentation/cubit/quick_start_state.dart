import '../../../sessions/domain/entities/session_round.dart';

sealed class QuickStartState {
  const QuickStartState();
}

final class QuickStartIdle extends QuickStartState {
  const QuickStartIdle();
}

final class QuickStartStarting extends QuickStartState {
  const QuickStartStarting();
}

final class QuickStartReady extends QuickStartState {
  const QuickStartReady(this.sessionId, this.round);

  final String sessionId;
  final SessionRound round;
}

final class QuickStartFailed extends QuickStartState {
  const QuickStartFailed(this.message);

  final String message;
}
