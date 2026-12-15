import 'package:flutter/material.dart';

import '../../core/theme.dart';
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
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        backgroundColor: kBg,
        appBar: AppBar(
          backgroundColor: kBlueDeep,
          foregroundColor: Colors.white,
          title: const Text(
            'الكباتن',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            indicatorColor: kMint,
            isScrollable: true,
            tabs: [
              Tab(text: 'الدرجات'),
              Tab(text: 'البونص'),
              Tab(text: 'الشيفتات'),
              Tab(text: 'الحسابات'),
              Tab(text: 'اعتماد الحسابات'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            DriverScoresTab(),
            DriverBonusTab(),
            DriverShiftsTab(),
            DriverEarningsTab(),
            DriverReviewsTab(),
          ],
        ),
      ),
    );
  }
}
