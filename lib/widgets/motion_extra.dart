import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Three dots that pulse while the assistant is answering. Small, cheap, and
/// it never blocks the input: the customer can keep typing while it runs.
class TypingDots extends StatefulWidget {
  const TypingDots({super.key, this.color = kBlue, this.size = 7});

  final Color color;
  final double size;

  @override
  State<TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat();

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
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final t = (_c.value - i * .18) % 1;
            final lift = math.sin(t * math.pi).clamp(0.0, 1.0);
            return Padding(
              padding: EdgeInsetsDirectional.only(end: i == 2 ? 0 : 5),
              child: Transform.translate(
                offset: Offset(0, -3 * lift),
                child: Opacity(
                  opacity: .45 + .55 * lift,
                  child: Container(
                    width: widget.size,
                    height: widget.size,
                    decoration: BoxDecoration(
                      color: widget.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

/// A badge that pops when its number changes, so adding to the cart is felt in
/// the tab bar as well as on the button.
class PopBadge extends StatefulWidget {
  const PopBadge({super.key, required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  State<PopBadge> createState() => _PopBadgeState();
}

class _PopBadgeState extends State<PopBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 320));

  @override
  void didUpdateWidget(PopBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.count != widget.count) {
      _c.forward(from: 0);
    }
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
      builder: (context, child) {
        final t = Curves.elasticOut.transform(_c.value.clamp(0.0, 1.0));
        final scale = _c.isAnimating ? 1 + .35 * t : 1.0;
        return Transform.scale(scale: scale, child: child);
      },
      child: widget.child,
    );
  }
}

/// A soft light band that sweeps across a placeholder block while a grid or a
/// list is still loading. One controller per block, no images, no network.
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    super.key,
    this.height = 14,
    this.width = double.infinity,
    this.radius = 8,
  });

  final double height;
  final double width;
  final double radius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat();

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
        final x = _c.value * 2 - 1;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(x - 1, 0),
              end: Alignment(x + 1, 0),
              colors: const [
                Color(0xFFE8EEF9),
                Color(0xFFF6F9FF),
                Color(0xFFE8EEF9),
              ],
              stops: const [0, .5, 1],
            ),
          ),
        );
      },
    );
  }
}

/// The placeholder a product grid shows while the catalog is still arriving:
/// the shape of the cards, with a light band sweeping across them, instead of
/// an empty screen.
class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({super.key, this.count = 4, this.padding});

  final int count;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 268,
      ),
      itemCount: count,
      itemBuilder: (context, _) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: kShadowSoft,
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Expanded(child: ShimmerBox(height: double.infinity, radius: 14)),
            SizedBox(height: 12),
            ShimmerBox(height: 12, width: 130),
            SizedBox(height: 8),
            ShimmerBox(height: 10, width: 80),
            SizedBox(height: 10),
            ShimmerBox(height: 14, width: 60),
          ],
        ),
      ),
    );
  }
}

/// A soft ring that grows and fades out of an active step, so the status that
/// is happening now reads as alive instead of a still dot.
class PulseRing extends StatefulWidget {
  const PulseRing({
    super.key,
    required this.size,
    required this.color,
    required this.child,
  });

  final double size;
  final Color color;
  final Widget child;

  @override
  State<PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<PulseRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final t = _c.value;
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: widget.size * (.7 + .3 * t),
                height: widget.size * (.7 + .3 * t),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withValues(alpha: .22 * (1 - t)),
                ),
              ),
              child!,
            ],
          );
        },
        child: widget.child,
      ),
    );
  }
}

/// A short thank-you that rises and fades in the middle of the screen, so a
/// submitted review or complaint never just disappears. It never blocks input
/// and it takes itself away.
class ThanksToast extends StatefulWidget {
  const ThanksToast({
    super.key,
    required this.message,
    this.icon = Icons.check_rounded,
    this.onDone,
  });

  final String message;
  final IconData icon;
  final VoidCallback? onDone;

  static void show(BuildContext context, String message,
      {IconData icon = Icons.check_rounded}) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => ThanksToast(
        message: message,
        icon: icon,
        onDone: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }

  @override
  State<ThanksToast> createState() => _ThanksToastState();
}

class _ThanksToastState extends State<ThanksToast>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 420))
    ..forward();

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1500), () {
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
    return IgnorePointer(
      child: Center(
        child: ScaleTransition(
          scale: CurvedAnimation(parent: _c, curve: Curves.elasticOut),
          child: FadeTransition(
            opacity: _c,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: kInk.withValues(alpha: .16),
                    blurRadius: 30,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFE7FBF3),
                    ),
                    child: Icon(widget.icon, color: kMint, size: 26),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: kInk,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
