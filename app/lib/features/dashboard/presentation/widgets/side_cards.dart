import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/focus_ring.dart';
import '../../../../core/widgets/mettle/surface_card.dart';

typedef _Rubric = ({String name, String body});

const _rubric = <_Rubric>[
  (name: AppStrings.scoredCorrectness, body: AppStrings.scoredCorrectnessBody),
  (name: AppStrings.scoredDepth, body: AppStrings.scoredDepthBody),
  (name: AppStrings.scoredClarity, body: AppStrings.scoredClarityBody),
  (name: AppStrings.scoredStructure, body: AppStrings.scoredStructureBody),
];

class HowScoredCard extends StatefulWidget {
  const HowScoredCard({super.key});

  @override
  State<HowScoredCard> createState() => _HowScoredCardState();
}

class _HowScoredCardState extends State<HowScoredCard> {
  int? _open = 0;

  void _toggle(int index) =>
      setState(() => _open = _open == index ? null : index);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CardTitle(text: AppStrings.scoredTitle),
          const SizedBox(height: MettleSpace.s3),
          for (final (index, entry) in _rubric.indexed) ...[
            Divider(
              height: MettleSpace.border,
              thickness: MettleSpace.border,
              color: colors.borderSubtle,
            ),
            _RubricRow(
              entry: entry,
              open: _open == index,
              onTap: () => _toggle(index),
            ),
          ],
        ],
      ),
    );
  }
}

class _RubricRow extends StatelessWidget {
  const _RubricRow({
    required this.entry,
    required this.open,
    required this.onTap,
  });

  static const minHeight = 48.0;

  final _Rubric entry;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: open,
          child: FocusRing(
            radius: MettleSpace.rSm,
            onTap: onTap,
            semanticLabel: entry.name,
            builder: (context, hovered, pressed) => ConstrainedBox(
              constraints: const BoxConstraints(minHeight: minHeight),
              child: Row(
                children: [
                  Expanded(child: Text(entry.name, style: styles.labelLarge)),
                  Icon(
                    open ? Icons.remove_rounded : Icons.add_rounded,
                    size: MettleSpace.iconCheck,
                    color: hovered ? colors.textPrimary : colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: context.motion(MettleMotion.expand),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: open
              ? Padding(
                  padding: const EdgeInsets.only(bottom: MettleSpace.s4),
                  child: Text(entry.body, style: styles.bodyMedium),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
