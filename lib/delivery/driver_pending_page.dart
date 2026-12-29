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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            children: [
              Image.asset('assets/othman_logo.png', height: 74),
              const SizedBox(height: 6),
              const Text('تطبيق الكابتن',
                  style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF7A8AA6))),
              // The animation is the screen: about 87% of the width, in the
              // middle, and it keeps breathing while he waits.
              Expanded(
                child: Center(
                  child: SizedBox(
                    width: width * 0.87,
                    child: Lottie.asset(
                      'assets/lottie/seeking_development.json',
                      fit: BoxFit.contain,
                      repeat: true,
                      errorBuilder: (context, error, stack) => const Icon(
                          Icons.hourglass_bottom_rounded,
                          size: 64,
                          color: Color(0xFF2F6BFF)),
                    ),
                  ),
                ),
              ),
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
              const SizedBox(height: 26),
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
    );
  }
}
