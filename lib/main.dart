import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config.dart';
import 'core/l10n.dart';
import 'core/theme.dart';
import 'delivery/delivery_main.dart';
import 'merchant/merchant_main.dart';
import 'pages/app_shell.dart';
import 'pages/auth_page.dart';
import 'pages/lock_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'services/notification_service.dart';
import 'services/push_service.dart';
import 'state/app_scope.dart';
import 'services/storage_service.dart';
import 'state/app_state.dart';
import 'widgets/force_update_gate.dart';
import 'widgets/points_award_card.dart';
import 'widgets/splash_intro.dart';

/// A nudge about a pending substitute offer, arriving while the app is not in
/// the foreground. FCM hands a data-only message to this handler even when the
/// app is closed, and this is the only place a full-screen intent notification
/// can be built from: a notification payload cannot carry one.
@pragma('vm:entry-point')
Future<void> nudgeBackgroundHandler(RemoteMessage message) async {
  if ((message.data['nudge'] ?? '').toString() != '1') return;
  await Firebase.initializeApp();
  await NotificationService.instance.init(appVariant: 'customer');
  final n = message.notification;
  await NotificationService.instance.showRinging(
    id: message.sentTime?.millisecondsSinceEpoch.remainder(1 << 31) ??
        DateTime.now().millisecondsSinceEpoch.remainder(1 << 31),
    title: n?.title ?? 'عثمان ماركت بيسألك على طلبك',
    body: n?.body ?? 'فيه بديل مستني ردك',
    payload: jsonEncode(message.data),
  );
}

Future<void> main() async {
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
  FirebaseMessaging.onBackgroundMessage(nudgeBackgroundHandler);
  // The language is decided before the first frame: the phone's language on a
  // first open, the customer's own choice on every open after that.
  await StorageService.init();
  await LanguageController.instance.init();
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
      child: ListenableBuilder(
        listenable: LanguageController.instance,
        builder: (context, _) {
          final lang = LanguageController.instance.lang;
          return MaterialApp(
            navigatorKey: pushNavigatorKey,
            debugShowCheckedModeBanner: false,
            title: AppConfig.appName,
            theme: buildAppTheme(),
            locale: lang.locale,
            supportedLocales: const [Locale('ar'), Locale('en'), Locale('fr')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) => ForceUpdateGate(
              app: 'customer',
              child: Directionality(
                textDirection:
                    lang.isRtl ? TextDirection.rtl : TextDirection.ltr,
                child: PointsAwardOverlay(
                  child: child ?? const SizedBox.shrink(),
                ),
              ),
            ),
            home: const _AppRoot(),
          );
        },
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
