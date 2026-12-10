import '../../../interview/domain/entities/key_point_result.dart';
import '../../domain/entities/coding_review.dart';
import '../../domain/entities/coding_task.dart';
import 'coding_task_model.dart';

abstract final class CodingReviewModel {
  static CodingReview fromRow(Map<String, dynamic> row) {
    final details = switch (row['details']) {
      final Map<dynamic, dynamic> details => details,
      _ => const <dynamic, dynamic>{},
    };
    final CodingTask? task = CodingTaskModel.fromJson(details['question']);

    return CodingReview(
      scores: row['kind'] == 'initial' ? scores(row['scores']) : null,
      title: task?.title ?? '',
      topic: task?.topic ?? '',
      isBug: task?.isBug ?? false,
      starterCode: task?.starterCode ?? '',
      strongAnswer: row['strong_answer'] as String? ?? '',
      explanation: details['explanation'] as String? ?? '',
      summary: details['summary'] as String? ?? '',
      isCode: details['is_code'] == true,
      keyPoints: KeyPointResult.listFromJson(row['key_points']),
      comments: _comments(details['comments']),
    );
  }

  static CodingScores? scores(Object? json) {
    if (json is! Map) return null;

    int score(String name) => switch (json[name]) {
      final int value => value,
      _ => 0,
    };
    return CodingScores(
      correctness: score('correctness'),
      edgeCases: score('edge_cases'),
      readability: score('readability'),
      flutterIdioms: score('flutter_idioms'),
    );
  }

  static List<LineComment> _comments(Object? json) {
    if (json is! List) return const [];
    return [
      for (final item in json.whereType<Map<dynamic, dynamic>>())
        if (item case {'line': final int line, 'text': final String text})
          (
            line: line,
            text: text,
            kind: switch (item['kind']) {
              'good' => CommentKind.good,
              'syntax' => CommentKind.syntax,
              _ => CommentKind.missed,
            },
          ),
    ];
  }
}
