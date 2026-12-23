import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import 'speed_nudge.dart';

/// The nudge itself: one line above the map, no button, nothing to dismiss.
///
/// It shows for six seconds and takes itself away, because a driver must not be
/// asked to tap anything. It sits over whatever screen is open, so it works on
/// the map, on the order page and on the dashboard.
class SpeedNudgeBanner extends StatefulWidget {
  const SpeedNudgeBanner({super.key, required this.event, this.duration});

  final SpeedNudgeEvent event;
  final Duration? duration;

  static OverlayEntry? _entry;

  /// Shows the banner over the app. Safe to call twice: the second call
  /// replaces the first instead of stacking.
  static void show(
    NavigatorState navigator, {
    required SpeedNudgeEvent event,
    Duration duration = const Duration(seconds: 6),
  }) {
    dismiss();
    final overlay = navigator.overlay;
    if (overlay == null) return;
    final entry = OverlayEntry(
      builder: (_) => SpeedNudgeBanner(event: event, duration: duration),
    );
    _entry = entry;
    overlay.insert(entry);
  }

  static void dismiss() {
    _entry?.remove();
    _entry = null;
  }

  @override
  State<SpeedNudgeBanner> createState() => _SpeedNudgeBannerState();
}

class _SpeedNudgeBannerState extends State<SpeedNudgeBanner>
    with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  )..forward();

  /// Drains the thin bar along the bottom of the card, so it is visible that
  /// the card is going away and nothing has to be tapped.
  late final AnimationController _drain = AnimationController(
    vsync: this,
    duration: widget.duration ?? const Duration(seconds: 6),
  )..forward();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    final total = widget.duration ?? const Duration(seconds: 6);
    _timer = Timer(total, () async {
      if (!mounted) return;
      await _controller.reverse();
      if (mounted) SpeedNudgeBanner.dismiss();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    _drain.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curved =
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    final brake = widget.event.kind == NudgeKind.hardBrake;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: SafeArea(
          bottom: false,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, -0.35),
              end: Offset.zero,
            ).animate(curved),
            child: FadeTransition(
              opacity: curved,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 13),
                    decoration: BoxDecoration(
                      color: kBlueDeep,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: kBlueDeep.withValues(alpha: .28),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: kAmber.withValues(alpha: .18),
                                borderRadius: BorderRadius.circular(11),
                              ),
                              child: Icon(
                                brake
                                    ? Icons.warning_amber_rounded
                                    : Icons.speed_rounded,
                                color: kAmber,
                                size: 21,
                              ),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    brake ? 'فرملت فجأة' : 'سرعتك كانت عالية',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    brake
                                        ? 'الطلب اللي معاك ممكن يتقلب، خد بالك'
                                        : 'لسلامتك وعشان تتجنب المخالفات، متعملهاش تاني',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12.5,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 11),
                        // The six seconds, made visible.
                        ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: SizedBox(
                            height: 3,
                            child: AnimatedBuilder(
                              animation: _drain,
                              builder: (context, _) {
                                final left = (1 - _drain.value).clamp(0.0, 1.0);
                                return Align(
                                  alignment: Alignment.centerRight,
                                  child: FractionallySizedBox(
                                    widthFactor: left,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: kAmber.withValues(alpha: .65),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
