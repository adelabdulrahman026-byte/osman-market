import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'delivery_auth_page.dart';
import 'delivery_dashboard_page.dart';
import 'state.dart';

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
      title: 'عثمان ماركت — كابتن',
      theme: buildAppTheme(isMerchant: true),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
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
    DeliveryState.instance.boot();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DeliveryState.instance,
      builder: (_, __) => DeliveryState.instance.authReady
          ? const DeliveryDashboard()
          : const DeliveryAuthPage(),
    );
  }
}
