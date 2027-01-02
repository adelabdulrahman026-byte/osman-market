import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/theme.dart';
import 'delivery_account_page.dart';
import 'delivery_earnings_page.dart';
import 'state.dart';

/// The three places the bar can take him.
enum DeliveryTab { trips, earnings, account }

/// The one place the bar's destinations are decided.
///
/// Every screen used to carry its own copy of this bar with its own callbacks,
/// and a page that was pushed without them drew a bar whose buttons did nothing.
/// There is no callback parameter any more, so that cannot happen: a page that
/// shows the bar gets a bar that works.
class DeliveryNav {
  const DeliveryNav._();

  static void go(BuildContext context, DeliveryTab tab) {
    final nav = Navigator.of(context);
    final s = DeliveryState.instance;
    switch (tab) {
      case DeliveryTab.trips:
        // The map is the root: going there means coming back down to it, so
        // «رجوع» from anywhere lands on the trip he is actually on.
        nav.popUntil((r) => r.isFirst);
        return;
      case DeliveryTab.account:
        // The page shows live state, so the read has to happen when he opens
        // it; nothing else refreshes while he sits on this tab.
        unawaited(s.refresh());
        nav.push(MaterialPageRoute(
          builder: (_) => DeliveryAccountPage(
            name: s.driverName,
            phone: s.supportPhone,
            score: s.score,
            onCallSupport: s.supportPhone.isEmpty
                ? null
                : () => launchUrl(Uri.parse('tel:${s.supportPhone}'),
                    mode: LaunchMode.externalApplication),
          ),
        ));
      case DeliveryTab.earnings:
        nav.push(MaterialPageRoute(builder: (ctx) => earningsPage(s, ctx)));
    }
  }

  /// The earnings screen built from live state, so the bar and every caller
  /// agree on the numbers.
  static Widget earningsPage(DeliveryState s, BuildContext context) {
    final waiting = s.earningsWaitingBranch > 0;
    final inHand = s.earningsInHand > 0;
    final state = waiting
        ? 'waiting_branch'
        : inHand
            ? 'in_hand'
            : 'confirmed';
    final cash = waiting
        ? s.earningsWaitingBranch
        : inHand
            ? s.earningsInHand
            : 0.0;
    return DeliveryEarningsPage(
      driverName: s.driverName,
      branchName: '',
      todayTotal: s.todayEarnings,
      last7Total: s.earningsWeekTotal,
      bars: s.earningsWeek,
      cashState: state,
      cashTotal: cash,
      cashDeliveries: s.mine
          .where((j) => j.paymentMethod == 'cash' && j.deliveredAt != null)
          .length,
      // The button that says he handed the cash to the branch. It used to have
      // no handler at all, so pressing it did nothing and the branch had
      // nothing to confirm.
      onHandCash: () async {
        final error = await s.handCashToBranch();
        if (!context.mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text(error ?? 'اتسجل إنك سلمت الكاش للفرع ✅'),
          ));
      },
    );
  }
}

/// The bottom bar, identical on the map, the account page and the earnings page.
class DeliveryBottomBar extends StatelessWidget {
  const DeliveryBottomBar({super.key, required this.current});

  final DeliveryTab current;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          EdgeInsets.only(bottom: MediaQuery.viewPaddingOf(context).bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: kLine)),
      ),
      child: Row(children: [
        _tab(
            context, 'حساب', Icons.person_outline_rounded, DeliveryTab.account),
        _tab(context, 'الأرباح', Icons.account_balance_wallet_outlined,
            DeliveryTab.earnings),
        _tab(context, 'التوصيلات', Icons.route_outlined, DeliveryTab.trips),
      ]),
    );
  }

  Widget _tab(
      BuildContext context, String label, IconData icon, DeliveryTab tab) {
    final active = tab == current;
    return Expanded(
      child: InkWell(
        onTap: () => DeliveryNav.go(context, tab),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 21, color: active ? kBlue : kMuted),
            const SizedBox(height: 3),
            Text(label,
                style: TextStyle(
                    fontFamily: 'Tajawal',
                    color: active ? kBlue : kMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }
}
