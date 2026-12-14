import 'dart:math';

import 'package:flutter/material.dart';

import '../../theme/mettle_space.dart';

Path dashed(Path source, {double dash = 5, double gap = 4}) {
  final path = Path();
  for (final metric in source.computeMetrics()) {
    for (var at = 0.0; at < metric.length; at += dash + gap) {
      path.addPath(
        metric.extractPath(at, min(at + dash, metric.length)),
        Offset.zero,
      );
    }
  }
  return path;
}

class DashedBorder extends StatelessWidget {
  const DashedBorder({
    required this.color,
    required this.radius,
    required this.child,
    super.key,
  });

  final Color color;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _DashedBorderPainter(color, radius),
    child: child,
  );
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter(this.color, this.radius);

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(MettleSpace.border / 2),
          Radius.circular(radius),
        ),
      );
    canvas.drawPath(
      dashed(outline),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = MettleSpace.border,
    );
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color || old.radius != radius;
}
