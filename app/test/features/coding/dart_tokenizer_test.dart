import 'package:flutter_test/flutter_test.dart';
import 'package:mettle/features/coding/domain/code/code_token.dart';
import 'package:mettle/features/coding/domain/code/dart_tokenizer.dart';

List<(CodeTokenKind, String)> _tokens(String code) => [
  for (final token in tokenizeDart(code))
    if (token.kind != CodeTokenKind.plain)
      (token.kind, code.substring(token.start, token.end)),
];

void main() {
  test('names each kind of token', () {
    expect(_tokens("@override final List<int> x = load(3, 'a'); // why"), [
      (CodeTokenKind.annotation, '@override'),
      (CodeTokenKind.keyword, 'final'),
      (CodeTokenKind.type, 'List'),
      (CodeTokenKind.type, 'int'),
      (CodeTokenKind.method, 'load'),
      (CodeTokenKind.number, '3'),
      (CodeTokenKind.string, "'a'"),
      (CodeTokenKind.comment, '// why'),
    ]);
  });

  test('a string may hold code with strings of its own', () {
    const code = r"""'a ${items.map((i) => '${i}').join(', ')} b'""";

    expect(_tokens('$code;'), [(CodeTokenKind.string, code)]);
  });

  test('a private class is a type', () {
    expect(_tokens('_HomeState'), [(CodeTokenKind.type, '_HomeState')]);
  });

  for (final code in [
    '', "'", '"""', '/*', r"'\", r"'${", r"'${'", "r'", '@', 'é ☃ 😀', //
  ]) {
    test('covers unfinished code end to end: $code', () {
      final tokens = tokenizeDart(code);

      expect(tokens.map((t) => code.substring(t.start, t.end)).join(), code);
    });
  }

  test('an unfinished string stops at the end of its line', () {
    expect(_tokens("'oops\nfinal"), [
      (CodeTokenKind.string, "'oops"),
      (CodeTokenKind.keyword, 'final'),
    ]);
  });
}
