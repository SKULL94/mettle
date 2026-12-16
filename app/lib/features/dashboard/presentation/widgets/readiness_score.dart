import 'package:flutter/material.dart';

import '../../../../core/constants/dashboard_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/buttons.dart';
import '../../../../core/widgets/mettle/interview_row.dart';
import '../../../../core/widgets/mettle/pills.dart';
import '../../../../core/widgets/mettle/score_ring.dart';
import '../../domain/entities/readiness.dart';
import '../../domain/entities/user_summary.dart';
import 'panel_columns.dart';
import 'readiness_panel.dart';
import 'readiness_progress.dart';
import 'sub_score_tiles.dart';

/// The readiness score, or what is left to unlock it.
class ReadinessScore extends StatelessWidget {
  const ReadinessScore({
    required this.readiness,
    required this.starting,
    required this.onNext,
    required this.onFeedback,
    super.key,
  });

  static const _rowMinWidth = 420.0;

  final Readiness readiness;
  final bool starting;
  final VoidCallback? onNext;
  final ValueChanged<String> onFeedback;

  @override
  Widget build(BuildContext context) {
    final ring = _Ring(readiness: readiness);
    final text = _Verdict(
      readiness: readiness,
      starting: starting,
      onNext: onNext,
      onFeedback: onFeedback,
    );

    return PanelSurface(
      child: PanelColumns(
        start: LayoutBuilder(
          builder: (context, constraints) =>
              constraints.maxWidth >= _rowMinWidth
              ? Row(
                  spacing: MettleSpace.s7,
                  children: [
                    ring,
                    Expanded(child: text),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: MettleSpace.s5,
                  children: [ring, text],
                ),
        ),
        end: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: MettleSpace.s4,
          children: [
            SubScoreTiles(readiness: readiness),
            if (readiness.stage == ReadinessStage.partial)
              ReadinessChecklist(readiness: readiness)
            else
              BandLegend(rules: readiness.rules),
          ],
        ),
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.readiness});

  final Readiness readiness;

  @override
  Widget build(BuildContext context) {
    final score = readiness.score;
    final band = readiness.band;
    final estimate = readiness.stage == ReadinessStage.estimate;

    return ScoreRing(
      score: score,
      muted: estimate,
      semanticLabel: score == null || band == null
          ? DashboardStrings.ringLocked(codingDone: readiness.coding.count > 0)
          : DashboardStrings.ringScore(
              score,
              estimate ? DashboardStrings.earlyEstimate : bandWordOf(band),
              readiness.level.label,
            ),
    );
  }
}

class _Verdict extends StatelessWidget {
  const _Verdict({
    required this.readiness,
    required this.starting,
    required this.onNext,
    required this.onFeedback,
  });

  final Readiness readiness;
  final bool starting;
  final VoidCallback? onNext;
  final ValueChanged<String> onFeedback;

  @override
  Widget build(BuildContext context) {
    final styles = context.text;
    final latest = readiness.recent.firstOrNull;
    final coding = readiness.nextStep.kind == NextStepKind.coding;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: MettleSpace.s3,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: MettleSpace.s2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              DashboardStrings.eyebrow(readiness.level.label),
              style: styles.eyebrow,
            ),
            ?_pill(context),
          ],
        ),
        Semantics(header: true, child: Text(_title, style: styles.panelTitle)),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(_body, style: styles.panelBody),
        ),
        Wrap(
          spacing: MettleSpace.s4,
          runSpacing: MettleSpace.s3,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (onNext != null)
              PrimaryButton(
                label: _nextLabel,
                busy: starting && coding,
                onPressed: onNext,
              ),
            if (readiness.stage == ReadinessStage.verdict && latest != null)
              TextLink(
                label: DashboardStrings.fullFeedback,
                large: true,
                onTap: () => onFeedback(latest.id),
              ),
          ],
        ),
      ],
    );
  }

  Widget? _pill(BuildContext context) => switch (readiness.stage) {
    ReadinessStage.estimate => StatusPill(
      label: DashboardStrings.earlyEstimate,
      color: context.colors.textStrong,
    ),
    ReadinessStage.verdict => StatusPill(
      label: bandWordOf(readiness.band!),
      color: bandColor(context, readiness.band!),
    ),
    _ => null,
  };

  String get _title {
    final level = readiness.level.label;
    return switch (readiness.stage) {
      ReadinessStage.estimate => DashboardStrings.estimateTitle,
      ReadinessStage.verdict => switch (readiness.band!) {
        ReadinessBand.interviewReady => DashboardStrings.readyTitle(level),
        ReadinessBand.developing => DashboardStrings.developingTitle(level),
        ReadinessBand.needsWork => DashboardStrings.needsWorkTitle(level),
      },
      _ => DashboardStrings.partialTitle,
    };
  }

  String get _body => switch (readiness.stage) {
    ReadinessStage.estimate => DashboardStrings.estimateBody(
      readiness.totalSessions,
      readiness.sessionsToVerdict,
    ),
    ReadinessStage.verdict =>
      '${DashboardStrings.verdictBody(readiness.totalSessions, readiness.theory.count, readiness.coding.count)}$_weakerSide',
    _ => DashboardStrings.partialBody(
      codingDone: readiness.coding.count > 0,
      codingOffered: readiness.codingOffered,
      countsEqually: readiness.rules.countsEqually,
    ),
  };

  String get _weakerSide {
    final theory = readiness.theory.score ?? 0;
    final coding = readiness.coding.score ?? 0;
    if (theory == coding) return '';
    return theory < coding
        ? DashboardStrings.theoryWeaker(readiness.weakestTopic)
        : DashboardStrings.codingWeaker;
  }

  String get _nextLabel => switch (readiness.nextStep) {
    NextStep(kind: NextStepKind.coding) => DashboardStrings.startCoding,
    NextStep(kind: NextStepKind.practiseTopic, :final topicName?) =>
      DashboardStrings.practise(topicName),
    _ => DashboardStrings.startTheory,
  };
}
