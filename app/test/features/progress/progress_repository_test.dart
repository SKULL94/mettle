import 'package:flutter_test/flutter_test.dart';
import 'package:mettle/core/result/result.dart';
import 'package:mettle/features/interview/domain/entities/interview_turn.dart';
import 'package:mettle/features/interview/domain/entities/question.dart';
import 'package:mettle/features/interview/domain/entities/turn_score.dart';
import 'package:mettle/features/progress/data/repositories/progress_repository_impl.dart';
import 'package:mettle/features/progress/domain/entities/progress_overview.dart';
import 'package:mettle/features/sessions/data/datasources/session_local_data_source.dart';
import 'package:mettle/features/sessions/data/models/session_record_model.dart';
import 'package:mettle/features/sessions/domain/entities/session_round.dart';
import 'package:mocktail/mocktail.dart';

class _MockSessions extends Mock implements SessionLocalDataSource {}

SessionRecordModel _interview(String id, int score) => SessionRecordModel(
  id: id,
  topic: 'fundamentals',
  completedAt: DateTime.utc(2026, 12),
  turns: [
    InterviewTurn(
      question: const Question(id: 'q', text: '?', index: 1, total: 3),
      answer: 'a',
      score: TurnScore(
        correctness: score,
        depth: score,
        clarity: score,
        structure: score,
      ),
    ),
  ],
);

SessionRecordModel _coding(String id, {String topic = ''}) =>
    SessionRecordModel(
      id: id,
      topic: topic,
      completedAt: DateTime.utc(2026, 12, 2),
      turns: const [],
      round: SessionRound.coding,
      savedOverall: 10,
    );

Future<ProgressOverview> _overview(List<SessionRecordModel> sessions) async {
  final source = _MockSessions();
  when(
    () => source.recentSessions(limit: any(named: 'limit')),
  ).thenAnswer((_) async => sessions);

  final result = await ProgressRepositoryImpl(source).getOverview();
  return (result as Success<ProgressOverview>).data;
}

void main() {
  test(
    'a coding round is listed but does not change interview scores',
    () async {
      final interviews = [_interview('b', 4), _interview('a', 2)];

      final before = await _overview(interviews);
      final after = await _overview([
        _coding('c', topic: 'fundamentals'),
        ...interviews,
      ]);

      expect(after.history, hasLength(3));
      expect(after.trend, before.trend);
      expect(after.trend, [40, 80]);
      expect(after.mastery.single.score, before.mastery.single.score);
      expect(after.mastery.single.sessionCount, 2);
    },
  );

  test('works when every session is a coding round', () async {
    final overview = await _overview([_coding('a')]);

    expect(overview.history, hasLength(1));
    expect(overview.trend, isEmpty);
    expect(overview.mastery, isEmpty);
  });
}
