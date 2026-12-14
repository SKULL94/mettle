import '../../domain/entities/coding_task.dart';

abstract final class CodingTaskModel {
  static CodingTask? fromJson(Object? json) {
    if (json is! Map) return null;

    return CodingTask(
      type: json['type'] == 'find_bug'
          ? CodingTaskType.findBug
          : CodingTaskType.writeCode,
      topic: _text(json['topic']),
      title: _text(json['title']),
      description: _text(json['description']),
      fileName: _text(json['file_name']),
      starterCode: _text(json['starter_code']),
      alreadyInProject: switch (json['already_in_project']) {
        final List<dynamic> items => items.whereType<String>().toList(),
        _ => const [],
      },
      errorMessage: _text(json['error_message']),
      submittedCode: _text(json['submitted_code']),
      highlight: switch (json['highlight']) {
        [final int first, final int last] => {
          for (var line = first; line <= last; line++) line,
        },
        _ => const {},
      },
    );
  }

  static String _text(Object? value) => value is String ? value : '';
}
