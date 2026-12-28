import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/dashboard_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/buttons.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../domain/entities/readiness.dart';
import 'round_header.dart';
import 'topic_chips.dart';

class TheoryCard extends StatelessWidget {
  const TheoryCard({
    required this.readiness,
    required this.topics,
    required this.width,
    required this.onStart,
    super.key,
  });

  /// Null when it could not be loaded; topics can still be started.
  final Readiness? readiness;
  final List<ReadinessTopic> topics;

  /// The room inside the card.
  final double width;

  static const _twoColumnsMin = 280.0;
  static const _buttonBesideMin = 380.0;

  /// Starts a topic, or a mix of them for null.
  final ValueChanged<String?> onStart;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 18,
        children: [
          const RoundHeader(
            icon: Icons.chat_bubble_outline_rounded,
            title: DashboardStrings.theoryTitle,
            body: DashboardStrings.theoryBody,
          ),
          _Recommended(
            readiness: readiness,
            topics: topics,
            stacked: width < _buttonBesideMin,
            onStart: onStart,
          ),
          if (topics.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Text(
                  DashboardStrings.chooseTopic,
                  style: context.text.overline.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TopicChips(
                  topics: topics,
                  columns: width >= _twoColumnsMin ? 2 : 1,
                  rules: readiness?.rules ?? const ScoringRules(),
                  onSelected: onStart,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Recommended extends StatelessWidget {
  const _Recommended({
    required this.readiness,
    required this.topics,
    required this.stacked,
    required this.onStart,
  });

  final Readiness? readiness;
  final List<ReadinessTopic> topics;
  final bool stacked;
  final ValueChanged<String?> onStart;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;
    final topic = readiness?.recommendedTopic ?? topics.firstOrNull;
    final codingNext = readiness?.nextStep.kind == NextStepKind.coding;

    void start() => onStart(topic?.id);

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          DashboardStrings.recommended,
          style: styles.eyebrow.copyWith(fontSize: 11, letterSpacing: 1.1),
        ),
        Text(
          topic?.name ?? AppStrings.mixedTopics,
          style: styles.labelLarge.copyWith(fontSize: 16),
        ),
        Text(_reason(topic), style: styles.bodySmall),
      ],
    );
    final button = codingNext
        ? SecondaryButton(
            label: DashboardStrings.startInterview,
            size: ButtonSize.medium,
            fullWidth: stacked,
            accent: true,
            onPressed: start,
          )
        : PrimaryButton(
            label: DashboardStrings.startInterview,
            size: ButtonSize.medium,
            fullWidth: stacked,
            onPressed: start,
          );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.recommendBg,
        borderRadius: BorderRadius.circular(MettleSpace.rMd),
        border: Border.all(color: colors.recommendBorder),
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [text, button],
            )
          : Row(
              spacing: 14,
              children: [
                Expanded(child: text),
                button,
              ],
            ),
    );
  }

  String _reason(ReadinessTopic? topic) {
    final lastScore = topic?.lastScore;
    return switch (readiness) {
      _ when topic == null => DashboardStrings.mixedTopicsBody,
      Readiness(stage: ReadinessStage.notStarted) =>
        DashboardStrings.reasonFirst,
      Readiness(theory: SideScore(count: 0)) => DashboardStrings.reasonUnlocks,
      _ when lastScore != null => DashboardStrings.reasonLowest(lastScore),
      _ => DashboardStrings.reasonUntried,
    };
  }
}
