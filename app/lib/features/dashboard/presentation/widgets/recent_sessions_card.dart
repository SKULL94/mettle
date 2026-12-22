import 'package:flutter/material.dart';

import '../../../../core/constants/dashboard_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/buttons.dart';
import '../../../../core/widgets/mettle/dashed_border.dart';
import '../../../../core/widgets/mettle/focus_ring.dart';
import '../../../../core/widgets/mettle/pills.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../sessions/domain/entities/session_round.dart';
import '../../domain/entities/readiness.dart';
import 'relative_day.dart';

class RecentSessionsCard extends StatelessWidget {
  const RecentSessionsCard({
    required this.sessions,
    required this.unfinished,
    required this.rules,
    required this.width,
    required this.onOpen,
    required this.onViewAll,
    super.key,
  });

  final List<RecentSession> sessions;

  /// How many sessions were ended early, so they can't be listed.
  final int unfinished;
  static const _tagBesideMin = 380.0;

  final ScoringRules rules;

  /// The room inside the card.
  final double width;
  final ValueChanged<String> onOpen;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Row(
            children: [
              const Expanded(
                child: CardTitle(text: DashboardStrings.recentTitle),
              ),
              if (sessions.isNotEmpty)
                TextLink(
                  label: DashboardStrings.viewAll,
                  large: true,
                  onTap: onViewAll,
                ),
            ],
          ),
          if (sessions.isEmpty)
            _Empty(unfinished: unfinished)
          else
            for (final session in sessions)
              _Row(
                session: session,
                tagAbove: width < _tagBesideMin,
                color: bandColor(context, rules.bandOf(session.score)),
                onTap: () => onOpen(session.id),
              ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.unfinished});

  final int unfinished;

  @override
  Widget build(BuildContext context) => DashedBorder(
    color: context.colors.borderStrong,
    radius: MettleSpace.rMd,
    child: Padding(
      padding: const EdgeInsets.all(MettleSpace.s6),
      child: Text(
        unfinished > 0
            ? DashboardStrings.unfinished(unfinished)
            : DashboardStrings.recentEmpty,
        textAlign: TextAlign.center,
        style: context.text.bodyMedium.copyWith(
          color: context.colors.textTertiary,
        ),
      ),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.session,
    required this.tagAbove,
    required this.color,
    required this.onTap,
  });

  final RecentSession session;
  final bool tagAbove;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;
    final isCoding = session.round == SessionRound.coding;
    final title = '${session.title} · ${session.level.label}';
    final meta = DashboardStrings.sessionMeta(
      relativeDay(session.completedAt),
      questions: isCoding ? session.questionCount : null,
    );

    return FocusRing(
      radius: MettleSpace.rMd,
      onTap: onTap,
      semanticLabel: DashboardStrings.openSession(title, meta, session.score),
      builder: (context, hovered, pressed) => AnimatedContainer(
        duration: context.motion(MettleMotion.fast),
        padding: const EdgeInsets.symmetric(
          horizontal: MettleSpace.s4,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: pressed ? colors.surfacePressed : colors.surfaceRaised,
          borderRadius: BorderRadius.circular(MettleSpace.rMd),
          border: Border.all(
            color: hovered ? colors.borderStrong : colors.borderDefault,
          ),
        ),
        child: Row(
          spacing: 14,
          children: [
            if (!tagAbove) _Tag(isCoding: isCoding),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  if (tagAbove)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: _Tag(isCoding: isCoding),
                    ),
                  Text(title, style: styles.labelMedium),
                  Text(meta, style: styles.caption),
                ],
              ),
            ),
            Text(
              '${session.score}',
              style: styles.score.copyWith(fontSize: 20, color: color),
            ),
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
}

class _Tag extends StatelessWidget {
  const _Tag({required this.isCoding});

  final bool isCoding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isCoding
            ? colors.coding.withValues(alpha: 0.12)
            : colors.accentTint,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        isCoding ? DashboardStrings.codingTag : DashboardStrings.theoryTag,
        style: context.text.badge.copyWith(
          letterSpacing: 0.66,
          color: isCoding ? colors.coding : colors.accentTextHover,
        ),
      ),
    );
  }
}
