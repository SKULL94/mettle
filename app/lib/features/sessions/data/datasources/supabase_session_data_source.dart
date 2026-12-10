import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../../core/error/exceptions.dart';
import '../../../coding/data/models/coding_review_model.dart';
import '../../../interview/data/models/question_codec.dart';
import '../../../interview/domain/entities/difficulty.dart';
import '../../../interview/domain/entities/interview_turn.dart';
import '../../../interview/domain/entities/question.dart';
import '../../../interview/domain/entities/key_point_result.dart';
import '../../../interview/domain/entities/turn_score.dart';
import '../../domain/entities/session_round.dart';
import '../models/session_record_model.dart';
import 'session_local_data_source.dart';

final class SupabaseSessionDataSource implements SessionLocalDataSource {
  SupabaseSessionDataSource(this._client);

  final sb.SupabaseClient _client;

  final _changes = StreamController<void>.broadcast();

  static const _sessions = 'sessions';

  // Naming a column the database doesn't have yet fails the whole query, so
  // History would break whenever the app is deployed before the server.
  static const _columns = '*, turns(*)';

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<SessionRecordModel>> recentSessions({int limit = 10}) async {
    final rows = await _guard(
      () => _client
          .from(_sessions)
          .select(_columns)
          .not('completed_at', 'is', null)
          .order('completed_at', ascending: false)
          .limit(limit),
    );

    // A session gets its turns when it finishes, so one left early has none.
    return [
      for (final row in rows)
        if (row case {'turns': [_, ...]}) _toModel(row),
    ];
  }

  @override
  Future<SessionRecordModel?> findById(String id) async {
    final row = await _guard(
      () => _client.from(_sessions).select(_columns).eq('id', id).maybeSingle(),
    );

    return row == null ? null : _toModel(row);
  }

  @override
  Future<void> save(SessionRecordModel record) async => _notify();

  @override
  Future<void> clear() async {
    final userId = _requireUserId();

    await _guard(() => _client.from(_sessions).delete().eq('user_id', userId));
    _notify();
  }

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  String _requireUserId() {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw const ServerException('not signed in');
    return id;
  }

  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on sb.PostgrestException catch (error) {
      throw ServerException(error.message);
    } on sb.AuthException catch (error) {
      throw ServerException(error.message);
    }
  }

  // A question and its follow-ups share a position, so ordinal decides.
  static int _order(Map<String, dynamic> turn) =>
      turn['ordinal'] as int? ?? turn['position'] as int;

  static SessionRecordModel _toModel(Map<String, dynamic> row) {
    try {
      final round = SessionRecordModel.roundFrom(row['round']);
      final turns =
          (row['turns'] as List<dynamic>? ?? const <dynamic>[])
              .cast<Map<String, dynamic>>()
              .toList()
            ..sort((a, b) => _order(a).compareTo(_order(b)));

      return SessionRecordModel(
        id: row['id'] as String,
        topic: row['topic'] as String? ?? '',
        completedAt: DateTime.parse(row['completed_at'] as String),
        turns: [for (final turn in turns) _toTurn(turn, round)],
        round: round,
        codingScores: CodingReviewModel.scores(row['scores']),
        savedOverall: row['overall'] as int?,
        level: switch (row['difficulty']) {
          final String id => Difficulty.fromId(id),
          _ => null,
        },
      );
    } on Object catch (error) {
      throw CacheException('malformed session row: $error');
    }
  }

  static InterviewTurn _toTurn(Map<String, dynamic> row, SessionRound round) {
    final correctness = row['correctness'] as int?;

    return InterviewTurn(
      question: Question(
        id: row['question_id'] as String,
        text: row['question'] as String,
        index: row['position'] as int,
        total: row['total'] as int,
        kind: QuestionCodec.kind(row['kind']),
        reason: QuestionCodec.reason(row['reason']),
      ),
      answer: row['answer'] as String?,
      review: round == SessionRound.coding
          ? CodingReviewModel.fromRow(row)
          : null,
      score: correctness == null
          ? null
          : TurnScore(
              correctness: correctness,
              depth: row['depth'] as int,
              clarity: row['clarity'] as int,
              structure: row['structure'] as int,
              missing: [
                for (final item
                    in row['missing'] as List<dynamic>? ?? const <dynamic>[])
                  item as String,
              ],
              keyPoints: KeyPointResult.listFromJson(row['key_points']),
              strongAnswer: row['strong_answer'] as String? ?? '',
            ),
    );
  }
}
