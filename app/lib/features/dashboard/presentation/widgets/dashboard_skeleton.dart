import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../../core/widgets/skeleton_box.dart';

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  static const titleWidth = 320.0;
  static const lineWidth = 520.0;
  static const shortLineWidth = 360.0;
  static const levelHeight = 64.0;
  static const buttonWidth = 300.0;
  static const buttonHeight = 56.0;
  static const lowerCardHeight = 260.0;

  @override
  Widget build(BuildContext context) {
    final compact = context.sizeClass.isCompact;
    final gap = context.sectionGap;

    return LayoutBuilder(
      builder: (context, constraints) {
        final padding = context.pagePadding;
        final contentWidth = constraints.maxWidth - padding.horizontal;
        final twoColumn = contentWidth >= MettleSpace.twoColumnMinWidth;

        const lower = SurfaceCard(child: SkeletonBox(height: lowerCardHeight));

        return SingleChildScrollView(
          padding: padding,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: MettleSpace.contentMaxWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  compact
                      ? const _HeroSkeleton(compact: true)
                      : const SurfaceCard(
                          padding: EdgeInsets.all(MettleSpace.s10),
                          child: _HeroSkeleton(compact: false),
                        ),
                  SizedBox(height: gap),
                  if (twoColumn)
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: lower),
                        SizedBox(width: MettleSpace.s6),
                        Expanded(flex: 2, child: lower),
                      ],
                    )
                  else ...[
                    lower,
                    SizedBox(height: gap),
                    lower,
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HeroSkeleton extends StatelessWidget {
  const _HeroSkeleton({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SkeletonBox(
          width: DashboardSkeleton.titleWidth,
          height: MettleSpace.s10,
        ),
        const SizedBox(height: MettleSpace.s4),
        const SkeletonBox.text(width: DashboardSkeleton.lineWidth),
        const SizedBox(height: MettleSpace.s2),
        const SkeletonBox.text(width: DashboardSkeleton.shortLineWidth),
        const SizedBox(height: MettleSpace.s7),
        const Row(
          children: [
            Expanded(child: SkeletonBox(height: DashboardSkeleton.levelHeight)),
            SizedBox(width: MettleSpace.s3),
            Expanded(child: SkeletonBox(height: DashboardSkeleton.levelHeight)),
            SizedBox(width: MettleSpace.s3),
            Expanded(child: SkeletonBox(height: DashboardSkeleton.levelHeight)),
          ],
        ),
        const SizedBox(height: MettleSpace.s6),
        SkeletonBox(
          width: compact ? double.infinity : DashboardSkeleton.buttonWidth,
          height: DashboardSkeleton.buttonHeight,
          radius: MettleSpace.rMd,
        ),
      ],
    );
  }
}
