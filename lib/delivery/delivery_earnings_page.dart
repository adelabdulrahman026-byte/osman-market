import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'delivery_bottom_bar.dart';

/// Panels 7, 8 and 9 on the approved board: the same earnings screen in the
/// three cash states the `driver_earnings.cash_state` column allows.
///
/// The card changes with the state and never ahead of it:
///   in_hand        the cash is with him, and the button hands it to the branch
///   waiting_branch he says he handed it over; the branch has not confirmed
///   confirmed      the branch confirmed it, and nothing is owed any more
class DeliveryEarningsPage extends StatelessWidget {
  const DeliveryEarningsPage({
    super.key,
    required this.driverName,
    required this.branchName,
    required this.todayTotal,
    required this.last7Total,
    required this.bars,
    required this.cashState,
    required this.cashTotal,
    required this.cashDeliveries,
    this.lastDeliveryWhen = '',
    this.lastDeliveryAmount = 0,
    this.handedAtLabel = '',
    this.confirmedAtLabel = '',
    this.settlements = const [],
    this.onHandCash,
    this.onAllSettlements,
    this.onAccount,
    this.onTrips,
  });

  final String driverName;
  final String branchName;
  final double todayTotal;
  final double last7Total;

  /// Seven values, oldest first, for the week chart. The last one is today.
  final List<double> bars;

  /// 'in_hand', 'waiting_branch' or 'confirmed'.
  final String cashState;
  final double cashTotal;
  final int cashDeliveries;
  final String lastDeliveryWhen;
  final double lastDeliveryAmount;
  final String handedAtLabel;
  final String confirmedAtLabel;
  final List<CashSettlement> settlements;

  final VoidCallback? onHandCash;
  final VoidCallback? onAllSettlements;
  final VoidCallback? onAccount;
  final VoidCallback? onTrips;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              children: [
                _header(),
                const SizedBox(height: 16),
                _weekCard(),
                const SizedBox(height: 14),
                _cashCard(),
                const SizedBox(height: 18),
                _settlementsHeader(),
                const SizedBox(height: 10),
                for (final s in settlements) ...[
                  _settlementRow(s),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 6),
                const Center(
                  child: Text('كل تسليم بيتسجل باسمك، والفرع بياكده',
                      style: TextStyle(
                          color: kMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500)),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          _bottomBar(context),
        ]),
      ),
    );
  }

  Widget _header() => Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Text('الأرباح',
              style: TextStyle(
                  color: kInk, fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('$driverName • $branchName',
              style: const TextStyle(
                  color: kMuted, fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      );

  Widget _weekCard() => Container(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
                color: Color(0x10101828),
                blurRadius: 22,
                offset: Offset(0, 10))
          ],
        ),
        child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('آخر 7 أيام',
                  style: TextStyle(
                      color: kMuted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(bars.isEmpty ? '—' : '${_money(last7Total)} ج.م',
                  style: const TextStyle(
                      color: kInk, fontSize: 22, fontWeight: FontWeight.w800)),
            ]),
            const Spacer(),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('أرباح اليوم',
                  style: TextStyle(
                      color: kMuted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              // A captain who has finished deliveries and sees a flat zero reads
              // it as a fault, so an empty day says what it is in words. The
              // number still shows the moment there is one.
              if (todayTotal == 0 && last7Total == 0)
                const Text('مفيش أرباح متسجلة لحد دلوقتي',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                        color: kInkSoft,
                        fontSize: 14,
                        height: 1.5,
                        fontWeight: FontWeight.w700))
              else
                Text('${_money(todayTotal)} ج.م',
                    style: const TextStyle(
                        color: kInk, fontSize: 30, fontWeight: FontWeight.w800)),
            ]),
          ]),
          const SizedBox(height: 12),
          if (bars.isEmpty)
            Container(
              height: 76,
              alignment: Alignment.center,
              child: const Text('لسه مفيش بيانات لأسبوع كامل',
                  style: TextStyle(
                      color: kMuted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600)),
            )
          else
            _bars(),
        ]),
      );

  Widget _bars() {
    const labels = ['الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد', 'الاتنين'];
    final values = bars.isEmpty ? List<double>.filled(7, 0) : bars;
    final top = values.fold<double>(1, (a, b) => b > a ? b : a);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < values.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Column(children: [
              Container(
                height: 6 + 62 * (values[i] / top),
                decoration: BoxDecoration(
                  color: i == values.length - 1
                      ? kBlue
                      : const Color(0xFFD8E1F7),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 6),
              Text(i < labels.length ? labels[i] : '',
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  style: TextStyle(
                      color: i == values.length - 1 ? kBlue : kMuted,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600)),
            ]),
          ),
        ],
      ],
    );
  }

  Widget _cashCard() {
    final waiting = cashState == 'waiting_branch';
    final confirmed = cashState == 'confirmed';
    final bg = confirmed
        ? const Color(0xFFE4F6EC)
        : waiting
            ? const Color(0xFFFCF0DA)
            : const Color(0xFF101A2E);
    final titleColor = confirmed
        ? const Color(0xFF0B6B4F)
        : waiting
            ? const Color(0xFF8A5A12)
            : const Color(0xFF9FB0CE);
    final bigColor = confirmed
        ? const Color(0xFF0B6B4F)
        : waiting
            ? kInk
            : Colors.white;
    final subColor = confirmed
        ? const Color(0xFF2E7A61)
        : waiting
            ? const Color(0xFF7A5A28)
            : const Color(0xFFC3CDE0);
    final ruleColor = confirmed
        ? const Color(0xFFBFE3D2)
        : waiting
            ? const Color(0xFFE8D3AC)
            : const Color(0xFF2A3B58);

    final title = confirmed
        ? 'كاش في إيدك'
        : waiting
            ? 'مستني تأكيد الفرع'
            : 'كاش في إيدك';
    final sub = confirmed
        ? (confirmedAtLabel.isEmpty
            ? 'الفرع أكد استلام الكاش'
            : '$confirmedAtLabel')
        : waiting
            ? (handedAtLabel.isEmpty
                ? 'سجلت إنك سلمت الكاش'
                : 'سجلت إنك سلمت الكاش $handedAtLabel')
            : 'من $cashDeliveries توصيلات دفع كاش النهاردة';
    final foot = confirmed
        ? 'مفيش حاجة عليك في الكاش ده'
        : waiting
            ? 'الفرع بايدك الاستلام. والشاشة بتتحدث لوحدها'
            : '';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14101828), blurRadius: 22, offset: Offset(0, 10))
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          if (confirmed || waiting)
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                  color: confirmed
                      ? const Color(0xFFCDEEDD)
                      : const Color(0xFFF7E3BE),
                  shape: BoxShape.circle),
              child: Icon(
                  confirmed
                      ? Icons.check_rounded
                      : Icons.schedule_rounded,
                  size: 19,
                  color: confirmed
                      ? const Color(0xFF0B6B4F)
                      : const Color(0xFF8A5A12)),
            )
          else
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                  color: const Color(0xFF2A2110),
                  borderRadius: BorderRadius.circular(14)),
              child: const Text('مستني تسليم الفرع',
                  style: TextStyle(
                      color: Color(0xFFE2B457),
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700)),
            ),
          const Spacer(),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(title,
                style: TextStyle(
                    color: titleColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text('${_money(cashTotal)} ج.م',
                style: TextStyle(
                    color: bigColor,
                    fontSize: 30,
                    fontWeight: FontWeight.w800)),
          ]),
        ]),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: Text(sub,
              textAlign: TextAlign.right,
              style: TextStyle(
                  color: subColor, fontSize: 13, fontWeight: FontWeight.w600)),
        ),
        const SizedBox(height: 12),
        Container(height: 1, color: ruleColor),
        const SizedBox(height: 10),
        Row(children: [
          Text('آخر تسليم',
              style: TextStyle(
                  color: subColor, fontSize: 12, fontWeight: FontWeight.w600)),
          const Spacer(),
          Text(
              lastDeliveryWhen.isEmpty
                  ? '—'
                  : '$lastDeliveryWhen • ${_money(lastDeliveryAmount)} ج.م',
              style: TextStyle(
                  color: confirmed ? const Color(0xFF0B6B4F) : subColor,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700)),
        ]),
        if (foot.isNotEmpty) ...[
          const SizedBox(height: 12),
          Center(
            child: Text(foot,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: confirmed
                        ? const Color(0xFF0B6B4F)
                        : const Color(0xFF8A5A12),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700)),
          ),
        ],
        if (!confirmed && !waiting) ...[
          const SizedBox(height: 14),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: onHandCash,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: kInk,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text('سلّمت الكاش للفرع',
                  style: TextStyle(
                      fontSize: 15.5, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _settlementsHeader() => Row(children: [
        const Text('تسليمات الكاش',
            style: TextStyle(
                color: kInk, fontSize: 16, fontWeight: FontWeight.w800)),
        const Spacer(),
        InkWell(
          onTap: onAllSettlements,
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('الكل',
                  style: TextStyle(
                      color: kBlue,
                      fontSize: 13,
                      fontWeight: FontWeight.w700)),
              Icon(Icons.chevron_left_rounded, color: kBlue, size: 18),
            ]),
          ),
        ),
      ]);

  Widget _settlementRow(CashSettlement s) {
    final waiting = s.state == 'waiting_branch';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: waiting ? const Color(0xFFFCF0DA) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0D101828), blurRadius: 14, offset: Offset(0, 6))
        ],
      ),
      child: Row(children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
              color: waiting
                  ? const Color(0xFFF7E3BE)
                  : const Color(0xFFDDF4E8),
              shape: BoxShape.circle),
          child: Icon(waiting ? Icons.schedule_rounded : Icons.check_rounded,
              size: 18,
              color: waiting
                  ? const Color(0xFF8A5A12)
                  : const Color(0xFF0B6B4F)),
        ),
        const SizedBox(width: 10),
        Text('${_money(s.amount)} ج.م',
            style: const TextStyle(
                color: kInk, fontSize: 16, fontWeight: FontWeight.w800)),
        const Spacer(),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(s.when,
              style: const TextStyle(
                  color: kInk, fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(s.label,
              style: TextStyle(
                  color: waiting ? const Color(0xFF8A5A12) : kMuted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600)),
        ]),
      ]),
    );
  }

  Widget _bottomBar(BuildContext context) =>
      const DeliveryBottomBar(current: DeliveryTab.earnings);

  Widget _tab(String label, IconData icon, bool active, VoidCallback? onTap) =>
      Expanded(
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(icon, size: 22, color: active ? kBlue : kMuted),
              const SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                      color: active ? kBlue : kMuted,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700)),
            ]),
          ),
        ),
      );

  static String _money(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
}

class CashSettlement {
  const CashSettlement({
    required this.when,
    required this.amount,
    required this.label,
    this.state = 'confirmed',
  });

  final String when;
  final double amount;
  final String label;

  /// 'confirmed' or 'waiting_branch'.
  final String state;
}
