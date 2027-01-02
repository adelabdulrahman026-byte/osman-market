import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../models.dart';
import 'invoice_settings.dart';
import 'pdf_share.dart';

/// فاتورة الطلب — نسختين: نسخة الكابتن (من غير باركود) ونسخة المحل (باركود
/// كل صنف). الشكل اللي المستخدم اختاره: الباركود هو البطل، والورقة أبيض وأسود
/// للطباعة.
///
/// كل اللي على الورقة جاي من الطلب نفسه: العميل، العنوان، الأصناف، باركود كل
/// صنف من الكتالوج، والإجماليات. مفيش أي رقم محسوب هنا غير مجموع السطر
/// (السعر × الكمية) اللي بيتطابق مع إجمالي الطلب.

/// مقاس الورقة في التصميم. بيتصوّر بعد كده بنسبة أعلى للطباعة.
const double kSheetWidth = 900;

/// أرقام عربية-هندية زي اللي في الورق المطبوع.
String arDigits(Object? value) {
  const western = '0123456789';
  const eastern = '٠١٢٣٤٥٦٧٨٩';
  final text = '${value ?? ''}';
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    final index = western.indexOf(char);
    buffer.write(index >= 0 ? eastern[index] : char);
  }
  return buffer.toString();
}

String _money(double value) =>
    arDigits(value.toStringAsFixed(2).replaceAll('.', '٫'));

String _qty(double value) {
  final whole = value == value.roundToDouble();
  return arDigits(whole ? value.toInt().toString() : value.toStringAsFixed(3));
}

String _clock(DateTime value) {
  final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
  final suffix = value.hour < 12 ? 'ص' : 'م';
  return '${arDigits(hour)}:${arDigits(value.minute.toString().padLeft(2, '0'))} $suffix';
}

String _date(DateTime value) =>
    '${arDigits(value.day)} / ${arDigits(value.month)} / ${arDigits(value.year)}';

// ─────────────────────────────  EAN-13  ─────────────────────────────

const _lCodes = [
  '0001101', '0011001', '0010011', '0111101', '0100011',
  '0110001', '0101111', '0111011', '0110111', '0001011',
];
const _gCodes = [
  '0100111', '0110011', '0011011', '0100001', '0011101',
  '0111001', '0000101', '0010001', '0001001', '0010111',
];
const _rCodes = [
  '1110010', '1100110', '1101100', '1000010', '1011100',
  '1001110', '1010000', '1000100', '1001000', '1110100',
];
const _parity = [
  'LLLLLL', 'LLGLGG', 'LLGGLG', 'LLGGGL', 'LGLLGG',
  'LGGLLG', 'LGGGLL', 'LGLGLG', 'LGLGGL', 'LGGLGL',
];

/// باركود المنتج كما هو على العلبة: ١٣ رقم بالخانة الأخيرة المحسوبة.
bool isValidEan13(String raw) {
  final code = raw.trim();
  if (!RegExp(r'^\d{13}$').hasMatch(code)) return false;
  final digits = [for (final c in code.split('')) int.parse(c)];
  var sum = 0;
  for (var i = 0; i < 12; i++) {
    sum += digits[i] * (i.isEven ? 1 : 3);
  }
  return (10 - sum % 10) % 10 == digits[12];
}

/// ٩٥ وحدة: البداية، ٦ أرقام، النص، ٦ أرقام، النهاية.
/// يبني كود EAN-13 صالح من ١٢ رقم: بيحسب رقم التحقق الأخير.
/// مستخدم لأوراق مش ليها باركود منتج — ورقة تقفيل الشيفت مثلًا.
String ean13FromBase(String base12) {
  final digits = base12.replaceAll(RegExp(r'[^0-9]'), '');
  final base = digits.padLeft(12, '0').substring(digits.length >= 12 ? digits.length - 12 : 0);
  var sum = 0;
  for (var i = 0; i < 12; i++) {
    final d = int.parse(base[i]);
    sum += i.isEven ? d : d * 3;
  }
  final check = (10 - (sum % 10)) % 10;
  return '$base$check';
}

String _modules(String code) {
  final digits = [for (final c in code.split('')) int.parse(c)];
  final parity = _parity[digits[0]];
  final buffer = StringBuffer('101');
  for (var i = 0; i < 6; i++) {
    buffer.write(parity[i] == 'L' ? _lCodes[digits[i + 1]] : _gCodes[digits[i + 1]]);
  }
  buffer.write('01010');
  for (var i = 7; i < 13; i++) {
    buffer.write(_rCodes[digits[i]]);
  }
  buffer.write('101');
  return buffer.toString();
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.code, this.module);

  final String code;
  final double module;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black;
    final bits = _modules(code);
    for (var i = 0; i < bits.length; i++) {
      if (bits[i] != '1') continue;
      canvas.drawRect(
          Rect.fromLTWH((11 + i) * module, 0, module, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.code != code || old.module != module;
}

/// الباركود كبير وواسع والأرقام تحته كبيرة، عشان يتقرأ بالعين وبالاسكانر.
class BarcodeBlock extends StatelessWidget {
  const BarcodeBlock({super.key, required this.code, this.module = 4, this.height = 110});

  final String code;
  final double module;
  final double height;

  static const int _units = 11 + 95 + 7;

  @override
  Widget build(BuildContext context) {
    final valid = isValidEan13(code);
    final width = _units * module;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: width,
          height: height,
          child: valid
              ? CustomPaint(painter: _BarsPainter(code.trim(), module))
              : Container(
                  decoration: BoxDecoration(border: Border.all(width: 2)),
                  alignment: Alignment.center,
                  child: const Text('بدون باركود',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                ),
        ),
        const SizedBox(height: 8),
        Text(
          valid ? arDigits(code.trim()) : '—',
          style: const TextStyle(
              fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 4),
        ),
      ],
    );
  }
}

// ─────────────────────────────  الورقة  ─────────────────────────────

class InvoiceSheet extends StatelessWidget {
  const InvoiceSheet(
      {super.key, required this.order, required this.market, this.customer = false});

  final Order order;

  /// نسخة المحل فيها باركود كل صنف؛ نسخة الكابتن من غير باركود ومن غير توقيع.
  final bool market;

  /// نسخة العميل: نسخة واحدة بس، وعليها سطر «حفاظاً على البيئة».
  final bool customer;

  bool get _paid =>
      order.paymentState == PaymentState.captured ||
      order.paymentState == PaymentState.authorized;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: kSheetWidth,
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(22, 18, 22, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(),
            Container(height: 3, color: Colors.black, margin: const EdgeInsets.only(top: 10, bottom: 8)),
            _headline(),
            _metaRow(),
            _customerRow(),
            const SizedBox(height: 13),
            _sectionTitle(market ? 'الأصناف وباركود كل صنف' : 'الأصناف'),
            ..._bands(),
            const SizedBox(height: 14),
            _totalsRow(),
            const SizedBox(height: 11),
            _notesBox(),
            if (InvoiceText.instance.noteText.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(border: Border.all(width: 2)),
                alignment: Alignment.center,
                child: Text(InvoiceText.instance.noteText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w900)),
              ),
            ],
            const SizedBox(height: 14),
            _footer(),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // اللوجو بيتطبع أبيض وأسود: تحويل لتدرّج رمادي وكونتراست عالي،
        // مش صبغة سودة (الصبغة بتعمل ظل أسود وتضيّع الرسم).
        ColorFiltered(
          colorFilter: const ColorFilter.matrix(<double>[
            0.372, 1.250, 0.126, 0, -106,
            0.372, 1.250, 0.126, 0, -106,
            0.372, 1.250, 0.126, 0, -106,
            0, 0, 0, 1, 0,
          ]),
          child: Image.asset('assets/othman_logo.png',
              width: 200, height: 200, fit: BoxFit.contain),
        ),
        const SizedBox(width: 16),
        Padding(
          padding: const EdgeInsets.only(top: 56),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('عثمان ماركت',
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, height: 1.1)),
              SizedBox(height: 4),
              Text('بقالة • طلبات أونلاين • توصيل', style: TextStyle(fontSize: 13)),
            ],
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(border: Border.all(width: 2.5)),
          child: Text(market ? 'نسخة الماركت' : 'نسخة الدليفري',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
        ),
      ],
    );
  }

  Widget _headline() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(market ? 'فاتورة طلب — نسخة المحل' : 'فاتورة طلب — نسخة الكابتن',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const Spacer(),
        Text(
            '${order.code} • ${_date(order.createdAt.toLocal())} • ${_clock(order.createdAt.toLocal())}',
            style: const TextStyle(fontSize: 12.5)),
      ],
    );
  }

  Widget _metaRow() {
    final method = order.paymentMethod.label;
    final reference = (order.paymentReference ?? '').trim();
    return _boxedRow([
      _cell('رقم الطلب', order.code),
      _cell('التاريخ والوقت',
          '${_date(order.createdAt.toLocal())} — ${_clock(order.createdAt.toLocal())}'),
      _cell('طريقة الدفع',
          order.paymentMethod == PaymentMethod.cash && !_paid
              ? 'كاش عند التسليم'
              : method),
      _cell('حالة الدفع',
          _paid ? 'مدفوع بالكامل' : (reference.isEmpty ? 'غير مدفوع' : 'غير مدفوع')),
    ]);
  }

  Widget _customerRow() {
    final phone = order.customerDisplayPhone;
    return Container(
      decoration: BoxDecoration(
        border: const Border(
            right: BorderSide(width: 1),
            bottom: BorderSide(width: 1),
            left: BorderSide(width: 1)),
      ),
      child: IntrinsicHeight(
        child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _cell(
                'العميل',
                phone.isEmpty
                    ? order.customerDisplayName
                    : '${order.customerDisplayName} — ${order.customerDisplayPhone}'),
          ),
          Expanded(child: _cell('العنوان', _addressLine())),
        ],
        ),
      ),
    );
  }

  String _addressLine() {
    final address = order.address;
    final parts = <String>[
      if (address.label.trim().isNotEmpty) address.label.trim(),
      address.fullDetails.trim(),
    ];
    return parts.where((p) => p.isNotEmpty).join(' — ');
  }

  Widget _cell(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF333333))),
          const SizedBox(height: 2),
          Text(value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  /// صف صناديق بعرض الورقة، وخط ١ بكسل بين كل صندوقين.
  Widget _boxedRow(List<Widget> cells) {
    return Container(
      decoration: BoxDecoration(border: Border.all(width: 2)),
      child: IntrinsicHeight(
        child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: i == 0
                      ? null
                      : const Border(right: BorderSide(width: 1)),
                ),
                child: cells[i],
              ),
            ),
        ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w900)),
      );

  List<Widget> _bands() {
    final lines = order.lines;
    final widgets = <Widget>[];
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final last = i == lines.length - 1;
      final total = line.price * line.quantity;
      final name = line.product.name.trim().isEmpty
          ? line.product.nameEn
          : line.product.name;
      final border = Border(
        right: const BorderSide(width: 2),
        left: const BorderSide(width: 2),
        top: const BorderSide(width: 2),
        bottom: last ? const BorderSide(width: 2) : BorderSide.none,
      );
      if (market) {
        widgets.add(Container(
          constraints: const BoxConstraints(minHeight: 152),
          decoration: BoxDecoration(border: border),
          child: IntrinsicHeight(
            child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 484,
                child: Container(
                  decoration: const BoxDecoration(
                      border: Border(left: BorderSide(width: 2))),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  alignment: Alignment.center,
                  child: BarcodeBlock(code: line.product.barcode),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(name,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w900, height: 1.35)),
                      const SizedBox(height: 8),
                      Text.rich(TextSpan(children: [
                        const TextSpan(text: 'الكمية: ', style: TextStyle(fontSize: 12)),
                        TextSpan(
                            text: _qty(line.quantity),
                            style: const TextStyle(
                                fontSize: 13.5, fontWeight: FontWeight.w900)),
                        TextSpan(
                            text: ' × ${_money(line.price)} ج',
                            style: const TextStyle(fontSize: 12)),
                      ])),
                    ],
                  ),
                ),
              ),
              Container(
                width: 130,
                decoration: const BoxDecoration(
                    border: Border(right: BorderSide(width: 2))),
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('الإجمالي',
                        style: TextStyle(fontSize: 10, color: Color(0xFF333333))),
                    const SizedBox(height: 2),
                    Text('${_money(total)} ج',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
            ],
            ),
          ),
        ));
      } else {
        widgets.add(Container(
          constraints: const BoxConstraints(minHeight: 92),
          decoration: BoxDecoration(border: border),
          child: IntrinsicHeight(
            child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(name,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w900, height: 1.35)),
                  ),
                ),
              ),
              _slimCell('الكمية', _qty(line.quantity)),
              _slimCell('السعر', '${_money(line.price)} ج'),
              SizedBox(
                width: 130,
                child: Container(
                  decoration: const BoxDecoration(
                      border: Border(right: BorderSide(width: 2))),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('الإجمالي',
                          style: TextStyle(fontSize: 10, color: Color(0xFF333333))),
                      const SizedBox(height: 2),
                      Text('${_money(total)} ج',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              ),
            ],
            ),
          ),
        ));
      }
    }
    return widgets;
  }

  Widget _slimCell(String label, String value) {
    return Container(
      width: 120,
      decoration: const BoxDecoration(border: Border(right: BorderSide(width: 2))),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF333333))),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  Widget _totalsRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _paymentBox()),
        const SizedBox(width: 14),
        SizedBox(width: 400, child: _sumBox()),
      ],
    );
  }

  Widget _paymentBox() {
    final reference = (order.paymentReference ?? '').trim();
    final due = _paid ? 0.0 : order.total;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 34, 12, 10),
          decoration: BoxDecoration(border: Border.all(width: 2)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('الدفع',
                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(
                [
                  if (_paid)
                    'مدفوع بالكامل — ${_money(order.total)} ج'
                  else
                    'غير مدفوع — المطلوب ${_money(order.total)} ج',
                  if (_paid && order.paymentMethod == PaymentMethod.card)
                    order.paymentMethod.label,
                  if (reference.isNotEmpty) 'رقم العملية: $reference',
                  'المطلوب عند التسليم: ${_money(due)} ج',
                ].join('\n'),
                style: const TextStyle(fontSize: 12, height: 1.85),
              ),
            ],
          ),
        ),
        if (_paid)
          PositionedDirectional(
            start: 16,
            top: -14,
            child: Transform.rotate(
              angle: -8 * math.pi / 180,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(width: 3),
                ),
                child: const Text('مدفوع',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _sumBox() {
    Widget row(String label, String value, {bool big = false}) => Container(
          padding: const EdgeInsets.symmetric(vertical: 3),
          decoration: big
              ? const BoxDecoration(
                  border: Border(top: BorderSide(width: 3)))
              : const BoxDecoration(
                  border: Border(bottom: BorderSide(width: .6, color: Color(0xFF000000)))),
          child: Row(
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: big ? 18 : 12.5,
                      fontWeight: big ? FontWeight.w900 : FontWeight.w500)),
              const Spacer(),
              Text(value,
                  style: TextStyle(
                      fontSize: big ? 18 : 12.5,
                      fontWeight: big ? FontWeight.w900 : FontWeight.w700)),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(border: Border.all(width: 2)),
      child: Column(
        children: [
          row('المجموع الفرعي', '${_money(order.subtotal)} ج'),
          row('رسوم التوصيل', '${_money(order.deliveryFee)} ج'),
          row('الخصم', '- ${_money(order.discount)} ج'),
          row('الإجمالي', '${_money(order.total)} ج', big: true),
        ],
      ),
    );
  }

  Widget _notesBox() {
    final note = order.note.trim();
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(border: Border.all(width: 1)),
      child: Text.rich(TextSpan(children: [
        const TextSpan(
            text: 'ملاحظات: ',
            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900)),
        TextSpan(
            text: note.isEmpty ? 'لا توجد ملاحظات على الطلب.' : note,
            style: const TextStyle(fontSize: 11.5)),
      ])),
    );
  }

  Widget _footer() {
    return Container(
      padding: const EdgeInsets.only(top: 8),
      decoration: const BoxDecoration(border: Border(top: BorderSide(width: 1))),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
              'شكراً لطلبك من عثمان ماركت • خدمة العملاء '
              '${InvoiceText.instance.phoneText} • ${InvoiceText.instance.footerText}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10)),
          if (customer) ...[
            const SizedBox(height: 4),
            Text(tr('invoice.eco'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────  شاشة الفاتورة  ─────────────────────────────

class InvoiceDocPage extends StatefulWidget {
  const InvoiceDocPage(
      {super.key, required this.order, this.only = 'both', this.customer = false});

  final Order order;

  /// نسخة العميل: نسخة واحدة بس وعليها سطر البيئة، والزرار بيحمّل PDF.
  final bool customer;

  /// 'both' | 'delivery' | 'market' — أي نسخة تتطبع من الشاشة دي.
  final String only;

  @override
  State<InvoiceDocPage> createState() => _InvoiceDocPageState();
}

class _InvoiceDocPageState extends State<InvoiceDocPage> {
  final GlobalKey _deliveryKey = GlobalKey();
  final GlobalKey _marketKey = GlobalKey();
  final GlobalKey _thermalDeliveryKey = GlobalKey();
  final GlobalKey _thermalMarketKey = GlobalKey();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // بيانات المحل اللي على الورق بتتقرأ مرة عند الفتح، والفاضي بيرجع
    // للافتراضي فالفواتير بتطبع حتى قبل ما الإعدادات تتظبط.
    InvoiceText.instance.refresh().then((_) {
      if (mounted) setState(() {});
    });
  }

  /// الرول الحراري هو الافتراضي (٨٠ مم)، وA4 اختياري. المقاس إعداد في
  /// التطبيق، مش ثابت في الكود.
  String _paper = 'thermal80';

  double? get _rollWidthPt => switch (_paper) {
        'thermal80' => 226.77, // ٨٠ مم
        'thermal58' => 164.41, // ٥٨ مم
        _ => null, // A4
      };

  Future<void> _print() async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final pages = <PdfPageImage>[];
      // نسخة العميل ورقة واحدة بس.
      final single = widget.customer;
      final keys = _rollWidthPt == null
          ? [
              if (!single && widget.only != 'market') _deliveryKey,
              if (widget.only != 'delivery') _marketKey,
            ]
          : [
              if (!single && widget.only != 'market') _thermalDeliveryKey,
              if (widget.only != 'delivery') _thermalMarketKey,
            ];
      for (final key in keys) {
        final page = await captureSheet(key,
            pixelRatio: _rollWidthPt == null ? 2.6 : 2.0);
        if (page != null) pages.add(page);
      }
      if (pages.isEmpty) {
        messenger.showSnackBar(
            const SnackBar(content: Text('مقدرناش نجهّز الفاتورة للطباعة')));
        return;
      }
      final stamp = DateTime.now();
      final name = 'invoice_${widget.order.code}_'
          '${stamp.year}${stamp.month.toString().padLeft(2, '0')}${stamp.day.toString().padLeft(2, '0')}'
          '_${stamp.hour.toString().padLeft(2, '0')}${stamp.minute.toString().padLeft(2, '0')}.pdf';
      final path = await sharePdfBytes(
          buildImagePdf(pages, rollWidthPt: _rollWidthPt), name);
      messenger.showSnackBar(SnackBar(
          content: Text(path == null
              ? 'مقدرناش نفتح نافذة المشاركة'
              : widget.customer
                  ? 'فاتورتك اتجهزت — تقدر تحفظها PDF'
                  : 'الفاتورة جاهزة للطباعة — صفحتين A4')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    return Scaffold(
      backgroundColor: const Color(0xFFE8EAEF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B2A6B),
        foregroundColor: Colors.white,
        title: Text('فاتورة ${order.code}',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'مقاس الورق',
            icon: const Icon(Icons.receipt_long_rounded),
            initialValue: _paper,
            onSelected: (value) => setState(() => _paper = value),
            itemBuilder: (_) => [
              const PopupMenuItem(
                  value: 'thermal80', child: Text('رول حراري ٨٠ مم')),
              const PopupMenuItem(
                  value: 'thermal58', child: Text('رول حراري ٥٨ مم')),
              PopupMenuItem(
                  value: 'a4',
                  child: Text(widget.customer ? 'ورق A4' : 'ورق A4 — نسختين')),
            ],
          ),
          IconButton(
            tooltip: 'طباعة / مشاركة',
            onPressed: _busy ? null : _print,
            icon: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.print_rounded),
          ),
        ],
      ),
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 40),
            children: [
              if (!widget.customer && widget.only != 'market') ...[
                _preview('نسخة الدليفري — للكابتن',
                    InvoiceSheet(order: order, market: false), 900 / 1330),
                const SizedBox(height: 16),
                _preview('رول حراري — نسخة الكابتن',
                    ThermalInvoiceSheet(order: order, market: false), 640 / 1750),
                const SizedBox(height: 16),
              ],
              if (widget.only != 'delivery') ...[
                _preview(widget.customer ? 'فاتورتك' : 'نسخة الماركت — للمحل',
                    InvoiceSheet(
                        order: order, market: true, customer: widget.customer),
                    900 / 1560),
                const SizedBox(height: 16),
                _preview(widget.customer ? 'فاتورتك — رول حراري' : 'رول حراري — نسخة المحل',
                    ThermalInvoiceSheet(
                        order: order, market: true, customer: widget.customer),
                    640 / 1750),
              ],
            ],
          ),
          // نسخة كاملة الحجم برّه الشاشة، هي اللي بتتصوّر للطباعة — عشان
          // الصورة تطلع بمقاس الورقة الأصلي مش بمقاس المعاينة.
          Positioned(
            left: -6000,
            top: 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RepaintBoundary(
                    key: _deliveryKey, child: InvoiceSheet(order: order, market: false)),
                RepaintBoundary(
                    key: _marketKey,
                    child: InvoiceSheet(
                        order: order, market: true, customer: widget.customer)),
                RepaintBoundary(
                    key: _thermalDeliveryKey,
                    child: ThermalInvoiceSheet(order: order, market: false)),
                RepaintBoundary(
                    key: _thermalMarketKey,
                    child: ThermalInvoiceSheet(
                        order: order, market: true, customer: widget.customer)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _preview(String label, Widget sheet, double aspect) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
        ),
        // نسبة ثابتة بتدي ارتفاع معلوم للـ FittedBox، من غيرها بيطلع بارتفاع
        // لانهائي ويفضل فاضي جوه القايمة.
        AspectRatio(
          aspectRatio: aspect,
          child: DecoratedBox(
            decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 10)]),
            child: FittedBox(
              fit: BoxFit.contain,
              alignment: Alignment.topCenter,
              child: sheet,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────  نسخة الرول الحراري  ─────────────────────────────

/// فاتورة الطلب على رول الطابعة الحرارية (٨٠ مم افتراضي، ٥٨ مم إعداد).
///
/// نفس شكل C بس في عمود واحد: اللوجو فوق، بيانات الطلب، ختم «مدفوع» على
/// قسم الدفع، وكل صنف اسمه وباركوده الكبير والأرقام تحته، وفي الآخر الإجمالي.
class ThermalInvoiceSheet extends StatelessWidget {
  const ThermalInvoiceSheet(
      {super.key, required this.order, this.market = true, this.customer = false});

  /// نسخة العميل: سطر «حفاظاً على البيئة» تحت الفاتورة.
  final bool customer;

  final Order order;

  /// نسخة المحل فيها باركود كل صنف؛ نسخة الكابتن من غير باركود.
  final bool market;

  static const double width = 640; // ٨٠ مم عند ٢٠٣ dpi

  bool get _paid =>
      order.paymentState == PaymentState.captured ||
      order.paymentState == PaymentState.authorized;

  @override
  Widget build(BuildContext context) {
    final reference = (order.paymentReference ?? '').trim();
    final phone = order.customerDisplayPhone;
    final note = order.note.trim();
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: width,
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(26, 24, 26, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: ColorFiltered(
                colorFilter: const ColorFilter.matrix(<double>[
                  0.372, 1.250, 0.126, 0, -106,
                  0.372, 1.250, 0.126, 0, -106,
                  0.372, 1.250, 0.126, 0, -106,
                  0, 0, 0, 1, 0,
                ]),
                child: Image.asset('assets/othman_logo.png',
                    width: 124, height: 124, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 6),
            const Center(
                child: Text('عثمان ماركت',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900))),
            const Center(
                child: Text('بقالة • طلبات أونلاين • توصيل',
                    style: TextStyle(fontSize: 16))),
            const _Dash(),
            Center(
                child: Text('فاتورة طلب',
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900))),
            const SizedBox(height: 4),
            _line('رقم الطلب', order.code),
            _line('التاريخ',
                '${_date(order.createdAt.toLocal())} — ${_clock(order.createdAt.toLocal())}'),
            _line('طريقة الدفع',
                order.paymentMethod == PaymentMethod.cash && !_paid
                    ? 'كاش عند التسليم'
                    : order.paymentMethod.label),
            const SizedBox(height: 18),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 28, 12, 10),
                  decoration: BoxDecoration(border: Border.all(width: 2)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _line('حالة الدفع', _paid ? 'مدفوع بالكامل' : 'غير مدفوع'),
                      if (reference.isNotEmpty) _line('رقم العملية', reference),
                    ],
                  ),
                ),
                if (_paid)
                  PositionedDirectional(
                    start: 14,
                    top: -18,
                    child: Transform.rotate(
                      angle: -8 * math.pi / 180,
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                        decoration: BoxDecoration(
                            color: Colors.white, border: Border.all(width: 3)),
                        child: const Text('مدفوع',
                            style:
                                TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text.rich(TextSpan(children: [
              const TextSpan(
                  text: 'العميل: ',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
              TextSpan(
                  text: phone.isEmpty
                      ? order.customerDisplayName
                      : '${order.customerDisplayName} — $phone',
                  style: const TextStyle(fontSize: 19)),
            ])),
            const SizedBox(height: 4),
            Text.rich(TextSpan(children: [
              const TextSpan(
                  text: 'العنوان: ',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
              TextSpan(
                  text: _addressLine(order), style: const TextStyle(fontSize: 19)),
            ])),
            const _Dash(solid: true),
            for (final line in order.lines) _item(line),
            if (note.isNotEmpty) ...[
              const _Dash(),
              Text('ملاحظات: $note', style: const TextStyle(fontSize: 18)),
            ],
            const _Dash(),
            _line('المجموع الفرعي', '${_money(order.subtotal)} ج'),
            _line('رسوم التوصيل', '${_money(order.deliveryFee)} ج'),
            _line('الخصم', '- ${_money(order.discount)} ج'),
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.only(top: 10),
              decoration: const BoxDecoration(border: Border(top: BorderSide(width: 3))),
              child: Row(children: [
                const Text('الإجمالي',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                const Spacer(),
                Text('${_money(order.total)} ج',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
              ]),
            ),
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(border: Border.all(width: 2)),
              child: Row(children: [
                const Text('المطلوب عند التسليم',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                const Spacer(),
                Text('${_money(_paid ? 0 : order.total)} ج',
                    style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
              ]),
            ),
            const SizedBox(height: 14),
            if (InvoiceText.instance.noteText.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(border: Border.all(width: 2)),
                alignment: Alignment.center,
                child: Text(InvoiceText.instance.noteText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w900)),
              ),
            ],
            const SizedBox(height: 14),
            Center(
                child: Text(
                    'شكراً لطلبك من عثمان ماركت\n'
                    'خدمة العملاء ${InvoiceText.instance.phoneText}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, height: 1.6))),
            if (customer) ...[
              const SizedBox(height: 10),
              Center(
                  child: Text(tr('invoice.eco'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 16,
                          height: 1.6,
                          fontWeight: FontWeight.w800))),
            ],
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Text(label, style: const TextStyle(fontSize: 19)),
          const Spacer(),
          Text(value,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        ]),
      );

  Widget _item(CartLine line) {
    final name =
        line.product.name.trim().isEmpty ? line.product.nameEn : line.product.name;
    final total = line.price * line.quantity;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(name,
              style: const TextStyle(
                  fontSize: 21, fontWeight: FontWeight.w900, height: 1.3)),
          const SizedBox(height: 8),
          if (market) Center(child: BarcodeBlock(code: line.product.barcode)),
          const SizedBox(height: 6),
          Row(children: [
            Text('${_qty(line.quantity)} × ${_money(line.price)} ج',
                style: const TextStyle(fontSize: 19)),
            const Spacer(),
            Text('${_money(total)} ج',
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
          ]),
        ],
      ),
    );
  }
}

String _addressLine(Order order) {
  final address = order.address;
  final parts = <String>[
    if (address.label.trim().isNotEmpty) address.label.trim(),
    address.fullDetails.trim(),
  ];
  return parts.where((p) => p.isNotEmpty).join(' — ');
}

class _Dash extends StatelessWidget {
  const _Dash({this.solid = false});

  final bool solid;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        height: solid ? 2 : 0,
        decoration: solid
            ? const BoxDecoration(color: Color(0xFF000000))
            : null,
        child: solid
            ? null
            : LayoutBuilder(
                builder: (context, constraints) {
                  final count = (constraints.maxWidth / 12).floor();
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < count; i++)
                        Container(width: 6, height: 2, color: const Color(0xFF000000)),
                    ],
                  );
                },
              ),
      );
}
