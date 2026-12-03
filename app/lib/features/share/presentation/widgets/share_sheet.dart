import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/widgets/mettle_snack_bar.dart';
import '../../../../core/widgets/skeleton_box.dart';
import '../../../../core/widgets/window_size.dart';
import '../../domain/entities/share_link.dart';
import '../../domain/entities/share_target.dart';
import '../cubit/share_cubit.dart';
import '../cubit/share_state.dart';
import 'share_actions.dart';
import 'share_preview.dart';

const _dialogMaxWidth = 520.0;

Future<void> showShareSheet(BuildContext context, ShareTarget target) {
  final sheet = BlocProvider(
    create: (_) =>
        ShareCubit(target: target, createShare: sl(), revokeShare: sl())
          ..load(),
    child: const ShareSheetView(),
  );

  if (context.isWideWindow) {
    return showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _dialogMaxWidth),
          child: sheet,
        ),
      ),
    );
  }

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => sheet,
  );
}

class ShareSheetView extends StatelessWidget {
  const ShareSheetView({super.key});

  @override
  Widget build(BuildContext context) {
    final isInvite = context.read<ShareCubit>().target is InviteShareTarget;

    return BlocListener<ShareCubit, ShareState>(
      listenWhen: (_, current) => current is ShareRevoked,
      listener: (context, _) {
        showMettleSnackBar(
          context,
          isInvite ? AppStrings.inviteStopped : AppStrings.shareStopped,
        );
        Navigator.of(context).pop();
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppDimens.lg,
          AppDimens.md,
          AppDimens.lg,
          AppDimens.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(isInvite: isInvite),
            const SizedBox(height: AppDimens.md),
            BlocBuilder<ShareCubit, ShareState>(
              builder: (context, state) => switch (state) {
                ShareLoading() || ShareRevoked() => const _Loading(),
                ShareError(:final message) => _Failed(message: message),
                ShareReady(:final link) => _Ready(
                  link: link,
                  isInvite: isInvite,
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.isInvite});

  final bool isInvite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            isInvite ? AppStrings.inviteTitle : AppStrings.shareTitle,
            style: theme.textTheme.titleLarge,
          ),
        ),
        IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SharePreviewSkeleton(),
        SizedBox(height: AppDimens.lg),
        SkeletonBox(height: AppDimens.controlHeight),
        SizedBox(height: AppDimens.sm),
        SkeletonBox(height: AppDimens.controlHeight),
        SizedBox(height: AppDimens.lg),
        SkeletonBox.text(width: 260),
        SizedBox(height: AppDimens.sm),
        SkeletonBox.text(width: 200),
      ],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
        const SizedBox(height: AppDimens.md),
        OutlinedButton(
          onPressed: () => context.read<ShareCubit>().load(),
          child: const Text(AppStrings.shareRetry),
        ),
      ],
    );
  }
}

class _Ready extends StatelessWidget {
  const _Ready({required this.link, required this.isInvite});

  final ShareLink link;
  final bool isInvite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SharePreview(imageUrl: link.imageUrl),
        const SizedBox(height: AppDimens.lg),
        ShareActions(
          link: link,
          subject: isInvite
              ? AppStrings.inviteSubject
              : AppStrings.shareSubject,
        ),
        const SizedBox(height: AppDimens.lg),
        if (isInvite)
          Text(AppStrings.inviteBody, style: note)
        else ...[
          Text(AppStrings.sharePrivacy, style: note),
          const SizedBox(height: AppDimens.sm),
          Text(AppStrings.shareReward, style: note),
        ],
        const SizedBox(height: AppDimens.md),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => _stopSharing(context),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
            child: const Text(AppStrings.shareStop),
          ),
        ),
      ],
    );
  }

  Future<void> _stopSharing(BuildContext context) async {
    final stopped = await context.read<ShareCubit>().revoke();
    if (stopped || !context.mounted) return;
    showMettleSnackBar(context, AppStrings.shareStopFailed);
  }
}
