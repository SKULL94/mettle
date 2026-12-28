import 'package:flutter/material.dart';

import '../../../../core/constants/app_dimens.dart';

class SubmitButton extends StatelessWidget {
  const SubmitButton({
    required this.label,
    required this.busy,
    required this.onPressed,
    super.key,
  });

  final String label;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppDimens.ctaHeight,
      child: FilledButton(
        onPressed: onPressed,
        child: busy
            ? const SizedBox.square(
                dimension: AppDimens.iconMd,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: AppDimens.sm),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: AppDimens.iconMd,
                  ),
                ],
              ),
      ),
    );
  }
}
