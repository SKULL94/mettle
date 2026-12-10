import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/widgets/skeleton_box.dart';

class TopicMasteryListSkeleton extends StatelessWidget {
  const TopicMasteryListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(AppDimens.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox.text(width: 120),
            SizedBox(height: AppDimens.sm),
            SkeletonBox(height: 6, radius: AppDimens.radiusPill),
            SizedBox(height: AppDimens.md),
            SkeletonBox.text(width: 90),
            SizedBox(height: AppDimens.sm),
            SkeletonBox(height: 6, radius: AppDimens.radiusPill),
          ],
        ),
      ),
    );
  }
}
