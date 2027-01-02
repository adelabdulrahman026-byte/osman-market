import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models.dart';
import '../services/supabase_service.dart';
import 'invoice_doc.dart';
import 'invoice_settings.dart';
import 'pdf_share.dart';
import 'state.dart';

/// شيفت الكاشير.
///
/// الكاشير بيفتح الشيفت بنقدية أولية بيده. لو أكّد طلب ومفيش شيفت مفتوح،
/// التطبيق بيفتح واحد لوحده بنقدية صفرية وبيقول له إنه عمل كده. التقفيل
/// دايماً بزر الكاشير، وبيطلع ورقة تقفيل شيفت فيها النقدية المعدودة
/// والمورّدة والفرق.
class StoreShift {
  const StoreShift({
    required this.id,
    required this.cashierId,
    required this.cashierName,
    required this.openedAt,
    this.closedAt,
    this.openingCash = 0,
    this.countedCash,
    this.handedCash,
    this.note = '',
  });

  final String id;
  final String cashierId;
  final String cashierName;
  final DateTime openedAt;
  final DateTime? closedAt;
  final double openingCash;
  final double? countedCash;
  final double? handedCash;
  final String note;

  bool get isOpen => closedAt == null;

  factory StoreShift.fromRow(Map<String, dynamic> row) => StoreShift(
        id: row['id']?.toString() ?? '',
        cashierId: row['cashier_id']?.toString() ?? '',
        cashierName: row['cashier_name']?.toString() ?? '',
        openedAt: DateTime.tryParse(row['opened_at']?.toString() ?? '') ??
            DateTime.now(),
        closedAt: row['closed_at'] == null
            ? null
            : DateTime.tryParse(row['closed_at'].toString()),
        openingCash: (row['opening_cash'] as num?)?.toDouble() ?? 0,
        countedCash: (row['counted_cash'] as num?)?.toDouble(),
        handedCash: (row['handed_cash'] as num?)?.toDouble(),
        note: row['note']?.toString() ?? '',
      );
}

/// الشيفت المفتوح دلوقتي، وكل الشيفتات اللي قبله.
class ShiftStore extends ChangeNotifier {
  ShiftStore._();

  static final ShiftStore instance = ShiftStore._();

  List<StoreShift> shifts = [];
  bool ready = false;
  String? error;

  StoreShift? get openShift {
    for (final shift in shifts) {
      if (shift.isOpen) return shift;
    }
    return null;
  }

  Future<void> refresh() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    final rows = await supabase.select(
      'store_shifts',
      columns: 'id,cashier_id,opened_at,closed_at,opening_cash,counted_cash,'
          'handed_cash,note',
      orderBy: 'opened_at',
      ascending: false,
      limit: 60,
    );
    shifts = [for (final row in rows) StoreShift.fromRow(row)];
    ready = true;
    error = null;
    notifyListeners();
  }

  /// يفتح شيفت جديد بالنقدية اللي في الدرج. بيرجع رسالة خطأ أو null.
  Future<String?> open(double openingCash) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return 'مفيش اتصال بالسيرفر';
    final inserted = await supabase.insert('store_shifts', {
      'opening_cash': openingCash,
    });
    if (!inserted) {
      return 'مقدرناش نفتح الشيفت — ${supabase.lastError ?? 'جرّب تاني'}';
    }
    await refresh();
    return null;
  }

  /// يقفل الشيفت: النقدية المعدودة واللي اتورّد للخزنة.
  Future<String?> closeShift(
    StoreShift shift, {
    required double countedCash,
    required double handedCash,
    String note = '',
  }) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return 'مفيش اتصال بالسيرفر';
    final ok = await supabase.update(
      'store_shifts',
      {
        'closed_at': DateTime.now().toUtc().toIso8601String(),
        'counted_cash': countedCash,
        'handed_cash': handedCash,
        if (note.trim().isNotEmpty) 'note': note.trim(),
      },
      eqColumn: 'id',
      eqValue: shift.id,
    );
    if (!ok) {
      return 'مقدرناش نقفل الشيفت — ${supabase.lastError ?? 'جرّب تاني'}';
    }
    await refresh();
    return null;
  }
}

/// أرقام الشيفت اللي بتتحسب من الطلبات المسجلة عليه.
class ShiftTotals {
  ShiftTotals(this.shift, List<Order> orders) {
    for (final order in orders) {
      if (order.shiftId != shift.id) continue;
      if (order.status == OrderStatus.cancelled) continue;
      count += 1;
      total += order.total;
      if (order.paymentMethod == PaymentMethod.cash) {
        cash += order.total;
      } else {
        other += order.total;
      }
    }
  }

  final StoreShift shift;
  int count = 0;
  double total = 0;
  double cash = 0;
  double other = 0;

  /// النقدية اللي المفروض تكون في الدرج: اللي بدأ بيه + الكاش اللي دخل.
  double get expectedCash => shift.openingCash + cash;
}

/// شاشة الشيفت: فتح، ملخص، وتقفيل بورقة.
class StoreShiftPage extends StatefulWidget {
  const StoreShiftPage({super.key});

  @override
  State<StoreShiftPage> createState() => _StoreShiftPageState();
}

class _StoreShiftPageState extends State<StoreShiftPage> {
  final TextEditingController _opening = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    ShiftStore.instance.refresh();
  }

  @override
  void dispose() {
    _opening.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final cash = double.tryParse(normalizeDigits(_opening.text.trim())) ?? 0;
    setState(() => _busy = true);
    final error = await ShiftStore.instance.open(cash);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    _opening.clear();
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('الشيفت اتفتح — يلا نبيع')));
  }

  Future<void> _close(StoreShift shift, ShiftTotals totals) async {
    final result = await showModalBottomSheet<_CloseResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CloseShiftSheet(totals: totals),
    );
    if (result == null || !mounted) return;
    setState(() => _busy = true);
    final error = await ShiftStore.instance.closeShift(
      shift,
      countedCash: result.counted,
      handedCash: result.handed,
      note: result.note,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    final closed = StoreShift(
      id: shift.id,
      cashierId: shift.cashierId,
      cashierName: shift.cashierName,
      openedAt: shift.openedAt,
      closedAt: DateTime.now(),
      openingCash: shift.openingCash,
      countedCash: result.counted,
      handedCash: result.handed,
      note: result.note,
    );
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => ShiftCloseDocPage(
            shift: closed, totals: ShiftTotals(closed, MerchantState.instance.orders))));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text('الشيفت',
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
      ),
      body: AnimatedBuilder(
        animation: Listenable.merge([ShiftStore.instance, MerchantState.instance]),
        builder: (context, _) {
          final store = ShiftStore.instance;
          if (!store.ready) {
            return const Center(child: CircularProgressIndicator());
          }
          final shift = store.openShift;
          if (shift == null) return _openForm();
          final totals = ShiftTotals(shift, MerchantState.instance.orders);
          return _openSummary(shift, totals);
        },
      ),
    );
  }

  Widget _openForm() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('افتح شيفت',
                  style:
                      TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              const Text(
                'اكتب النقدية اللي في الدرج دلوقتي (الفلوس اللي بدأت بيها). '
                'الشيفت بيتقفل بورقة فيها المعدود والمورّد والفرق.',
                style: TextStyle(fontSize: 12.5, height: 1.7, color: kMuted),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _opening,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'النقدية الافتتاحية (ج.م)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: _busy ? null : _open,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('افتح الشيفت'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _openSummary(StoreShift shift, ShiftTotals totals) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                const Icon(Icons.schedule_rounded, color: kMint),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('شيفت مفتوح من ${clockTime(shift.openedAt)}',
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w900)),
                ),
                Text(shortDate(shift.openedAt),
                    style: const TextStyle(fontSize: 12, color: kMuted)),
              ]),
              const SizedBox(height: 14),
              _row('النقدية الافتتاحية', totals.shift.openingCash),
              _row('طلبات على الشيفت', totals.count.toDouble(), plain: true),
              _row('مبيعات كاش', totals.cash),
              _row('مبيعات كارت/محفظة', totals.other),
              const Divider(height: 22),
              _row('إجمالي المبيعات', totals.total, bold: true),
              _row('المفروض في الدرج', totals.expectedCash, bold: true),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _close(shift, totals),
                  icon: const Icon(Icons.lock_rounded),
                  label: const Text('تقفيل الشيفت'),
                  style: FilledButton.styleFrom(backgroundColor: kRose),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String label, double value, {bool bold = false, bool plain = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Text(label,
            style: TextStyle(
                fontSize: 13,
                color: bold ? kInk : kMuted,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w500)),
        const Spacer(),
        Text(plain ? value.toStringAsFixed(0) : egp(value),
            style: TextStyle(
                fontSize: bold ? 16 : 13.5,
                fontWeight: bold ? FontWeight.w900 : FontWeight.w700)),
      ]),
    );
  }
}

class _CloseResult {
  const _CloseResult(this.counted, this.handed, this.note);
  final double counted;
  final double handed;
  final String note;
}

class _CloseShiftSheet extends StatefulWidget {
  const _CloseShiftSheet({required this.totals});

  final ShiftTotals totals;

  @override
  State<_CloseShiftSheet> createState() => _CloseShiftSheetState();
}

class _CloseShiftSheetState extends State<_CloseShiftSheet> {
  final TextEditingController _counted = TextEditingController();
  final TextEditingController _handed = TextEditingController();
  final TextEditingController _note = TextEditingController();

  @override
  void dispose() {
    _counted.dispose();
    _handed.dispose();
    _note.dispose();
    super.dispose();
  }

  double _value(TextEditingController c) =>
      double.tryParse(normalizeDigits(c.text.trim())) ?? 0;

  @override
  Widget build(BuildContext context) {
    final expected = widget.totals.expectedCash;
    final counted = _value(_counted);
    final diff = counted - expected;
    return Container(
      padding: EdgeInsets.only(
          left: 16, right: 16, top: 16, bottom: 16 + MediaQuery.of(context).viewInsets.bottom),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('تقفيل الشيفت',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text('المفروض في الدرج ${egp(expected)}',
                style: const TextStyle(fontSize: 12.5, color: kMuted)),
            const SizedBox(height: 14),
            TextField(
              controller: _counted,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'النقدية المعدودة (ج.م)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _handed,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'المورّد للخزنة (ج.م)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              decoration: const InputDecoration(
                labelText: 'ملاحظات (اختياري)',
                border: OutlineInputBorder(),
              ),
            ),
            if (_counted.text.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: diff == 0
                      ? const Color(0xFFE8F6EE)
                      : const Color(0xFFFDECEC),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(children: [
                  Icon(
                      diff == 0
                          ? Icons.check_circle_rounded
                          : Icons.error_outline_rounded,
                      color: diff == 0 ? kMint : kRose,
                      size: 20),
                  const SizedBox(width: 8),
                  Text(
                    diff == 0
                        ? 'الدرج مظبوط — مفيش فرق'
                        : 'فرق ${egp(diff.abs())} ${diff > 0 ? 'زيادة' : 'نقص'}',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: diff == 0 ? kMint : kRose),
                  ),
                ]),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: _counted.text.trim().isEmpty
                    ? null
                    : () => Navigator.of(context).pop(_CloseResult(
                          _value(_counted),
                          _value(_handed),
                          _note.text.trim(),
                        )),
                child: const Text('اقفل واطلع ورقة التقفيل'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ورقة تقفيل الشيفت: نفس شكل الفاتورة، رول ٨٠ مم، وبتنزل PDF.
class ShiftCloseDocPage extends StatefulWidget {
  const ShiftCloseDocPage(
      {super.key, required this.shift, required this.totals});

  final StoreShift shift;
  final ShiftTotals totals;

  @override
  State<ShiftCloseDocPage> createState() => _ShiftCloseDocPageState();
}

class _ShiftCloseDocPageState extends State<ShiftCloseDocPage> {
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
            const SnackBar(content: Text('مقدرناش نجهّز ورقة التقفيل')));
        return;
      }
      final path = await sharePdfBytes(buildImagePdf([page], rollWidthPt: 226.77),
          'shift_${widget.shift.id}.pdf');
      messenger.showSnackBar(SnackBar(
          content: Text(path == null
              ? 'مقدرناش نفتح نافذة المشاركة'
              : 'ورقة التقفيل جاهزة — تقدر تحفظها PDF')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8EAEF),
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text('تقفيل الشيفت',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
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
              AspectRatio(
                aspectRatio: 640 / 1750,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                      color: Colors.white,
                      boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 10)]),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    alignment: Alignment.topCenter,
                    child: ShiftCloseSheet(
                        shift: widget.shift, totals: widget.totals),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: -6000,
            top: 0,
            child: RepaintBoundary(
              key: _key,
              child:
                  ShiftCloseSheet(shift: widget.shift, totals: widget.totals),
            ),
          ),
        ],
      ),
    );
  }
}

/// الورقة نفسها — ٦٤٠ بكسل = ٨٠ مم.
class ShiftCloseSheet extends StatelessWidget {
  const ShiftCloseSheet(
      {super.key, required this.shift, required this.totals});

  final StoreShift shift;
  final ShiftTotals totals;

  @override
  Widget build(BuildContext context) {
    final counted = shift.countedCash ?? 0;
    final handed = shift.handedCash ?? 0;
    final diff = counted - totals.expectedCash;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: 640,
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(22, 20, 22, 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Center(child: InvoiceLogo(size: 230)),
            const SizedBox(height: 6),
            const Center(
              child: Text('عثمان ماركت',
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 4),
            const Center(
              child: Text('ورقة تقفيل شيفت',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 12),
            const Divider(height: 2, thickness: 2, color: Colors.black),
            const SizedBox(height: 10),
            _line('التاريخ', shortDate(shift.openedAt)),
            _line('من', clockTime(shift.openedAt)),
            _line('إلى', clockTime(shift.closedAt ?? DateTime.now())),
            _line('الكاشير', shift.cashierName.isEmpty ? '—' : shift.cashierName),
            const SizedBox(height: 10),
            const Divider(height: 2, thickness: 1, color: Colors.black),
            const SizedBox(height: 10),
            _money('النقدية الافتتاحية', shift.openingCash),
            _money('مبيعات كاش', totals.cash),
            _money('مبيعات كارت/محفظة', totals.other),
            _money('إجمالي المبيعات', totals.total, bold: true),
            const SizedBox(height: 8),
            const Divider(height: 2, thickness: 1, color: Colors.black),
            const SizedBox(height: 8),
            _money('المفروض في الدرج', totals.expectedCash, bold: true),
            _money('المعدود', counted, bold: true),
            _money('المورّد للخزنة', handed),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
              decoration:
                  BoxDecoration(border: Border.all(color: Colors.black, width: 2)),
              child: Row(children: [
                Text(diff == 0 ? 'الفرق' : (diff > 0 ? 'زيادة' : 'نقص'),
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w900)),
                const Spacer(),
                Text(arDigits(diff.abs()),
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w900)),
                const SizedBox(width: 6),
                const Text('ج.م', style: TextStyle(fontSize: 18)),
              ]),
            ),
            if (shift.note.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Text('ملاحظات: ${shift.note}',
                  style: const TextStyle(fontSize: 17, height: 1.5)),
            ],
            const SizedBox(height: 14),
            Center(
              // باركود صالح مبني من وقت فتح الشيفت (سنة/شهر/يوم/ساعة/دقيقة
              // وثانية = ١٢ رقم) + رقم التحقق، عشان يتقرأ بأي ماسح.
              child: BarcodeBlock(
                  code: ean13FromBase(_stampCode(shift.openedAt)),
                  module: 3,
                  height: 90),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                  'شكراً لطلبك من عثمان ماركت\n'
                  'خدمة العملاء ${InvoiceText.instance.phoneText}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, height: 1.6)),
            ),
          ],
        ),
      ),
    );
  }

  static String _stampCode(DateTime at) {
    final t = at.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(t.year % 100)}${two(t.month)}${two(t.day)}'
        '${two(t.hour)}${two(t.minute)}${two(t.second)}';
  }

  Widget _line(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Text(label, style: const TextStyle(fontSize: 18)),
          const Spacer(),
          Text(value,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        ]),
      );

  Widget _money(String label, double value, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Text(label,
              style: TextStyle(
                  fontSize: bold ? 20 : 18,
                  fontWeight: bold ? FontWeight.w900 : FontWeight.w400)),
          const Spacer(),
          Text(arDigits(value),
              style: TextStyle(
                  fontSize: bold ? 20 : 18,
                  fontWeight: bold ? FontWeight.w900 : FontWeight.w700)),
        ]),
      );
}
