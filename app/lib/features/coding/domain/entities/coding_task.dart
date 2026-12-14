enum CodingTaskType { writeCode, findBug }

class CodingTask {
  const CodingTask({
    required this.type,
    required this.topic,
    required this.title,
    required this.description,
    required this.fileName,
    required this.starterCode,
    this.alreadyInProject = const [],
    this.errorMessage = '',
    this.submittedCode = '',
    this.highlight = const {},
  });

  final CodingTaskType type;
  final String topic;
  final String title;
  final String description;
  final String fileName;
  final String starterCode;
  final List<String> alreadyInProject;
  final String errorMessage;

  /// Set on follow-ups, with the line numbers the follow-up is about.
  final String submittedCode;
  final Set<int> highlight;

  bool get isBug => type == CodingTaskType.findBug;
}
