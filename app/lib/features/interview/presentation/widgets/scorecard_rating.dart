import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../bloc/scorecard_rating_cubit.dart';
import '../bloc/scorecard_rating_state.dart';

class ScorecardRating extends StatelessWidget {
  const ScorecardRating({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<ScorecardRatingCubit, ScorecardRatingState>(
      builder: (context, state) => Card(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.ratingPrompt,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  _ThumbButton(helpful: true, state: state),
                  const SizedBox(width: AppDimens.xs),
                  _ThumbButton(helpful: false, state: state),
                ],
              ),
              if (state.helpful != null && !state.commented) ...[
                const SizedBox(height: AppDimens.sm),
                _CommentField(sending: state.sending),
              ],
              _StatusLine(state: state),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThumbButton extends StatelessWidget {
  const _ThumbButton({required this.helpful, required this.state});

  final bool helpful;
  final ScorecardRatingState state;

  @override
  Widget build(BuildContext context) {
    final selected = state.helpful == helpful;

    return IconButton(
      isSelected: selected,
      tooltip: helpful ? AppStrings.ratingFair : AppStrings.ratingUnfair,
      onPressed: state.sending
          ? null
          : () => context.read<ScorecardRatingCubit>().rate(helpful: helpful),
      icon: Icon(helpful ? Icons.thumb_up_outlined : Icons.thumb_down_outlined),
      selectedIcon: Icon(
        helpful ? Icons.thumb_up_rounded : Icons.thumb_down_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class _CommentField extends StatefulWidget {
  const _CommentField({required this.sending});

  final bool sending;

  @override
  State<_CommentField> createState() => _CommentFieldState();
}

class _CommentFieldState extends State<_CommentField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    await context.read<ScorecardRatingCubit>().comment(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            enabled: !widget.sending,
            minLines: 1,
            maxLines: 4,
            maxLength: ApiConstants.feedbackMaxChars,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              hintText: AppStrings.ratingCommentHint,
              counterText: '',
            ),
          ),
        ),
        const SizedBox(width: AppDimens.sm),
        ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, value, _) => FilledButton(
            onPressed: widget.sending || value.text.trim().isEmpty
                ? null
                : _send,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, AppDimens.controlHeight),
            ),
            child: const Text(AppStrings.ratingCommentSend),
          ),
        ),
      ],
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.state});

  final ScorecardRatingState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final (text, color) = switch (state.status) {
      RatingStatus.failed => (AppStrings.ratingError, theme.colorScheme.error),
      RatingStatus.saved when state.commented => (
        AppStrings.ratingCommentThanks,
        theme.colorScheme.onSurfaceVariant,
      ),
      RatingStatus.saved => (
        AppStrings.ratingThanks,
        theme.colorScheme.onSurfaceVariant,
      ),
      _ => (null, null),
    };

    if (text == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppDimens.sm),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(color: color),
      ),
    );
  }
}
