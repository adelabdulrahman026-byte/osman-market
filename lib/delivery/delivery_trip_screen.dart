import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../core/theme.dart';
import '../models.dart';
import '../services/route_service.dart';
import '../widgets/map_canvas.dart';
import 'delivery_proof_page.dart';
import 'delivery_trip_page.dart';
import 'delivery_trip_sheet.dart';
import 'state.dart';

/// The trip screen: the map holds the top of the screen and the sheet holds the
/// customer, the order and the cash.
///
/// «الملاحة» opens the turn-by-turn page on top of this one. That page draws
/// the route and the driver dot; this screen deliberately does not, so there is
/// only one place that owns the navigation.
class DeliveryTripScreen extends StatefulWidget {
  const DeliveryTripScreen({
    super.key,
    required this.job,
    this.onBack,
    this.onCall,
    this.onChat,
    this.onCopyNote,
    this.onProblem,
    this.onDelivered,
  });

  final DeliveryJob job;
  final VoidCallback? onBack;
  final VoidCallback? onCall;
  final VoidCallback? onChat;
  final VoidCallback? onCopyNote;
  final void Function(String problem)? onProblem;
  final VoidCallback? onDelivered;

  @override
  State<DeliveryTripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends State<DeliveryTripScreen> {
  String? _style;
  MapLibreMapController? _map;
  RoutePlan? _plan;
  Symbol? _shopPin;
  Symbol? _customerPin;

  /// The customer's point, when the order carries one. Null means the address
  /// never got a pin, and then «الملاحة» has nothing to navigate to and stays
  /// off rather than opening a map on the wrong street.
  GeoPoint? get _point {
    final a = widget.job.address;
    final lat = (a['lat'] as num?)?.toDouble();
    final lng = (a['lng'] as num?)?.toDouble();
    if (lat != null && lng != null) return GeoPoint(lat, lng);
    return null;
  }

  @override
  void initState() {
    super.initState();
    loadMapStyle().then((s) {
      if (mounted) setState(() => _style = s);
    });
  }

  /// The shop, when the order carries one. Null means no pin was ever dropped
  /// for the branch, and then the overview is the customer point alone rather
  /// than a line from somewhere invented.
  GeoPoint? get _shop {
    final job = widget.job;
    if (!job.hasStorePoint) return null;
    return GeoPoint(job.storeLat!, job.storeLng!);
  }

  /// Once the style is up: put the shop and the customer on the map, and plan
  /// the leg the pill describes. One plan per screen, cached by the service, so
  /// a rebuild never costs another routing credit.
  Future<void> _onStyle() async {
    final c = _map;
    if (c == null) return;
    final shop = _shop;
    final customer = _point;
    try {
      if (shop != null) {
        _shopPin = await c.addSymbol(SymbolOptions(
          geometry: LatLng(shop.lat, shop.lng),
          iconImage: 'marker-15',
          iconSize: 1.5,
          iconColor: kAmber.toString(),
        ));
      }
      if (customer != null) {
        _customerPin = await c.addSymbol(SymbolOptions(
          geometry: LatLng(customer.lat, customer.lng),
          iconImage: 'marker-15',
          iconSize: 1.5,
          iconColor: kBlue.toString(),
        ));
      }
    } catch (_) {
      // A map that is not ready: the pill still fills in from the route below.
    }
    if (shop == null || customer == null) return;
    final plan = await RouteService.instance.plan(shop, customer);
    if (!mounted || plan == null) return;
    setState(() => _plan = plan);
  }

  @override
  void dispose() {
    _shopPin = null;
    _customerPin = null;
    super.dispose();
  }

  /// «تم التسليم» opens the photo screen for this order. The upload and the
  /// close happen there, so this screen does not guess at either.
  void _openProof() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => DeliveryProofPage(job: widget.job),
    ));
  }

  void _openNavigation() {
    final point = _point;
    if (point == null) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => DeliveryTripPage(
        destination: point,
        addressText: widget.job.addressText,
        customerPhone: widget.job.customerPhone,
        orderCreatedAt: widget.job.createdAt,
        driverAssignedAt: widget.job.driverAssignedAt,
        market: widget.job.hasStorePoint
            ? GeoPoint(widget.job.storeLat!, widget.job.storeLng!)
            : null,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final point = _point;
    final target = point ?? const GeoPoint(31.2156, 29.9553);
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(children: [
        Positioned.fill(
          child: _style == null
              ? const ColoredBox(color: Color(0xFFE9EDF3))
              : MapLibreMap(
                  styleString: _style!,
                  initialCameraPosition: CameraPosition(
                    target: LatLng(target.lat, target.lng),
                    zoom: 16,
                  ),
                  compassEnabled: false,
                  rotateGesturesEnabled: false,
                  tiltGesturesEnabled: false,
                  trackCameraPosition: false,
                  myLocationEnabled: false,
                  onMapCreated: (c) => _map = c,
                  onStyleLoadedCallback: _onStyle,
                ),
        ),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Row(children: [
                Material(
                  color: Colors.white,
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: widget.onBack ?? () => Navigator.of(context).maybePop(),
                    child: const SizedBox(
                        width: 42,
                        height: 42,
                        child: Icon(Icons.chevron_left_rounded,
                            color: kInk, size: 24)),
                  ),
                ),
                const Spacer(),
                // Filled in from the shop-to-customer route once it answers;
                // hidden until then rather than showing a zero.
                TripRoutePill(
                  minutes: _plan == null ? null : (_plan!.timeS / 60).round(),
                  km: _plan == null ? null : _plan!.distanceM / 1000,
                ),
              ]),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(left: 14, bottom: 12),
              child: Align(
                alignment: Alignment.centerRight,
                child: TripNavChip(
                  onTap: point == null ? null : _openNavigation,
                ),
              ),
            ),
            DeliveryTripSheet(
              job: widget.job,
              onCall: widget.onCall,
              onChat: widget.onChat,
              onCopyNote: widget.onCopyNote,
              onProblem: widget.onProblem,
              onDelivered: widget.onDelivered ?? _openProof,
            ),
          ]),
        ),
      ]),
    );
  }
}
