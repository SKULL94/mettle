import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../interview/domain/entities/key_point_result.dart';

class CodingKeyPoints extends StatelessWidget {
  const CodingKeyPoints({required this.points, super.key});

  static const _labelWidth = 72.0;

  final List<KeyPointResult> points;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final styles = context.text;

    return Column(
      children: [
        for (final point in points)
          Padding(
            padding: const EdgeInsets.only(bottom: MettleSpace.s3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: _labelWidth,
                  child: _Status(status: point.status),
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      style: styles.bodyMedium.copyWith(
                        color: colors.textPrimary,
                      ),
                      children: [
                        TextSpan(text: point.text),
                        if (point.fromFollowUp)
                          TextSpan(
                            text: ' ${AppStrings.fromFollowUp}',
                            style: TextStyle(color: colors.textTertiary),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.status});

  final KeyPointStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (label, color) = switch (status) {
      KeyPointStatus.covered => (AppStrings.keyPointCovered, colors.success),
      KeyPointStatus.partial => (AppStrings.keyPointPartly, colors.warning),
      KeyPointStatus.missed => (AppStrings.keyPointMissed, colors.danger),
    };

    return Text(
      label,
      style: context.text.labelMedium.copyWith(color: color, fontSize: 13),
    );
  }
}
