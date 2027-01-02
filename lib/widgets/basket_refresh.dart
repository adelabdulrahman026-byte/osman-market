import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/theme.dart';

/// Pull to refresh, drawn as a shopping basket coming up from behind the top
/// of the page.
///
/// The further the finger pulls, the higher the basket rises and the more of
/// the shop's basics drop into it: milk, then eggs, then bread. Letting go
/// tips the basket over, throws the shopping up and lets the page fall back
/// into place while the refresh runs.
class BasketRefresh extends StatefulWidget {
  const BasketRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.color = Colors.white,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final Color color;

  @override
  State<BasketRefresh> createState() => _BasketRefreshState();
}

class _BasketRefreshState extends State<BasketRefresh>
    with TickerProviderStateMixin {
  /// How far down the finger has pulled, in logical pixels, as the widgets see
  /// it: written once per frame however many pointer moves the finger sent.
  final ValueNotifier<double> _pull = ValueNotifier<double>(0);

  double _rawPull = 0;
  bool _flushScheduled = false;

  /// The pull that fills the basket to the brim.
  static const double _fullPull = 110;

  /// The deepest pull of the current drag.
  double _peakPull = 0;

  bool _running = false;

  /// The tip-over and the shopping flying up, once the finger lets go.
  late final AnimationController _tip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 620),
  );

  /// The basket going back down when the pull was not deep enough.
  late final AnimationController _settle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 240),
  )..addListener(() {
      _writePull(_settleFrom * (1 - Curves.easeOutCubic.transform(_settle.value)));
    });

  double _settleFrom = 0;

  @override
  void dispose() {
    _pull.dispose();
    _tip.dispose();
    _settle.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification note) {
    if (_running) return false;
    if (note is ScrollStartNotification) {
      _peakPull = 0;
    } else if (note is OverscrollNotification) {
      // A page that clamps reports the pull as overscroll; a page that bounces
      // reports it as negative pixels. Both arrive here in logical pixels.
      if (note.overscroll < 0) _setPull(_rawPull - note.overscroll);
    } else if (note is ScrollUpdateNotification) {
      final pixels = note.metrics.pixels;
      if (pixels < 0) _setPull(-pixels);
    } else if (note is ScrollEndNotification) {
      if (!_running) _settleBack();
    }
    return false;
  }

  void _setPull(double value) {
    final next = value.clamp(0.0, _fullPull * 1.2);
    if (next > _peakPull) _peakPull = next;
    if ((next - _rawPull).abs() < 0.5) return;
    _rawPull = next;
    _scheduleFlush();
  }

  /// One pull update per frame, however many the finger sent.
  void _scheduleFlush() {
    if (_flushScheduled) return;
    _flushScheduled = true;
    SchedulerBinding.instance.scheduleFrameCallback((_) {
      _flushScheduled = false;
      if (mounted) _writePull(_rawPull);
    });
    SchedulerBinding.instance.scheduleFrame();
  }

  void _writePull(double value) {
    _rawPull = value;
    if ((value - _pull.value).abs() < 0.01) return;
    _pull.value = value;
  }

  void _settleBack() {
    if (_pull.value <= 0.5) {
      _writePull(0);
      return;
    }
    _settleFrom = _pull.value;
    _settle.forward(from: 0);
  }

  /// Flutter decided to refresh: the basket tips over, the shopping flies up,
  /// and the whole thing goes away while the work runs.
  Future<void> _refresh() async {
    _settle.stop();
    _running = true;
    _writePull(_pull.value < _fullPull * 0.9 ? _fullPull * 0.9 : _pull.value);
    _tip.forward(from: 0);
    try {
      await widget.onRefresh();
    } finally {
      _running = false;
      // Let the tip finish before the basket drops out of sight.
      if (_tip.value < 1) {
        await _tip.animateTo(1, duration: const Duration(milliseconds: 260));
      }
      _writePull(0);
      _tip.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return RefreshIndicator.noSpinner(
      onRefresh: _refresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: Stack(
          children: [
            Positioned.fill(child: widget.child),
            Positioned(
              top: top,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: SizedBox(
                    height: 150,
                    child: CustomPaint(
                      isComplex: false,
                      willChange: true,
                      painter: _BasketPainter(pull: _pull, tip: _tip),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The basket, the three things that drop into it, and the moment it tips.
class _BasketPainter extends CustomPainter {
  _BasketPainter({required this.pull, required this.tip})
      : super(repaint: Listenable.merge([pull, tip]));

  final ValueNotifier<double> pull;
  final AnimationController tip;

  static const double _fullPull = 110;
  static const double _basketW = 96;
  static const double _basketH = 58;

  /// Where each thing starts dropping, as a share of the full pull.
  static const List<double> _dropAt = [0.22, 0.5, 0.78];

  @override
  void paint(Canvas canvas, Size size) {
    final rise = (pull.value / _fullPull).clamp(0.0, 1.15);
    if (rise <= 0.001 && tip.value <= 0.001) return;

    final centreX = size.width / 2;
    // It comes up from behind the top edge: fully hidden at rest, then its
    // rim clears the edge at about a third of the pull.
    final basketTop = -_basketH - 14 + (_basketH + 30) * rise.clamp(0.0, 1.0);
    final basketLeft = centreX - _basketW / 2;
    final tipT = Curves.easeInOutCubic.transform(tip.value.clamp(0.0, 1.0));
    // The basket leans over and slides away as it empties.
    final lean = tipT * 0.5;
    final fade = 1 - Curves.easeIn.transform(
        ((tip.value - 0.62) / 0.38).clamp(0.0, 1.0));

    canvas.save();
    if (lean > 0) {
      final pivot = Offset(centreX + _basketW * 0.34, basketTop + _basketH);
      canvas.translate(pivot.dx, pivot.dy);
      canvas.rotate(lean);
      canvas.translate(-pivot.dx, -pivot.dy - tipT * 10);
    }
    canvas.saveLayer(
      Offset.zero & size,
      Paint()..color = Colors.white.withValues(alpha: fade.clamp(0.0, 1.0)),
    );

    // ── the basket ────────────────────────────────────────────────────────
    _drawBasket(canvas, Rect.fromLTWH(basketLeft, basketTop, _basketW, _basketH));
    canvas.restore();

    // ── the shopping, drawn over the basket so it is seen standing in it ────────
    for (var i = 0; i < _dropAt.length; i++) {
      final start = _dropAt[i];
      final local = ((rise - start) / (1 - start)).clamp(0.0, 1.0);
      if (local <= 0) continue;
      final fall = Curves.easeOutBack.transform(local);
      final slotX = centreX - 26 + i * 26.0;
      // Each thing sits with its top just above the rim and its bottom behind
      // the basket, so the three read as one row standing in it.
      final slotY = basketTop + 20;
      final fromY = basketTop - 56;
      var itemY = fromY + (slotY - fromY) * fall;
      var itemX = slotX;
      var angle = (1 - fall) * (i.isEven ? -0.5 : 0.5);
      var opacity = 1.0;
      if (tipT > 0) {
        // Thrown up and out, each one a little different.
        final t = ((tipT - i * 0.06) / 0.9).clamp(0.0, 1.0);
        final up = Curves.easeOut.transform(t);
        itemY -= 96 * up;
        itemX += (i - 1) * 26.0 * up;
        angle += up * (i.isEven ? -2.2 : 2.2);
        opacity = 1 - Curves.easeIn.transform(t);
      }
      _drawItem(canvas, i, Offset(itemX, itemY), angle, opacity);
    }

    canvas.restore();
  }

  void _drawBasket(Canvas canvas, Rect r) {
    final body = Path()
      ..moveTo(r.left + 4, r.top + 10)
      ..lineTo(r.right - 4, r.top + 10)
      ..lineTo(r.right - 14, r.bottom)
      ..lineTo(r.left + 14, r.bottom)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [kBlue, const Color(0xFF1546A0)],
        ).createShader(r),
    );
    // Weave: three lines across the body, lighter blue.
    final weave = Paint()
      ..color = Colors.white.withValues(alpha: 0.28)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (final f in [0.36, 0.58, 0.8]) {
      final y = r.top + 10 + (r.bottom - r.top - 10) * f;
      final inset = 4 + 10 * f;
      canvas.drawLine(Offset(r.left + inset, y), Offset(r.right - inset, y), weave);
    }
    // The rim.
    final rim = RRect.fromRectAndRadius(
      Rect.fromLTWH(r.left, r.top, r.width, 13),
      const Radius.circular(6),
    );
    canvas.drawRRect(rim, Paint()..color = const Color(0xFF2E74E8));
    canvas.drawRRect(
      rim,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    // A short handle over the rim.
    final handle = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromLTWH(r.center.dx - 15, r.top - 11, 30, 26),
      math.pi,
      math.pi,
      false,
      handle,
    );
  }

  /// 0: milk carton, 1: eggs, 2: bread.
  void _drawItem(Canvas canvas, int kind, Offset at, double angle, double opacity) {
    if (opacity <= 0.01) return;
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    canvas.translate(-at.dx, -at.dy);
    if (opacity < 1) {
      canvas.saveLayer(
        Rect.fromCircle(center: at, radius: 26),
        Paint()..color = Colors.white.withValues(alpha: opacity),
      );
    }
    switch (kind) {
      case 0: // لبن: carton with a blue band
        final carton = RRect.fromRectAndRadius(
          Rect.fromCenter(center: at, width: 16, height: 24),
          const Radius.circular(3),
        );
        canvas.drawRRect(carton, Paint()..color = Colors.white);
        canvas.drawRect(
          Rect.fromCenter(center: at.translate(0, 3), width: 16, height: 6),
          Paint()..color = const Color(0xFFDCEBFF),
        );
        canvas.drawRRect(
          carton,
          Paint()
            ..color = const Color(0xFF9DB8E0)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );
      case 1: // بيض: three eggs in a tray
        final tray = RRect.fromRectAndRadius(
          Rect.fromCenter(center: at.translate(0, 5), width: 22, height: 8),
          const Radius.circular(3),
        );
        canvas.drawRRect(tray, Paint()..color = const Color(0xFFE8D3B0));
        for (final dx in [-6.0, 0.0, 6.0]) {
          canvas.drawOval(
            Rect.fromCenter(center: at.translate(dx, 0), width: 8, height: 11),
            Paint()..color = const Color(0xFFFFFBF2),
          );
        }
      default: // عيش: a loaf
        final loaf = RRect.fromRectAndRadius(
          Rect.fromCenter(center: at.translate(0, 2), width: 24, height: 13),
          const Radius.circular(7),
        );
        canvas.drawRRect(loaf, Paint()..color = const Color(0xFFE0A24E));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: at.translate(0, -1), width: 20, height: 7),
            const Radius.circular(5),
          ),
          Paint()..color = const Color(0xFFF3C98A),
        );
    }
    if (opacity < 1) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BasketPainter old) =>
      old.pull != pull || old.tip != tip;
}
