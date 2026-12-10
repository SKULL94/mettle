import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mettle/features/interview/domain/entities/interview_turn.dart';
import 'package:mettle/features/interview/domain/entities/question.dart';
import 'package:mettle/features/sessions/data/datasources/session_local_data_source.dart';
import 'package:mettle/features/sessions/data/models/session_record_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SessionLocalDataSource> _sourceWith(String? stored) async {
  SharedPreferences.setMockInitialValues(<String, Object>{'sessions': ?stored});
  return SessionLocalDataSourceStored(await SharedPreferences.getInstance());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final startsEmpty = <String, String?>{
    'a fresh install': null,
    'the old summary-only format': '[{"id":"seed-1","overall_score":58}]',
    'an unreadable payload': 'not json at all',
    'a future schema version': jsonEncode({
      'version': 99,
      'sessions': <Object>[],
    }),
    'a cleared store': jsonEncode({'version': 2, 'sessions': <Object>[]}),
  };

  for (final MapEntry(key: name, value: stored) in startsEmpty.entries) {
    test('$name starts empty without an error', () async {
      final source = await _sourceWith(stored);

      expect(await source.recentSessions(), isEmpty);
    });
  }

  test('a follow-up survives being saved and loaded', () async {
    final source = await _sourceWith(null);

    await source.save(
      SessionRecordModel(
        id: 'sesn_1',
        topic: 'fundamentals',
        completedAt: DateTime.utc(2026, 12),
        turns: const [
          InterviewTurn(
            question: Question(
              id: 'q-0-1',
              text: 'Why?',
              index: 1,
              total: 3,
              kind: QuestionKind.followUp,
              reason: FollowUpReason.depth,
            ),
            answer: 'Because.',
          ),
        ],
      ),
    );

    final question = (await source.findById('sesn_1'))!.turns.single.question;
    expect(question.kind, QuestionKind.followUp);
    expect(question.reason, FollowUpReason.depth);
  });
}
