import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/mettle/segmented_tabs.dart';
import 'coding_draft.dart';
import 'editor_status.dart';

class EditorHeader extends StatelessWidget {
  const EditorHeader({
    required this.draft,
    required this.compact,
    required this.canReset,
    required this.showingChanges,
    required this.onShowChanges,
    super.key,
  });

  static const _oneRowMinWidth = 640.0;
  static const _switchWidth = 256.0;

  final CodingDraft draft;
  final bool compact;

  /// Null hides the button.
  final bool? canReset;
  final bool showingChanges;

  /// Null hides the Edit / Show changes switch.
  final ValueChanged<bool>? onShowChanges;

  Future<void> _reset(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: AppStrings.resetTitle,
      message: AppStrings.resetBody,
      confirmLabel: AppStrings.reset,
    );
    if (confirmed && context.mounted) draft.reset();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final changes = switch (onShowChanges) {
      final show? => SegmentedTabs(
        options: const [
          SegmentedOption(label: AppStrings.edit),
          SegmentedOption(label: AppStrings.showChanges),
        ],
        selected: showingChanges ? 1 : 0,
        onSelected: (index) => show(index == 1),
      ),
      null => null,
    };
    final reset = switch (canReset) {
      final enabled? => ListenableBuilder(
        listenable: draft.code,
        builder: (context, label) => TextButton(
          onPressed: enabled && draft.isChanged ? () => _reset(context) : null,
          child: label!,
        ),
        child: Text(
          changes == null && !compact
              ? AppStrings.resetToStarter
              : AppStrings.reset,
        ),
      ),
      null => null,
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MettleSpace.s4,
        vertical: MettleSpace.s2,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderSubtle)),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final file = _FileInfo(draft: draft, compact: compact);
          if (box.maxWidth >= _oneRowMinWidth) {
            return Row(
              children: [
                Expanded(child: file),
                if (changes != null)
                  SizedBox(width: _switchWidth, child: changes),
                ?reset,
              ],
            );
          }
          return Column(
            children: [
              file,
              if (changes != null || reset != null) ...[
                const SizedBox(height: MettleSpace.s2),
                Row(
                  children: [
                    Expanded(child: changes ?? const SizedBox.shrink()),
                    ?reset,
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _FileInfo extends StatelessWidget {
  const _FileInfo({required this.draft, required this.compact});

  final CodingDraft draft;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    final file = Row(
      children: [
        Flexible(flex: 3, child: _FileTab(draft: draft)),
        const SizedBox(width: MettleSpace.s3),
        if (draft.task.isBug && !compact)
          Flexible(
            flex: 2,
            child: ValueListenableBuilder<int>(
              valueListenable: draft.changeCount,
              builder: (context, count, _) => count == 0
                  ? const SizedBox.shrink()
                  : Text(
                      AppStrings.linesChanged(count),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.caption.copyWith(
                        color: colors.accentText,
                      ),
                    ),
            ),
          )
        else if (!compact)
          Text(AppStrings.languageDart, style: context.text.caption),
      ],
    );
    if (!compact) return file;

    return Row(
      children: [
        Expanded(child: file),
        const SizedBox(width: MettleSpace.s2),
        IssueCount(draft: draft),
      ],
    );
  }
}

class _FileTab extends StatelessWidget {
  const _FileTab({required this.draft});

  static const _dot = 6.0;

  final CodingDraft draft;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MettleSpace.s3,
        vertical: MettleSpace.s2,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(MettleSpace.rSm),
        border: Border.all(color: colors.borderDefault),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              draft.task.fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.monoSmall.copyWith(
                fontSize: 13,
                color: colors.textPrimary,
              ),
            ),
          ),
          ValueListenableBuilder<int>(
            valueListenable: draft.changeCount,
            builder: (context, count, _) => count == 0
                ? const SizedBox.shrink()
                : Container(
                    width: _dot,
                    height: _dot,
                    margin: const EdgeInsets.only(left: MettleSpace.s2),
                    decoration: BoxDecoration(
                      color: colors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
