import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/confirm_dialog.dart';

Future<void> confirmEndSession(BuildContext context) async {
  final confirmed = await showConfirmDialog(
    context,
    title: AppStrings.endSessionTitle,
    message: AppStrings.endSessionBody,
    confirmLabel: AppStrings.endSession,
    cancelLabel: AppStrings.keepGoing,
  );
  if (confirmed && context.mounted) context.go(AppRoutes.dashboard);
}
