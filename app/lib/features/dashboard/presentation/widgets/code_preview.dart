import 'package:flutter/material.dart';

import '../../../../core/constants/dashboard_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';

/// A picture of a find-the-bug question, so screen readers skip it.
class CodePreview extends StatelessWidget {
  const CodePreview({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return ExcludeSemantics(
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colors.bgSidebar,
          borderRadius: BorderRadius.circular(MettleSpace.rMd),
          border: Border.all(color: colors.borderDefault),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _TitleBar(),
            Divider(height: 1, thickness: 1, color: colors.borderDefault),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: MettleSpace.s4,
                vertical: 14,
              ),
              child: Text.rich(
                _code(colors),
                softWrap: false,
                overflow: TextOverflow.clip,
                style: TextStyle(
                  fontFamily: MettleText.mono,
                  fontSize: 13,
                  height: 1.7,
                  color: colors.textStrong,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static TextSpan _code(MettleColors colors) {
    TextSpan paint(String text, Color color) => TextSpan(
      text: text,
      style: TextStyle(color: color),
    );

    return TextSpan(
      children: [
        paint('ListView', colors.accentText),
        const TextSpan(text: '.builder(\n  itemCount: items.length '),
        paint('+ 1', colors.danger),
        const TextSpan(text: ',\n  itemBuilder: (_, i) => '),
        paint('Text', colors.codeType),
        const TextSpan(text: '(items[i]),\n)'),
      ],
    );
  }
}

class _TitleBar extends StatelessWidget {
  const _TitleBar();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    child: Row(
      spacing: 6,
      children: [
        for (var dot = 0; dot < 3; dot++)
          Container(
            width: MettleSpace.s2,
            height: MettleSpace.s2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: context.colors.borderStrong,
            ),
          ),
        const SizedBox(width: 2),
        Expanded(
          child: Text(
            DashboardStrings.codePreviewFile,
            style: context.text.caption,
          ),
        ),
      ],
    ),
  );
}
