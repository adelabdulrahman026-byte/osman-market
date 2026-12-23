import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'state.dart';

/// The shop's points rate, at the top of the offers tab.
///
/// Every conversion from points to wallet money reads this number on the
/// server, so the merchant changes it once here and every customer phone
/// follows without a rebuild. One number, in the same place he already tunes
/// his offers.
class PointsRateCard extends StatelessWidget {
  const PointsRateCard({super.key});

  @override
  Widget build(BuildContext context) {
    final state = MerchantState.instance;
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final rate = state.pointsPerPound;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            onTap: () => _edit(context, rate),
            child: Row(
              children: [
                const Icon(Icons.stars_rounded, size: 20, color: kAmber),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'سعر النقاط',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: kInk,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${trNum(rate)} نقطة = ${trNum(1)} جنيه',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: kMuted,
                        ),
                      ),
                      const Text(
                        'بيتحسب على كل تحويل جديد',
                        style: TextStyle(fontSize: 10.5, color: kMuted),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.edit_rounded, color: kBlue, size: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _edit(BuildContext context, int current) async {
    final controller = TextEditingController(text: '$current');
    final rate = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('كل كام نقطة = جنيه؟'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'عدد النقاط في الجنيه',
                helperText: 'مثال: ١٠ يعني ١٠٠ نقطة = ١٠ جنيه',
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'الرقم ده بيتقرأ وقت التحويل نفسه، فالتغيير بيسري على كل عميل '
              'من أول تحويل بعده، ومش بيرجع يشيل نقاط حد اتخصمت قبل كده.',
              style: TextStyle(fontSize: 11, color: kMuted),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('رجوع'),
          ),
          TextButton(
            onPressed: () {
              final parsed = int.tryParse(
                controller.text.replaceAll(RegExp(r'[^0-9]'), ''),
              );
              Navigator.of(dialogContext).pop(parsed);
            },
            child: const Text('احفظ'),
          ),
        ],
      ),
    );
    if (rate == null || rate == current) return;
    if (rate <= 0) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الرقم لازم يكون أكبر من صفر')),
        );
      }
      return;
    }
    final error = await MerchantState.instance.setPointsPerPound(rate);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }
}
