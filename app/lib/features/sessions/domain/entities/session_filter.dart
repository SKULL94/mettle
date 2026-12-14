import 'session_round.dart';
import 'session_summary.dart';

enum SessionFilter {
  all,
  theory,
  coding;

  SessionRound? get round => switch (this) {
    SessionFilter.all => null,
    SessionFilter.theory => SessionRound.interview,
    SessionFilter.coding => SessionRound.coding,
  };

  List<SessionSummary> of(List<SessionSummary> sessions) => [
    for (final session in sessions)
      if (round == null || session.round == round) session,
  ];
}
