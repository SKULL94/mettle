import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../constants/app_strings.dart';
import '../../constants/dashboard_strings.dart';
import '../../theme/mettle_colors.dart';
import '../../theme/mettle_text.dart';
import '../../theme/size_class.dart';

/// The overall score as a ring, or a dashed ring while it is locked.
class ScoreRing extends StatelessWidget {
  const ScoreRing({
    required this.score,
    required this.semanticLabel,
    this.muted = false,
    super.key,
  });

  static const size = 132.0;
  static const _duration = Duration(milliseconds: 600);

  final int? score;
  final String semanticLabel;

  /// For an early estimate, which is not a verdict yet.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final value = score;

    return Semantics(
      label: semanticLabel,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: value == null
              ? CustomPaint(
                  painter: _DashedRingPainter(colors.track),
                  child: const _LockedLabel(),
                )
              : TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: value / 100),
                  duration: context.motion(_duration),
                  curve: Curves.easeOut,
                  builder: (context, sweep, child) => CustomPaint(
                    painter: _ScoreRingPainter(
                      sweep: sweep,
                      track: colors.track,
                      progress: muted ? colors.accentMuted : colors.accent,
                    ),
                    child: child,
                  ),
                  child: _ScoreLabel(score: value),
                ),
        ),
      ),
    );
  }
}

class _ScoreLabel extends StatelessWidget {
  const _ScoreLabel({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Text('$score', style: context.text.score.copyWith(fontSize: 36)),
      const SizedBox(height: 4),
      Text(AppStrings.outOf100, style: context.text.caption),
    ],
  );
}

class _LockedLabel extends StatelessWidget {
  const _LockedLabel();

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 2,
    children: [
      Icon(
        Icons.lock_outline_rounded,
        size: 18,
        color: context.colors.textTertiary,
      ),
      Text(DashboardStrings.overall, style: context.text.caption),
      Text(DashboardStrings.locked, style: context.text.caption),
    ],
  );
}

const _stroke = 10.0;

Paint _ringPaint(Color color) => Paint()
  ..color = color
  ..style = PaintingStyle.stroke
  ..strokeWidth = _stroke;

Rect _ringRect(Size size) => (Offset.zero & size).deflate(_stroke);

class _ScoreRingPainter extends CustomPainter {
  const _ScoreRingPainter({
    required this.sweep,
    required this.track,
    required this.progress,
  });

  final double sweep;
  final Color track;
  final Color progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = _ringRect(size);
    canvas.drawArc(rect, 0, 2 * math.pi, false, _ringPaint(track));
    if (sweep <= 0) return;

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * sweep.clamp(0.0, 1.0),
      false,
      _ringPaint(progress)..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ScoreRingPainter old) =>
      old.sweep != sweep || old.track != track || old.progress != progress;
}

class _DashedRingPainter extends CustomPainter {
  const _DashedRingPainter(this.color);

  static const _dash = 6.0;
  static const _gap = 8.0;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = _ringRect(size);
    final count = (math.pi * rect.width / (_dash + _gap)).round();
    final step = 2 * math.pi / count;
    final paint = _ringPaint(color);

    for (var index = 0; index < count; index++) {
      canvas.drawArc(
        rect,
        index * step - math.pi / 2,
        step * _dash / (_dash + _gap),
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedRingPainter old) => old.color != color;
}
