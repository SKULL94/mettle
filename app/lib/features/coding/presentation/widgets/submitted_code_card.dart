import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import 'code_controller.dart';
import 'code_editor.dart';

class SubmittedCodeCard extends StatefulWidget {
  const SubmittedCodeCard({
    required this.code,
    required this.highlight,
    super.key,
  });

  final String code;
  final Set<int> highlight;

  @override
  State<SubmittedCodeCard> createState() => _SubmittedCodeCardState();
}

class _SubmittedCodeCardState extends State<SubmittedCodeCard> {
  static const _fontSize = 13.0;
  static const _shownLines = 8;
  static const _linesAbove = 2;

  late final _controller = CodeController(code: widget.code);
  bool _expanded = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Keeps the highlighted lines in view with a little code above them.
  int get _firstLine {
    if (_expanded || widget.highlight.isEmpty) return 1;
    final wanted = widget.highlight.reduce(math.min) - _linesAbove;
    final last = math.max(_controller.lineCount - _shownLines + 1, 1);
    return wanted.clamp(1, last);
  }

  @override
  Widget build(BuildContext context) {
    final lines = _expanded
        ? _controller.lineCount
        : math.min(_controller.lineCount, _shownLines);

    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _Header(
            expanded: _expanded,
            onToggle: _controller.lineCount > _shownLines
                ? () => setState(() => _expanded = !_expanded)
                : null,
          ),
          SizedBox(
            height: lines * codeLineHeight(_fontSize) + MettleSpace.s3 * 2,
            child: CodeEditor(
              key: ValueKey(_expanded),
              controller: _controller,
              readOnly: true,
              fontSize: _fontSize,
              highlightLines: widget.highlight,
              firstLine: _firstLine,
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.expanded, required this.onToggle});

  final bool expanded;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      constraints: const BoxConstraints(minHeight: MettleSpace.s12),
      padding: const EdgeInsets.symmetric(horizontal: MettleSpace.s4),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderSubtle)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.lock_outline_rounded,
            size: MettleSpace.iconLockNav,
            color: colors.textTertiary,
          ),
          const SizedBox(width: MettleSpace.s2),
          Flexible(
            child: Text(
              AppStrings.submittedCode,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelMedium,
            ),
          ),
          const SizedBox(width: MettleSpace.s2),
          Text(AppStrings.readOnly, style: context.text.caption),
          const Spacer(),
          if (onToggle != null)
            TextButton(
              onPressed: onToggle,
              child: Text(expanded ? AppStrings.collapse : AppStrings.expand),
            ),
        ],
      ),
    );
  }
}
