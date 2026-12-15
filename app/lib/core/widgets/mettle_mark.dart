import 'package:flutter/widgets.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

/// The Mettle logo, drawn on the same 120 x 120 grid as
/// docs/brand/svg/mettle-icon.svg. Its colours don't follow the theme.
class MettleMark extends StatefulWidget {
  const MettleMark({
    this.size = 36,
    this.showTile = true,
    this.blinkCursor = false,
    super.key,
  });

  final double size;
  final bool showTile;

  /// For the splash only. Ignored when the platform asks for reduced motion.
  final bool blinkCursor;

  @override
  State<MettleMark> createState() => _MettleMarkState();
}

class _MettleMarkState extends State<MettleMark> with TickerProviderStateMixin {
  AnimationController? _blink;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncBlink();
  }

  @override
  void didUpdateWidget(MettleMark oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncBlink();
  }

  void _syncBlink() {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final shouldBlink = widget.blinkCursor && !reduceMotion;
    if (shouldBlink && _blink == null) {
      _blink = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1060),
      )..repeat();
    } else if (!shouldBlink) {
      _blink?.dispose();
      _blink = null;
    }
  }

  @override
  void dispose() {
    _blink?.dispose();
    super.dispose();
  }

  Widget _paint({required bool cursorOn}) => CustomPaint(
    size: Size.square(widget.size),
    painter: _MettleMarkPainter(
      showTile: widget.showTile,
      small: widget.size < 40,
      cursorOn: cursorOn,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final blink = _blink;

    return Semantics(
      label: AppStrings.appName,
      image: true,
      child: blink == null
          ? _paint(cursorOn: true)
          : AnimatedBuilder(
              animation: blink,
              builder: (context, _) => _paint(cursorOn: blink.value < 0.5),
            ),
    );
  }
}

class _MettleMarkPainter extends CustomPainter {
  const _MettleMarkPainter({
    required this.showTile,
    required this.small,
    required this.cursorOn,
  });

  final bool showTile;

  /// Thickens the strokes and narrows the cursor so small marks stay legible.
  final bool small;
  final bool cursorOn;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 120);

    if (showTile) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(0, 0, 120, 120),
          const Radius.circular(28),
        ),
        Paint()..color = AppColors.brandTile,
      );
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = small ? 16 : 14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(
      Path()
        ..moveTo(19, 88)
        ..lineTo(19, 50)
        ..lineTo(45, 74),
      stroke..color = AppColors.brandStart,
    );
    canvas.drawPath(
      Path()
        ..moveTo(45, 74)
        ..lineTo(79, 30)
        ..lineTo(79, 88),
      stroke..color = AppColors.brandRise,
    );

    if (cursorOn) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          small
              ? const Rect.fromLTWH(92.5, 83, 14.5, 9)
              : const Rect.fromLTWH(91, 83, 16, 9),
          const Radius.circular(4.5),
        ),
        Paint()..color = AppColors.brandCursor,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_MettleMarkPainter old) =>
      old.showTile != showTile ||
      old.small != small ||
      old.cursorOn != cursorOn;
}
