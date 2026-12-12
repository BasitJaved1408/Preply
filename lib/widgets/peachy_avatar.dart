import 'dart:async';
import 'package:flutter/material.dart';

class PeachyAvatar extends StatefulWidget {
  final double size;

  const PeachyAvatar({super.key, this.size = 56});

  @override
  State<PeachyAvatar> createState() => _PeachyAvatarState();
}

class _PeachyAvatarState extends State<PeachyAvatar> {
  bool _isBlinking = false;
  Timer? _blinkTimer;

  @override
  void initState() {
    super.initState();
    _blinkTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      if (!mounted) return;
      setState(() => _isBlinking = true);
      await Future.delayed(const Duration(milliseconds: 160));
      if (!mounted) return;
      setState(() => _isBlinking = false);
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: CustomPaint(
        painter: _PeachyPainter(isBlinking: _isBlinking),
      ),
    );
  }
}

class _PeachyPainter extends CustomPainter {
  final bool isBlinking;

  _PeachyPainter({required this.isBlinking});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.56);
    final radius = w * 0.40;

    // Warm orange body gradient
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFA940), Color(0xFFFF7A00), Color(0xFFE85D04)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, bodyPaint);

    // Subtle top-left highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.28)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.36, h * 0.40),
        width: w * 0.16,
        height: h * 0.09,
      ),
      highlightPaint,
    );

    // Stem
    final stemPaint = Paint()
      ..color = const Color(0xFF6B3E26)
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.50, h * 0.18),
      Offset(w * 0.53, h * 0.08),
      stemPaint,
    );

    // Cute green leaf
    final leafPaint = Paint()
      ..color = const Color(0xFF38B000)
      ..style = PaintingStyle.fill;
    final leafPath = Path()
      ..moveTo(w * 0.52, h * 0.14)
      ..quadraticBezierTo(w * 0.72, h * 0.03, w * 0.76, h * 0.16)
      ..quadraticBezierTo(w * 0.62, h * 0.22, w * 0.52, h * 0.14);
    canvas.drawPath(leafPath, leafPaint);

    // Rosy cheeks
    final cheekPaint = Paint()
      ..color = const Color(0xFFFF4D6D).withOpacity(0.35)
      ..style = PaintingStyle.fill;
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * 0.30, h * 0.62), width: w * 0.13, height: h * 0.08),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(w * 0.70, h * 0.62), width: w * 0.13, height: h * 0.08),
      cheekPaint,
    );

    // Eyes (blinking or open with white sparkle)
    final eyePaint = Paint()
      ..color = const Color(0xFF231F20)
      ..style = PaintingStyle.fill
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round;

    if (isBlinking) {
      canvas.drawLine(Offset(w * 0.33, h * 0.53), Offset(w * 0.42, h * 0.53), eyePaint);
      canvas.drawLine(Offset(w * 0.58, h * 0.53), Offset(w * 0.67, h * 0.53), eyePaint);
    } else {
      canvas.drawCircle(Offset(w * 0.38, h * 0.53), w * 0.048, eyePaint);
      canvas.drawCircle(Offset(w * 0.62, h * 0.53), w * 0.048, eyePaint);

      final sparklePaint = Paint()..color = Colors.white;
      canvas.drawCircle(Offset(w * 0.365, h * 0.515), w * 0.017, sparklePaint);
      canvas.drawCircle(Offset(w * 0.605, h * 0.515), w * 0.017, sparklePaint);
    }

    // Happy smile arc
    final smilePaint = Paint()
      ..color = const Color(0xFF231F20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.042
      ..strokeCap = StrokeCap.round;
    final smileRect = Rect.fromCenter(
      center: Offset(w * 0.50, h * 0.62),
      width: w * 0.22,
      height: h * 0.15,
    );
    canvas.drawArc(smileRect, 0.15, 2.84, false, smilePaint);
  }

  @override
  bool shouldRepaint(covariant _PeachyPainter oldDelegate) =>
      oldDelegate.isBlinking != isBlinking;
}
