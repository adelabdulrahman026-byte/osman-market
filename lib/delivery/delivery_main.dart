import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/force_update_gate.dart';
import 'delivery_auth_page.dart';
import 'delivery_dashboard_page.dart';
import 'driver_pending_page.dart';
import 'safety/safety_service.dart';
import 'safety/speed_nudge.dart';
import 'state.dart';

/// Root navigator. The safety check-in has to be able to cover whatever screen
/// the driver is on, so it is pushed here rather than from a page.
final GlobalKey<NavigatorState> deliveryNavigatorKey =
    GlobalKey<NavigatorState>();

/// Delivery app entry: `flutter build --dart-define=DELIVERY=true`.
class DeliveryApp extends StatefulWidget {
  const DeliveryApp({super.key});

  @override
  State<DeliveryApp> createState() => _DeliveryAppState();
}

class _DeliveryAppState extends State<DeliveryApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: deliveryNavigatorKey,
      title: 'عثمان ماركت — كابتن',
      theme: buildAppTheme(isMerchant: true),
      builder: (context, child) => ForceUpdateGate(
        app: 'delivery',
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
      routes: {
        '/': (context) => const DeliveryHome(),
      },
    );
  }
}

class DeliveryHome extends StatefulWidget {
  const DeliveryHome({super.key});

  @override
  State<DeliveryHome> createState() => _DeliveryHomeState();
}

class _DeliveryHomeState extends State<DeliveryHome> {
  @override
  void initState() {
    super.initState();
    DriverSafetyService.instance.attachNavigator(deliveryNavigatorKey);
    SpeedNudge.instance.attachNavigator(deliveryNavigatorKey);
    unawaited(DriverSafetyService.instance.init());
    DeliveryState.instance.boot();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DeliveryState.instance,
      builder: (_, __) {
        final state = DeliveryState.instance;
        if (!state.authReady) return const DeliveryAuthPage();
        // A captain the store has not activated does not get the dashboard at
        // all: he gets the waiting screen, and the work gate stays shut.
        if (state.pendingApproval) return const DriverPendingPage();
        return const DeliveryDashboard();
      },
    );
  }
}
