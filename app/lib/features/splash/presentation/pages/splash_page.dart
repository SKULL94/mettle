import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle_mark.dart';
import '../cubit/splash_cubit.dart';
import '../cubit/splash_state.dart';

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
            if (state is! SplashReady) return;

            context.go(state.signedIn ? AppRoutes.dashboard : AppRoutes.signIn);
          },
          child: const Scaffold(
            backgroundColor: AppColors.brandInk,
            body: Center(child: _Lockup()),
          ),
        ),
      ),
    );
  }
}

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
