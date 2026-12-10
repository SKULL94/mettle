import 'package:flutter_test/flutter_test.dart';
import 'package:mettle/features/coding/domain/code/bracket_check.dart';

List<(int, String)> _issues(String code) => [
  for (final issue in findBracketIssues(code)) (issue.line, issue.bracket),
];

void main() {
  test('balanced code has no issues', () {
    expect(_issues('void f(List<int> a) {\n  a[0] = (1);\n}'), isEmpty);
  });

  test('reports an unclosed bracket on its own line', () {
    expect(_issues('void f() {\n  print(1;\n}'), [(2, '(')]);
  });

  test('reports a closing bracket that was never opened', () {
    expect(_issues('a;\n}'), [(2, '}')]);
  });

  test('reports every bracket left open', () {
    expect(_issues('f(\n[\n{'), [(1, '('), (2, '['), (3, '{')]);
  });

  test('ignores brackets in strings and comments', () {
    expect(_issues("a = ')('; // {\n/* [ */ b = \"\"\"\n(\n\"\"\";"), isEmpty);
  });

  test('counts lines inside multi-line strings', () {
    expect(_issues("a = '''\n\n''';\n)"), [(4, ')')]);
  });
}
