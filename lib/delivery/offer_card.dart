import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models.dart';
import '../services/route_service.dart';
import 'state.dart';
import '../core/ar_count.dart';

/// The offer, as the driver meets it: a white sheet over the live map with the
/// seconds he has left, what the trip is worth, and one swipe to take it.
///
/// The count comes from the offer row's own expiry, never from a local sixty,
/// because pg_cron expires offers on the server every thirty seconds and a
/// local clock drifts the moment the app is backgrounded. When it reaches zero
/// the card closes itself and sends nothing: the server has already expired
/// that offer and a decline would be a lie.
class DriverOfferCard extends StatefulWidget {
  const DriverOfferCard({
    super.key,
    required this.offer,
    this.driverPoint,
    this.bottomRadius = 0,
  });

  /// Rounded at the bottom when the card floats over the screen instead of
  /// sitting on the bottom edge.
  final double bottomRadius;

  final DriverOffer offer;

  /// The driver's own last fix, for the distance line. Null means the line is
  /// not drawn, which is also what happens while the store has no coordinates.
  final ({double lat, double lng})? driverPoint;

  @override
  State<DriverOfferCard> createState() => _DriverOfferCardState();
}

class _DriverOfferCardState extends State<DriverOfferCard> {
  Timer? _ticker;
  double? _routeKm;
  int? _routeMinutes;
  bool _busy = false;
  double _drag = 0;
  bool _settling = false;

  static const double _trackWidth = 308;
  static const double _trackHeight = 54;
  static const double _barWidth = 318;
  static const double _barHeight = 7.5;
  static const Duration _window = Duration(seconds: 60);

  @override
  void initState() {
    super.initState();
    unawaited(_planRoute());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (widget.offer.seconds <= 0) {
        _ticker?.cancel();
        // Expired on the server: close, and do not decline.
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

  bool get _staleError {
    final text = _lastError ?? '';
    return text.contains('مش معروض') ||
        text.contains('حد تاني') ||
        text.contains('اتقبل') ||
        text.contains('اتسجل');
  }

  String? _lastError;

  Future<void> _accept() async {
    if (_busy) return;
    setState(() => _busy = true);
    final error = await DeliveryState.instance.acceptOffer();
    if (!mounted) return;
    _lastError = error;
    if (error == null || _staleError) {
      // Either it landed, or the card was stale: both end with no card.
      DeliveryState.instance.clearOffer();
      if (error != null) unawaited(DeliveryState.instance.refresh());
      setState(() => _busy = false);
      return;
    }
    setState(() {
      _busy = false;
      _drag = 0;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _reject() async {
    if (_busy) return;
    setState(() => _busy = true);
    await DeliveryState.instance.rejectOffer();
    if (!mounted) return;
    DeliveryState.instance.clearOffer();
    setState(() => _busy = false);
  }

  void _onDragUpdate(DragUpdateDetails d) {
    if (_busy || _settling) return;
    setState(() {
      _drag = (_drag - d.delta.dx).clamp(0.0, _trackWidth - _trackHeight);
    });
  }

  void _onDragEnd(DragEndDetails d) {
    if (_busy || _settling) return;
    final max = _trackWidth - _trackHeight;
    if (_drag >= max * 0.8) {
      setState(() => _settling = true);
      _accept();
      return;
    }
    setState(() => _drag = 0);
  }

  /// Which load of a split order this is, and how much of it is his. A load
  /// with no slot yet is a big order shared between captains, and it says so
  /// without inventing a load number for him.
  String? get _loadLine {
    final job = widget.offer.job;
    final split = job?.split;
    if (job == null || split == null) return null;
    if (!split.hasLoad) {
      return 'طلبية كبيرة، متقسمة على ${split.of} كباتن';
    }
    final mine = split.loadOf(job.lines).length;
    return 'حملة ${split.slot} من ${split.of} — ${itemsCount(mine)} عليك';
  }

  /// The real ride to the branch, not the crow's line: distance and minutes in
  /// motorbike terms. The straight line below is what shows until this answers,
  /// so the card never waits on the network to say something.
  Future<void> _planRoute() async {
    final p = widget.driverPoint;
    final job = widget.offer.job;
    if (p == null || job == null || !job.hasStorePoint) return;
    final plan = await RouteService.instance
        .plan(GeoPoint(p.lat, p.lng), GeoPoint(job.storeLat!, job.storeLng!));
    if (!mounted || plan == null) return;
    setState(() {
      _routeKm = plan.distanceM / 1000;
      _routeMinutes = (plan.timeS / 60).round();
    });
  }

  double get _distanceKm {
    final p = widget.driverPoint;
    final job = widget.offer.job;
    if (p == null || job == null || !job.hasStorePoint) return -1;
    const r = 6371.0;
    double rad(double v) => v * math.pi / 180.0;
    final dLat = rad(job.storeLat! - p.lat);
    final dLng = rad(job.storeLng! - p.lng);
    final a = math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(p.lat)) *
            math.cos(rad(job.storeLat!)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * r * math.asin(math.min(1, math.sqrt(a)));
  }

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    final job = offer.job;
    final left = offer.seconds;
    final fraction = (left / _window.inSeconds).clamp(0.0, 1.0);
    final km = _distanceKm;
    final cash = job != null && job.cashToCollect > 0;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: const Radius.circular(28),
          bottom: Radius.circular(widget.bottomRadius),
        ),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1F0A1433), blurRadius: 24, offset: Offset(0, -6)),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('عرض توصيل جديد',
              style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF8895AF))),
          const SizedBox(height: 2),
          Text('$left',
              style: const TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 45,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  color: kInk)),
          const Text('ثانية',
              style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: kMuted)),
          const SizedBox(height: 10),
          // Remaining time, anchored to the right edge and draining toward it.
          SizedBox(
            width: _barWidth,
            height: _barHeight,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(_barHeight),
              child: Row(
                children: [
                  Expanded(
                    flex: (fraction * 1000).round().clamp(1, 999),
                    child: Container(color: kAmber),
                  ),
                  Expanded(
                    flex: ((1 - fraction) * 1000).round().clamp(1, 999),
                    child: Container(color: const Color(0xFFF9E2B8)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          // The order's own zone once it is here. Until then the card says it
          // is fetching: «منطقة غير معروفة» was never a fact about the order,
          // only a payload the card had not received.
          Text(_zoneText(job),
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: job == null ? 19 : 32,
                  fontWeight: FontWeight.w800,
                  color: job == null ? kMuted : kInk)),
          if (_loadLine != null) ...[
            const SizedBox(height: 6),
            Text(_loadLine!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF9A6200))),
          ],
          if (_routeKm != null || km >= 0) ...[
            const SizedBox(height: 2),
            Text(
                _routeKm != null
                    ? '${_routeKm!.toStringAsFixed(1)} كم · ${_routeMinutes ?? 0} دقيقة منك'
                    : '${km.toStringAsFixed(1)} كم منك',
                style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: kMuted)),
          ],
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(job == null ? '—' : job.total.toStringAsFixed(0),
                  style: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: kInk)),
              const SizedBox(width: 4),
              const Text('ج.م',
                  style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: kInkSoft)),
            ],
          ),
          // Cash is a claim about the order, so it is only drawn once the order
          // is here, with the amount he will actually collect. With no order the
          // old card said «مدفوع بالفعل» over a cash order, which is the one
          // line a captain must never be wrong on.
          if (job != null) ...[
            const SizedBox(height: 4),
            Text(
                cash
                    ? 'تحصيل كاش ${_money(job.cashToCollect)} ج.م عند التسليم'
                    : 'مدفوع بالفعل — مفيش كاش',
                style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFA8B1C4))),
          ],
          const SizedBox(height: 16),
          _swipeTrack(),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _busy ? null : _reject,
            style: TextButton.styleFrom(
              foregroundColor: kMuted,
              minimumSize: const Size(0, 36),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('رفض',
                style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: kMuted)),
          ),
        ],
      ),
    );
  }

  /// The zone line: the order's own zone once it is here, and a plain
  /// statement that it is still coming until then.
  String _zoneText(DeliveryJob? job) {
    if (job == null) return 'بنجيب تفاصيل الطلب…';
    final zone = job.zone.trim();
    return zone.isEmpty ? 'منطقة غير محددة' : zone;
  }

  static String _money(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  Widget _swipeTrack() {
    final max = _trackWidth - _trackHeight;
    final passed = _drag >= max * 0.4;
    return SizedBox(
      width: _trackWidth,
      height: _trackHeight,
      child: Stack(
        children: [
          Container(
            width: _trackWidth,
            height: _trackHeight,
            decoration: BoxDecoration(
                color: const Color(0xFFF3F6FD),
                borderRadius: BorderRadius.circular(_trackHeight / 2)),
          ),
          if (_drag > 0)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                width: _drag + _trackHeight,
                height: _trackHeight,
                decoration: BoxDecoration(
                    color: const Color(0xFFCDE6DE),
                    borderRadius: BorderRadius.circular(_trackHeight / 2)),
              ),
            ),
          Positioned(
            left: 0,
            right: _drag + _trackHeight,
            top: 0,
            bottom: 0,
            child: Center(
              child: Text(passed ? 'كمل' : 'اسحب للقبول',
                  style: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: kInkSoft)),
            ),
          ),
          Positioned(
            right: _drag,
            top: 0,
            child: GestureDetector(
              onHorizontalDragUpdate: _onDragUpdate,
              onHorizontalDragEnd: _onDragEnd,
              child: Container(
                width: _trackHeight,
                height: _trackHeight,
                decoration:
                    const BoxDecoration(color: kMint, shape: BoxShape.circle),
                child: _busy
                    ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.chevron_left_rounded,
                        color: Colors.white,
                        size: 28,
                        textDirection: TextDirection.ltr),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
