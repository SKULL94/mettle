import 'code_token.dart';

const _keywords = <String>{
  'abstract', 'as', 'assert', 'async', 'await', 'base', 'break', 'case',
  'catch', 'class', 'const', 'continue', 'covariant', 'default', 'do',
  'dynamic', 'else', 'enum', 'extends', 'extension', 'external', 'factory',
  'false', 'final', 'finally', 'for', 'get', 'if', 'implements', 'import',
  'in', 'is', 'late', 'mixin', 'new', 'null', 'on', 'operator', 'part',
  'required', 'rethrow', 'return', 'sealed', 'set', 'static', 'super',
  'switch', 'sync', 'this', 'throw', 'true', 'try', 'typedef', 'var', 'void',
  'when', 'while', 'with', 'yield', //
};

const _types = <String>{'int', 'double', 'bool', 'num'};

final _word = RegExp(r'[A-Za-z_$][\w$]*');
final _number = RegExp(r'0[xX][0-9a-fA-F]+|\d+(\.\d+)?([eE][+-]?\d+)?');
final _annotation = RegExp(r'@[A-Za-z_$][\w$.]*');
final _typeName = RegExp(r'^_*[A-Z]');
final _callStart = RegExp(r'\s*\(');

/// Splits Dart code into tokens that cover it end to end.
///
/// The code is usually half-typed, so anything unfinished runs to the end of
/// the text instead of failing.
List<CodeToken> tokenizeDart(String code) {
  final tokens = <CodeToken>[];
  var plainStart = 0;
  var at = 0;

  void add(CodeTokenKind kind, int end) {
    if (plainStart < at) {
      tokens.add(CodeToken(CodeTokenKind.plain, plainStart, at));
    }
    tokens.add(CodeToken(kind, at, end));
    at = end;
    plainStart = end;
  }

  while (at < code.length) {
    if (_commentEnd(code, at) case final end?) {
      add(CodeTokenKind.comment, end);
    } else if (_stringEnd(code, at) case final end?) {
      add(CodeTokenKind.string, end);
    } else if (_annotation.matchAsPrefix(code, at) case final match?) {
      add(CodeTokenKind.annotation, match.end);
    } else if (_number.matchAsPrefix(code, at) case final match?) {
      add(CodeTokenKind.number, match.end);
    } else if (_word.matchAsPrefix(code, at) case final match?) {
      final kind = _wordKind(match[0]!, code, match.end);
      if (kind == CodeTokenKind.plain) {
        at = match.end;
      } else {
        add(kind, match.end);
      }
    } else {
      at++;
    }
  }

  if (plainStart < at) {
    tokens.add(CodeToken(CodeTokenKind.plain, plainStart, at));
  }
  return tokens;
}

CodeTokenKind _wordKind(String word, String code, int end) {
  if (_keywords.contains(word)) return CodeTokenKind.keyword;
  if (_types.contains(word) || _typeName.hasMatch(word)) {
    return CodeTokenKind.type;
  }
  if (_callStart.matchAsPrefix(code, end) != null) return CodeTokenKind.method;
  return CodeTokenKind.plain;
}

int? _commentEnd(String code, int start) {
  if (code.startsWith('//', start)) {
    final end = code.indexOf('\n', start);
    return end < 0 ? code.length : end;
  }
  if (code.startsWith('/*', start)) {
    final end = code.indexOf('*/', start + 2);
    return end < 0 ? code.length : end + 2;
  }
  return null;
}

int? _stringEnd(String code, int start) {
  var at = start;
  final isRaw = code.startsWith('r', at);
  if (isRaw) at++;
  if (at >= code.length || (code[at] != "'" && code[at] != '"')) return null;

  final quote = code[at];
  final isTriple = code.startsWith(quote * 3, at);
  final close = isTriple ? quote * 3 : quote;
  at += close.length;

  while (at < code.length) {
    if (code.startsWith(close, at)) return at + close.length;
    if (!isTriple && code[at] == '\n') return at;
    if (!isRaw && code[at] == r'\') {
      at += 2;
    } else if (!isRaw && code.startsWith(r'${', at)) {
      at = _interpolationEnd(code, at + 2);
    } else {
      at++;
    }
  }
  return code.length;
}

/// Finds the end of `${...}`, which may hold braces and strings of its own.
int _interpolationEnd(String code, int start) {
  var depth = 1;
  var at = start;
  while (at < code.length) {
    if (_stringEnd(code, at) case final end?) {
      at = end;
      continue;
    }
    if (code[at] == '\n') return at;
    if (code[at] == '{') depth++;
    if (code[at] == '}' && --depth == 0) return at + 1;
    at++;
  }
  return code.length;
}
