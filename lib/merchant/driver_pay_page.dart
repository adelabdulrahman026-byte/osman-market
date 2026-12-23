import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/ui.dart';
import 'driver_pay.dart';
import 'state.dart';

/// The driver pay rate card: tiers by order value, each tier a fixed amount the
/// driver earns. Separate from the delivery fee the customer pays, and stored
/// as one settings row so it changes without a build.
class DriverPayView extends StatefulWidget {
  const DriverPayView({super.key});

  @override
  State<DriverPayView> createState() => _DriverPayViewState();
}

class _DriverPayViewState extends State<DriverPayView> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await MerchantState.instance.refreshSplitSettings();
    if (!mounted) return;
    setState(() => _loading = false);
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save(DriverPayRule next, {String? done}) async {
    final error = await MerchantState.instance.saveDriverPay(next);
    if (!mounted) return;
    if (error != null) {
      _toast(error);
      return;
    }
    setState(() {});
    if (done != null) _toast(done);
  }

  Future<void> _editTier(DriverPayRule rule, {DriverPayTier? tier}) async {
    final fromController = TextEditingController(
        text: tier == null ? '' : '${tier.minOrderValue}');
    final amountController =
        TextEditingController(text: tier == null ? '' : _egp(tier.amountEgp));
    final result = await showDialog<Object>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tier == null ? 'شريحة جديدة' : 'تعديل الشريحة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'الشريحة بتقول: لو قيمة اللي الكابتن شايله وصلت للرقم ده أو أكتر، '
              'ياخد المبلغ ده.',
              style: TextStyle(fontSize: 12, color: kInk, height: 1.5),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: fromController,
              keyboardType: TextInputType.number,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'قيمة الطلب من',
                suffixText: 'ج.م',
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'الكابتن ياخد',
                suffixText: 'ج.م',
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          if (tier != null)
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop('delete'),
              child: const Text('امسح الشريحة'),
            ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('cancel'),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              final from = int.tryParse(fromController.text.trim());
              final amount = double.tryParse(
                  amountController.text.trim().replaceAll('٫', '.'));
              if (from == null || from < 0 || amount == null || amount < 0) {
                Navigator.of(dialogContext).pop('invalid');
                return;
              }
              Navigator.of(dialogContext)
                  .pop(DriverPayTier(minOrderValue: from, amountEgp: amount));
            },
            child: const Text('احفظ'),
          ),
        ],
      ),
    );
    fromController.dispose();
    amountController.dispose();
    if (!mounted) return;
    if (result == 'invalid') {
      _toast('اكتب رقمين صح: قيمة الطلب والمبلغ');
      return;
    }
    if (result == 'cancel') return;
    final tiers = [...rule.tiers];
    if (result == 'delete' && tier != null) {
      tiers.removeWhere((item) => identical(item, tier));
    } else if (result is DriverPayTier) {
      if (tier == null) {
        tiers.add(result);
      } else {
        final index = tiers.indexWhere((item) => identical(item, tier));
        if (index >= 0) tiers[index] = result;
      }
    }
    if (tiers.isEmpty) {
      _toast('لازم شريحة واحدة على الأقل، وإلا الكابتن هياخد صفر');
      return;
    }
    await _save(rule.copyWith(tiers: tiers), done: 'اتحفظ أجر الكابتن');
  }

  static String _egp(num value) {
    final rounded = value.roundToDouble();
    return value == rounded
        ? rounded.toStringAsFixed(0)
        : value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final state = MerchantState.instance;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        if (_loading) {
          return const Center(child: CircularProgressIndicator());
        }
        final rule = state.driverPay;
        final tiers = rule.sortedTiers;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'أجر الكابتن',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: kInk,
                          ),
                        ),
                      ),
                      Switch(
                        value: rule.enabled,
                        onChanged: (value) => _save(
                          rule.copyWith(enabled: value),
                          done:
                              value ? 'أجر الكابتن مفعّل' : 'أجر الكابتن متوقف',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'ده اللي الكابتن بياخده على توصيل الأوردر. منفصل تماماً عن سعر '
                    'التوصيل اللي العميل بيدفعه: سعر التوصيل بيتحدد من الزون، '
                    'وأجر الكابتن بيتحدد من قيمة اللي شايله.',
                    style: TextStyle(fontSize: 11.5, color: kInk, height: 1.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'شرايح الأجر',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'كل شريحة: لو قيمة الطلب وصلت للرقم ده أو أكتر، الكابتن ياخد '
                    'المبلغ المكتوب. الشريحة الأعلى اللي تنطبق هي اللي بتحسب.',
                    style: TextStyle(fontSize: 11.5, color: kInk, height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  for (final tier in tiers)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _editTier(rule, tier: tier),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: kBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tier.minOrderValue == 0
                                      ? 'أي أوردر'
                                      : 'من ${tier.minOrderValue} ج.م',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: kInk,
                                  ),
                                ),
                              ),
                              Text(
                                'الكابتن ياخد ${_egp(tier.amountEgp)} ج.م',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w900,
                                  color: kInk,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.edit_rounded,
                                  size: 15, color: kInk),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 2),
                  SoftButton(
                    label: 'أضف شريحة',
                    icon: Icons.add_rounded,
                    expand: true,
                    onTap: () => _editTier(rule),
                  ),
                  if (rule.problems.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    for (final problem in rule.problems)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          problem,
                          style: const TextStyle(
                            fontSize: 11,
                            color: kInk,
                            height: 1.4,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'مثال محسوب',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (var i = 0; i < tiers.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        _exampleLine(rule, tiers, i),
                        style: const TextStyle(
                            fontSize: 12, color: kInk, height: 1.5),
                      ),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    _splitExample(rule),
                    style:
                        const TextStyle(fontSize: 12, color: kInk, height: 1.6),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'الأوردر المتقسّم',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'لو الأوردر أكبر من حمولة كابتن واحد واتقسم على كابتنين، كل كابتن '
                    'بياخد أجر شريحة اللود اللي معاه لوحده، بالفلوس اللي في اللود ده، '
                    'مش نص أجر الأوردر كله. يعني كل واحد بيتحاسب على اللي شايله.',
                    style: TextStyle(fontSize: 11.5, color: kInk, height: 1.6),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'المبلغ ده هو القاعدة اللي الحساب بيقرأها وقت التسليم، والسجل نفسه '
                    'في أرباح الكباتن.',
                    style: TextStyle(fontSize: 11, color: kInk, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// One line of the worked example, worded the way the tier actually reads:
  /// the first tier covers everything under the next one, and the rest say
  /// "from N or more".
  static String _exampleLine(
      DriverPayRule rule, List<DriverPayTier> tiers, int index) {
    final tier = tiers[index];
    final pay = rule.amountFor(tier.minOrderValue);
    if (tiers.length == 1) {
      return 'أي أوردر ← الكابتن ياخد ${_egp(pay)} ج.م';
    }
    if (index == 0 && tier.minOrderValue == 0) {
      final next = tiers[1].minOrderValue;
      return 'أوردر أقل من $next ج.م ← الكابتن ياخد ${_egp(pay)} ج.م';
    }
    return 'أوردر من ${tier.minOrderValue} ج.م أو أكتر ← الكابتن ياخد '
        '${_egp(pay)} ج.م';
  }

  /// A worked example built from the merchant's own ladder, so the numbers on
  /// screen are his numbers and not a made-up sample.
  static String _splitExample(DriverPayRule rule) {
    final tiers = rule.sortedTiers;
    if (tiers.isEmpty) return '';
    final top = tiers.last.minOrderValue;
    final total = top <= 0 ? 300 : top + 50;
    final first = (total * 0.65).round();
    final second = total - first;
    final firstPay = rule.amountFor(first);
    final secondPay = rule.amountFor(second);
    return 'لو أوردر بـ $total ج.م اتقسم لودين: لود بـ $first ج.م و لود بـ '
        '$second ج.م، الكابتن الأول ياخد ${_egp(firstPay)} ج.م والتاني ياخد '
        '${_egp(secondPay)} ج.م، والمجموع ${_egp(firstPay + secondPay)} ج.م.';
  }
}
