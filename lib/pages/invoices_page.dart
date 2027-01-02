import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../merchant/invoice_doc.dart';
import '../models.dart';
import '../state/app_scope.dart';

/// «سجل فواتير» في تطبيق العميل: كل طلب بفاتورته، والضغط على أي طلب بيفتح
/// الفاتورة نفسها — نفس ورقة المحل اللي بتتطبع، عليها سطر «حفاظاً على البيئة»،
/// وتنزيل PDF من نفس الشاشة.
class InvoicesPage extends StatelessWidget {
  const InvoicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final orders = [...state.orders]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2A6B),
        foregroundColor: Colors.white,
        title: Text(
          tr('invoices.title'),
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w800, fontSize: 17),
        ),
      ),
      body: orders.isEmpty
          ? _empty(context)
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
              itemCount: orders.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4, right: 4, left: 4),
                    child: Text(
                      tr('invoices.sub'),
                      style: const TextStyle(
                          fontSize: 12.5, color: Color(0xFF6B7280), height: 1.5),
                    ),
                  );
                }
                return _card(context, orders[index - 1]);
              },
            ),
    );
  }

  Widget _empty(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt_long_rounded,
                size: 64, color: Color(0xFF9AA3B2)),
            const SizedBox(height: 14),
            Text(
              tr('invoices.empty'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w700, height: 1.6),
            ),
            const SizedBox(height: 8),
            Text(
              tr('invoices.emptySub'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 12.5, color: Color(0xFF6B7280), height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context, Order order) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => InvoiceDocPage(order: order, customer: true),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      order.code,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ),
                  Text(
                    egp(order.total),
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0B2A6B)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text(
                    shortDate(order.createdAt),
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _statusText(order.status),
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF6B7280)),
                  ),
                  const Spacer(),
                  Text(
                    tr('invoices.open'),
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1D6FE0)),
                  ),
                  const Icon(Icons.chevron_left_rounded,
                      size: 18, color: Color(0xFF1D6FE0)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _statusText(OrderStatus status) => switch (status) {
        OrderStatus.awaitingPayment => tr('status.awaitingPayment'),
        OrderStatus.awaitingMerchant => tr('status.awaitingMerchant'),
        OrderStatus.confirmed => tr('status.confirmed'),
        OrderStatus.preparing => tr('status.preparing'),
        OrderStatus.onTheWay => tr('status.onTheWay'),
        OrderStatus.delivered => tr('status.delivered'),
        OrderStatus.cancelled => tr('status.cancelled'),
      };
}
