import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/skeleton_box.dart';

const _imageAspectRatio = 1200 / 630;

class SharePreviewSkeleton extends StatelessWidget {
  const SharePreviewSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const AspectRatio(
      aspectRatio: _imageAspectRatio,
      child: SkeletonBox(radius: AppDimens.radiusCard),
    );
  }
}

class SharePreview extends StatelessWidget {
  const SharePreview({required this.imageUrl, super.key});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      child: AspectRatio(
        aspectRatio: _imageAspectRatio,
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
          loadingBuilder: (context, child, progress) =>
              progress == null ? child : const SharePreviewSkeleton(),
          errorBuilder: (context, error, stackTrace) => const _Unavailable(),
        ),
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ColoredBox(
      color: theme.colorScheme.surfaceContainerHigh,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.image_not_supported_outlined,
              size: AppDimens.iconMd,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppDimens.sm),
            Text(
              AppStrings.sharePreviewUnavailable,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
