import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/force_update_gate.dart';
import 'merchant_auth_page.dart';
import 'merchant_dashboard_page.dart';
import 'state.dart';

class MerchantApp extends StatefulWidget {
  const MerchantApp({super.key});

  @override
  State<MerchantApp> createState() => _MerchantAppState();
}

class _MerchantAppState extends State<MerchantApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'عثمان ماركت — بائع',
      theme: buildAppTheme(isMerchant: true),
      builder: (context, child) => ForceUpdateGate(
        app: 'merchant',
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        ),
      ),
      routes: {
        '/': (context) => const MerchantHome(),
      },
    );
  }
}

class MerchantHome extends StatefulWidget {
  const MerchantHome({super.key});

  @override
  State<MerchantHome> createState() => _MerchantHomeState();
}

class _MerchantHomeState extends State<MerchantHome> {
  @override
  void initState() {
    super.initState();
    MerchantState.instance.boot();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: MerchantState.instance,
      builder: (_, __) => MerchantState.instance.authReady
          ? const MerchantDashboard()
          : const MerchantAuthPage(),
    );
  }
}
