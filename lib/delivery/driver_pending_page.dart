import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../core/theme.dart';
import 'state.dart';

/// What a captain sees while the store has not activated his account yet.
///
/// It is the light screen he approved: the small logo, the animation large in
/// the middle, «حسابك قيد المراجعة» and one quiet way out. Nothing here opens
/// work: the dashboard is not reachable until the server says the account is
/// active, and this screen replaces it rather than sitting on top of it.
class DriverPendingPage extends StatelessWidget {
  const DriverPendingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: const Color(0xFFEDF2FC),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, size) => Padding(
            padding: EdgeInsets.fromLTRB(24, 10, 24, size.maxHeight * 0.05),
            child: Column(
              children: [
                Image.asset('assets/othman_logo.png', height: 76),
                const SizedBox(height: 4),
                const Text('تطبيق الكابتن',
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF7A8AA6))),
                SizedBox(height: size.maxHeight * 0.015),
                // The animation is the screen. Its own canvas carries margins
                // around the drawing, so the box is a little wider than the
                // phone: the drawing itself then lands at about 87% of the
                // width, as in the mockup, with the faint halo behind it.
                SizedBox(
                  height: size.maxHeight * 0.40,
                  width: double.infinity,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: width * 1.0,
                        height: width * 1.0,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(colors: [
                            Color(0xFFFFFFFF),
                            Color(0xFFF3F8FF),
                            Color(0x00EDF2FC),
                          ], stops: [0.0, 0.5, 1.0]),
                        ),
                      ),
                      OverflowBox(
                        maxWidth: width * 1.32,
                        maxHeight: width * 1.32,
                        child: Lottie.asset(
                          'assets/lottie/seeking_development.json',
                          fit: BoxFit.contain,
                          repeat: true,
                          errorBuilder: (context, error, stack) =>
                              const Icon(Icons.hourglass_bottom_rounded,
                                  size: 64, color: Color(0xFF2F6BFF)),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: size.maxHeight * 0.012),
                const Text(
                  'حسابك قيد المراجعة',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0A1B3D)),
                ),
                const SizedBox(height: 10),
                const Text(
                  'جاري الموافقة من قبل الإدارة',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF16233F)),
                ),
                const SizedBox(height: 8),
                const Text(
                  'استنى شوية وهنبلغك',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: Color(0xFF7A8AA6)),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton(
                    onPressed: () => DeliveryState.instance.logout(),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF2F6BFF),
                      side: const BorderSide(color: Color(0xFFD7E2F7)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40)),
                    ),
                    child: const Text('تسجيل الخروج',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
