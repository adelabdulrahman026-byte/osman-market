import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/ui.dart';

/// الرسومات اللي المستخدم باعتها، كل واحدة لشاشة.
///
/// الخلفية السودة اتشالت من الصور نفسها، فهي بتقعد على خلفية التطبيق الفاتحة
/// من غير كارت غامق. الألوان كلها مسطّحة، مفيش تدرجات.
class MerchantArt {
  const MerchantArt._();

  static const String orders = 'assets/illustrations/orders.png';
  static const String content = 'assets/illustrations/content.png';
  static const String customers = 'assets/illustrations/customers.png';
  static const String riders = 'assets/illustrations/riders.png';
  static const String products = 'assets/illustrations/products.png';
  static const String staff = 'assets/illustrations/staff.png';
  static const String reviews = 'assets/illustrations/reviews.png';
  static const String activity = 'assets/illustrations/activity.png';
}

/// كارت الهيدر: رسمة كبيرة على جنب، والكلام والأرقام على الجنب التاني.
///
/// بيتحط في أول الشاشة، وبيظهر سواء فيه بيانات أو لأ — الرسومات مش حكر على
/// الحالة الفاضية.
class MerchantArtHeader extends StatelessWidget {
  const MerchantArtHeader({
    super.key,
    required this.art,
    required this.title,
    this.body,
    this.stats = const [],
    this.height = 96,
  });

  final String art;
  final String title;
  final String? body;
  final List<MerchantArtStat> stats;
  final double height;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 14.5, fontWeight: FontWeight.w900, color: kInk),
                ),
                if (body != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    body!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 10.5, height: 1.5, color: kMuted),
                  ),
                ],
                if (stats.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final s in stats)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: s.color.withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            s.label,
                            style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w900,
                                color: s.color),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          Image.asset(
            art,
            height: height,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
          ),
        ],
      ),
    );
  }
}

class MerchantArtStat {
  const MerchantArtStat(this.label, this.color);

  final String label;
  final Color color;
}

/// الحالة الفاضية برسمة كبيرة بدل الإيموجي.
class MerchantArtEmpty extends StatelessWidget {
  const MerchantArtEmpty({
    super.key,
    required this.art,
    required this.title,
    this.body,
    this.height = 200,
  });

  final String art;
  final String title;
  final String? body;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              art,
              height: height,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 15.5, fontWeight: FontWeight.w900, color: kInk),
            ),
            if (body != null && body!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                body!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 11.5, height: 1.7, color: kMuted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
