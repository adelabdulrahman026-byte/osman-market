import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'scan_page.dart';
import 'state.dart';

/// Points at the counter.
///
/// The customer shows the QR on his membership card; the staff phone scans it
/// and types how many points to give. The QR carries his phone number, and the
/// server turns that into the customer and writes the ledger row, so this
/// screen never looks anyone up and a staff phone cannot read a profile.
class PointsScanPage extends StatefulWidget {
  const PointsScanPage({super.key});

  @override
  State<PointsScanPage> createState() => _PointsScanPageState();
}

class _PointsScanPageState extends State<PointsScanPage> {
  final TextEditingController _points = TextEditingController(text: '100');
  String _phone = '';
  String _error = '';
  bool _busy = false;

  @override
  void dispose() {
    _points.dispose();
    super.dispose();
  }

  /// The customer app writes 'OTHMAN-MEMBER:<phone>'. Anything else that looks
  /// like a phone is accepted too, because a customer may show a code the shop
  /// printed earlier.
  String _phoneFromCode(String code) {
    var text = code.trim();
    const prefix = 'OTHMAN-MEMBER:';
    if (text.toUpperCase().startsWith(prefix)) {
      text = text.substring(prefix.length);
    }
    return text.replaceAll(RegExp(r'[^0-9+]'), '');
  }

  Future<void> _scan() async {
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const ScanPage()),
    );
    if (!mounted || code == null) return;
    final phone = _phoneFromCode(code);
    setState(() {
      _phone = phone;
      _error = phone.length < 8 ? 'الكود ده مش فيه رقم عميل' : '';
    });
  }

  int get _pointsValue =>
      int.tryParse(_points.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  Future<void> _give() async {
    if (_phone.length < 8) {
      setState(() => _error = 'امسح كود العميل الأول');
      return;
    }
    final points = _pointsValue;
    if (points <= 0) {
      setState(() => _error = 'اكتب عدد نقاط أكبر من صفر');
      return;
    }
    setState(() {
      _busy = true;
      _error = '';
    });
    final result =
        await MerchantState.instance.creditPointsByPhone(_phone, points);
    if (!mounted) return;
    setState(() => _busy = false);
    if (result == null) {
      setState(
          () => _error = 'مقدرناش نضيف النقاط. اتأكد إن الكود لعميل مسجل.');
      return;
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تم'),
        content: Text(
          '${result.name.isEmpty ? 'العميل' : result.name} بقى عنده '
          '${trNum(result.points)} نقطة.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('تمام'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    setState(() => _phone = '');
  }

  @override
  Widget build(BuildContext context) {
    final rate = MerchantState.instance.pointsPerPound;
    final value = rate <= 0 ? 0.0 : _pointsValue / rate;
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text(
          'نقاط بالكود',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'امسح كود العميل',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'الكود اللي على كارت العضوية في تطبيق العميل. النقاط بتتسجل '
                    'على السيرفر فورًا، وبتظهرله في المحفظة.',
                    style: TextStyle(fontSize: 11, color: kMuted),
                  ),
                  const SizedBox(height: 12),
                  SoftButton(
                    label: _phone.isEmpty ? 'افتح الكاميرا' : 'امسح كود تاني',
                    icon: Icons.qr_code_scanner_rounded,
                    color: kBlue,
                    expand: true,
                    onTap: _busy ? null : _scan,
                  ),
                  if (_phone.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            size: 18, color: kMint),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'كود مقروء: ${trNum(_phone)}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: kInk,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'كام نقطة؟',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _points,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'النقاط',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final n in const [50, 100, 200, 500])
                        ChoiceChip(
                          label: Text(trNum(n)),
                          selected: _pointsValue == n,
                          showCheckmark: false,
                          selectedColor: kMint,
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: _pointsValue == n ? Colors.white : kInk,
                          ),
                          onSelected: (_) {
                            _points.text = '$n';
                            setState(() {});
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'بسعر النهاردة (${trNum(rate)} نقطة = ${trNum(1)} جنيه) '
                    'يعني ${egpAr(value)} في المحفظة لما يحوّلهم.',
                    style: const TextStyle(fontSize: 11, color: kMuted),
                  ),
                ],
              ),
            ),
            if (_error.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                _error,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: kRose,
                ),
              ),
            ],
            const SizedBox(height: 16),
            SoftButton(
              label: _busy ? 'بنسجل…' : 'سجّل النقاط',
              icon: Icons.stars_rounded,
              color: kMint,
              expand: true,
              height: 52,
              onTap: _busy ? null : _give,
            ),
            // Room to scroll the button clear of an open keyboard on a short
            // phone.
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }
}
