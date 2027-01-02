import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../state/app_scope.dart';

/// How loud the points card is when it lands.
///
/// [calm] states the number and stops. [festive] scales the number in and
/// throws a light shower of stars behind it, once, when the card appears.
enum PointsAwardStyle { calm, festive }

/// «تم إضافة نقاط»: the card the customer sees the moment the counter credits
/// him, drawn inside the app rather than as a system notification, because he
/// is already looking at it.
///
/// It is the same shape as the merchant's closing card: one line, one number,
/// one «تمام» that puts it away. The card stays until he taps, and a card he
/// tapped never comes back: the row is marked read here and on the server.
class PointsAwardCard extends StatefulWidget {
  const PointsAwardCard({super.key, this.style = PointsAwardStyle.calm});

  final PointsAwardStyle style;

  @override
  State<PointsAwardCard> createState() => _PointsAwardCardState();
}

class _PointsAwardCardState extends State<PointsAwardCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  String? _shown;

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  void _playOnce(String id) {
    if (_shown == id) return;
    _shown = id;
    if (widget.style == PointsAwardStyle.festive) {
      _enter.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final award = state.pointsAwardToShow;
        if (award == null) return const SizedBox.shrink();
        _playOnce(award.id);
        final added = award.pointsAwarded ?? 0;
        final total = award.pointsTotal ?? 0;
        final festive = widget.style == PointsAwardStyle.festive;
        final body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.stars_rounded, size: 20, color: _green),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'تم إضافة نقاط',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: _greenDark,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => state.dismissPointsAward(award),
                  child: const Text(
                    'تمام',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: kBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            if (festive)
              ScaleTransition(
                scale: CurvedAnimation(
                  parent: _enter,
                  curve: const Interval(0, 0.7, curve: Curves.easeOutBack),
                ),
                alignment: Alignment.centerLeft,
                child: _numbers(added, total, festive: true),
              )
            else
              _numbers(added, total, festive: false),
          ],
        );
        return Container(
          margin: const EdgeInsets.fromLTRB(12, 10, 12, 2),
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          decoration: BoxDecoration(
            color: _greenBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _greenLine),
          ),
          child: festive
              ? Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _StarsPainter(progress: _enter),
                        ),
                      ),
                    ),
                    body,
                  ],
                )
              : body,
        );
      },
    );
  }

  Widget _numbers(int added, int total, {required bool festive}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '+${trNum(added)} نقطة',
            style: TextStyle(
              fontSize: festive ? 34 : 20,
              fontWeight: FontWeight.w900,
              color: _greenDark,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'رصيدك ${trNum(total)} نقطة',
            style: TextStyle(
              fontSize: festive ? 14 : 12.5,
              fontWeight: FontWeight.w800,
              color: _greenSoft,
            ),
          ),
        ],
      );
}

const Color _green = Color(0xFF0B6B45);
const Color _greenDark = Color(0xFF0B6B45);
const Color _greenSoft = Color(0xFF2F6B52);
const Color _greenBg = Color(0xFFE9FBF1);
const Color _greenLine = Color(0xFFB6ECD0);

/// A light shower of stars behind the number: they leave the middle, spread,
/// and fade, once, as the card arrives. Nothing loops, so a card left on
/// screen is quiet after the first second.
class _StarsPainter extends CustomPainter {
  _StarsPainter({required this.progress}) : super(repaint: progress);

  final Animation<double> progress;

  static const int _count = 12;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t <= 0 || t >= 1) return;
    final out = Curves.easeOutCubic.transform(t);
    final fade = 1 - Curves.easeIn.transform(((t - 0.35) / 0.65).clamp(0.0, 1.0));
    final centre = Offset(size.width * 0.18, size.height * 0.62);
    final paint = Paint()..color = const Color(0xFFFFC94D).withValues(alpha: fade);
    for (var i = 0; i < _count; i++) {
      // Not a ring: the spread and the reach differ per star, so the burst
      // reads as thrown sparks rather than a drawn circle.
      final spread = 0.55 + (i * 37 % 11) / 11 * 0.9;
      final angle = (math.pi * 2 / _count) * i - math.pi / 2 + (i % 5) * 0.18;
      final distance = 14 + (24 + (i * 53 % 47)) * out;
      final at = centre +
          Offset(math.cos(angle) * distance * spread,
              math.sin(angle) * distance * 0.62);
      final r = (i % 4 == 0 ? 3.6 : 1.9) * (0.55 + 0.45 * (1 - out));
      if (i % 4 == 0) {
        _star(canvas, at, r * 2.4, paint);
      } else {
        canvas.drawCircle(at, r, paint);
      }
    }
  }

  /// A four-point sparkle, drawn as two thin diamonds.
  void _star(Canvas canvas, Offset at, double r, Paint paint) {
    final path = Path()
      ..moveTo(at.dx, at.dy - r)
      ..lineTo(at.dx + r * 0.28, at.dy)
      ..lineTo(at.dx, at.dy + r)
      ..lineTo(at.dx - r * 0.28, at.dy)
      ..close()
      ..moveTo(at.dx - r, at.dy)
      ..lineTo(at.dx, at.dy - r * 0.28)
      ..lineTo(at.dx + r, at.dy)
      ..lineTo(at.dx, at.dy + r * 0.28)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _StarsPainter old) => old.progress != progress;
}
