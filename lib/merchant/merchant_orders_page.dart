import 'package:flutter/material.dart';

import '../core/format.dart';
import '../models.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import '../widgets/othman_logo.dart';
import 'merchant_order_detail_page.dart';
import 'state.dart';

class MerchantOrdersPage extends StatelessWidget {
  const MerchantOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = MerchantState.instance;

    return AnimatedBuilder(
      animation: state,
      builder: (_, __) => Scaffold(
        appBar: AppBar(
            leading: const Padding(
                padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
            title: const Text('الطلبات'),
            centerTitle: true),
        body: Column(
          children: [
            if (state.loadError != null)
              Container(
                width: double.infinity,
                color: kAmber.withValues(alpha: .15),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  children: [
                    const Icon(Icons.cloud_off_rounded,
                        size: 16, color: kAmber),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        state.loadError!,
                        style: const TextStyle(fontSize: 11.5, color: kInk),
                      ),
                    ),
                    TextButton(
                      onPressed: state.refresh,
                      child: const Text('إعادة المحاولة',
                          style: TextStyle(fontSize: 11.5)),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : state.activeOrders.isEmpty && state.orders.isEmpty
                      ? const Center(
                          child: EmptyState(
                            emoji: '📭',
                            title: 'لا يوجد طلبات جديدة',
                            body: 'إذا جاء طلب جديد هتوصلك تحديث فوراً.',
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          itemCount: state.orders.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) {
                            final o = state.orders[i];
                            return _OrderCard(
                              order: o,
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      MerchantOrderDetailPage(order: o),
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: kLine),
          boxShadow: kShadowSoft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'طلب ${order.code}',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w900, color: kInk),
                  ),
                ),
                StatusChip(label: order.status.label, color: kBlue),
              ],
            ),
            const SizedBox(height: 8),
            for (final line in order.lines.take(3))
              Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(children: [
                    ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                            width: 32,
                            height: 32,
                            child: ProductImage(
                                product: line.product, emojiFontSize: 18))),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text('${line.product.name} × ${line.quantity}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600)))
                  ])),
            if (order.lines.length > 3)
              Text('+ ${order.lines.length - 3} أصناف أخرى',
                  style: const TextStyle(color: kMuted, fontSize: 11)),
            const SizedBox(height: 8),
            Text('${order.address.receiver} • ${order.address.phone}',
                style: const TextStyle(color: kInkSoft, fontSize: 11)),
            const SizedBox(height: 5),
            Text(egp(order.total),
                style: const TextStyle(
                    fontWeight: FontWeight.w900, color: kBlue, fontSize: 17)),
            const SizedBox(height: 10),
            Text(
              'التوصيل: ${egp(order.deliveryFee)} • الخصم: -${egp(order.discount)}',
              style: const TextStyle(fontSize: 12, color: kMuted),
            ),
          ],
        ),
      ),
    );
  }
}
