import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import 'code_controller.dart';
import 'code_typing_formatter.dart';

/// Keys that are hard to reach on a phone's keyboard.
class SymbolRow extends StatelessWidget {
  const SymbolRow({required this.controller, required this.enabled, super.key});

  final CodeController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    // The tap region keeps the phone's keyboard open when a key is tapped.
    return TextFieldTapRegion(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _SymbolKey(
              label: AppStrings.tabKey,
              onTap: enabled ? () => controller.insert(codeIndent) : null,
            ),
            for (final symbol in AppStrings.symbolKeys) ...[
              const SizedBox(width: MettleSpace.s1),
              _SymbolKey(
                label: symbol,
                onTap: enabled ? () => controller.type(symbol) : null,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SymbolKey extends StatelessWidget {
  const _SymbolKey({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Semantics(
      button: true,
      child: Material(
        color: colors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MettleSpace.rSm),
          side: BorderSide(color: colors.borderDefault),
        ),
        child: InkWell(
          onTap: onTap,
          canRequestFocus: false,
          borderRadius: BorderRadius.circular(MettleSpace.rSm),
          child: SizedBox.square(
            dimension: MettleSpace.minTouchTarget,
            child: Center(
              child: Text(
                label,
                style: context.text.monoMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
