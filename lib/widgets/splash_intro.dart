import 'dart:math' as math;

import 'package:flutter/material.dart';

/// The launch screen: the owner's splash artwork, brought in as one motion.
///
/// The picture itself is the design (wordmark at the top, Osman and his cart at
/// the bottom), so the motion is built around it: it settles from above while
/// Osman rides up from the bottom edge, one soft sheen crosses the blue, and
/// then it rests. The whole sequence is [total], exactly the length the launch
/// screen had before this artwork arrived, and the caller closes it as soon as
/// the app has finished loading.
class SplashIntro extends StatefulWidget {
  const SplashIntro({super.key, this.onDone});

  /// Called once when the [total] sequence has finished.
  final VoidCallback? onDone;

  static const Duration total = Duration(milliseconds: 1600);

  /// The artwork the owner approved. The taller 1440 file is the same picture,
  /// so one asset covers every screen the app runs on.
  static const String asset = 'assets/splash/splash_portrait.png';

  @override
  State<SplashIntro> createState() => _SplashIntroState();
}

class _SplashIntroState extends State<SplashIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: SplashIntro.total,
  );

  // The picture settles down into place: it starts a touch low and large and
  // lands at its own size, which reads as Osman rising from the bottom edge.
  late final Animation<double> _rise = CurvedAnimation(
    parent: _c,
    curve: const Interval(0, .62, curve: Curves.easeOutCubic),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _c,
    curve: const Interval(0, .34, curve: Curves.easeOut),
  );
  // One sheen, left to right, across the blue.
  late final Animation<double> _sheen = CurvedAnimation(
    parent: _c,
    curve: const Interval(.30, .88, curve: Curves.easeInOut),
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
        final rise = _rise.value;
        final size = MediaQuery.sizeOf(context);
        return Material(
          // The artwork's own top colour, so the native window behind it and
          // the first painted frame are the same blue.
          color: const Color(0xFF022482),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Transform.translate(
                offset: Offset(0, (1 - rise) * size.height * .10),
                child: Transform.scale(
                  // From the top: the wordmark comes down and settles.
                  alignment: Alignment.topCenter,
                  scale: 1 + (1 - rise) * .06,
                  child: Opacity(
                    opacity: _fade.value,
                    child: Image.asset(
                      SplashIntro.asset,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                      gaplessPlayback: true,
                      filterQuality: FilterQuality.medium,
                      errorBuilder: (context, _, __) =>
                          const ColoredBox(color: Color(0xFF022482)),
                    ),
                  ),
                ),
              ),
              // One soft sheen, gone by the end.
              Positioned.fill(
                child: IgnorePointer(
                  child: Opacity(
                    opacity: math.sin(_sheen.value * math.pi) * .18,
                    child: FractionallySizedBox(
                      widthFactor: .55,
                      alignment: Alignment(-1.6 + _sheen.value * 3.2, 0),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0x00FFFFFF),
                              Color(0xFFFFFFFF),
                              Color(0x00FFFFFF),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
