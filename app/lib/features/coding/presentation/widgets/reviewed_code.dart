import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../domain/entities/coding_review.dart';
import 'code_colors.dart';

Color _commentColor(CommentKind kind, MettleColors colors) => switch (kind) {
  CommentKind.good => colors.success,
  CommentKind.missed => colors.danger,
  CommentKind.syntax => colors.warning,
};

/// Read-only code with each comment under the line it is about.
class ReviewedCode extends StatelessWidget {
  const ReviewedCode({required this.code, this.comments = const [], super.key});

  final String code;
  final List<LineComment> comments;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final lines = codeLines(code.trimRight(), colors);
    final unplaced = comments.where(
      (comment) => comment.line < 1 || comment.line > lines.length,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: MettleSpace.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final comment in unplaced) _Comment(comment),
          for (final (index, spans) in lines.indexed) ...[
            _Line(
              number: index + 1,
              spans: spans,
              tint: comments
                  .where((comment) => comment.line == index + 1)
                  .map((comment) => _commentColor(comment.kind, colors))
                  .firstOrNull,
            ),
            for (final comment in comments)
              if (comment.line == index + 1) _Comment(comment),
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.number, required this.spans, required this.tint});

  static const _gutter = 40.0;

  final int number;
  final List<TextSpan> spans;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = TextStyle(
      fontFamily: MettleText.mono,
      fontSize: 13,
      height: 1.55,
      letterSpacing: 0,
      color: colors.textPrimary,
      fontFeatures: const [FontFeature.disable('calt')],
    );

    return ColoredBox(
      color: tint?.withValues(alpha: 0.08) ?? Colors.transparent,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: _gutter,
            child: ExcludeSemantics(
              child: Text(
                '$number',
                textAlign: TextAlign.right,
                style: style.copyWith(color: tint ?? colors.textTertiary),
              ),
            ),
          ),
          const SizedBox(width: MettleSpace.s3),
          Expanded(
            child: Text.rich(TextSpan(style: style, children: spans)),
          ),
          const SizedBox(width: MettleSpace.s3),
        ],
      ),
    );
  }
}

class _Comment extends StatelessWidget {
  const _Comment(this.comment);

  final LineComment comment;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = _commentColor(comment.kind, colors);

    return Container(
      margin: const EdgeInsets.fromLTRB(
        MettleSpace.s12,
        MettleSpace.s1,
        MettleSpace.s3,
        MettleSpace.s2,
      ),
      padding: const EdgeInsets.all(MettleSpace.s3),
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(MettleSpace.rSm),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text.rich(
        TextSpan(
          style: context.text.bodySmall.copyWith(color: colors.textPrimary),
          children: [
            TextSpan(
              text: switch (comment.kind) {
                CommentKind.good => '${AppStrings.commentGood} ',
                CommentKind.missed => '${AppStrings.commentMissed} ',
                CommentKind.syntax => '${AppStrings.commentSyntax} ',
              },
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
            TextSpan(text: comment.text),
          ],
        ),
      ),
    );
  }
}
