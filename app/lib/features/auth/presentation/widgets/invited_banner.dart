import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';

class InvitedBanner extends StatelessWidget {
  const InvitedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppDimens.radiusCard),
      ),
      child: Row(
        children: [
          Icon(
            Icons.card_giftcard_rounded,
            size: AppDimens.iconMd,
            color: theme.colorScheme.onPrimaryContainer,
          ),
          const SizedBox(width: AppDimens.sm),
          Expanded(
            child: Text(
              AppStrings.invitedBanner,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
