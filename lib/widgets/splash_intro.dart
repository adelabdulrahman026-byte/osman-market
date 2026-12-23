import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../core/l10n.dart';
import 'othman_logo.dart';

/// The launch screen: a hand-built 1.6 s motion graphic.
///
/// The mascot drops in on a small spring, a wave rises from the bottom edge and
/// settles as a soft lighter band across the lower third, then the tagline
/// fades and rises into place. Every frame is drawn from one
/// [AnimationController], so there is no file to decode and nothing that can
/// silently fall back.
class SplashIntro extends StatefulWidget {
  const SplashIntro({super.key, this.onDone});

  /// Called once when the 1.6 s sequence has finished.
  final VoidCallback? onDone;

  static const Duration total = Duration(milliseconds: 1600);

  @override
  State<SplashIntro> createState() => _SplashIntroState();
}

class _SplashIntroState extends State<SplashIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: SplashIntro.total,
  );

  // 1. logo drop: 0 - 620ms, small overshoot
  late final Animation<double> _drop = CurvedAnimation(
    parent: _c,
    curve: const Interval(0, .39, curve: Curves.easeOutBack),
  );
  late final Animation<double> _logoFade = CurvedAnimation(
    parent: _c,
    curve: const Interval(0, .22, curve: Curves.easeOut),
  );
  // 2. wave rises from the bottom edge and settles in the lower third
  late final Animation<double> _wave = CurvedAnimation(
    parent: _c,
    curve: const Interval(.30, .80, curve: Curves.easeOutCubic),
  );
  // 3. tagline: 1240 - 1500ms
  late final Animation<double> _tag = CurvedAnimation(
    parent: _c,
    curve: const Interval(.78, .94, curve: Curves.easeOutCubic),
  );

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(() {
      if (mounted) widget.onDone?.call();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final size = MediaQuery.sizeOf(context);
        final logo = math.min(size.width * .50, 210.0);
        return Material(
          color: kBlueDeep,
          child: DecoratedBox(
            decoration: const BoxDecoration(gradient: kHeroGradient),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  top: -110,
                  right: -80,
                  child: Container(
                    width: 320,
                    height: 320,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [
                        kSky.withValues(alpha: .22),
                        kSky.withValues(alpha: 0),
                      ]),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: CustomPaint(
                    painter: _WavePainter(progress: _wave.value),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Opacity(
                        opacity: _logoFade.value,
                        child: Transform.translate(
                          offset: Offset(0, -54 * (1 - _drop.value)),
                          child: Transform.scale(
                            scale: .88 + .12 * _drop.value,
                            child: OthmanLogo(size: logo),
                          ),
                        ),
                      ),
                      // The logo already carries the name; no second line of
                      // text under it.
                      SizedBox(height: logo * .10),
                      Opacity(
                        opacity: _tag.value,
                        child: Transform.translate(
                          offset: Offset(0, 12 * (1 - _tag.value)),
                          child: Text(
                            tr('splash.tagline'),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: .78),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A wave that rises from the bottom edge and settles as a lighter band across
/// the lower third, leaving the deep gradient above it untouched.
class _WavePainter extends CustomPainter {
  _WavePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    // Resting crest sits at 62% of the height; it starts just under the edge.
    final restY = size.height * .67;
    final startY = size.height + size.height * .10;
    final crestY = startY + (restY - startY) * progress;

    Path band(double y, double amp, double phase) {
      final path = Path()..moveTo(0, y);
      const steps = 32;
      for (var i = 0; i <= steps; i++) {
        final dx = size.width * i / steps;
        final dy = y + math.sin((i / steps) * math.pi * 2 + phase) * amp;
        path.lineTo(dx, dy);
      }
      path
        ..lineTo(size.width, size.height + 40)
        ..lineTo(0, size.height + 40)
        ..close();
      return path;
    }

    // soft second crest behind, for depth
    final back = band(crestY + 26, 18, .8);
    canvas.drawPath(
      back,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            kSky.withValues(alpha: .16),
            kBlue.withValues(alpha: .30),
          ],
        ).createShader(Rect.fromLTWH(0, crestY, size.width, size.height)),
    );

    // the band itself
    final front = band(crestY, 20, 0);
    canvas.drawPath(
      front,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            kSky.withValues(alpha: .26),
            kBlue.withValues(alpha: .45),
          ],
        ).createShader(Rect.fromLTWH(0, crestY, size.width, size.height)),
    );

    // the crest line, so the sweep reads while it travels
    final line = Path()..moveTo(0, crestY);
    const steps = 32;
    for (var i = 0; i <= steps; i++) {
      final dx = size.width * i / steps;
      final dy = crestY + math.sin((i / steps) * math.pi * 2) * 20;
      line.lineTo(dx, dy);
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = Colors.white.withValues(alpha: .20)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.progress != progress;
}
