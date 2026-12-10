import 'code_token.dart';
import 'dart_tokenizer.dart';

class BracketIssue {
  const BracketIssue({required this.line, required this.bracket});

  /// Counted from 1, as the editor shows it.
  final int line;
  final String bracket;
}

const _pairs = <String, String>{')': '(', ']': '[', '}': '{'};

/// Finds brackets with no partner, ignoring those in strings and comments.
List<BracketIssue> findBracketIssues(String code) {
  final issues = <BracketIssue>[];
  final open = <BracketIssue>[];
  var line = 1;

  for (final token in tokenizeDart(code)) {
    final skip =
        token.kind == CodeTokenKind.string ||
        token.kind == CodeTokenKind.comment;

    for (var at = token.start; at < token.end; at++) {
      final char = code[at];
      if (char == '\n') line++;
      if (skip) continue;

      if (_pairs.containsValue(char)) {
        open.add(BracketIssue(line: line, bracket: char));
        continue;
      }

      final partner = _pairs[char];
      if (partner == null) continue;

      final match = open.lastIndexWhere((issue) => issue.bracket == partner);
      if (match < 0) {
        issues.add(BracketIssue(line: line, bracket: char));
      } else {
        issues.addAll(open.sublist(match + 1));
        open.length = match;
      }
    }
  }

  return [...issues, ...open]..sort((a, b) => a.line.compareTo(b.line));
}
