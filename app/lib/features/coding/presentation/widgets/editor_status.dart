import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../domain/code/bracket_check.dart';
import 'coding_draft.dart';

class IssueCount extends StatelessWidget {
  const IssueCount({required this.draft, super.key});

  final CodingDraft draft;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ValueListenableBuilder<List<BracketIssue>>(
      valueListenable: draft.issues,
      builder: (context, issues, _) => Text(
        issues.isEmpty
            ? AppStrings.noIssues
            : AppStrings.issueCount(issues.length),
        style: context.text.monoSmall.copyWith(
          color: issues.isEmpty ? colors.success : colors.danger,
        ),
      ),
    );
  }
}

class IssueStrip extends StatelessWidget {
  const IssueStrip({required this.draft, super.key});

  static const _shown = 3;

  final CodingDraft draft;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ValueListenableBuilder<List<BracketIssue>>(
      valueListenable: draft.issues,
      builder: (context, issues, _) {
        if (issues.isEmpty) return const SizedBox.shrink();

        return Container(
          width: double.infinity,
          color: colors.danger.withValues(alpha: 0.08),
          padding: const EdgeInsets.symmetric(
            horizontal: MettleSpace.s4,
            vertical: MettleSpace.s2,
          ),
          child: Text(
            issues
                .take(_shown)
                .map((it) => AppStrings.unmatchedBracket(it.line, it.bracket))
                .join('\n'),
            style: context.text.monoSmall.copyWith(color: colors.danger),
          ),
        );
      },
    );
  }
}

class EditorStatusBar extends StatelessWidget {
  const EditorStatusBar({
    required this.draft,
    required this.showLegend,
    super.key,
  });

  final CodingDraft draft;
  final bool showLegend;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final mono = context.text.monoSmall;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MettleSpace.s4,
        vertical: MettleSpace.s2,
      ),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.borderSubtle)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: MettleSpace.s4,
              children: [
                ListenableBuilder(
                  listenable: draft.code,
                  builder: (context, _) => Text(
                    AppStrings.cursorAt(draft.code.line, draft.code.column),
                    style: mono,
                  ),
                ),
                Text(AppStrings.indentSize, style: mono),
                IssueCount(draft: draft),
              ],
            ),
          ),
          const SizedBox(width: MettleSpace.s3),
          if (showLegend) ...[
            Container(width: 3, height: MettleSpace.s3, color: colors.accent),
            const SizedBox(width: MettleSpace.s2),
          ],
          if (showLegend)
            Text(AppStrings.editedLines, style: context.text.caption)
          else
            Expanded(
              child: Text(
                AppStrings.pasteOff,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: context.text.caption,
              ),
            ),
        ],
      ),
    );
  }
}
