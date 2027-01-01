import 'package:flutter/material.dart';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';

/// Pull to refresh, drawn as a small orbiting dot over the page.
///
/// The page itself does not move. The pull only draws a faint translucent
/// white circle with a solid white dot travelling round it, sitting over the
/// blue header on top of the content: nothing is clipped and nothing comes up
/// from behind an edge. Letting go runs the refresh Flutter already triggers.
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

  /// The pull that takes the dot all the way round.
  static const double _fullPull = 96;

  /// The deepest pull of the current drag.
  double _peakPull = 0;

  bool _running = false;

  /// The dot keeps going round while the refresh runs.
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );

  /// The pull going back to nothing when the finger lets go.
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
    _spin.dispose();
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
    final next = value.clamp(0.0, _fullPull * 1.35);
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

  /// Flutter decided to refresh: the dot keeps travelling while the work runs,
  /// and the ring fades away when it is done.
  Future<void> _refresh() async {
    _settle.stop();
    _running = true;
    _spin.repeat();
    _writePull(_pull.value < 24 ? 24 : _pull.value);
    try {
      await widget.onRefresh();
    } finally {
      _running = false;
      _spin.stop();
      _settleBack();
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
            // Over the page, never behind it and never clipped by it.
            Positioned(
              top: top + 8,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: Center(
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        isComplex: false,
                        willChange: true,
                        painter: _OrbitPainter(
                          pull: _pull,
                          spin: _spin,
                          running: () => _running,
                          color: widget.color,
                        ),
                      ),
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

/// The faint circle and the dot going round it.
class _OrbitPainter extends CustomPainter {
  _OrbitPainter({
    required this.pull,
    required this.spin,
    required this.running,
    required this.color,
  }) : super(repaint: Listenable.merge([pull, spin]));

  final ValueNotifier<double> pull;
  final AnimationController spin;
  final bool Function() running;
  final Color color;

  static const double _radius = 15;
  static const double _dot = 3.6;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    final armed = running();
    final progress = (pull.value / 96).clamp(0.0, 1.35);

    // It appears with the first few pixels of the pull, and stays while the
    // refresh runs, so the finger sees it answer at once.
    final opacity = armed ? 1.0 : (pull.value / 26).clamp(0.0, 1.0);
    if (opacity <= 0.01) return;

    canvas.drawCircle(
      centre,
      _radius,
      Paint()..color = color.withValues(alpha: 0.16 * opacity),
    );
    canvas.drawCircle(
      centre,
      _radius,
      Paint()
        ..color = color.withValues(alpha: 0.38 * opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    final turns = armed ? spin.value : progress;
    final angle = -1.5707963267948966 + turns * 6.283185307179586;
    final dot = centre +
        Offset(
          (_radius - _dot + 1.5) * math.cos(angle),
          (_radius - _dot + 1.5) * math.sin(angle),
        );
    canvas.drawCircle(dot, _dot, Paint()..color = color.withValues(alpha: opacity));
  }

  @override
  bool shouldRepaint(covariant _OrbitPainter old) =>
      old.pull != pull || old.spin != spin;
}
