import 'package:flutter/material.dart';

import '../core/format.dart';
import '../merchant/invoice_doc.dart';
import '../merchant/pdf_share.dart';
import 'state.dart';

/// فاتورة الكابتن داخل تطبيق التوصيل.
///
/// نسخة احتياطية من فاتورة الطلب معاه في الشاشة: نفس الورقة اللي في المحل،
/// بنفس الباركود والأرقام، عشان لو ورقة المحل ضاعت أو اتقطعت يقدر يوريها.
/// بتتبني من الطلب اللي في إيد الكابتن نفسه (DeliveryJob)، مش من نسخة تانية.
class DeliveryInvoicePage extends StatefulWidget {
  const DeliveryInvoicePage({super.key, required this.job});

  final DeliveryJob job;

  @override
  State<DeliveryInvoicePage> createState() => _DeliveryInvoicePageState();
}

class _DeliveryInvoicePageState extends State<DeliveryInvoicePage> {
  final GlobalKey _key = GlobalKey();
  bool _busy = false;

  Future<void> _download() async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final page = await captureSheet(_key, pixelRatio: 2.0);
      if (page == null) {
        messenger.showSnackBar(
            const SnackBar(content: Text('مقدرناش نجهّز الفاتورة')));
        return;
      }
      final job = widget.job;
      final name = 'invoice_${job.code}_${job.id}.pdf';
      final path = await sharePdfBytes(
          buildImagePdf([page], rollWidthPt: 226.77), name);
      messenger.showSnackBar(SnackBar(
          content: Text(path == null
              ? 'مقدرناش نفتح نافذة المشاركة'
              : 'فاتورتك جاهزة — تقدر تحفظها PDF')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8EAEF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2A6B),
        foregroundColor: Colors.white,
        title: Text('فاتورة ${widget.job.code}',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'تنزيل PDF',
            onPressed: _busy ? null : _download,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.download_rounded),
          ),
        ],
      ),
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 40),
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text('نسخة الكابتن — رول حراري',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
              ),
              AspectRatio(
                aspectRatio: 640 / 1750,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                      color: Colors.white,
                      boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 10)]),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    alignment: Alignment.topCenter,
                    child: DeliveryInvoiceSheet(job: widget.job),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: -6000,
            top: 0,
            child: RepaintBoundary(
                key: _key, child: DeliveryInvoiceSheet(job: widget.job)),
          ),
        ],
      ),
    );
  }
}

/// الورقة نفسها: ٦٤٠ بكسل عرض = ٨٠ مم عند ٢٠٣ dpi.
class DeliveryInvoiceSheet extends StatelessWidget {
  const DeliveryInvoiceSheet({super.key, required this.job});

  final DeliveryJob job;

  static const double width = 640;

  String get _addressLine {
    final a = job.address;
    final parts = <String>[
      if ((a['label'] ?? '').toString().trim().isNotEmpty)
        a['label'].toString().trim(),
      if ((a['line1'] ?? a['street'] ?? '').toString().trim().isNotEmpty)
        (a['line1'] ?? a['street']).toString().trim(),
      if ((a['area'] ?? a['zone'] ?? '').toString().trim().isNotEmpty)
        (a['area'] ?? a['zone']).toString().trim(),
    ];
    if (parts.isEmpty) {
      return job.zone.isEmpty ? '—' : job.zone;
    }
    return parts.join('، ');
  }

  String get _paymentLabel => switch (job.paymentMethod) {
        'cash' => 'كاش عند التسليم',
        'card' => 'مدفوع بالكارت',
        _ => job.paymentMethod,
      };

  @override
  Widget build(BuildContext context) {
    final total = job.total;
    final linesTotal = job.lines.fold<double>(
        0, (sum, line) => sum + line.price * line.quantity);
    final fees = total - linesTotal;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: width,
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Center(child: InvoiceLogo(size: 230)),
            const SizedBox(height: 6),
            Center(
              child: Text('عثمان ماركت',
                  style: const TextStyle(
                      fontSize: 34, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 2),
            Center(
              child: Text(
                  job.storeName.isEmpty ? 'أونلاين ماركت' : job.storeName,
                  style: const TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 12),
            const Divider(height: 2, thickness: 2, color: Colors.black),
            const SizedBox(height: 10),
            _line('رقم الطلب', job.code),
            _line('التاريخ', '${shortDate(job.createdAt)} — ${clockTime(job.createdAt)}'),
            _line('الكابتن', DeliveryState.instance.driverName.isEmpty ? '—' : DeliveryState.instance.driverName),
            const SizedBox(height: 8),
            const Divider(height: 2, thickness: 1, color: Colors.black),
            const SizedBox(height: 8),
            _line('العميل', job.customerName.isEmpty ? '—' : job.customerName),
            if (job.customerPhone.isNotEmpty) _line('الموبايل', job.customerPhone),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Text('العنوان: $_addressLine',
                  style: const TextStyle(fontSize: 18, height: 1.5)),
            ),
            const SizedBox(height: 10),
            const Divider(height: 2, thickness: 1, color: Colors.black),
            const SizedBox(height: 8),
            for (final line in job.lines) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Expanded(
                    child: Text(
                      '${line.name}${line.unit.isEmpty ? '' : ' (${line.unit})'}',
                      style: const TextStyle(fontSize: 18, height: 1.4),
                    ),
                  ),
                  Text('${arDigits(line.quantity)} × ${arDigits(line.price)}',
                      style: const TextStyle(fontSize: 18)),
                ]),
              ),
              if (line.barcode.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: BarcodeBlock(code: line.barcode, module: 2, height: 44),
                ),
            ],
            const SizedBox(height: 8),
            const Divider(height: 2, thickness: 1, color: Colors.black),
            const SizedBox(height: 8),
            _line('إجمالي الأصناف', arDigits(linesTotal)),
            if (fees.abs() > 0.009) _line('توصيل ورسوم', arDigits(fees)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              decoration:
                  BoxDecoration(border: Border.all(color: Colors.black, width: 2)),
              child: Row(children: [
                Text('الإجمالي',
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w900)),
                const Spacer(),
                Text(arDigits(total),
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w900)),
                const SizedBox(width: 6),
                const Text('ج.م', style: TextStyle(fontSize: 18)),
              ]),
            ),
            const SizedBox(height: 8),
            _line('طريقة الدفع', _paymentLabel),
            const SizedBox(height: 14),
            Center(
              child: Text('نسخة الكابتن — للتحقق عند التسليم',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                  'شكراً لطلبك من عثمان ماركت\n'
                  'خدمة العملاء 01093139047',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, height: 1.6)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Text(label, style: const TextStyle(fontSize: 18)),
          const Spacer(),
          Flexible(
            child: Text(value,
                textAlign: TextAlign.left,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
          ),
        ]),
      );
}

/// «سجل فواتير» في تطبيق التوصيل: فواتير كل التوصيلات اللي خلّصها.
class DeliveryInvoicesPage extends StatelessWidget {
  const DeliveryInvoicesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final jobs = [...DeliveryState.instance.mine]
      ..sort((a, b) => (b.deliveredAt ?? b.createdAt)
          .compareTo(a.deliveredAt ?? a.createdAt));

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2A6B),
        foregroundColor: Colors.white,
        title: const Text('سجل فواتير',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
      ),
      body: jobs.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Text(
                  'مفيش فواتير لسه — أول توصيل تخلّصه، فاتورته هتظهر هنا.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, height: 1.6),
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 28),
              itemCount: jobs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final job = jobs[index];
                return Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => DeliveryInvoicePage(job: job),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Row(children: [
                        const Icon(Icons.receipt_long_rounded,
                            color: Color(0xFF1D6FE0)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(job.code,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800)),
                              const SizedBox(height: 4),
                              Text(
                                  '${shortDate(job.deliveredAt ?? job.createdAt)} • ${job.customerName.isEmpty ? job.zone : job.customerName}',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF6B7280))),
                            ],
                          ),
                        ),
                        Text(egp(job.total),
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF0B2A6B))),
                        const Icon(Icons.chevron_left_rounded,
                            size: 18, color: Color(0xFF1D6FE0)),
                      ]),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
