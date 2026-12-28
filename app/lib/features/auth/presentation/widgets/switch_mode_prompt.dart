import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../cubit/sign_in_state.dart';

class SwitchModePrompt extends StatelessWidget {
  const SwitchModePrompt({
    required this.mode,
    required this.onPressed,
    super.key,
  });

  final AuthMode mode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSignIn = mode == AuthMode.signIn;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            isSignIn ? AppStrings.authNoAccount : AppStrings.authHaveAccount,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        TextButton(
          onPressed: onPressed,
          child: Text(isSignIn ? AppStrings.authSignUp : AppStrings.authSignIn),
        ),
      ],
    );
  }
}
