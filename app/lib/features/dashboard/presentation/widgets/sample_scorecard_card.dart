import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/score_ring.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../interview/presentation/widgets/answer_key.dart';
import 'sample_scorecard.dart';

class SampleScorecardCard extends StatelessWidget {
  const SampleScorecardCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;
    final compact = context.sizeClass.isCompact;

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: CardTitle(
                  text: compact
                      ? AppStrings.sampleTitleShort
                      : AppStrings.sampleTitle,
                  large: !compact,
                ),
              ),
              const SizedBox(width: MettleSpace.s3),
              const _SampleTag(),
            ],
          ),
          const SizedBox(height: MettleSpace.s5),
          Row(
            children: [
              _SampleRing(compact: compact),
              SizedBox(width: compact ? MettleSpace.s5 : MettleSpace.s8),
              const Expanded(child: _SampleBars()),
            ],
          ),
          const SizedBox(height: MettleSpace.s5),
          Divider(
            height: MettleSpace.border,
            thickness: MettleSpace.border,
            color: colors.borderSubtle,
          ),
          const SizedBox(height: MettleSpace.s5),
          if (!compact) ...[
            Text(AppStrings.sampleQuestionLabel, style: styles.overline),
            const SizedBox(height: MettleSpace.s2),
          ],
          Text(AppStrings.sampleQuestion, style: styles.labelLarge),
          const SizedBox(height: MettleSpace.s3),
          for (final point in SampleScorecard.pointsFor(compact: compact))
            KeyPointRow(point: point, showStatusLabel: true),
          const StrongAnswerPanel(answer: AppStrings.sampleStrongAnswer),
        ],
      ),
    );
  }
}

class _SampleTag extends StatelessWidget {
  const _SampleTag();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MettleSpace.s2,
        vertical: MettleSpace.s1,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceRaised,
        borderRadius: BorderRadius.circular(MettleSpace.rSm),
      ),
      child: Text(AppStrings.sampleTag, style: context.text.overline),
    );
  }
}

class _SampleRing extends StatelessWidget {
  const _SampleRing({required this.compact});

  static const size = 120.0;
  static const compactSize = 88.0;

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;
    final dimension = compact ? compactSize : size;

    return Semantics(
      label: AppStrings.sampleRingSemantics,
      child: ExcludeSemantics(
        child: SizedBox(
          width: dimension,
          height: dimension,
          child: CustomPaint(
            painter: ScoreArcPainter(
              sweep: SampleScorecard.overall / SampleScorecard.maxScore,
              track: colors.borderDefault,
              progress: colors.accent,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${SampleScorecard.overall}',
                    style: styles.headline.copyWith(
                      fontSize: compact ? 22 : 28,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                  if (!compact)
                    Text(AppStrings.sampleOutOf, style: styles.caption),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SampleBars extends StatelessWidget {
  const _SampleBars();

  static const barHeight = 6.0;
  static const labelWidth = 96.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;

    return Column(
      children: [
        for (final (index, dimension)
            in SampleScorecard.dimensions.indexed) ...[
          if (index > 0) const SizedBox(height: MettleSpace.s3),
          Row(
            children: [
              SizedBox(
                width: labelWidth,
                child: Text(dimension.label, style: styles.bodySmall),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(MettleSpace.rFull),
                  child: LinearProgressIndicator(
                    value: dimension.score / SampleScorecard.maxScore,
                    minHeight: barHeight,
                    backgroundColor: colors.borderDefault,
                    valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
                  ),
                ),
              ),
              const SizedBox(width: MettleSpace.s3),
              Text(
                dimension.score.toStringAsFixed(1),
                style: styles.labelMedium.copyWith(color: colors.textPrimary),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
