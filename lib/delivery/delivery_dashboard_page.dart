import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import '../widgets/othman_logo.dart';
import 'delivery_order_detail_page.dart';
import 'driver_score_page.dart';
import 'offer_card.dart';
import 'state.dart';
import '../services/supabase_service.dart';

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
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: Colors.white),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.person_rounded),
                  tooltip: 'درجتي وحسابي',
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const DriverScorePage())),
                ),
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
            body: Column(
              children: [
                const _DutyStrip(),
                Expanded(
                  child: TabBarView(
                    children: [
                      // An offer sits above the list while it is live: the card
                      // is the only place the driver can answer it.
                      Column(
                        children: [
                          if (state.offer != null)
                            DriverOfferCard(offer: state.offer!),
                          Expanded(
                            child: _jobList(state.available,
                                empty: 'مفيش طلبات جاهزة دلوقتي'),
                          ),
                        ],
                      ),
                      _jobList(state.mine, empty: 'لسه ما استلمتش طلبات'),
                    ],
                  ),
                ),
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

  /// A finished delivery has to read as finished at a glance: mint surface, a
  /// filled check, «تم التسليم» in mint and the delivery time under the code.
  /// An active row keeps a thin amber edge, so the two are told apart without
  /// reading a word.
  static String _clock(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'ص' : 'م'}';
  }

  Widget _jobCard(BuildContext context, DeliveryJob job) {
    final delivered = job.status == 'delivered';
    final done = job.deliveredAt;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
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
                            'اتسلّم ${_clock(done.toLocal())}',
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

/// A thin strip above the lists: the driver's availability switch. Turning it
/// on opens a shift, turning it off closes it, which is what attendance and
/// the worked hours in his score are built from.
class _DutyStrip extends StatefulWidget {
  const _DutyStrip();
  @override
  State<_DutyStrip> createState() => _DutyStripState();
}

class _DutyStripState extends State<_DutyStrip> {
  bool _onShift = false;
  bool _busy = false;
  bool _ready = false;
  DateTime? _since;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final client = SupabaseService.instance.client;
    if (client == null) return;
    try {
      final raw = await client.rpc('driver_shift_status');
      if (!mounted) return;
      final map = raw is Map ? Map<String, dynamic>.from(raw) : null;
      final shift = map?['shift'];
      final started = shift is Map ? shift['started_at'] : null;
      setState(() {
        _onShift = map?['on_shift'] == true;
        _since = started == null
            ? null
            : DateTime.tryParse(started.toString())?.toLocal();
        _ready = true;
      });
    } catch (_) {
      if (mounted) setState(() => _ready = false);
    }
  }

  Future<void> _toggle(bool on) async {
    final client = SupabaseService.instance.client;
    if (client == null) return;
    setState(() => _busy = true);
    try {
      await client.rpc(on ? 'driver_shift_start' : 'driver_shift_end');
      await _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('مقدرناش نغيّر حالتك. جرب تاني')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const SizedBox.shrink();
    return Container(
      color: _onShift ? kMint.withValues(alpha: .12) : Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
      child: Row(children: [
        Icon(_onShift ? Icons.wifi_tethering_rounded : Icons.wifi_tethering_off_rounded,
            size: 18, color: _onShift ? kMint : kMuted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            _onShift
                ? 'متاح — شيفتك بدأ ${_since == null ? '' : clockTime(_since!)}'
                : 'غير متاح — فعّل الاستلام عشان الطلبات تيجي عليك',
            style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: _onShift ? kInk : kMuted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Switch.adaptive(
          value: _onShift,
          activeTrackColor: kMint,
          onChanged: _busy ? null : _toggle,
        ),
      ]),
    );
  }
}
