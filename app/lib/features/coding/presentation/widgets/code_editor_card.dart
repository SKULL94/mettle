import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_space.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import 'changes_view.dart';
import 'code_editor.dart';
import 'coding_draft.dart';
import 'editor_header.dart';
import 'editor_status.dart';
import 'symbol_row.dart';

class CodeEditorCard extends StatefulWidget {
  const CodeEditorCard({
    required this.draft,
    required this.compact,
    required this.readOnly,
    this.isFollowUp = false,
    super.key,
  });

  final CodingDraft draft;
  final bool compact;
  final bool readOnly;
  final bool isFollowUp;

  @override
  State<CodeEditorCard> createState() => _CodeEditorCardState();
}

class _CodeEditorCardState extends State<CodeEditorCard> {
  bool _showingChanges = false;

  bool get _comparesChanges => widget.draft.task.isBug && !widget.isFollowUp;

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SurfaceCard(
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(MettleSpace.rLg),
              child: Column(
                children: [
                  EditorHeader(
                    draft: draft,
                    compact: widget.compact,
                    canReset: widget.isFollowUp ? null : !widget.readOnly,
                    showingChanges: _showingChanges,
                    onShowChanges: _comparesChanges
                        ? (show) => setState(() => _showingChanges = show)
                        : null,
                  ),
                  Expanded(
                    child: IndexedStack(
                      sizing: StackFit.expand,
                      index: _showingChanges ? 1 : 0,
                      children: [
                        _editor(),
                        if (_showingChanges)
                          ChangesView(diff: draft.diff, fontSize: _fontSize)
                        else
                          const SizedBox.shrink(),
                      ],
                    ),
                  ),
                  IssueStrip(draft: draft),
                  if (!widget.compact)
                    EditorStatusBar(draft: draft, showLegend: _comparesChanges),
                ],
              ),
            ),
          ),
        ),
        if (widget.compact && !_showingChanges) ...[
          const SizedBox(height: MettleSpace.s2),
          SymbolRow(controller: draft.code, enabled: !widget.readOnly),
        ],
      ],
    );
  }

  double get _fontSize => widget.compact ? 12 : 14;

  Widget _editor() {
    final draft = widget.draft;

    return ListenableBuilder(
      listenable: Listenable.merge([draft.issues, draft.edited]),
      builder: (context, _) => CodeEditor(
        controller: draft.code,
        focusNode: draft.codeFocus,
        readOnly: widget.readOnly,
        fontSize: _fontSize,
        gutterWidth: widget.compact ? 30 : 44,
        issueLines: {for (final issue in draft.issues.value) issue.line},
        editedLines: _comparesChanges ? draft.edited.value : const {},
      ),
    );
  }
}
