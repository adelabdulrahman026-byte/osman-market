import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';
import 'scan_page.dart';
import 'state.dart';

/// The confirm step before points are written: the name and both numbers, so
/// the counter reads them out loud before the ledger moves. Returns true only
/// when the staff phone taps the yes button.
Future<bool> confirmPointsAward(
  BuildContext context, {
  required String name,
  required int points,
  required int total,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('تأكيد النقاط'),
      content: Text(
        'هتدّي ${trNum(points)} نقطة لـ $name.\n'
        // Not «هيبقى عنده»: Tajawal's final ه reads as م at dialog size, so the
        // sentence says the balance instead of the letter.
        'الرصيد هيبقى ${trNum(total)} نقطة.',
        style: const TextStyle(height: 1.6),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('أيوه، سجّلها'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// The confirm step before an award is taken back. The original row is never
/// touched: the dialog says a reversal is written beside it.
Future<bool> confirmPointsReversal(
  BuildContext context, {
  required String name,
  required int points,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('تراجع عن النقاط'),
      content: Text(
        'هنشيل ${trNum(points)} نقطة من رصيد $name؟\n'
        'العملية الأصلية مش بتتمسح، بنسجّل تراجع جنبها بالسالب.',
        style: const TextStyle(height: 1.6),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('أيوه، ارجعها'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// What one ledger row did, in the words the counter uses.
String counterKindLabel(String kind) {
  switch (kind) {
    case 'qr_credit':
      return 'نقاط من الفرع';
    case 'convert':
      return 'تحويل للمحفظة';
    case 'order_payment':
      return 'دفع من المحفظة';
    case 'adjust':
      return 'تسوية';
    default:
      return kind;
  }
}

/// Points at the counter.
///
/// The customer shows the QR on his membership card; the staff phone scans it
/// and types how many points to give. The QR carries his phone number, and the
/// server turns that into the customer and writes the ledger row, so this
/// screen never looks anyone up and a staff phone cannot read a profile.
///
/// The screen shows the customer's name and his balance before the award is
/// written, because the number a staff phone types is the number the customer
/// argues about at the till. The same list holds the undo: a wrong award is
/// reversed with a row beside it, never by deleting or editing the original.
class PointsScanPage extends StatefulWidget {
  const PointsScanPage({super.key});

  /// A widget test has no server and no camera, so it can hand this screen a
  /// customer to draw: the card, its undo, and the two confirm steps. Never set
  /// in the app.
  @visibleForTesting
  static ({String phone, CounterCustomer customer})? debugSeed;

  @override
  State<PointsScanPage> createState() => _PointsScanPageState();
}

class _PointsScanPageState extends State<PointsScanPage> {
  final TextEditingController _points = TextEditingController(text: '100');
  String _phone = '';
  String _error = '';
  bool _busy = false;
  bool _looking = false;
  CounterCustomer? _customer;

  @override
  void initState() {
    super.initState();
    final seed = PointsScanPage.debugSeed;
    if (seed != null) {
      _phone = seed.phone;
      _customer = seed.customer;
    }
  }

  @override
  void dispose() {
    _points.dispose();
    super.dispose();
  }

  /// The customer app writes `OTHMAN-MEMBER:<phone>`. Anything else that looks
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
    if (phone.length < 8) {
      setState(() {
        _phone = '';
        _customer = null;
        _error = 'الكود اللي اتقرا مش فيه رقم عميل. لو العميل لسه مضافش رقمه '
            'في حسابه، يضيفه من صفحة حسابه في تطبيق العميل، وبعدها كوده '
            'هيبقى شغال.';
      });
      return;
    }
    setState(() {
      _phone = phone;
      _customer = null;
      _error = '';
      _looking = true;
    });
    await _lookup();
  }

  Future<void> _lookup() async {
    final customer =
        await MerchantState.instance.customerPointsByPhone(_phone);
    if (!mounted) return;
    setState(() {
      _looking = false;
      _customer = customer;
      if (customer == null) {
        _error = 'مش عارفين نوصل للسيرفر. جرّب تاني.';
      } else if (!customer.found) {
        _error = 'مفيش عميل على السيستم بالرقم ده. اتأكد إن العميل مضاف رقمه '
            'في حسابه، وإن الكود بتاع كارت شغال.';
      } else {
        _error = '';
      }
    });
  }

  int get _pointsValue =>
      int.tryParse(_points.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  String get _name {
    final name = _customer?.name ?? '';
    return name.trim().isEmpty ? 'العميل' : name;
  }

  Future<void> _give() async {
    if (_phone.length < 8) {
      setState(() => _error = 'امسح كود العميل الأول');
      return;
    }
    final customer = _customer;
    if (customer == null || !customer.found) {
      setState(() => _error = 'مفيش عميل مقروء على الشاشة. امسح الكود تاني.');
      return;
    }
    final points = _pointsValue;
    if (points <= 0) {
      setState(() => _error = 'اكتب عدد نقاط أكبر من صفر');
      return;
    }

    // The confirm step. The number and the name are what the counter says out
    // loud, so they are both on the screen before anything is written.
    final confirmed = await confirmPointsAward(
      context,
      name: _name,
      points: points,
      total: customer.points + points,
    );
    if (!mounted || !confirmed) return;

    setState(() {
      _busy = true;
      _error = '';
    });
    final result =
        await MerchantState.instance.creditPointsByPhone(_phone, points);
    if (!mounted) return;
    if (result == null) {
      setState(() {
        _busy = false;
        _error = 'مقدرناش نضيف النقاط. اتأكد إن الكود لعميل مسجل.';
      });
      return;
    }
    await _lookup();
    if (!mounted) return;
    setState(() => _busy = false);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تم'),
        content: Text(
          '${result.name.isEmpty ? 'العميل' : result.name} — '
          'الرصيد بقى ${trNum(result.points)} نقطة.\n'
          'لو الرقم غلط، ارجعها من «آخر الحركات» تحت.',
          style: const TextStyle(height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('تمام'),
          ),
        ],
      ),
    );
  }

  Future<void> _reverse(CounterEntry entry) async {
    final ok = await confirmPointsReversal(
      context,
      name: _name,
      points: entry.points,
    );
    if (!mounted || !ok) return;

    setState(() => _busy = true);
    final result = await MerchantState.instance.reversePoints(entry.id);
    if (!mounted) return;
    if (result == null) {
      final said = SupabaseService.instance.lastServerMessage ?? '';
      final message = said.contains('already spent')
          ? 'مش هينفع نرجعها: العميل صرف النقاط دي خلاص.'
          : said.contains('already reversed')
              ? 'النقاط دي اترجعت قبل كده.'
              : 'مقدرناش نرجع النقاط. جرّب تاني.';
      setState(() {
        _busy = false;
        _error = message;
      });
      return;
    }
    await _lookup();
    if (!mounted) return;
    setState(() => _busy = false);
  }

  Widget _customerCard() {
    final customer = _customer;
    if (_looking) {
      return const AppCard(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text('بندوّر على العميل…',
                style: TextStyle(fontSize: 12, color: kMuted)),
          ],
        ),
      );
    }
    if (customer == null || !customer.found) return const SizedBox.shrink();
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.person_rounded, size: 18, color: kBlueDeep),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  customer.name.trim().isEmpty ? 'عميل' : customer.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
              ),
              Text(
                '${trNum(customer.points)} نقطة',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: kMint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 8),
          const Text(
            'آخر الحركات',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: kInk,
            ),
          ),
          if (customer.entries.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'مفيش حركات على النقاط لسه.',
                style: TextStyle(fontSize: 11, color: kMuted),
              ),
            ),
          for (final entry in customer.entries)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${counterKindLabel(entry.kind)} · '
                          // Isolated left to right, so the sign stays in front
                          // of the digits instead of jumping to the far end of
                          // the Arabic sentence.
                          '\u2066${entry.points > 0 ? '+' : '−'}'
                          '${trNum(entry.points.abs())}\u2069',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: kInk,
                          ),
                        ),
                        if (entry.at != null)
                          Text(
                            '${trNum(shortDate(entry.at!))} · '
                            '${clockTime(entry.at!)}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: kMuted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (entry.reversible)
                    TextButton(
                      onPressed: _busy ? null : () => _reverse(entry),
                      style: TextButton.styleFrom(
                        foregroundColor: kRose,
                        minimumSize: const Size(0, 32),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text(
                        'تراجع',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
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
            if (_phone.isNotEmpty) ...[
              const SizedBox(height: 12),
              _customerCard(),
            ],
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
