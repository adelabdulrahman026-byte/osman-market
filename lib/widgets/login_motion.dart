import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Small vector-only login animation. Stops after arrival, respects reduced motion.
class LoginMotion extends StatefulWidget {
  const LoginMotion({super.key, required this.child, this.light = false});
  final Widget child;
  final bool light;
  @override
  State<LoginMotion> createState() => _LoginMotionState();
}

class _LoginMotionState extends State<LoginMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2400));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion.value = 1;
    } else if (_motion.value == 0) {
      _motion.forward();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
      animation: _motion,
      child: widget.child,
      builder: (context, child) {
        final entrance =
            Curves.easeOutCubic.transform((_motion.value * 3).clamp(0, 1));
        return Stack(fit: StackFit.passthrough, children: [
          Positioned.fill(
              child: IgnorePointer(
                  child: CustomPaint(
                      painter: _LoginShapes(_motion.value, widget.light)))),
          Transform.translate(
              offset: Offset(0, 18 * (1 - entrance)),
              child: Opacity(opacity: entrance, child: child)),
        ]);
      });
}

class _LoginShapes extends CustomPainter {
  const _LoginShapes(this.progress, this.light);
  final double progress;
  final bool light;
  @override
  void paint(Canvas canvas, Size size) {
    final color = light ? Colors.white : const Color(0xFF2760FF);
    for (var i = 0; i < 5; i++) {
      final phase = progress * math.pi * 2 + i;
      final center = Offset(size.width * (.12 + i * .2) + math.sin(phase) * 10,
          size.height * (.1 + (i % 3) * .26) + math.cos(phase) * 16);
      final paint = Paint()
        ..color = color.withValues(alpha: light ? .055 : .035)
        ..style = i.isEven ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 2;
      if (i.isEven) {
        canvas.drawCircle(center, 25 + i * 8, paint);
      } else {
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(phase * .12);
        canvas.drawRRect(
            RRect.fromRectAndRadius(const Rect.fromLTWH(-22, -22, 44, 44),
                const Radius.circular(13)),
            paint);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(_LoginShapes old) =>
      old.progress != progress || old.light != light;
}
