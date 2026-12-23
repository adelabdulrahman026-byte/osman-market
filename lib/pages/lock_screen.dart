import 'package:flutter/material.dart';

import '../core/config.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/biometric_service.dart';
import '../state/app_scope.dart';
import '../widgets/othman_logo.dart';

/// The unlock screen shown when a signed-in customer turned the biometric lock
/// on. It replaces the old behaviour of dropping a signed-in customer back on
/// the login form every time the app opened.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final result =
        await BiometricService.instance.authenticate(reason: tr('lock.reason'));
    if (!mounted) return;
    setState(() => _busy = false);
    final state = AppScope.of(context, listen: false);
    if (result == BiometricOutcome.success) {
      state.unlockApp();
      return;
    }
    if (result == BiometricOutcome.unavailable) {
      // No sensor on this phone any more: the password is the way in.
      state.requireAuth();
      return;
    }
    setState(() => _error = tr('lock.error'));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final name = state.profile?.firstName ?? '';
    return Scaffold(
      backgroundColor: kBlueDeep,
      body: Container(
        decoration: const BoxDecoration(gradient: kHeroGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 26),
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerRight,
                  child: OthmanLogo(size: 32),
                ),
                const Spacer(),
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: .12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .28),
                      width: 1.6,
                    ),
                  ),
                  child: const Icon(
                    Icons.fingerprint_rounded,
                    color: Colors.white,
                    size: 60,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  name.isEmpty
                      ? tr('lock.welcomeBack')
                      : tr('lock.welcome', vars: {'name': name}),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _error ?? tr('lock.prompt'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _error == null
                        ? Colors.white.withValues(alpha: .72)
                        : const Color(0xFFFFC7D0),
                    fontSize: 12.5,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _unlock,
                    icon: const Icon(Icons.fingerprint_rounded, size: 20),
                    label: Text(_busy ? tr('lock.opening') : tr('lock.open')),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: kBlueDeep,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => state.requireAuth(),
                  child: Text(
                    tr('lock.usePin'),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .82),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  AppConfig.appName,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .38),
                    fontSize: 11,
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
