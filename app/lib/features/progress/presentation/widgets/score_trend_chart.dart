import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/mettle_colors.dart';
import '../../../../core/theme/mettle_space.dart';
import '../../../../core/theme/mettle_text.dart';
import '../../../../core/widgets/mettle/dashed_border.dart';
import '../../../../core/widgets/mettle/interview_row.dart';
import '../../../sessions/domain/entities/session_round.dart';

/// One line on the chart, oldest point first.
class TrendSeries {
  const TrendSeries({
    required this.round,
    required this.color,
    required this.points,
  });

  final SessionRound round;
  final Color color;
  final List<({DateTime at, int score})> points;

  bool get isCoding => round == SessionRound.coding;
}

class ScoreTrendChart extends StatelessWidget {
  const ScoreTrendChart({required this.series, super.key});

  static const _height = 260.0;

  final List<TrendSeries> series;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      height: _height,
      child: CustomPaint(
        painter: _TrendPainter(
          series: series,
          grid: colors.borderDefault,
          ready: colors.success,
          label: context.text.monoSmall,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({
    required this.series,
    required this.grid,
    required this.ready,
    required this.label,
  });

  static const _gutter = 40.0;
  static const _footer = 28.0;
  static const _inset = 16.0;
  static const _top = 100;
  static const _step = 20;
  static const _usualFloor = 40;
  static const _maxDates = 4;
  static const _dateWidth = 100.0;
  static const _dot = 4.0;

  final List<TrendSeries> series;
  final Color grid;
  final Color ready;
  final TextStyle label;

  late final _points = [for (final line in series) ...line.points];

  late final _start = _points
      .map((p) => p.at.millisecondsSinceEpoch)
      .reduce(min);
  late final _end = _points.map((p) => p.at.millisecondsSinceEpoch).reduce(max);

  // Low scores need the whole scale; otherwise start higher to show detail.
  late final _floor = _points.any((p) => p.score < _usualFloor)
      ? 0
      : _usualFloor;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTRB(
      _gutter,
      _dot * 2,
      size.width,
      size.height - _footer,
    );
    if (plot.width <= _inset * 2) return;

    _paintGrid(canvas, plot);
    _paintDates(canvas, plot);
    for (final line in series) {
      _paintLine(canvas, plot, line);
    }
  }

  double _y(Rect plot, int score) =>
      plot.bottom - plot.height * (score - _floor) / (_top - _floor);

  double _x(Rect plot, int at) => _start == _end
      ? plot.center.dx
      : plot.left +
            _inset +
            (plot.width - _inset * 2) * (at - _start) / (_end - _start);

  void _paintGrid(Canvas canvas, Rect plot) {
    final paint = Paint()..color = grid;
    for (var score = _floor; score <= _top; score += _step) {
      final y = _y(plot, score);
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), paint);

      final text = _text('$score');
      text.paint(
        canvas,
        Offset(plot.left - MettleSpace.s3 - text.width, y - text.height / 2),
      );
    }

    final y = _y(plot, interviewReadyScore);
    canvas.drawPath(
      dashed(
        Path()
          ..moveTo(plot.left, y)
          ..lineTo(plot.right, y),
      ),
      Paint()
        ..color = ready
        ..style = PaintingStyle.stroke,
    );
    final text = _text(
      AppStrings.interviewReadyLine(interviewReadyScore),
      color: ready,
    );
    text.paint(
      canvas,
      Offset(plot.left + MettleSpace.s1, y - text.height - MettleSpace.s1),
    );
  }

  void _paintDates(Canvas canvas, Rect plot) {
    final count = min(_maxDates, max(2, plot.width ~/ _dateWidth));
    String? previous;

    for (var index = 0; index < count; index++) {
      final at = _start + (_end - _start) * index ~/ (count - 1);
      final date = DateTime.fromMillisecondsSinceEpoch(at);
      final name = '${date.day} ${AppStrings.monthsShort[date.month - 1]}';
      if (name == previous) continue;
      previous = name;

      final text = _text(name);
      final x = (_x(plot, at) - text.width / 2).clamp(
        plot.left,
        plot.right - text.width,
      );
      text.paint(canvas, Offset(x, plot.bottom + MettleSpace.s2));
    }
  }

  void _paintLine(Canvas canvas, Rect plot, TrendSeries line) {
    final spots = [
      for (final point in line.points)
        Offset(
          _x(plot, point.at.millisecondsSinceEpoch),
          _y(plot, point.score),
        ),
    ];

    final path = Path()..addPolygon(spots, false);
    canvas.drawPath(
      line.isCoding ? dashed(path) : path,
      Paint()
        ..color = line.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final fill = Paint()..color = line.color;
    for (final spot in spots) {
      if (line.isCoding) {
        canvas.drawRect(Rect.fromCircle(center: spot, radius: _dot), fill);
      } else {
        canvas.drawCircle(spot, _dot, fill);
      }
    }
  }

  TextPainter _text(String value, {Color? color}) => TextPainter(
    text: TextSpan(
      text: value,
      style: label.copyWith(color: color),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.series != series || old.label != label;
}
