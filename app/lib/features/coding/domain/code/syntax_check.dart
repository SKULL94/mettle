import 'package:analyzer/dart/analysis/utilities.dart';

typedef SyntaxIssue = ({int line, String message});

/// Places a snippet can be valid in: a file, a class or a function.
const _wrappers = [('', ''), ('class _ { ', '\n}'), ('_() async { ', '\n}')];

/// Finds the first syntax error on each line, using Dart's own parser.
///
/// Answers may be only the part that changes, so code that isn't a whole file
/// is also read as class members and as statements.
List<SyntaxIssue> findSyntaxIssues(String code) {
  var fewest = _parse(code, _wrappers.first);
  for (final wrapper in _wrappers.skip(1)) {
    if (fewest.isEmpty) break;
    final issues = _parse(code, wrapper);
    if (issues.length < fewest.length) fewest = issues;
  }

  // An open quote or comment makes the parser misread whatever follows it.
  final open = fewest.where((it) => it.message.startsWith('Unterminated'));
  final lines = <int>{};
  return [
    for (final issue in open.isEmpty ? fewest : open)
      if (lines.add(issue.line)) issue,
  ];
}

List<SyntaxIssue> _parse(String code, (String, String) wrapper) {
  final (before, after) = wrapper;
  final result = parseString(
    content: '$before$code$after',
    throwIfDiagnostics: false,
  );
  final lastLine = '\n'.allMatches(code.trimRight()).length + 1;

  final errors = [...result.errors]
    ..sort((a, b) => a.offset.compareTo(b.offset));
  return [
    for (final error in errors)
      (
        line: result.lineInfo
            .getLocation(error.offset)
            .lineNumber
            .clamp(1, lastLine),
        message: error.message,
      ),
  ];
}
