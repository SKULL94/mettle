import '../../../coding/domain/entities/coding_task.dart';

enum QuestionKind { initial, followUp }

enum FollowUpReason {
  depth,
  correctness,
  clarity,
  structure,
  edgeCases,
  readability,
  flutterIdioms,
}

class Question {
  const Question({
    required this.id,
    required this.text,
    required this.index,
    required this.total,
    this.kind = QuestionKind.initial,
    this.reason,
    this.task,
  });

  final String id;
  final String text;
  final int index;
  final int total;
  final QuestionKind kind;
  final FollowUpReason? reason;

  /// Set in coding rounds only.
  final CodingTask? task;

  bool get isFollowUp => kind == QuestionKind.followUp;
}
