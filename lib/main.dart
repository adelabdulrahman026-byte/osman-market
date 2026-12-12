import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/config.dart';
import 'core/theme.dart';
import 'delivery/delivery_main.dart';
import 'merchant/merchant_main.dart';
import 'pages/app_shell.dart';
import 'pages/auth_page.dart';
import 'pages/lock_screen.dart';
import 'state/app_scope.dart';
import 'state/app_state.dart';
import 'widgets/splash_intro.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Edge to edge: the status bar stays visible and transparent, and the app's
  // own background runs behind the clock. Each screen sets its own icon
  // brightness through an AnnotatedRegion: light over the dark splash, dark
  // over the light app.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  // Merchant entry point: `flutter build --dart-define=MERCHANT=true`.
  if (const bool.fromEnvironment('MERCHANT')) {
    runApp(const MerchantApp());
    return;
  }
  // Delivery entry point: `flutter build --dart-define=DELIVERY=true`.
  if (const bool.fromEnvironment('DELIVERY')) {
    runApp(const DeliveryApp());
    return;
  }
  runApp(const OsmanMarketApp());
}

class OsmanMarketApp extends StatefulWidget {
  const OsmanMarketApp({super.key});

  @override
  State<OsmanMarketApp> createState() => _OsmanMarketAppState();
}

class _OsmanMarketAppState extends State<OsmanMarketApp> {
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = AppState();
    _state.boot();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: AppConfig.appName,
        theme: buildAppTheme(),
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
        home: const _AppRoot(),
      ),
    );
  }
}

class _AppRoot extends StatelessWidget {
  const _AppRoot();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (state.phase == AppPhase.ready && state.locked) {
      return const LockScreen(key: ValueKey('lock'));
    }
    final child = switch (state.phase) {
      AppPhase.booting => const BootScreen(key: ValueKey('boot')),
      AppPhase.auth => const AuthPage(key: ValueKey('auth')),
      AppPhase.ready => const AppShell(key: ValueKey('shell')),
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: child,
    );
  }
}

class BootScreen extends StatelessWidget {
  const BootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: SplashIntro(),
    );
  }
}
