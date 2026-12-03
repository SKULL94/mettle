import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../share/domain/entities/share_target.dart';
import '../../../share/presentation/widgets/share_sheet.dart';
import 'settings_section.dart';

class InviteSection extends StatelessWidget {
  const InviteSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SettingsSection(
      title: AppStrings.inviteSection,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: SettingsRow(
          title: AppStrings.inviteRow,
          body: AppStrings.inviteRowBody,
          trailing: Icon(
            Icons.card_giftcard_rounded,
            size: AppDimens.iconMd,
            color: theme.colorScheme.primary,
          ),
          onTap: () => showShareSheet(context, const InviteShareTarget()),
        ),
      ),
    );
  }
}
