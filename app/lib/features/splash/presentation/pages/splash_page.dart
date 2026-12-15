import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/platform/boot_signal.dart';
import '../../../../core/platform/launch_link.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle_mark.dart';
import '../../../../core/widgets/mettle_snack_bar.dart';
import '../cubit/splash_cubit.dart';
import '../cubit/splash_state.dart';

String? _noticeFor(LaunchLink link, SplashReady state) => switch (link) {
  LaunchLink.none => null,
  _ when state.viaGoogle && !state.signedIn => AppStrings.authFailed,
  _ when state.viaGoogle && state.newAccount => AppStrings.authGoogleWelcome,
  _ when state.viaGoogle => AppStrings.authGoogleSignedIn,
  LaunchLink.expired => AppStrings.authLinkExpired,
  LaunchLink.verified =>
    state.signedIn
        ? AppStrings.authVerifiedSignedIn
        : AppStrings.authVerifiedSignIn,
};

const _overlay = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: AppColors.brandInk,
  systemNavigationBarIconBrightness: Brightness.light,
);

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SplashCubit(sl(), sl())..warmUp(),
      child: const SplashView(),
    );
  }
}

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.dark(),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: _overlay,
        child: BlocListener<SplashCubit, SplashState>(
          listener: (context, state) {
            if (state is SplashFailed) {
              signalBootComplete();
              return;
            }
            if (state is! SplashReady) return;

            final overlay = Overlay.maybeOf(context, rootOverlay: true);
            final notice = _noticeFor(LaunchLinkReader.take(), state);

            context.go(state.signedIn ? AppRoutes.dashboard : AppRoutes.signIn);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              signalBootComplete();
              if (overlay != null && notice != null) {
                showMettleSnackBarIn(overlay, notice);
              }
            });
          },
          child: Scaffold(
            backgroundColor: AppColors.brandInk,
            body: BlocBuilder<SplashCubit, SplashState>(
              builder: (context, state) => switch (state) {
                SplashWarmingUp() ||
                SplashReady() => const Center(child: _Lockup()),
                SplashFailed(:final message) => SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimens.md,
                        vertical: AppDimens.xl,
                      ),
                      child: _BootstrapError(message: message),
                    ),
                  ),
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Mirrors the HTML splash in web/index.html, so the hand-off doesn't jump.
class _Lockup extends StatelessWidget {
  const _Lockup();

  @override
  Widget build(BuildContext context) {
    final compact = context.sizeClass.isCompact;
    final text = context.text;
    final nameSize = compact ? 38.0 : 44.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: MettleMark(size: compact ? 96 : 112, blinkCursor: true),
        ),
        const SizedBox(height: 22),
        Text(
          AppStrings.appName,
          style: text.display.copyWith(
            fontSize: nameSize,
            height: 1,
            fontWeight: FontWeight.w700,
            letterSpacing: nameSize * -0.02,
            color: AppColors.brandText,
          ),
        ),
        const SizedBox(height: MettleSpace.s3),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: MettleSpace.s6),
          child: Text(
            AppStrings.appTagline,
            textAlign: TextAlign.center,
            style: text.bodyLarge.copyWith(
              height: 1.5,
              color: AppColors.brandMuted,
            ),
          ),
        ),
        const SizedBox(height: MettleSpace.s7),
        SizedBox(
          width: 120,
          child: LinearProgressIndicator(
            value: MediaQuery.disableAnimationsOf(context) ? 1 : null,
            minHeight: 4,
            borderRadius: BorderRadius.circular(2),
            backgroundColor: AppColors.brandTrack,
            color: AppColors.brandRise,
          ),
        ),
      ],
    );
  }
}

class _BootstrapError extends StatelessWidget {
  const _BootstrapError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppStrings.appName,
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimens.md),
        Text(
          message,
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppDimens.lg),
        FilledButton(
          onPressed: context.read<SplashCubit>().retry,
          child: const Text(AppStrings.retry),
        ),
      ],
    );
  }
}
