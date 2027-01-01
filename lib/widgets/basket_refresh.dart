import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

const int _slowmo = int.fromEnvironment('REFRESH_SLOWMO', defaultValue: 1);

/// Pull to refresh, drawn as a shopping basket instead of a spinner.
///
/// The mechanics are Flutter's own: this wraps [RefreshIndicator.noSpinner], so
/// the drag, the trigger distance, the settle and the refresh callback behave
/// exactly as they do with the stock indicator, on every physics this app uses
/// (the bouncing one on the home and عثمان باي, the clamping one on chat). What
/// is replaced is the paint: the pull reveals a basket rising from behind the
/// page, products drop into it as the pull grows, and on release it tips and
/// they fly up onto the page while it settles back.
///
/// The overlay never takes a gesture, never awaits anything and never holds the
/// refresh back: the callback runs the moment Flutter decides to refresh.
class BasketRefresh extends StatefulWidget {
  const BasketRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.color = kBlue,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final Color color;

  @override
  State<BasketRefresh> createState() => _BasketRefreshState();
}

class _BasketRefreshState extends State<BasketRefresh>
    with TickerProviderStateMixin {
  /// How far down the finger has pulled, in logical pixels.
  final ValueNotifier<double> _pull = ValueNotifier<double>(0);

  /// The release sequence: the basket tips, the products fly up, it settles.
  ///
  /// `--dart-define=REFRESH_SLOWMO=n` stretches it for capture only: a frame
  /// grab takes about a second, so the preview is recorded slowed down and
  /// played back at speed. Shipped builds leave it at 1.
  late final AnimationController _release = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 760 * _slowmo),
  );

  /// The pull it takes to arm the refresh. RefreshIndicator's own trigger is
  /// about this much, so the basket is full at the same moment it fires.
  static const double _fullPull = 96;

  bool _running = false;

  /// The pull the basket was at when the finger let go. The page springs back
  /// at once, so without this the basket would jump to the top edge while it is
  /// still tipping; the release animation uses this instead of the live pull.
  double _frozenBand = 0;

  /// The deepest pull of the current drag. The live pull is gone by the time the
  /// page has sprung back, and the spring back can arrive before the end of the
  /// drag is reported, so the release starts from this, not from [_pull].
  double _peakPull = 0;

  @override
  void dispose() {
    _pull.dispose();
    _release.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification note) {
    if (_running) return false;
    if (note is ScrollStartNotification) {
      _peakPull = 0;
    } else if (note is OverscrollNotification) {
      // A clamping list does not move its pixels past the edge: the pull is
      // the overscroll it reports, with the same resistance the indicator has.
      final drag = note.dragDetails;
      if (drag != null && note.overscroll < 0) {
        _setPull(_pull.value - note.overscroll * 0.55);
      }
    } else if (note is ScrollUpdateNotification) {
      // The finger's own movement, summed, is the truest measure of the pull:
      // it does not depend on which physics the screen uses, and it does not
      // go quiet the moment the list stops moving. Only at the very top, so a
      // drag in the middle of the page never raises the basket.
      final delta = note.scrollDelta ?? 0;
      if (note.dragDetails != null && note.metrics.extentBefore <= 0.5) {
        if (delta != 0) _setPull(_pull.value - delta);
      } else if (delta > 0 && _pull.value > 0) {
        // The page is coming back up under its own momentum: the finger has
        // let go. Start the release here, from the deepest pull, so the basket
        // never blinks out between the pull and the tip.
        _playRelease();
      }
    } else if (note is ScrollEndNotification) {
      // The end of the drag, whichever way the page got here: if there was a
      // real pull during it, the basket plays its release now. Whether Flutter
      // armed a refresh is its own call and does not gate the animation.
      _playRelease();
    }
    return false;
  }

  void _setPull(double value) {
    final next = value.clamp(0.0, _fullPull * 1.35);
    if (next > _peakPull) _peakPull = next;
    if ((next - _pull.value).abs() < 0.5) return;
    _pull.value = next;
  }

  /// The finger let go. The tip, the products flying onto the page and the
  /// basket sinking away are one 760ms sequence started from the deepest pull
  /// of the drag; the page springs back underneath it on its own schedule.
  void _playRelease() {
    if (_peakPull < 32) return;
    if (_release.isAnimating || _release.value > 0) return;
    _frozenBand = _peakPull;
    _pull.value = 0;
    _release.forward(from: 0).whenComplete(() {
      if (mounted) _release.value = 0;
    });
  }

  /// Flutter decided to refresh. The data request goes out first; the tip is
  /// painted while it runs, and it never waits for the animation to finish.
  Future<void> _refresh() async {
    if (!_running) {
      _running = true;
      _playRelease();
    }
    try {
      await widget.onRefresh();
    } finally {
      _running = false;
      _pull.value = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator.noSpinner(
      onRefresh: _refresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: Stack(
          children: [
            widget.child,
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: _BasketLayer(
                  pull: _pull,
                  release: _release,
                  frozenBand: () => _frozenBand,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BasketLayer extends StatelessWidget {
  const _BasketLayer({
    required this.pull,
    required this.release,
    required this.frozenBand,
  });

  final ValueNotifier<double> pull;
  final AnimationController release;
  final double Function() frozenBand;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([pull, release]),
      builder: (context, _) {
        final p = (pull.value / 96).clamp(0.0, 1.35);
        final r = release.value;
        if (p <= 0.001 && (r >= 1 || r <= 0)) {
          return const SizedBox(height: 0);
        }
        return SizedBox(
          height: 224,
          width: double.infinity,
          child: CustomPaint(
            painter: _BasketPainter(
              progress: p,
              release: release.isAnimating || r > 0 ? r : 0,
              frozenPull: frozenBand(),
            ),
          ),
        );
      },
    );
  }
}

/// The basket, and the products on their way into it or out of it.
class _BasketPainter extends CustomPainter {
  _BasketPainter({
    required this.progress,
    required this.release,
    required this.frozenPull,
  });

  /// 0 = no pull, 1 = full pull (the refresh is armed), up to 1.35 overpull.
  final double progress;

  /// 0..1 through the release: tip, fly, settle.
  final double release;

  /// The pull the finger was at when it let go, in logical pixels.
  final double frozenPull;

  static const Color _wood = Color(0xFFC98B4B);
  static const Color _woodDark = Color(0xFFA76C34);
  static const Color _woodLight = Color(0xFFE0A968);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final cx = w / 2;

    // A page that bounces reports the pull as negative pixels; one that clamps
    // reports it as overscroll. Either way it arrives here in logical pixels.
    final liveBand = progress.clamp(0.0, 1.35) * 96;
    final band = release > 0 ? frozenPull : liveBand;
    if (band <= 0.5) return;

    final rise = Curves.easeOutCubic.transform((band / 96).clamp(0.0, 1.0));
    final tip = release <= 0
        ? 0.0
        : Curves.easeInOut.transform((release / 0.30).clamp(0.0, 1.0));
    final fly = release <= 0.22
        ? 0.0
        : Curves.easeOutCubic.transform(((release - 0.22) / 0.48).clamp(0.0, 1.0));
    final sink = release <= 0.58
        ? 0.0
        : Curves.easeInCubic.transform(((release - 0.58) / 0.42).clamp(0.0, 1.0));

    // The basket rides just above the page edge, which is where the pull is.
    final basketY = band * 0.92 + 48 * sink;
    final basketW = 86.0 + 14 * rise;

    // Once the products are on their way up, the basket sinks away instead of
    // floating over the page: it fades out as it goes.
    final fade = release <= 0.62
        ? 1.0
        : 1.0 -
            Curves.easeIn
                .transform(((release - 0.62) / 0.38).clamp(0.0, 1.0));

    canvas.saveLayer(
      Offset.zero & size,
      Paint()..color = Colors.white.withValues(alpha: fade),
    );
    canvas.save();
    canvas.translate(cx, basketY);
    canvas.rotate(-0.46 * tip);
    canvas.translate(0, -10 * fly);

    // The basket's own back, then the products sitting in it, then the front
    // lip over their bottoms: that is what makes them read as inside it.
    _basketBack(canvas, basketW);

    const dropAt = [0.26, 0.52, 0.78];
    for (var i = 0; i < dropAt.length; i++) {
      if (band / 96 < dropAt[i] * 0.9) continue;
      final t = Curves.easeOutBack
          .transform(((band / 96 - dropAt[i]) / 0.20).clamp(0.0, 1.0));
      final restX = (i - 1) * (basketW * 0.28);
      // Sitting in the mouth of the basket: high enough that the rim in front
      // covers only their bottoms.
      final restY = -38.0 - (i == 1 ? 5 : 0);
      final fromY = restY - 62 * (1 - t);
      final opacity = (1 - fly).clamp(0.0, 1.0);
      final fx = restX + (i - 1) * 14 * fly;
      final fy = fromY - 96 * fly;
      _product(canvas, i, Offset(fx, fy), opacity, 1.22 - 0.1 * fly);
    }

    _basketFront(canvas, basketW);
    canvas.restore();
    canvas.restore();
  }

  void _basketBack(Canvas canvas, double w) {
    const h = 40.0;
    final top = -h * 0.55;
    final body = Paint()..color = _wood;
    final path = Path()
      ..moveTo(-w / 2, top)
      ..lineTo(w / 2, top)
      ..lineTo(w / 2 - 12, top + h)
      ..lineTo(-w / 2 + 12, top + h)
      ..close();
    canvas.drawPath(path, body);
    // Two weave lines, so the basket reads as woven and not as a box.
    for (var i = 1; i <= 2; i++) {
      final y = top + h * (i / 3);
      canvas.drawLine(
        Offset(-w / 2 + 3 * i, y),
        Offset(w / 2 - 3 * i, y),
        Paint()
          ..color = _woodDark.withValues(alpha: 0.5)
          ..strokeWidth = 2,
      );
    }
    // A highlight down one side.
    canvas.drawPath(
      Path()
        ..moveTo(-w / 2 + 6, top + 8)
        ..lineTo(-w / 2 + 16, top + h - 4)
        ..lineTo(-w / 2 + 24, top + h - 4)
        ..lineTo(-w / 2 + 14, top + 8)
        ..close(),
      Paint()..color = _woodLight,
    );
    // The handle, behind everything.
    final handle = Paint()
      ..color = _woodDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(0, top), width: w * 0.72, height: 34),
      math.pi,
      math.pi,
      false,
      handle,
    );
  }

  void _basketFront(Canvas canvas, double w) {
    const h = 40.0;
    final top = -h * 0.55;
    // The rim in front of the products: the mouth of the basket.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-w / 2, top - 4, w, 11),
        const Radius.circular(4),
      ),
      Paint()..color = _woodDark,
    );
  }

  /// 0 bread, 1 eggs, 2 milk: the three things the shop sells most, drawn with
  /// the same flat shapes as the rest of the app.
  void _product(
      Canvas canvas, int kind, Offset at, double opacity, double scale) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(scale);
    final fade = Paint()..color = Colors.white.withValues(alpha: opacity);

    switch (kind) {
      case 0: // a loaf
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 30, height: 18),
            const Radius.circular(9),
          ),
          Paint()..color = const Color(0xFFD9A05B).withValues(alpha: opacity),
        );
        canvas.drawLine(
          const Offset(-8, -4),
          const Offset(-4, 4),
          Paint()
            ..color = const Color(0xFFB77F3F).withValues(alpha: opacity)
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round,
        );
        break;
      case 1: // an egg carton
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 30, height: 16),
            const Radius.circular(6),
          ),
          Paint()..color = const Color(0xFFEBD9BC).withValues(alpha: opacity),
        );
        for (var i = -1; i <= 1; i++) {
          canvas.drawOval(
            Rect.fromCenter(
                center: Offset(i * 8.0, -3), width: 9, height: 11),
            fade,
          );
        }
        break;
      default: // a milk bottle
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: const Offset(0, 2), width: 16, height: 24),
            const Radius.circular(5),
          ),
          fade,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: const Offset(0, -11), width: 8, height: 6),
            const Radius.circular(2),
          ),
          Paint()..color = kBlue.withValues(alpha: opacity),
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BasketPainter old) =>
      old.progress != progress ||
      old.release != release ||
      old.frozenPull != frozenPull;
}
