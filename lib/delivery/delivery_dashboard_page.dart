import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import '../widgets/othman_logo.dart';
import 'delivery_order_detail_page.dart';
import 'delivery_home_page.dart';
import 'offer_card.dart';
import 'state.dart';
import '../core/ar_count.dart';

/// Driver dashboard: orders ready to claim + the driver's active deliveries.
class DeliveryDashboard extends StatelessWidget {
  const DeliveryDashboard({super.key});

  /// The home screen is the map, the switch, the day's money and the trip he is
  /// on. The old list is gone: a driver is offered one order at a time, so a
  /// browsable list could only show him orders he cannot take.
  @override
  Widget build(BuildContext context) => const DeliveryHomePage();
}

class DeliveryJobCard extends StatelessWidget {
  const DeliveryJobCard({super.key, required this.job, this.onTap});

  final DeliveryJob job;
  final VoidCallback? onTap;

  static String clock(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'ص' : 'م'}';
  }

  @override
  Widget build(BuildContext context) {
    final delivered = job.status == 'delivered';
    final done = job.deliveredAt;

    return AppCard(
      padding: const EdgeInsets.all(14),
      color: delivered ? kMint.withValues(alpha: .07) : kCard,
      border: delivered
          ? Border.all(color: kMint.withValues(alpha: .28))
          : const Border(left: BorderSide(color: kAmber, width: 3)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'طلب ${job.code}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                    if (delivered && done != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          'اتسلّم ${clock(done.toLocal())}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: kMint,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (delivered)
                Row(
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: const BoxDecoration(
                        color: kMint,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.check,
                          size: 13, color: Colors.white),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'تم التسليم',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: kMint,
                      ),
                    ),
                  ],
                )
              else
                StatusChip(
                  label: job.dispatched
                      ? 'في الطريق'
                      : job.claimed
                          ? 'استلمته — جهّز للخروج'
                          : 'جاهز للاستلام',
                  color: job.dispatched ? kBlue : kAmber,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${itemsCount(job.lines.length)} • ${egp(job.total)}'
            '${job.cashToCollect > 0 ? ' • كاش عند الاستلام ${egp(job.cashToCollect)}' : ''}',
            style: const TextStyle(fontSize: 11, color: kMuted),
          ),
          const SizedBox(height: 4),
          Text(
            job.addressText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: kMuted),
          ),
          const SizedBox(height: 10),
          PrimaryButton(
            label: 'تفاصيل التوصيلة',
            height: 40,
            gradient: kBlueGradient,
            onTap: onTap,
          ),
        ],
      ),
    );
  }
}
