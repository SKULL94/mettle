import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_space.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../../core/widgets/skeleton_box.dart';
import 'card_row.dart';
import 'dashboard_page_frame.dart';
import 'readiness_panel.dart';

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  static const _cardHeight = 360.0;

  @override
  Widget build(BuildContext context) {
    const card = SurfaceCard(child: SkeletonBox(height: _cardHeight));

    return DashboardPageFrame(
      builder: (context, _) => [
        const ReadinessPanelSkeleton(),
        const Align(
          alignment: Alignment.centerLeft,
          child: SkeletonBox(width: 180, height: MettleSpace.s8),
        ),
        const CardRow(start: card, end: card),
      ],
    );
  }
}
