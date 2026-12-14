import 'package:flutter/material.dart';

import '../core/theme.dart';

/// The one line a captain has to see before he rides: a paper that ran out, or
/// one that runs out inside a week. It names the paper and says what to do.
///
/// It draws nothing when all three are fine, or when none of them is known, so
/// a missing profile can never show up as a green "everything is fine".
class DriverPapersBanner extends StatelessWidget {
  const DriverPapersBanner({
    super.key,
    this.licenceExpiry,
    this.motoLicenceExpiry,
    this.insuranceExpiry,
    this.now,
    this.onCall,
  });

  final DateTime? licenceExpiry;
  final DateTime? motoLicenceExpiry;
  final DateTime? insuranceExpiry;
  final DateTime? now;
  final VoidCallback? onCall;

  static const _soonDays = 7;

  @override
  Widget build(BuildContext context) {
    final papers = <(String, DateTime?)>[
      ('رخصة القيادة', licenceExpiry),
      ('رخصة الموتوسيكل', motoLicenceExpiry),
      ('التأمين', insuranceExpiry),
    ];
    final today = now ?? DateTime.now();
    final start = DateTime(today.year, today.month, today.day);

    (String, int)? worst;
    for (final p in papers) {
      final d = p.$2;
      if (d == null) continue;
      final days =
          DateTime(d.year, d.month, d.day).difference(start).inDays;
      if (days > _soonDays) continue;
      // An expired paper always outranks one that is about to expire, and
      // between two of the same kind the longer overdue one wins.
      if (worst == null ||
          days < worst.$2 ||
          (days < 0 && worst.$2 >= 0)) {
        worst = (p.$1, days);
      }
    }
    if (worst == null) return const SizedBox.shrink();

    final name = worst.$1;
    final days = worst.$2;
    final expired = days < 0;
    final title = expired
        ? '$name منتهي من ${_ago(-days)}'
        : days == 0
            ? '$name بينتهي النهاردة'
            : '$name بينتهي كمان ${_ahead(days)}';
    final sub = expired
        ? 'متكملش شغل قبل ما تجدده'
        : 'جدده قبل ما ينتهي';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFDECEA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3C9C4)),
      ),
      child: Row(children: [
        if (onCall != null)
          Material(
            color: Colors.white,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onCall,
              child: const SizedBox(
                  width: 38,
                  height: 38,
                  child: Icon(Icons.call_outlined,
                      color: Color(0xFFD64545), size: 19)),
            ),
          )
        else
          const Icon(Icons.error_outline_rounded,
              color: Color(0xFFD64545), size: 22),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(title,
                textAlign: TextAlign.right,
                style: const TextStyle(
                    color: Color(0xFF9E2B22),
                    fontSize: 14,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(sub,
                textAlign: TextAlign.right,
                style: const TextStyle(
                    color: Color(0xFFB3352B),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600)),
          ]),
        ),
      ]),
    );
  }

  /// «يوم», «يومين», «3 أيام», «11 يوم».
  static String _ago(int days) {
    if (days == 1) return 'يوم';
    if (days == 2) return 'يومين';
    if (days <= 10) return '$days أيام';
    return '$days يوم';
  }

  static String _ahead(int days) {
    if (days == 1) return 'يوم';
    if (days == 2) return 'يومين';
    if (days <= 10) return '$days أيام';
    return '$days يوم';
  }
}
