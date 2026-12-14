import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_colors.dart';
import '../../domain/code/code_token.dart';
import '../../domain/code/dart_tokenizer.dart';

TextStyle? codeTokenStyle(CodeTokenKind kind, MettleColors colors) =>
    switch (kind) {
      CodeTokenKind.keyword => TextStyle(color: colors.accentText),
      CodeTokenKind.type => TextStyle(color: colors.codeType),
      CodeTokenKind.string => TextStyle(color: colors.success),
      CodeTokenKind.method ||
      CodeTokenKind.number ||
      CodeTokenKind.annotation => TextStyle(color: colors.warning),
      CodeTokenKind.comment => TextStyle(
        color: colors.textTertiary,
        fontStyle: FontStyle.italic,
      ),
      CodeTokenKind.plain => null,
    };

/// Colours the code and splits it into lines.
List<List<TextSpan>> codeLines(String code, MettleColors colors) {
  final lines = <List<TextSpan>>[[]];

  for (final token in tokenizeDart(code)) {
    final pieces = code.substring(token.start, token.end).split('\n');
    for (final (index, piece) in pieces.indexed) {
      if (index > 0) lines.add([]);
      if (piece.isEmpty) continue;
      lines.last.add(
        TextSpan(text: piece, style: codeTokenStyle(token.kind, colors)),
      );
    }
  }
  return lines;
}
