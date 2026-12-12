import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import '../widgets/othman_logo.dart';
import 'delivery_order_detail_page.dart';
import 'state.dart';

/// Driver dashboard: orders ready to claim + the driver's active deliveries.
class DeliveryDashboard extends StatelessWidget {
  const DeliveryDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DeliveryState.instance,
      builder: (context, _) {
        final state = DeliveryState.instance;
        return DefaultTabController(
          length: 2,
          child: Scaffold(
            backgroundColor: kBg,
            appBar: AppBar(
              leading: const Padding(
                  padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
              backgroundColor: kBlueDeep,
              foregroundColor: Colors.white,
              title: const Text(
                'توصيلات عثمان ماركت',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: state.refresh,
                ),
              ],
              bottom: const TabBar(
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white54,
                indicatorColor: kMint,
                tabs: [
                  Tab(text: 'متاحة'),
                  Tab(text: 'توصيلاتي'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _jobList(state.available, empty: 'مفيش طلبات جاهزة دلوقتي'),
                _jobList(state.mine, empty: 'لسه ما استلمتش طلبات'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _jobList(List<DeliveryJob> jobs, {required String empty}) {
    if (jobs.isEmpty) {
      return EmptyState(
        emoji: '🛵',
        title: empty,
        body: 'اسحب لتحديث القائمة أو استنى طلب جديد.',
      );
    }
    return RefreshIndicator(
      onRefresh: DeliveryState.instance.refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: jobs.length,
        itemBuilder: (context, i) => _jobCard(context, jobs[i]),
      ),
    );
  }

  Widget _jobCard(BuildContext context, DeliveryJob job) {
    final delivered = job.status == 'delivered';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'طلب ${job.code}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                ),
                StatusChip(
                  label: delivered
                      ? 'اتسلّم ✅'
                      : job.dispatched
                          ? 'في الطريق'
                          : job.claimed
                              ? 'استلمته — جهّز للخروج'
                              : 'جاهز للاستلام',
                  color: delivered
                      ? kMint
                      : job.dispatched
                          ? kBlue
                          : kAmber,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${job.lines.length} صنف • ${egp(job.total)}'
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
              label: job.claimed ? 'تفاصيل التوصيلة' : 'استلم الطلب',
              height: 40,
              gradient: job.claimed ? kBlueGradient : kMintGradient,
              onTap: () {
                if (job.claimed) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => DeliveryOrderDetailPage(jobId: job.id),
                    ),
                  );
                } else {
                  _claim(context, job);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _claim(BuildContext context, DeliveryJob job) async {
    final error = await DeliveryState.instance.claimOrder(job.id);
    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DeliveryOrderDetailPage(jobId: job.id),
      ),
    );
  }
}
