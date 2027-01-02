import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models.dart';
import 'invoice_doc.dart';
import 'state.dart';

/// «سجل فواتير» — كل فاتورة طلبت من المحل، والشيفت والكاشير اللي خدوها.
///
/// اللي بيتعرض هو طلبات المحل نفسها (نفس مصدر شاشة الطلبات)، وكل صف بيفتح
/// فاتورته بنفس شكل C: نسخة الكابتن ونسخة المحل والرول الحراري.
class MerchantInvoiceLogPage extends StatefulWidget {
  const MerchantInvoiceLogPage({super.key});

  @override
  State<MerchantInvoiceLogPage> createState() => _MerchantInvoiceLogPageState();
}

class _MerchantInvoiceLogPageState extends State<MerchantInvoiceLogPage> {
  bool _loading = true;
  int _days = 30;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    await MerchantState.instance.refreshOrders(full: true);
    if (mounted) setState(() => _loading = false);
  }

  List<Order> get _rows {
    final from = DateTime.now().subtract(Duration(days: _days));
    final list = MerchantState.instance.orders
        .where((order) => order.createdAt.isAfter(from))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  String _when(DateTime at) {
    final local = at.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(local.day)}/${two(local.month)}/${local.year} — '
        '${two(local.hour)}:${two(local.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text('سجل فواتير',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        actions: [
          PopupMenuButton<int>(
            tooltip: 'المدة',
            icon: const Icon(Icons.date_range_rounded),
            initialValue: _days,
            onSelected: (value) => setState(() => _days = value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 1, child: Text('النهارده')),
              PopupMenuItem(value: 7, child: Text('آخر أسبوع')),
              PopupMenuItem(value: 30, child: Text('آخر شهر')),
              PopupMenuItem(value: 365, child: Text('آخر سنة')),
            ],
          ),
          IconButton(
            tooltip: 'تحديث',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _loading && rows.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 30),
                itemCount: rows.length + 1,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: kBlue.withValues(alpha: .08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        rows.isEmpty
                            ? 'مفيش فواتير في المدة دي.'
                            : '${rows.length} فاتورة — اضغط أي فاتورة تفتحها وتطبعها.',
                        style: const TextStyle(
                            fontSize: 12, color: kInk, height: 1.5),
                      ),
                    );
                  }
                  return _row(rows[index - 1]);
                },
              ),
            ),
    );
  }

  Widget _row(Order order) {
    final shift = order.shiftId.trim();
    final cashier = order.confirmedByName.trim().isNotEmpty
        ? order.confirmedByName.trim()
        : (order.confirmedBy.trim().isNotEmpty ? order.confirmedBy.trim() : '');
    final who = [
      if (shift.isNotEmpty) 'الشيفت: ${shift.substring(0, shift.length.clamp(0, 8))}',
      if (cashier.isNotEmpty) 'الكاشير: $cashier',
    ].join(' • ');
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => InvoiceDocPage(order: order)),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(order.code,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: kInk)),
                const SizedBox(width: 8),
                Text(_when(order.createdAt),
                    style: const TextStyle(fontSize: 11.5, color: kMuted)),
                const Spacer(),
                Text(egpMoney(order.total),
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: kBlue)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(order.customerDisplayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, color: kInk)),
                ),
                Text(order.status.label,
                    style: const TextStyle(fontSize: 11, color: kMuted)),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              who.isEmpty ? 'الشيفت والكاشير لسه مش متسجلين' : who,
              style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: who.isEmpty ? kMuted : kInkSoft),
            ),
          ],
        ),
      ),
    );
  }
}

/// جنيه بالشكل اللي الشاشات بتستخدمه، من غير ما نستورد حزمة كاملة.
String egpMoney(double value) {
  final whole = value == value.roundToDouble();
  final text = whole
      ? value.toInt().toString()
      : value.toStringAsFixed(2);
  return '$text ج.م';
}
