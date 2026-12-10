import '../../domain/entities/question.dart';

/// Reads the question fields shared by the API, Supabase and local storage.
///
/// The server writes `follow_up` while local storage writes `followUp`, and one
/// unreadable turn must not stop the rest of History from loading.
abstract final class QuestionCodec {
  static QuestionKind kind(Object? value) => switch (value) {
    'follow_up' || 'followUp' => QuestionKind.followUp,
    _ => QuestionKind.initial,
  };

  static FollowUpReason? reason(Object? value) => switch (value) {
    'depth' => FollowUpReason.depth,
    'correctness' => FollowUpReason.correctness,
    'clarity' => FollowUpReason.clarity,
    'structure' => FollowUpReason.structure,
    'edge_cases' || 'edgeCases' => FollowUpReason.edgeCases,
    'readability' => FollowUpReason.readability,
    'flutter_idioms' || 'flutterIdioms' => FollowUpReason.flutterIdioms,
    _ => null,
  };
}
