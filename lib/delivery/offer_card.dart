import 'dart:async';

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../models.dart';
import '../widgets/order_offer_map.dart';
import 'state.dart';

/// The order that came to this driver, with the minute he has to answer.
///
/// One card, two buttons, and a ring that runs out. When it reaches zero the
/// offer is gone: the server expires it and passes the order to the next
/// driver, so the card closes itself instead of pretending he can still take
/// it.
class DriverOfferCard extends StatefulWidget {
  const DriverOfferCard({super.key, required this.offer});

  final DriverOffer offer;

  @override
  State<DriverOfferCard> createState() => _DriverOfferCardState();
}

class _DriverOfferCardState extends State<DriverOfferCard> {
  Timer? _ticker;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (widget.offer.remaining == Duration.zero) {
        _ticker?.cancel();
        DeliveryState.instance.clearOffer();
        return;
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _accept() async {
    if (_busy) return;
    setState(() => _busy = true);
    final error = await DeliveryState.instance.acceptOffer();
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _reject() async {
    if (_busy) return;
    setState(() => _busy = true);
    await DeliveryState.instance.rejectOffer();
    if (!mounted) return;
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    final job = offer.job;
    final total = offer.seconds;
    const window = 60;
    final fraction = (total / window).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: kBlueDeep,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: kBlueDeep.withValues(alpha: .25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: kAmber.withValues(alpha: .18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.notifications_active_rounded,
                    color: kAmber, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job == null ? 'طلب جديد' : 'طلب ${job.code}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      job == null
                          ? 'مستني ردك'
                          : '${job.zone} • ${egp(job.total)}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                      ),
                    ),
                    if (job?.split != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          job!.split!.hasLoad
                              ? 'حملة ${job.split!.slot} من ${job.split!.of} — ${job.split!.lineIds.length} صنف عليك'
                              : 'طلبية كبيرة، متقسمة على ${job.split!.of} كباتن',
                          style: const TextStyle(
                            color: kAmber,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                width: 46,
                height: 46,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 46,
                      height: 46,
                      child: CircularProgressIndicator(
                        value: fraction,
                        strokeWidth: 3,
                        backgroundColor: Colors.white24,
                        valueColor:
                            const AlwaysStoppedAnimation<Color>(kAmber),
                      ),
                    ),
                    Text(
                      '$total',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (job != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: OrderOfferMap(
                // The shop's own point from the order payload. Null until the
                // merchant drops the pin, and the line below says so rather
                // than leaving the driver to guess why there is no map.
                market: job.hasStorePoint
                    ? GeoPoint(job.storeLat!, job.storeLng!)
                    : null,
                customer: _customerPoint(job),
              ),
            ),
            if (!job.hasStorePoint)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  'نقطة المحل لسه مش متحددة — الخريطة تظهر أول ما تتحدد',
                  style: TextStyle(color: Colors.white70, fontSize: 11.5),
                ),
              ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 46,
                  child: FilledButton(
                    onPressed: _busy ? null : _accept,
                    style: FilledButton.styleFrom(
                      backgroundColor: kMint,
                      foregroundColor: kBlueDeep,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: _busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: kBlueDeep),
                          )
                        : const Text(
                            'قبول الطلب',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 46,
                  child: OutlinedButton(
                    onPressed: _busy ? null : _reject,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white70,
                      side: const BorderSide(color: Colors.white24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: const Text('رفض'),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// The customer's pin from the order address, when it has one. No pin means
  /// no customer point, and the map draws what it can.
  static GeoPoint? _customerPoint(DeliveryJob job) {
    final lat = job.address['lat'];
    final lng = job.address['lng'];
    if (lat is num && lng is num) {
      return GeoPoint(lat.toDouble(), lng.toDouble());
    }
    return null;
  }
}
