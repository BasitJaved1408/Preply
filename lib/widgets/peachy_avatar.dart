import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';

// Alias so any existing screens referencing PeachyAvatar automatically render Cleo!
typedef PeachyAvatar = CleoAvatar;

class CleoAvatar extends StatefulWidget {
  final double size;
  final bool showHalo;

  const CleoAvatar({
    super.key,
    this.size = 56,
    this.showHalo = false,
  });

  @override
  State<CleoAvatar> createState() => _CleoAvatarState();
}

class _CleoAvatarState extends State<CleoAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bodyColor = context.watch<ThemeProvider>().cleoBodyColor;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value * 2 * math.pi;
        final hoverOffset = math.sin(t) * (widget.size * 0.06);
        final wingAngle = math.sin(t * 2) * 0.28;
        final isBlinking = _controller.value > 0.92;

        return Transform.translate(
          offset: Offset(0, hoverOffset),
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _CleoMascotPainter(
                bodyColor: bodyColor,
                wingAngle: wingAngle,
                isBlinking: isBlinking,
                showHalo: widget.showHalo,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CleoMascotPainter extends CustomPainter {
  final Color bodyColor;
  final double wingAngle;
  final bool isBlinking;
  final bool showHalo;

  _CleoMascotPainter({
    required this.bodyColor,
    required this.wingAngle,
    required this.isBlinking,
    required this.showHalo,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.54);
    final isDarkBody = bodyColor.computeLuminance() < 0.35;

    if (showHalo) {
      final haloPaint = Paint()
        ..color = CalmFocusColors.midnightNavy.withValues(alpha: 0.08)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(center, w * 0.48, haloPaint);
    }

    final outlinePaint = Paint()
      ..color = CalmFocusColors.midnightNavy
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.032).clamp(1.2, 3.0);

    final bodyPaint = Paint()
      ..color = bodyColor
      ..style = PaintingStyle.fill;

    // Fluttering bubbly wings
    _drawWing(canvas, Offset(w * 0.17, h * 0.52), w * 0.14, -wingAngle,
        bodyPaint, outlinePaint);
    _drawWing(canvas, Offset(w * 0.83, h * 0.52), w * 0.14, wingAngle,
        bodyPaint, outlinePaint);

    // Antenna with Sage Green focus spark
    final antennaTop = Offset(w * 0.5, h * 0.13);
    canvas.drawLine(Offset(w * 0.5, h * 0.25), antennaTop, outlinePaint);
    canvas.drawCircle(
      antennaTop,
      w * 0.055,
      Paint()..color = CalmFocusColors.sageGreen,
    );
    canvas.drawCircle(antennaTop, w * 0.055, outlinePaint);

    // Fluffy bubbly cloud body
    final puffs = <Offset>[
      center,
      Offset(w * 0.34, h * 0.56),
      Offset(w * 0.66, h * 0.56),
      Offset(w * 0.39, h * 0.42),
      Offset(w * 0.61, h * 0.42),
      Offset(w * 0.42, h * 0.68),
      Offset(w * 0.58, h * 0.68),
    ];
    final puffRadii = <double>[
      w * 0.28,
      w * 0.15,
      w * 0.15,
      w * 0.14,
      w * 0.14,
      w * 0.13,
      w * 0.13,
    ];

    final cloudPath = Path();
    for (int i = 0; i < puffs.length; i++) {
      cloudPath.addOval(
        Rect.fromCircle(center: puffs[i], radius: puffRadii[i]),
      );
    }

    canvas.drawShadow(
      cloudPath,
      CalmFocusColors.deepSlateBg.withValues(alpha: 0.18),
      4.0,
      false,
    );
    canvas.drawPath(cloudPath, bodyPaint);
    canvas.drawPath(cloudPath, outlinePaint);

    // Expressive eyes & smile
    final featureColor =
        isDarkBody ? Colors.white : CalmFocusColors.deepSlateBg;
    final eyePaint = Paint()..color = featureColor;

    final leftEye = Offset(w * 0.41, h * 0.52);
    final rightEye = Offset(w * 0.59, h * 0.52);

    if (isBlinking) {
      final blinkPaint = Paint()
        ..color = featureColor
        ..strokeWidth = (w * 0.032).clamp(1.2, 2.6)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(leftEye.dx - w * 0.04, leftEye.dy),
        Offset(leftEye.dx + w * 0.04, leftEye.dy),
        blinkPaint,
      );
      canvas.drawLine(
        Offset(rightEye.dx - w * 0.04, rightEye.dy),
        Offset(rightEye.dx + w * 0.04, rightEye.dy),
        blinkPaint,
      );
    } else {
      canvas.drawCircle(leftEye, w * 0.045, eyePaint);
      canvas.drawCircle(rightEye, w * 0.045, eyePaint);
      final shinePaint = Paint()..color = Colors.white;
      canvas.drawCircle(
        Offset(leftEye.dx - w * 0.015, leftEye.dy - w * 0.015),
        w * 0.016,
        shinePaint,
      );
      canvas.drawCircle(
        Offset(rightEye.dx - w * 0.015, rightEye.dy - w * 0.015),
        w * 0.016,
        shinePaint,
      );
    }

    // Rosy cheeks
    final cheekPaint = Paint()
      ..color = CalmFocusColors.softCoral.withValues(alpha: 0.38);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.34, h * 0.58),
        width: w * 0.09,
        height: h * 0.05,
      ),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.66, h * 0.58),
        width: w * 0.09,
        height: h * 0.05,
      ),
      cheekPaint,
    );

    // Friendly smile
    final smilePaint = Paint()
      ..color = featureColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.03).clamp(1.2, 2.4)
      ..strokeCap = StrokeCap.round;
    final smileRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.58),
      width: w * 0.13,
      height: h * 0.09,
    );
    canvas.drawArc(smileRect, 0.15 * math.pi, 0.7 * math.pi, false, smilePaint);
  }

  void _drawWing(Canvas canvas, Offset pivot, double radius, double angle,
      Paint fill, Paint stroke) {
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(angle);
    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: radius * 1.4,
      height: radius * 0.85,
    );
    canvas.drawOval(rect, fill);
    canvas.drawOval(rect, stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CleoMascotPainter oldDelegate) =>
      oldDelegate.bodyColor != bodyColor ||
      oldDelegate.wingAngle != wingAngle ||
      oldDelegate.isBlinking != isBlinking;
}
