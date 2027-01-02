import '../merchant_riders_page.dart';
import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../state.dart';
import 'driver_bonus_tab.dart';
import 'driver_earnings_tab.dart';
import 'driver_scores_tab.dart';
import 'driver_shifts_tab.dart';
import 'driver_reviews_tab.dart';

/// One place for everything about the drivers: their score and batch, the
/// bonus rules, their shifts and their money.
class DriversHubPage extends StatelessWidget {
  const DriversHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Each part of the hub is its own permission, so a staff account can be
    // given the shifts without the money.
    final state = MerchantState.instance;
    final parts = <(String, String, Widget)>[
      if (state.can('drivers.scores'))
        ('drivers.scores', 'الدرجات', const DriverScoresTab()),
      if (state.can('drivers.bonus'))
        ('drivers.bonus', 'البونص', const DriverBonusTab()),
      if (state.can('drivers.shifts'))
        ('drivers.shifts', 'الشيفتات', const DriverShiftsTab()),
      if (state.can('drivers.money'))
        ('drivers.money', 'الحسابات', const DriverEarningsTab()),
      if (state.can('drivers.money'))
        ('drivers.reviews', 'اعتماد الحسابات', const DriverReviewsTab()),
    ];
    if (parts.isEmpty) {
      return const Scaffold(
        backgroundColor: kBg,
        body: Center(
          child: Text('مفيش حاجة متاحة للحساب ده في قسم الكباتن.',
              style: TextStyle(fontSize: 13, color: kMuted)),
        ),
      );
    }
    return DefaultTabController(
      length: parts.length,
      child: Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(
          backgroundColor: kBlueDeep,
          foregroundColor: Colors.white,
          title: const Text(
            'الكباتن',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
          actions: [
            // تتبع الكباتن: خريطة صغيرة فوق وقايمة كاملة بالأوردر والحالة
            // والتقييم — شكل ٦ اللي المستخدم اختاره.
            IconButton(
              tooltip: 'تتبع الكباتن',
              icon: const Icon(Icons.my_location_rounded),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const MerchantRidersPage()),
              ),
            ),
          ],
          bottom: TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            indicatorColor: kMint,
            isScrollable: true,
            tabs: [for (final part in parts) Tab(text: part.$2)],
          ),
        ),
        body: TabBarView(
          children: [for (final part in parts) part.$3],
        ),
      ),
    );
  }
}
