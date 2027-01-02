import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/supabase_service.dart';

/// بيانات المحل اللي بتطبع على الفاتورة، والرسالة اللي تحتها.
///
/// بتتقرأ من `store_settings` مرة واحدة وبتتشارك مع كل الفواتير (ورق ورول)،
/// والفاضي معناه إن الفاتورة بترجع للافتراضي المكتوب في الكود — فلو الأعمدة
/// الجديدة لسه ما اتطبقتش على قاعدة البيانات، الفواتير بتطبع عادي.
class InvoiceText {
  InvoiceText._();

  static final InvoiceText instance = InvoiceText._();

  static const String defaultPhone = '01093139047';
  static const String defaultFooter =
      'الفاتورة صادرة من التطبيق — عثمان ماركت';
  static const String defaultAddress = 'الإسكندرية';

  String phone = '';
  String address = '';
  String footer = '';
  String note = '';

  /// الأعمدة موجودة في القاعدة ولا لسه (الميجريشن 20270370).
  bool columnsReady = false;

  String get phoneText => phone.trim().isEmpty ? defaultPhone : phone.trim();
  String get addressText =>
      address.trim().isEmpty ? defaultAddress : address.trim();
  String get footerText => footer.trim().isEmpty ? defaultFooter : footer.trim();
  String get noteText => note.trim();

  Future<void> refresh() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    final rows = await supabase.selectOrNull('store_settings', limit: 1);
    if (rows == null || rows.isEmpty) return;
    final row = rows.first;
    columnsReady = row.containsKey('invoice_phone');
    phone = '${row['invoice_phone'] ?? ''}'.trim();
    address = '${row['invoice_address'] ?? ''}'.trim();
    footer = '${row['invoice_footer'] ?? ''}'.trim();
    note = '${row['invoice_note'] ?? ''}'.trim();
  }

  /// يحفظ الأربعة مع بعض. بيرجع رسالة الخطأ، أو null لو اتحفظوا.
  Future<String?> save({
    required String phone,
    required String address,
    required String footer,
    required String note,
  }) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return 'مفيش اتصال بالسيرفر';
    final ok = await supabase.update(
      'store_settings',
      {
        'invoice_phone': phone.trim(),
        'invoice_address': address.trim(),
        'invoice_footer': footer.trim(),
        'invoice_note': note.trim(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      eqColumn: 'id',
      eqValue: 1,
    );
    if (!ok) {
      return 'مقدرناش نحفظ — اتأكد إن ملف SQL بتاع الفواتير اتطبق على قاعدة البيانات';
    }
    this.phone = phone.trim();
    this.address = address.trim();
    this.footer = footer.trim();
    this.note = note.trim();
    columnsReady = true;
    return null;
  }
}

/// شاشة إعدادات الفاتورة: رقم المحل، العنوان، سطر آخر الفاتورة، ورسالة تحتها.
class MerchantInvoiceSettingsPage extends StatefulWidget {
  const MerchantInvoiceSettingsPage({super.key});

  @override
  State<MerchantInvoiceSettingsPage> createState() =>
      _MerchantInvoiceSettingsPageState();
}

class _MerchantInvoiceSettingsPageState
    extends State<MerchantInvoiceSettingsPage> {
  late final TextEditingController _phone =
      TextEditingController(text: InvoiceText.instance.phone);
  late final TextEditingController _address =
      TextEditingController(text: InvoiceText.instance.address);
  late final TextEditingController _footer =
      TextEditingController(text: InvoiceText.instance.footer);
  late final TextEditingController _note =
      TextEditingController(text: InvoiceText.instance.note);
  bool _busy = false;

  @override
  void dispose() {
    _phone.dispose();
    _address.dispose();
    _footer.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final error = await InvoiceText.instance.save(
      phone: _phone.text,
      address: _address.text,
      footer: _footer.text,
      note: _note.text,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(error ?? 'اتحفظت بيانات الفاتورة ✅'),
        backgroundColor: error == null ? kMint : kRose,
      ));
  }

  Widget _field(String label, TextEditingController controller, String hint,
      {int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        maxLines: lines,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        decoration: InputDecoration(labelText: label, hintText: hint),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text('بيانات الفاتورة',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        actions: [
          TextButton(
            onPressed: _busy ? null : _save,
            child: const Text('حفظ',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        children: [
          const Text(
            'اللي بتكتبه هنا بيطبع على فاتورة الطلب وفاتورة تقفيل الشيفت، ورق ورول.',
            style: TextStyle(fontSize: 12.5, color: kMuted, height: 1.5),
          ),
          const SizedBox(height: 18),
          _field('رقم خدمة العملاء', _phone, InvoiceText.defaultPhone),
          _field('عنوان المحل', _address, InvoiceText.defaultAddress),
          _field('سطر آخر الفاتورة', _footer, InvoiceText.defaultFooter),
          _field('رسالة تحت الفاتورة', _note, 'مثال: رمضان كريم', lines: 2),
          if (!InvoiceText.instance.columnsReady)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: kAmber.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'الحفظ محتاج تحديث قاعدة البيانات (ملف SQL) يتطبق مرة واحدة. '
                'قبل كده الفواتير بتطبع بالبيانات الافتراضية.',
                style: TextStyle(fontSize: 12, color: kInk, height: 1.5),
              ),
            ),
          const SizedBox(height: 18),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _busy ? null : _save,
              child: Text(_busy ? 'بيحفظ…' : 'حفظ البيانات'),
            ),
          ),
        ],
      ),
    );
  }
}
