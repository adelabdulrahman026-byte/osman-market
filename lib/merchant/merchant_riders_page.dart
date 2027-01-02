import 'dart:async';

import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../models.dart';
import '../services/supabase_service.dart';
import '../widgets/map_canvas.dart';
import '../widgets/othman_logo.dart';
import '../widgets/ui.dart';
import 'merchant_order_detail_page.dart';
import 'merchant_art.dart';
import 'state.dart';

/// تتبع الكباتن: خريطة صغيرة فوق فيها كل كابتن شغال، وتحتها القايمة الكاملة —
/// كل كابتن بالأوردر اللي شايله وحالته دلوقتي وتقييمه وعدد تقييمات العملاء.
///
/// الشكل ده اللي المستخدم اختاره (شكل ٦): القايمة هي الشاشة والخريطة كارت فوق.
class MerchantRidersPage extends StatefulWidget {
  const MerchantRidersPage({super.key});

  @override
  State<MerchantRidersPage> createState() => _MerchantRidersPageState();
}

class _Rider {
  _Rider({
    required this.id,
    required this.name,
    required this.phone,
    required this.vehicle,
    required this.active,
    this.order,
    this.stars = 0,
    this.ratingCount = 0,
    this.position,
    this.positionAt,
  });

  final String id;
  final String name;
  final String phone;
  final String vehicle;
  final bool active;
  final Order? order;
  final double stars;
  final int ratingCount;
  final LatLng? position;
  final DateTime? positionAt;

  /// «في الطريق» / «مستلم» / «متاح» — من حالة الأوردر نفسه.
  String get stateLabel {
    final order = this.order;
    if (order == null) return 'متاح';
    switch (order.status) {
      case OrderStatus.onTheWay:
        return order.dispatchedAt != null ? 'مستلم وفي الطريق' : 'في الطريق';
      case OrderStatus.delivered:
        return 'سلّم';
      default:
        return 'مشغول';
    }
  }

  Color get stateColor {
    final order = this.order;
    if (order == null) return kBlue;
    return order.status == OrderStatus.onTheWay
        ? const Color(0xFF0E8A4F)
        : kAmber;
  }
}

class _MerchantRidersPageState extends State<MerchantRidersPage> {
  List<_Rider> _riders = const [];
  bool _loading = true;
  MapLibreMapController? _map;
  bool _mapReady = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _map = null;
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final state = MerchantState.instance;
    await state.refreshSplitDrivers();
    final supabase = SupabaseService.instance;

    // تقييمات العملاء لكل كابتن: متوسط النجوم وعدد التقييمات.
    final ratings = <String, List<int>>{};
    // آخر موقع لكل أوردر شغال.
    final positions = <String, (LatLng, DateTime)>{};
    if (supabase.isReady) {
      final rows = await supabase.selectOrNull(
        'driver_ratings',
        columns: 'driver_id,stars,created_at',
        orderBy: 'created_at',
        ascending: false,
        limit: 500,
      );
      for (final row in rows ?? const []) {
        final id = row['driver_id']?.toString() ?? '';
        final stars = (row['stars'] as num?)?.toInt() ?? 0;
        if (id.isEmpty || stars <= 0) continue;
        ratings.putIfAbsent(id, () => []).add(stars);
      }
      final fixes = await supabase.selectOrNull(
        'order_driver_locations',
        columns: 'order_id,lat,lng,updated_at',
        limit: 200,
      );
      for (final row in fixes ?? const []) {
        final orderId = row['order_id']?.toString() ?? '';
        final lat = (row['lat'] as num?)?.toDouble();
        final lng = (row['lng'] as num?)?.toDouble();
        if (orderId.isEmpty || lat == null || lng == null) continue;
        final at = DateTime.tryParse(row['updated_at']?.toString() ?? '');
        final previous = positions[orderId];
        if (previous != null && at != null && at.isBefore(previous.$2)) continue;
        positions[orderId] = (LatLng(lat, lng), at ?? DateTime.now());
      }
    }

    // الأوردر مربوط بالكابتن باسمه: الطلب بيحمل driver_name من السيرفر،
    // وهو نفس الاسم اللي جاي من لوحة الكباتن.
    final byDriver = <String, Order>{};
    for (final order in state.orders) {
      final name = order.driverName.trim();
      if (name.isEmpty) continue;
      if (order.status != OrderStatus.onTheWay &&
          order.status != OrderStatus.confirmed &&
          order.status != OrderStatus.preparing) {
        continue;
      }
      byDriver[name] = order;
    }

    final riders = <_Rider>[];
    for (final driver in state.splitDrivers) {
      final id = driver['id']?.toString() ?? '';
      if (id.isEmpty) continue;
      final order = byDriver[(driver['name']?.toString() ?? '').trim()];
      final stars = ratings[id];
      final position = order == null ? null : positions[order.id];
      riders.add(_Rider(
        id: id,
        name: (driver['name']?.toString().trim().isNotEmpty ?? false)
            ? driver['name'].toString()
            : 'كابتن',
        phone: driver['phone']?.toString() ?? '',
        vehicle: _vehicleLabel(driver['vehicle_type']?.toString() ?? ''),
        active: driver['active'] == true && driver['blocked'] != true,
        order: order,
        stars: stars == null || stars.isEmpty
            ? 0
            : stars.reduce((a, b) => a + b) / stars.length,
        ratingCount: stars?.length ?? 0,
        position: position?.$1,
        positionAt: position?.$2,
      ));
    }
    riders.sort((a, b) {
      final aBusy = a.order == null ? 1 : 0;
      final bBusy = b.order == null ? 1 : 0;
      if (aBusy != bBusy) return aBusy - bBusy;
      return b.stars.compareTo(a.stars);
    });
    if (!mounted) return;
    setState(() {
      _riders = riders;
      _loading = false;
    });
    _drawMarkers();
  }

  static String _vehicleLabel(String type) => switch (type) {
        'motorcycle' => 'موتوسيكل',
        'car' => 'عربية',
        'tuktuk' => 'توك توك',
        'bicycle' => 'عجلة',
        'van' => 'فان',
        '' => '',
        _ => type,
      };

  Future<void> _drawMarkers() async {
    final controller = _map;
    if (controller == null || !_mapReady) return;
    await controller.clearCircles();
    for (final rider in _riders) {
      final position = rider.position;
      if (position == null) continue;
      await controller.addCircle(CircleOptions(
        geometry: position,
        circleRadius: 14,
        circleColor: rider.order == null ? '#1F5EFF' : '#0E8A4F',
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 3,
      ));
    }
  }

  int get _busyCount => _riders.where((r) => r.order != null).length;

  /// الكاميرا بتبدأ على أول كابتن عنده موقع، وإلا على الإسكندرية.
  LatLng _initialTarget() {
    for (final rider in _riders) {
      final position = rider.position;
      if (position != null) return position;
    }
    return const LatLng(31.2001, 29.9187);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text(
          'تتبع الكباتن',
          style: TextStyle(
              fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
        ),
        actions: [
          IconButton(
              tooltip: 'تحديث',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _load),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 24),
          children: [
            MerchantArtHeader(
              art: MerchantArt.riders,
              title: 'الكباتن',
              body: 'كل كابتن شغال دلوقتي، أوردره، وحركته على الخريطة',
              stats: [
                MerchantArtStat('${trNum(_busyCount)} شغال', kMint),
                MerchantArtStat('${trNum(_riders.length)} كابتن', kBlue),
              ],
            ),
            const SizedBox(height: 10),
            _mapCard(),
            const SizedBox(height: 8),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${trNum(_busyCount)} كابتن شغالين من ${trNum(_riders.length)}',
                      style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w800)),
                  const Text('التقييمات من العملاء',
                      style: TextStyle(fontSize: 10, color: kMuted)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (_loading)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_riders.isEmpty)
              const EmptyState(
                emoji: '🛵',
                title: 'مفيش كباتن مسجلين لسه',
                body: 'أول ما كابتن يسجّل هيظهر هنا بموقعه وأوردره وتقييمه',
              )
            else
              for (final rider in _riders) _riderCard(rider),
          ],
        ),
      ),
    );
  }

  Widget _mapCard() {
    final withPosition = _riders.where((r) => r.position != null).length;
    return SizedBox(
      height: 190,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            FutureBuilder<String>(
              future: loadMapStyle(),
              builder: (context, snapshot) {
                final style = snapshot.data;
                if (style == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return MapLibreMap(
                  styleString: style,
                  initialCameraPosition:
                      CameraPosition(target: _initialTarget(), zoom: 12),
                  compassEnabled: false,
                  rotateGesturesEnabled: false,
                  tiltGesturesEnabled: false,
                  onMapCreated: (controller) => _map = controller,
                  onStyleLoadedCallback: () {
                    _mapReady = true;
                    _drawMarkers();
                  },
                );
              },
            ),
            if (withPosition == 0)
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .92),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'مفيش موقع لايف لكابتن دلوقتي — القايمة تحت فيها آخر حالة لكل كابتن',
                    style: TextStyle(fontSize: 10.5, color: kInk),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _riderCard(_Rider rider) {
    final order = rider.order;
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        onTap: order == null
            ? null
            : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => MerchantOrderDetailPage(order: order)),
                ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: rider.stateColor.withValues(alpha: .12),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                rider.name.characters.first,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: rider.stateColor),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rider.vehicle.isEmpty
                        ? rider.name
                        : '${rider.name} · ${rider.vehicle}',
                    style: const TextStyle(
                        fontSize: 11.5, fontWeight: FontWeight.w900),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      [
                        if (order != null) order.code,
                        rider.stateLabel,
                        if (rider.stars > 0)
                          '★ ${rider.stars.toStringAsFixed(1)} (${trNum(rider.ratingCount)})'
                        else
                          'مفيش تقييمات',
                      ].join(' · '),
                      style: const TextStyle(fontSize: 10, color: kMuted),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: rider.stateColor.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                rider.stateLabel,
                style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: rider.stateColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
