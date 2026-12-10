import '../../../coding/domain/entities/coding_review.dart';
import '../../../sessions/domain/entities/session_round.dart';
import 'interview_topic.dart';
import 'interview_turn.dart';
import 'turn_score.dart';

class Scorecard {
  const Scorecard({
    required this.sessionId,
    required this.topic,
    required this.turns,
    required this.overall,
    required this.dimensions,
    this.round = SessionRound.interview,
    this.codingScores,
  });

  final String sessionId;
  final InterviewTopic topic;
  final List<InterviewTurn> turns;
  final int overall;
  final TurnScore dimensions;
  final SessionRound round;
  final CodingScores? codingScores;

  bool get isCoding => round == SessionRound.coding;

  int get answeredCount =>
      turns.where((t) => (t.answer ?? '').isNotEmpty).length;

  int get followUpCount => turns.where((t) => t.question.isFollowUp).length;

  int get questionCount => turns.where((t) => !t.question.isFollowUp).length;

  List<String> get missing {
    final seen = <String>{};
    for (final turn in turns) {
      seen.addAll(turn.score?.missing ?? const <String>[]);
    }
    return seen.toList();
  }
}
