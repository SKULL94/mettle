import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';

class ForgotPassword extends StatelessWidget {
  const ForgotPassword({required this.onPressed, super.key});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onPressed,
      child: Text(
        AppStrings.authForgotPassword,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
