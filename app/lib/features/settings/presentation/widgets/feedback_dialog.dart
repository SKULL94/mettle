import 'package:flutter/material.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/feedback_kind.dart';

typedef FeedbackSender =
    Future<String?> Function(FeedbackKind kind, String message);

Future<bool> showFeedbackDialog(
  BuildContext context, {
  required FeedbackSender onSend,
}) async {
  final sent = await showDialog<bool>(
    context: context,
    builder: (_) => _FeedbackDialog(onSend: onSend),
  );
  return sent ?? false;
}

class _FeedbackDialog extends StatefulWidget {
  const _FeedbackDialog({required this.onSend});

  final FeedbackSender onSend;

  @override
  State<_FeedbackDialog> createState() => _FeedbackDialogState();
}

class _FeedbackDialogState extends State<_FeedbackDialog> {
  final _controller = TextEditingController();
  var _kind = FeedbackKind.bug;
  var _sending = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });

    final error = await widget.onSend(_kind, _controller.text);
    if (!mounted) return;

    if (error == null) {
      Navigator.of(context).pop(true);
      return;
    }

    setState(() {
      _sending = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(AppStrings.feedback, style: theme.textTheme.titleLarge),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppDimens.dialogMaxWidth),
        child: SizedBox(
          width: AppDimens.dialogMaxWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _KindPicker(
                selected: _kind,
                onChanged: _sending
                    ? null
                    : (kind) => setState(() => _kind = kind),
              ),
              const SizedBox(height: AppDimens.md),
              TextField(
                controller: _controller,
                enabled: !_sending,
                autofocus: true,
                minLines: 4,
                maxLines: 8,
                maxLength: ApiConstants.feedbackMaxChars,
                decoration: const InputDecoration(
                  hintText: AppStrings.feedbackHint,
                ),
              ),
              if (_error case final error?)
                Text(
                  error,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        AppDimens.lg,
        0,
        AppDimens.lg,
        AppDimens.lg,
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(false),
          style: TextButton.styleFrom(
            minimumSize: const Size(0, AppDimens.controlHeight),
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.md),
          ),
          child: const Text(AppStrings.cancel),
        ),
        ValueListenableBuilder(
          valueListenable: _controller,
          builder: (context, value, _) => FilledButton(
            onPressed: _sending || value.text.trim().isEmpty ? null : _send,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, AppDimens.controlHeight),
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.lg),
            ),
            child: const Text(AppStrings.feedbackSend),
          ),
        ),
      ],
    );
  }
}

class _KindPicker extends StatelessWidget {
  const _KindPicker({required this.selected, required this.onChanged});

  final FeedbackKind selected;
  final ValueChanged<FeedbackKind>? onChanged;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;

    return SegmentedButton<FeedbackKind>(
      showSelectedIcon: false,
      selected: {selected},
      onSelectionChanged: onChanged == null
          ? null
          : (selection) => onChanged(selection.first),
      segments: const [
        ButtonSegment(
          value: FeedbackKind.bug,
          icon: Icon(Icons.bug_report_outlined),
          label: Text(AppStrings.feedbackKindBug),
        ),
        ButtonSegment(
          value: FeedbackKind.idea,
          icon: Icon(Icons.lightbulb_outline_rounded),
          label: Text(AppStrings.feedbackKindIdea),
        ),
      ],
    );
  }
}
