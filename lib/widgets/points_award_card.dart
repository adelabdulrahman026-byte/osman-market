import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../state/app_scope.dart';

/// How loud the points box is when it lands.
///
/// [calm] states the number and stops. [festive] scales the number in and
/// throws a light shower of stars behind it, once, when the box appears.
enum PointsAwardStyle { lightGlass, darkGlass }

/// «تم إضافة نقاط»: the box the customer gets the moment the counter credits
/// him, over whatever screen he is on.
///
/// It is a box in the middle of the screen with a light dim behind it, not a
/// strip at the top: points can land while he is in the cart, in Osman Pay or
/// in a product page, and the box has to read the same everywhere. «تمام»
/// puts it away, and a box he put away never comes back: the row is marked
/// read here and on the server.
///
/// Two glass finishes, the app's own blue either way: [PointsAwardStyle.lightGlass]
/// is a thin, see-through pane with dark blue ink, [PointsAwardStyle.darkGlass]
/// is a deeper gradient with white ink and the number in the shop's green.
class PointsAwardOverlay extends StatefulWidget {
  const PointsAwardOverlay({
    super.key,
    required this.child,
    this.style = PointsAwardStyle.lightGlass,
  });

  final Widget child;
  final PointsAwardStyle style;

  @override
  State<PointsAwardOverlay> createState() => _PointsAwardOverlayState();
}

class _PointsAwardOverlayState extends State<PointsAwardOverlay>
    with SingleTickerProviderStateMixin {
  /// The bag animation: it plays twice and then holds its last frame, so a box
  /// left on the screen is still instead of looping at the customer.
  late final AnimationController _lottie = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );
  int _plays = 0;
  String? _started;

  @override
  void initState() {
    super.initState();
    _lottie.addStatusListener((status) {
      if (status != AnimationStatus.completed) return;
      if (_plays < 1) {
        _plays++;
        _lottie.forward(from: 0);
        return;
      }
      // The clip empties the bag on its way out; hold the frame where the
      // shopping is still in it, so the box stays a picture instead of a gap.
      _lottie.value = 0.52;
    });
  }

  @override
  void dispose() {
    _lottie.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final award = state.pointsAwardToShow;
        if (award == null) return widget.child;
        final style = widget.style;
        if (_started != award.id) {
          _started = award.id;
          _plays = 0;
          _lottie.forward(from: 0);
        }
        final dark = style == PointsAwardStyle.darkGlass;
        final added = award.pointsAwarded ?? 0;
        final total = award.pointsTotal ?? 0;
        return Stack(
          children: [
            widget.child,
            // The dim is part of the box: it takes the taps so nothing behind
            // moves while the customer reads how many points he got.
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: dark ? 0.42 : 0.30),
                ),
              ),
            ),
            Positioned.fill(
              child: Center(
                child: _box(state, award, added: added, total: total, dark: dark),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _box(
    dynamic state,
    dynamic award, {
    required int added,
    required int total,
    required bool dark,
  }) {
    final width = math.min(320.0, MediaQuery.sizeOf(context).width * 0.84);
    final ink = dark ? Colors.white : const Color(0xFF0B2B6B);
    final sub = dark ? const Color(0xE6FFFFFF) : const Color(0xFF2B4C8C);
    final radius = BorderRadius.circular(24);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: width,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: dark
                  ? const [Color(0xE61E5BFF), Color(0xF20B2F86)]
                  : const [Color(0x99FFFFFF), Color(0x664B8BFF)],
            ),
            border: Border.all(
              color: dark
                  ? Colors.white.withValues(alpha: 0.28)
                  : Colors.white.withValues(alpha: 0.85),
              width: 1.2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 232,
                height: 232,
                child: Lottie.asset(
                  'assets/lottie/points_award.json',
                  controller: _lottie,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'تم إضافة نقاط',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: dark ? Colors.white : kInk,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                // An RLM keeps the plus on the number's right side without a
                // glyph of its own (the isolate marks drew as two dots).
                '\u200F+${trNum(added)} نقطة',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 46,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                  color: dark ? kRose : kDiscountRed,
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'رصيدك ${trNum(total)} نقطة',
                style: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: dark ? const Color(0xCCFFFFFF) : const Color(0xFF33518C),
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => state.dismissPointsAward(award),
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        dark ? Colors.white : const Color(0xFF2F6BFF),
                    foregroundColor:
                        dark ? const Color(0xFF0B2F86) : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'تمام',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
