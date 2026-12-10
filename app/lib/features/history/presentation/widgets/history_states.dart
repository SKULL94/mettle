import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/theme/size_class.dart';
import '../../../../core/widgets/mettle/boxes.dart';
import '../../../../core/widgets/mettle/buttons.dart';
import '../../../../core/widgets/mettle/surface_card.dart';
import '../../../progress/presentation/cubit/progress_cubit.dart';

class HistoryBusy extends StatelessWidget {
  const HistoryBusy({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: MettleSpace.s12),
      child: Center(
        child: CircularProgressIndicator(color: context.colors.accent),
      ),
    );
  }
}

class HistoryEmpty extends StatelessWidget {
  const HistoryEmpty({
    this.title = AppStrings.historyEmptyTitle,
    this.body = AppStrings.historyEmptyBody,
    this.action = AppStrings.historyEmptyCta,
    this.onStart,
    super.key,
  });

  final String title;
  final String? body;
  final String action;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final message = body;

    return SurfaceCard(
      padding: EdgeInsets.all(context.startCardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardTitle(text: title),
          if (message != null) ...[
            const SizedBox(height: MettleSpace.s2),
            Text(message, style: context.text.bodyMedium),
          ],
          const SizedBox(height: MettleSpace.s5),
          Align(
            alignment: Alignment.centerLeft,
            child: PrimaryButton(
              label: action,
              trailingIcon: Icons.arrow_forward_rounded,
              onPressed: onStart ?? () => context.go(AppRoutes.dashboard),
            ),
          ),
        ],
      ),
    );
  }
}

class HistoryFailed extends StatelessWidget {
  const HistoryFailed({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InfoBox(
            icon: Icons.error_outline_rounded,
            title: AppStrings.historyFailedTitle,
            body: message,
          ),
          const SizedBox(height: MettleSpace.s4),
          Align(
            alignment: Alignment.centerLeft,
            child: SecondaryButton(
              label: AppStrings.retry,
              onPressed: () => context.read<ProgressCubit>().load(),
            ),
          ),
        ],
      ),
    );
  }
}
