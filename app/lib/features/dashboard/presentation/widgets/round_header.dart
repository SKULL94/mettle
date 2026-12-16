import 'package:flutter/material.dart';

import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/surface_card.dart';

class RoundHeader extends StatelessWidget {
  const RoundHeader({
    required this.icon,
    required this.title,
    required this.body,
    this.badge,
    super.key,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final badge = this.badge;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: MettleSpace.s2,
      children: [
        Row(
          spacing: 10,
          children: [
            Icon(icon, size: 22, color: colors.accentText),
            Flexible(child: CardTitle(text: title)),
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: colors.accent,
                  borderRadius: BorderRadius.circular(MettleSpace.rFull),
                ),
                child: Text(badge, style: context.text.badge),
              ),
          ],
        ),
        Text(body, style: context.text.bodyMedium),
      ],
    );
  }
}
