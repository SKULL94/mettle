import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/dashboard_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/buttons.dart';
import '../../../../core/widgets/mettle/score_ring.dart';
import '../../../../core/widgets/skeleton_box.dart';
import '../../domain/entities/readiness.dart';
import '../cubit/readiness_state.dart';
import 'panel_columns.dart';
import 'readiness_hero.dart';
import 'readiness_score.dart';

/// The top of the dashboard: a first step, a score, or why there is none.
class ReadinessPanel extends StatelessWidget {
  const ReadinessPanel({
    required this.state,
    required this.freeFirst,
    required this.starting,
    required this.onNext,
    required this.onHowScored,
    required this.onFeedback,
    required this.onRetry,
    super.key,
  });

  final ReadinessState state;
  final bool freeFirst;
  final bool starting;

  /// Null when there are no sessions left to start.
  final VoidCallback? onNext;
  final VoidCallback onHowScored;
  final ValueChanged<String> onFeedback;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final readiness = state.readiness;

    return switch (readiness) {
      null when state is ReadinessFailed => _Failed(onRetry: onRetry),
      null => const ReadinessPanelSkeleton(),
      Readiness(stage: ReadinessStage.notStarted) => ReadinessHero(
        readiness: readiness,
        freeFirst: freeFirst,
        onStart: onNext,
        onHowScored: onHowScored,
      ),
      _ => ReadinessScore(
        readiness: readiness,
        starting: starting,
        onNext: onNext,
        onFeedback: onFeedback,
      ),
    };
  }
}

class PanelSurface extends StatelessWidget {
  const PanelSurface({required this.child, this.hero = false, super.key});

  static const radius = 18.0;

  final Widget child;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final compact = context.sizeClass.isCompact;

    return Container(
      padding: EdgeInsets.all(switch (hero) {
        _ when compact => MettleSpace.s5,
        true => 36,
        false => MettleSpace.s8,
      }),
      decoration: BoxDecoration(
        color: hero ? colors.heroBg : colors.surfaceCard,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: hero ? colors.heroBorder : colors.borderDefault,
        ),
      ),
      child: child,
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => PanelSurface(
    child: Wrap(
      spacing: MettleSpace.s4,
      runSpacing: MettleSpace.s2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(DashboardStrings.loadFailed, style: context.text.panelBody),
        TextLink(label: AppStrings.tryAgain, large: true, onTap: onRetry),
      ],
    ),
  );
}

class ReadinessPanelSkeleton extends StatelessWidget {
  const ReadinessPanelSkeleton({super.key});

  static const _tileHeight = 106.0;

  @override
  Widget build(BuildContext context) => Semantics(
    label: DashboardStrings.loading,
    child: const PanelSurface(
      child: PanelColumns(
        start: Row(
          children: [
            SkeletonBox.circle(size: ScoreRing.size),
            SizedBox(width: MettleSpace.s7),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: MettleSpace.s3,
                children: [
                  SkeletonBox.text(width: 160),
                  SkeletonBox(height: MettleSpace.s8),
                  SkeletonBox.text(width: double.infinity),
                ],
              ),
            ),
          ],
        ),
        end: Row(
          spacing: MettleSpace.s3,
          children: [
            Expanded(child: SkeletonBox(height: _tileHeight)),
            Expanded(child: SkeletonBox(height: _tileHeight)),
          ],
        ),
      ),
    ),
  );
}
