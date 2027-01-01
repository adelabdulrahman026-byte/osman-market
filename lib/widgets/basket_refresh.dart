import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../core/theme.dart';

const int _slowmo = int.fromEnvironment('REFRESH_SLOWMO', defaultValue: 1);

/// Test-only: how many times the pull reached the widgets. One per frame is
/// the point; a drag that sends four moves in a frame must not count four.
@visibleForTesting
int basketPullFlushes = 0;

double _devicePixelRatio(BuildContext context) =>
    MediaQuery.maybeDevicePixelRatioOf(context) ?? 1;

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

  /// The pull as the finger last reported it. A drag can deliver several of
  /// these inside one frame, and each one used to move the page and repaint
  /// the basket on the spot: that is a frame's work done twice or three times
  /// over, which a phone shows as stutter. The value below is what the widgets
  /// see, and it is written once per frame.
  double _rawPull = 0;
  bool _flushScheduled = false;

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

  /// The page springing back up after the finger lets go.
  late final AnimationController _spring = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 260 * _slowmo),
  )..addListener(() {
      _setPullNow(
        _springFrom * (1 - Curves.easeOutCubic.transform(_spring.value)),
      );
    });

  double _springFrom = 0;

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
    _spring.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification note) {
    if (_running) return false;
    if (note is ScrollStartNotification) {
      _peakPull = 0;
    } else if (note is OverscrollNotification) {
      // The page is moved by the pull itself, so the pull is the overscroll the
      // list reports, one to one. Only at the very top, so a drag in the middle
      // of the page never raises the basket.
      if (note.overscroll < 0) {
        _setPull(_pull.value - note.overscroll);
      }
    } else if (note is ScrollUpdateNotification) {
      // A bouncing list moves its pixels instead; keep that path working too.
      final pixels = note.metrics.pixels;
      if (pixels < 0) _setPull(-pixels);
    } else if (note is ScrollEndNotification) {
      _playRelease();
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
      if (!mounted) return;
      final next = _rawPull;
      if ((next - _pull.value).abs() < 0.01) return;
      basketPullFlushes++;
      _pull.value = next;
    });
    SchedulerBinding.instance.scheduleFrame();
  }

  void _setPullNow(double value) {
    _rawPull = value;
    if ((value - _pull.value).abs() < 0.01) return;
    basketPullFlushes++;
    _pull.value = value;
  }

  /// The finger let go. The tip, the products flying onto the page and the
  /// basket sinking away are one 760ms sequence started from the deepest pull
  /// of the drag; the page springs back underneath it on its own schedule.
  void _playRelease() {
    if (_peakPull < 32) {
      _springBack();
      return;
    }
    if (_release.isAnimating || _release.value > 0) return;
    _frozenBand = _peakPull;
    _release.forward(from: 0).whenComplete(() {
      if (mounted) _release.value = 0;
    });
    _springBack();
  }

  /// The page returns to where it was, and with it the gap the basket came up
  /// through closes.
  void _springBack() {
    if (_pull.value <= 0.5) {
      _setPullNow(0);
      return;
    }
    _springFrom = _pull.value;
    _spring.forward(from: 0);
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
      _springBack();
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
            // The whole page moves down as one piece, header and all, opening
            // the gap above it that the basket comes up through.
            Positioned.fill(
              child: ValueListenableBuilder<double>(
                valueListenable: _pull,
                builder: (context, pull, child) => Transform.translate(
                  // Whole device pixels: a fractional offset re-rasterises the
                  // page's picture every frame instead of moving the one the
                  // compositor already has.
                  offset: Offset(
                    0,
                    (pull * _devicePixelRatio(context)).roundToDouble() /
                        _devicePixelRatio(context),
                  ),
                  // The page is painted once and only moved from then on.
                  // Without this boundary every frame of the drag repaints the
                  // whole page, photos and all, which is what a phone shows as
                  // jank.
                  child: RepaintBoundary(child: child),
                ),
                child: widget.child,
              ),
            ),
            // The overlay is clipped to the strip above the page's top edge, so
            // the basket only ever shows in the gap the pull opens: it comes up
            // from behind the page and the page edge cuts it off, instead of
            // reading as a sticker floating over the content.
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
    // Built once. The painter listens to the pull and the release itself, so a
    // frame of the drag repaints this small layer and rebuilds no widgets at
    // all.
    return SizedBox(
      height: 224,
      width: double.infinity,
      child: RepaintBoundary(
        child: CustomPaint(
          isComplex: false,
          willChange: true,
          painter: _BasketPainter(
            pull: pull,
            release: release,
            frozenBand: frozenBand,
          ),
        ),
      ),
    );
  }
}

/// The basket, and the products on their way into it or out of it.
class _BasketPainter extends CustomPainter {
  _BasketPainter({
    required this.pull,
    required this.release,
    required this.frozenBand,
  }) : super(repaint: Listenable.merge([pull, release]));

  /// The live pull, in logical pixels.
  final ValueNotifier<double> pull;

  /// 0..1 through the release: tip, fly, settle.
  final AnimationController release;

  /// The pull the finger was at when it let go, in logical pixels.
  final double Function() frozenBand;

  /// The tub's outline only changes when its width does, so it is built once
  /// per width instead of once per frame.
  double _bodyWidth = -1;
  Path? _bodyCache;


  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final cx = w / 2;

    // A page that bounces reports the pull as negative pixels; one that clamps
    // reports it as overscroll. Either way it arrives here in logical pixels.
    final edge = pull.value;
    final liveBand = (edge / 96).clamp(0.0, 1.35) * 96;
    final rel = (release.isAnimating || release.value > 0) ? release.value : 0.0;
    // The page edge is at the pull, so the basket is only drawn in the gap the
    // pull opens: it comes up from behind the page, and the page edge cuts it
    // off instead of it reading as a sticker over the content.
    if (edge <= 0.5 || rel >= 1) return;
    final band = rel > 0 ? frozenBand() : liveBand;
    if (band <= 0.5) return;

    canvas.save();
    canvas.clipRect(
      Rect.fromLTWH(0, 0, size.width, edge.clamp(0.0, size.height)),
    );

    final rise = Curves.easeOutCubic.transform((band / 96).clamp(0.0, 1.0));
    final tip = rel <= 0
        ? 0.0
        : Curves.easeInOut.transform((rel / 0.30).clamp(0.0, 1.0));
    final fly = rel <= 0.22
        ? 0.0
        : Curves.easeOutCubic.transform(((rel - 0.22) / 0.48).clamp(0.0, 1.0));
    final sink = rel <= 0.58
        ? 0.0
        : Curves.easeInCubic.transform(((rel - 0.58) / 0.42).clamp(0.0, 1.0));

    // The page edge is at the pull, so the basket is parked with its lower
    // part past that edge, where the page covers it: it comes up from behind
    // the page. On the release it lifts clear of the edge as it tips, then
    // sinks back down behind it.
    final basketY = band - 20 - 34 * tip + 46 * sink;
    final basketW = 78.0 + 10 * rise;

    // Once the products are on their way up, the basket sinks away instead of
    // floating over the page: it fades out as it goes.
    final fade = rel <= 0.62
        ? 1.0
        : 1.0 -
            Curves.easeIn.transform(((rel - 0.62) / 0.38).clamp(0.0, 1.0));

    // The fade is the only thing that needs an offscreen buffer, and it only
    // happens in the last third of the release: during the drag there is none.
    final fading = fade < 0.999;
    if (fading) {
      canvas.saveLayer(
        Offset.zero & size,
        Paint()..color = Colors.white.withValues(alpha: fade),
      );
    }
    canvas.save();
    canvas.translate(cx, basketY);
    canvas.rotate(-0.40 * tip);
    canvas.translate(0, -10 * fly);

    // The basket's own back, then the products sitting in it, then the front
    // lip over their bottoms: that is what makes them read as inside it.
    _basketBack(canvas, basketW);

    const dropAt = [0.26, 0.52, 0.78];
    for (var i = 0; i < dropAt.length; i++) {
      if (band / 96 < dropAt[i] * 0.9) continue;
      final t = Curves.easeOutBack
          .transform(((band / 96 - dropAt[i]) / 0.20).clamp(0.0, 1.0));
      final restX = (i - 1) * (basketW * 0.34);
      // Sitting in the mouth of the basket: high enough that the rim in front
      // covers only their bottoms.
      final restY = -16.0 - (i == 1 ? 3 : 0);
      final fromY = restY - 62 * (1 - t);
      final opacity = (1 - fly).clamp(0.0, 1.0);
      final fx = restX + (i - 1) * 14 * fly;
      final fy = fromY - 96 * fly;
      _product(canvas, i, Offset(fx, fy), opacity, 1.15 - 0.1 * fly);
    }

    _basketFront(canvas, basketW);
    canvas.restore();
    if (fading) canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BasketPainter old) =>
      old.pull != pull || old.release != release;

  static const Color _outline = Color(0xFF6B4A2A);
  static const Color _body = Color(0xFFEFC98D);
  static const Color _bodyDark = Color(0xFFDDAF6B);
  static const Color _bodyLight = Color(0xFFF9E3BB);
  static const Color _rim = Color(0xFFC98B4B);
  static const Color _rimDark = Color(0xFFA76C34);

  /// The basket from the mock: a wide woven tub, darker rim across the top,
  /// a lighter panel down the left, drawn with a thin dark outline.
  Path _bodyPath(double w) {
    const h = 40.0;
    if (_bodyCache != null && _bodyWidth == w) return _bodyCache!;
    _bodyWidth = w;
    return _bodyCache = Path()
      ..moveTo(-w / 2, -4)
      ..lineTo(w / 2, -4)
      ..lineTo(w / 2 - 11, h)
      ..quadraticBezierTo(0, h + 5, -w / 2 + 11, h)
      ..close();
  }

  void _basketBack(Canvas canvas, double w) {
    final body = _bodyPath(w);
    canvas.drawPath(body, Paint()..color = _body);

    // The weave: three bands and the seams between them.
    canvas.save();
    canvas.clipPath(body);
    for (var i = 0; i < 3; i++) {
      final y = 6.0 + i * 11.5;
      canvas.drawRect(
        Rect.fromLTWH(-w / 2, y, w, 9),
        Paint()..color = _bodyDark.withValues(alpha: 0.55),
      );
    }
    // The lighter panel down the left, as in the mock.
    canvas.drawPath(
      Path()
        ..moveTo(-w / 2 + 6, -4)
        ..lineTo(-w / 2 + 20, -4)
        ..lineTo(-w / 2 + 26, 40)
        ..lineTo(-w / 2 + 12, 40)
        ..close(),
      Paint()..color = _bodyLight.withValues(alpha: 0.85),
    );
    canvas.restore();

    canvas.drawPath(
      body,
      Paint()
        ..color = _outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // The rim: a thick bar across the mouth, slightly overhanging.
    final rim = RRect.fromRectAndRadius(
      Rect.fromLTWH(-w / 2 - 3, -11, w + 6, 13),
      const Radius.circular(5),
    );
    canvas.drawRRect(rim, Paint()..color = _rim);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-w / 2 - 3, -10, w + 6, 4),
        const Radius.circular(3),
      ),
      Paint()..color = _rimDark,
    );
    canvas.drawRRect(
      rim,
      Paint()
        ..color = _outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  /// The front of the mouth, over the items' bottoms, so they sit inside.
  void _basketFront(Canvas canvas, double w) {
    final front = RRect.fromRectAndRadius(
      Rect.fromLTWH(-w / 2 - 1, -6, w + 2, 7),
      const Radius.circular(4),
    );
    canvas.drawRRect(front, Paint()..color = _rim);
    canvas.drawRRect(
      front,
      Paint()
        ..color = _outline
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
  }

  /// The three items from the mock, in the same order: a loaf, a carton of
  /// eggs, a bottle of milk. Flat shapes, dark outline, one white highlight.
  void _product(
      Canvas canvas, int kind, Offset at, double opacity, double scale) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(scale);
    final line = Paint()
      ..color = _outline.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    Paint fill(Color c) => Paint()..color = c.withValues(alpha: opacity);

    switch (kind) {
      case 0: // the loaf
        final loaf = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 36, height: 19),
          const Radius.circular(9),
        );
        canvas.drawRRect(loaf, fill(const Color(0xFFE3AC63)));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-16, -7, 32, 4),
            const Radius.circular(2),
          ),
          fill(const Color(0xFFF2C98A)),
        );
        for (var i = -1; i <= 1; i++) {
          canvas.drawLine(
            Offset(i * 8.0 - 2, -3),
            Offset(i * 8.0 + 2, 3),
            Paint()
              ..color = const Color(0xFFB77F3F).withValues(alpha: opacity)
              ..strokeWidth = 2
              ..strokeCap = StrokeCap.round,
          );
        }
        canvas.drawRRect(loaf, line);
        break;
      case 1: // the egg carton
        final carton = RRect.fromRectAndRadius(
          Rect.fromCenter(center: const Offset(0, 2), width: 36, height: 17),
          const Radius.circular(4),
        );
        canvas.drawRRect(carton, fill(const Color(0xFFF4E6CB)));
        for (var i = -1; i <= 1; i++) {
          canvas.drawOval(
            Rect.fromCenter(center: Offset(i * 9.0, -4), width: 10, height: 12),
            fill(Colors.white),
          );
        }
        canvas.drawRect(
          Rect.fromLTWH(-17, 4, 34, 5),
          fill(const Color(0xFFC0583F)),
        );
        canvas.drawRRect(carton, line);
        break;
      default: // the milk bottle
        final bottle = RRect.fromRectAndRadius(
          Rect.fromCenter(center: const Offset(0, 3), width: 17, height: 25),
          const Radius.circular(4),
        );
        canvas.drawRRect(bottle, fill(Colors.white));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-4, -13, 8, 5),
            const Radius.circular(1.5),
          ),
          fill(kBlue),
        );
        canvas.drawRect(
          Rect.fromLTWH(-7, 2, 14, 9),
          fill(kBlue),
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 6), width: 4, height: 5),
          fill(Colors.white),
        );
        canvas.drawRRect(bottle, line);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-4, -13, 8, 5),
            const Radius.circular(1.5),
          ),
          line,
        );
    }
    canvas.restore();
  }

}
