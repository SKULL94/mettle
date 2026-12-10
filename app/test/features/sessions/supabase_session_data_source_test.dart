import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mettle/features/interview/domain/entities/question.dart';
import 'package:mettle/features/sessions/data/datasources/supabase_session_data_source.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Map<String, dynamic> _turn({
  required int position,
  String kind = 'initial',
  String? reason,
}) => <String, dynamic>{
  'position': position,
  'question_id': 'q-$position-$kind',
  'question': 'What does a Key do?',
  'total': 3,
  'kind': kind,
  'reason': reason,
  'answer': 'It preserves state.',
  'correctness': 4,
  'depth': 2,
  'clarity': 4,
  'structure': 3,
  'missing': <String>[],
  'key_points': null,
  'strong_answer': null,
};

SupabaseSessionDataSource _sourceReturning(
  List<Map<String, dynamic>> turns, {
  Map<String, dynamic> session = const {},
}) {
  final body = jsonEncode([
    {
      'id': 'sesn_1',
      'topic': 'keys',
      'completed_at': '2026-12-01T10:00:00+00:00',
      'turns': turns,
      ...session,
    },
  ]);
  final client = SupabaseClient(
    'http://localhost',
    'test-key',
    httpClient: MockClient(
      (request) async => http.Response(
        body,
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
        request: request,
      ),
    ),
  );
  addTearDown(client.dispose);
  return SupabaseSessionDataSource(client);
}

void main() {
  test('loads a session that contains a follow-up', () async {
    final source = _sourceReturning([
      _turn(position: 1),
      _turn(position: 1, kind: 'follow_up', reason: 'depth'),
    ]);

    final session = (await source.recentSessions()).single;

    expect(session.turns, hasLength(2));
    expect(session.questionCount, 1);
    expect(session.turns.last.question.kind, QuestionKind.followUp);
    expect(session.turns.last.question.reason, FollowUpReason.depth);
  });

  test('loads a session without follow-ups', () async {
    final source = _sourceReturning([_turn(position: 1), _turn(position: 2)]);

    final session = (await source.recentSessions()).single;

    expect(session.questionCount, 2);
    expect(session.dimensions.correctness, 4);
  });

  test('an unknown follow-up reason does not break History', () async {
    final source = _sourceReturning([
      _turn(position: 1),
      _turn(position: 1, kind: 'follow_up', reason: 'something_new'),
    ]);

    final session = (await source.recentSessions()).single;

    expect(session.turns.last.question.isFollowUp, isTrue);
    expect(session.turns.last.question.reason, isNull);
  });

  test('loads a coding round with its saved score', () async {
    final source = _sourceReturning(
      [
        {
          ..._turn(position: 1),
          'correctness': null,
          'depth': null,
          'clarity': null,
          'structure': null,
          'scores': {'correctness': 4, 'edge_cases': 3},
        },
      ],
      session: {'round': 'coding', 'overall': 72, 'topic': null},
    );

    final summary = (await source.recentSessions()).single.toSummary();

    expect(summary.isCoding, isTrue);
    expect(summary.overallScore, 72);
    expect(summary.questionCount, 1);
  });

  test('follow-ups stay right after their question', () async {
    final source = _sourceReturning([
      {..._turn(position: 2), 'ordinal': 2},
      {..._turn(position: 1, kind: 'follow_up'), 'ordinal': 1},
      {..._turn(position: 1), 'ordinal': 0},
    ]);

    final session = (await source.recentSessions()).single;

    expect(
      [for (final turn in session.turns) turn.question.id],
      ['q-1-initial', 'q-1-follow_up', 'q-2-initial'],
    );
  });

  test('loads what the coding scorecard shows', () async {
    final source = _sourceReturning(
      [
        {
          ..._turn(position: 1),
          'correctness': null,
          'answer': 'void main() {}',
          'scores': {
            'correctness': 5,
            'edge_cases': 3,
            'readability': 4,
            'flutter_idioms': 2,
          },
          'strong_answer': 'the answer',
          'key_points': [
            {'text': 'Loads', 'status': 'covered', 'from_follow_up': true},
          ],
          'details': {
            'question': {
              'title': 'Fix it',
              'topic': 'State',
              'type': 'find_bug',
              'starter_code': 'broken',
            },
            'explanation': 'It leaked.',
            'is_code': true,
            'summary': 'Good fix.',
            'comments': [
              {'line': 2, 'kind': 'good', 'text': 'Nice.'},
              {'line': 'x', 'text': 'ignored'},
            ],
          },
        },
        {..._turn(position: 1, kind: 'follow_up'), 'correctness': null},
      ],
      session: {'round': 'coding'},
    );

    final turns = (await source.recentSessions()).single.turns;
    final review = turns.first.review!;

    expect(review.scores!.average, 3.5);
    expect(review.title, 'Fix it');
    expect(review.isBug, isTrue);
    expect(review.starterCode, 'broken');
    expect(review.explanation, 'It leaked.');
    expect(review.keyPoints.single.fromFollowUp, isTrue);
    expect(review.comments.single.text, 'Nice.');
    expect(turns.last.review!.scores, isNull);
  });

  test('an interview score still comes from its turns', () async {
    final source = _sourceReturning(
      [_turn(position: 1)],
      session: {'round': 'interview', 'overall': 99},
    );

    final summary = (await source.recentSessions()).single.toSummary();

    expect(summary.isCoding, isFalse);
    expect(summary.overallScore, 65);
  });

  test('does not name columns the database might not have yet', () async {
    late Uri requested;
    final client = SupabaseClient(
      'http://localhost',
      'test-key',
      httpClient: MockClient((request) async {
        requested = request.url;
        return http.Response('[]', 200, request: request);
      }),
    );
    addTearDown(client.dispose);

    await SupabaseSessionDataSource(client).recentSessions();

    expect(requested.queryParameters['select'], '*,turns(*)');
  });
}
