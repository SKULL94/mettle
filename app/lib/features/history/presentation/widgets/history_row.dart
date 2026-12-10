import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/dashed_border.dart';
import '../../../../core/widgets/mettle/focus_ring.dart';
import '../../../../core/widgets/mettle/interview_row.dart';
import '../../../../core/widgets/mettle/pills.dart';
import '../../../coding/presentation/widgets/skill_label.dart';
import '../../../sessions/domain/entities/session_summary.dart';
import '../../../sessions/presentation/widgets/round_chip.dart';
import '../../../sessions/presentation/widgets/session_title.dart';

class HistoryRow extends StatelessWidget {
  const HistoryRow({required this.session, required this.onTap, super.key});

  final SessionSummary session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;
    final compact = context.sizeClass.isCompact;
    final chip = RoundChip(round: session.round, muted: session.allSkipped);

    return FocusRing(
      radius: MettleSpace.rMd,
      onTap: onTap,
      semanticLabel: [
        sessionTitle(session),
        _detail,
        if (!session.allSkipped)
          AppStrings.scoreSemantics(
            session.overallScore,
            bandWordOf(bandOf(session.overallScore)),
          ),
      ].join(', '),
      builder: (context, hovered, pressed) => _RowFrame(
        hovered: hovered,
        pressed: pressed,
        dashed: session.allSkipped,
        child: Row(
          spacing: MettleSpace.s3,
          children: [
            _RoundIcon(session: session),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: MettleSpace.s1,
                children: [
                  Text(sessionTitle(session), style: styles.labelMedium),
                  Text(_detail, style: styles.caption),
                  if (compact) chip,
                ],
              ),
            ),
            if (!compact) chip,
            _Score(session: session),
            Icon(
              Icons.chevron_right_rounded,
              size: MettleSpace.iconCheck,
              color: colors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }

  String get _detail {
    final questions = session.questionCount;
    final weakest = session.codingScores?.weakest;

    return [
      interviewDateLabel(session.completedAt.toLocal()),
      ...switch (session) {
        SessionSummary(allSkipped: true) => [
          AppStrings.allQuestionsSkipped(questions),
          AppStrings.notCounted,
        ],
        SessionSummary(isCoding: true) => [
          AppStrings.codingMix(questions - session.bugCount, session.bugCount),
          if (weakest != null) AppStrings.weakestIn(skillLabel(weakest)),
        ],
        _ => [
          AppStrings.questionCount(questions),
          if (session.followUpCount > 0)
            AppStrings.followUpCount(session.followUpCount),
        ],
      },
    ].join(AppStrings.metaSeparator);
  }
}

class _RowFrame extends StatelessWidget {
  const _RowFrame({
    required this.hovered,
    required this.pressed,
    required this.dashed,
    required this.child,
  });

  final bool hovered;
  final bool pressed;
  final bool dashed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final border = hovered ? colors.borderStrong : colors.borderDefault;

    final row = AnimatedContainer(
      duration: context.motion(MettleMotion.fast),
      curve: Curves.easeOut,
      padding: const EdgeInsets.all(MettleSpace.s4),
      decoration: BoxDecoration(
        color: pressed ? colors.surfacePressed : colors.surfaceRaised,
        borderRadius: BorderRadius.circular(MettleSpace.rMd),
        border: dashed
            ? null
            : Border.all(color: border, width: MettleSpace.border),
      ),
      child: child,
    );

    if (!dashed) return row;
    return DashedBorder(
      color: hovered ? colors.textTertiary : colors.borderStrong,
      radius: MettleSpace.rMd,
      child: row,
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.session});

  static const _size = 40.0;
  static const _tint = 0.14;

  final SessionSummary session;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = switch (session) {
      SessionSummary(allSkipped: true) => colors.textTertiary,
      SessionSummary(isCoding: true) => colors.coding,
      _ => colors.accentText,
    };

    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: _tint),
        borderRadius: BorderRadius.circular(MettleSpace.rSm),
      ),
      child: Icon(
        session.isCoding
            ? Icons.code_rounded
            : Icons.chat_bubble_outline_rounded,
        size: MettleSpace.iconNav,
        color: color,
      ),
    );
  }
}

class _Score extends StatelessWidget {
  const _Score({required this.session});

  final SessionSummary session;

  @override
  Widget build(BuildContext context) {
    final score = session.overallScore;

    return Text(
      session.allSkipped ? AppStrings.noScore : '$score',
      style: context.text.monoLarge.copyWith(
        color: session.allSkipped
            ? context.colors.textTertiary
            : bandColor(context, bandOf(score)),
      ),
    );
  }
}
