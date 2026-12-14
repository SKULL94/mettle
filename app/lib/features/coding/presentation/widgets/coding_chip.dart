import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';

class CodingChip extends StatelessWidget {
  const CodingChip({
    required this.label,
    this.color,
    this.border,
    this.fill,
    this.icon,
    super.key,
  });

  final String label;
  final Color? color;
  final Color? border;
  final Color? fill;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final foreground = color ?? colors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: MettleSpace.s3,
        vertical: MettleSpace.s1,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(MettleSpace.rFull),
        border: Border.all(color: border ?? colors.borderDefault),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: MettleSpace.iconCheck, color: foreground),
            const SizedBox(width: MettleSpace.s1),
          ],
          Flexible(
            child: Text(
              label.toUpperCase(),
              style: context.text.overline.copyWith(
                color: foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
