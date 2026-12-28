import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/mettle_snack_bar.dart';
import '../../../../core/widgets/window_size.dart';
import '../../../share/domain/repositories/referral_repository.dart';
import '../cubit/sign_in_cubit.dart';
import '../cubit/sign_in_state.dart';
import '../widgets/auth_field.dart';
import '../widgets/auth_mode_tabs.dart';
import '../widgets/auth_shell.dart';
import '../widgets/email_divider.dart';
import '../widgets/forgot_password.dart';
import '../widgets/google_button.dart';
import '../widgets/invited_banner.dart';
import '../widgets/remember_device.dart';
import '../widgets/submit_button.dart';
import '../widgets/switch_mode_prompt.dart';

class SignInPage extends StatelessWidget {
  const SignInPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignInCubit(sl()),
      child: SignInView(
        invited: sl<ReferralRepository>().pendingReferral() != null,
      ),
    );
  }
}

class SignInView extends StatelessWidget {
  const SignInView({this.invited = false, super.key});

  final bool invited;

  @override
  Widget build(BuildContext context) {
    return BlocListener<SignInCubit, SignInState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        switch (state.status) {
          case SignInSucceeded():
            context.go(AppRoutes.dashboard);
          case SignInFailed(:final message):
            showMettleSnackBar(context, message);
            context.read<SignInCubit>().dismissError();
          case SignInResetSent():
            showMettleSnackBar(context, AppStrings.authResetSent);
            context.read<SignInCubit>().dismissError();
          case SignInEditing() || SignInBusy():
            break;
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<SignInCubit, SignInState>(
            builder: (context, state) {
              final isWide = context.isWideWindow;
              final form = _Form(
                state: state,
                framed: isWide,
                invited: invited,
              );
              if (!isWide) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimens.md,
                    AppDimens.sm,
                    AppDimens.md,
                    AppDimens.xl,
                  ),
                  child: form,
                );
              }

              return AuthShell(
                heading: AppStrings.headline,
                subtitle: AppStrings.authSubtitle,
                backendHost: sl<ApiClient>().baseUrl,
                child: form,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Form extends StatelessWidget {
  const _Form({
    required this.state,
    required this.framed,
    required this.invited,
  });

  final SignInState state;
  final bool framed;
  final bool invited;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cubit = context.read<SignInCubit>();
    final isSignIn = state.mode == AuthMode.signIn;

    final children = <Widget>[
      const SizedBox(height: AppDimens.lg),

      if (invited) ...[
        const InvitedBanner(),
        const SizedBox(height: AppDimens.lg),
      ],

      AuthModeTabs(mode: state.mode, onChanged: cubit.setMode),
      const SizedBox(height: AppDimens.xl),

      if (!framed) ...[
        Text(
          isSignIn ? AppStrings.authWelcomeBack : AppStrings.authCreateAccount,
          style: theme.textTheme.displaySmall,
        ),
        const SizedBox(height: AppDimens.sm),
        Text(
          AppStrings.authSubtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppDimens.xl),
      ],

      GoogleButton(
        busy: state.busyAction == AuthAction.google,
        onPressed: state.isBusy ? null : cubit.continueWithGoogle,
      ),
      const SizedBox(height: AppDimens.lg),

      const EmailDivider(),
      const SizedBox(height: AppDimens.lg),

      AuthField(
        key: ValueKey('email-${state.mode}'),
        label: AppStrings.authEmailLabel,
        hint: AppStrings.authEmailHint,
        icon: Icons.mail_outline_rounded,
        errorText: cubit.emailError,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        onChanged: cubit.emailChanged,
      ),
      const SizedBox(height: AppDimens.md),

      AuthField(
        key: ValueKey('password-${state.mode}'),
        label: AppStrings.authPasswordLabel,
        icon: Icons.lock_outline_rounded,
        obscure: state.obscurePassword,
        errorText: cubit.passwordError,
        textInputAction: TextInputAction.done,
        onChanged: cubit.passwordChanged,
        onSubmitted: (_) => cubit.submit(),
        trailingLabel: isSignIn
            ? ForgotPassword(
                onPressed: state.isBusy ? null : cubit.forgotPassword,
              )
            : null,
        suffix: IconButton(
          onPressed: cubit.toggleObscure,
          tooltip: state.obscurePassword
              ? AppStrings.authShowPassword
              : AppStrings.authHidePassword,
          icon: Icon(
            state.obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
        ),
      ),
      const SizedBox(height: AppDimens.md),

      RememberDevice(
        value: state.rememberDevice,
        onChanged: (_) => cubit.toggleRemember(),
      ),
      const SizedBox(height: AppDimens.lg),

      SubmitButton(
        label: isSignIn
            ? AppStrings.authSubmitSignIn
            : AppStrings.authSubmitSignUp,
        busy: state.busyAction == AuthAction.email,
        onPressed: state.isBusy ? null : cubit.submit,
      ),

      if (!framed) ...[
        const SizedBox(height: AppDimens.lg),
        SwitchModePrompt(
          mode: state.mode,
          onPressed: () =>
              cubit.setMode(isSignIn ? AuthMode.signUp : AuthMode.signIn),
        ),
      ],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }
}
