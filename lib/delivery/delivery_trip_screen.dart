import 'dart:async';

import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../core/theme.dart';
import '../models.dart';
import '../services/route_service.dart';
import '../widgets/map_canvas.dart';
import 'delivery_proof_page.dart';
import 'delivery_trip_page.dart';
import 'delivery_trip_sheet.dart';
import 'safety/speed_nudge.dart';
import 'state.dart';

/// TEMPORARY. True only in a build made with --dart-define=TEMP_SPEED_TEST=true,
/// and false when that key is absent, which is every normal build.
///
/// It adds one control to the trip screen that feeds the speeding warning a
/// synthetic run, so the banner, the sound and the haptic can be proved on a
/// handset without a ride. It goes out with the next build and comes straight
/// back out after it.
const bool _speedTestEnabled = bool.fromEnvironment('TEMP_SPEED_TEST');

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
    this.mapBackdrop,
    this.onBack,
    this.onProblem,
    this.onDelivered,
  });

  final DeliveryJob job;

  /// Drawn instead of the map when it is set; a render hands in a picture of
  /// the city, because the platform view cannot paint in a widget test. Null in
  /// the app, where the map is the map.
  final Widget? mapBackdrop;
  final VoidCallback? onBack;

  /// Passed straight to the sheet's three problem buttons. Null keeps the
  /// section off the sheet rather than drawing buttons that do nothing.
  final Future<String?> Function(String problem)? onProblem;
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

  /// The temporary speed-test run, all of it inert unless the flag above is on.
  Timer? _speedTestTimer;
  bool _speedTestRunning = false;
  bool _speedTestDone = false;
  int _speedTestLeft = 0;
  int _speedTestStep = 0;
  double _speedTestLat = 0;
  double _speedTestLng = 0;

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
    _speedTestTimer?.cancel();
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

  /// Twelve fixes, five seconds apart, at 80 km/h on a road whose limit is 60:
  /// the cadence of a real ride, through the same gate and the same banner.
  ///
  /// They start 2 km away from the customer so the 150 m "parking is not
  /// speeding" bubble cannot swallow the run, and they carry a good accuracy
  /// and speed error so the filters treat them like a real fix on an open road.
  void _startSpeedTest() {
    if (_speedTestRunning) return;
    final anchor = _point ?? const GeoPoint(31.2156, 29.9553);
    setState(() {
      _speedTestRunning = true;
      _speedTestDone = false;
      _speedTestLeft = 12;
      _speedTestStep = 0;
      _speedTestLat = anchor.lat + 0.018;
      _speedTestLng = anchor.lng;
    });
    _speedTestTimer?.cancel();
    _speedTestTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      // One step is 0.001 degrees of latitude, about 111 m: 80 km/h over five
      // seconds, so the ground covered matches the speed being reported.
      final lat = _speedTestLat - _speedTestStep * 0.001;
      SpeedNudge.instance.onFix(SpeedFix(
        lat: lat,
        lng: _speedTestLng,
        at: DateTime.now(),
        speedKmh: 80,
        speedErrorMps: 0.5,
        accuracyM: 8,
      ));
      setState(() {
        _speedTestStep += 1;
        _speedTestLeft -= 1;
        if (_speedTestLeft <= 0) {
          _speedTestRunning = false;
          _speedTestDone = true;
          timer.cancel();
        }
      });
    });
  }

  Widget _speedTestChip() => Material(
        color: const Color(0xFF43201C),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: _speedTestRunning ? null : _startSpeedTest,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.science_outlined, color: Colors.white, size: 17),
              const SizedBox(width: 6),
              Text(
                  _speedTestRunning
                      ? 'تجربة… $_speedTestLeft'
                      : _speedTestDone
                          ? 'التجربة خلصت'
                          : 'جرّب تحذير السرعة',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final point = _point;
    final target = point ?? const GeoPoint(31.2156, 29.9553);
    return Scaffold(
      backgroundColor: kBg,
      body: Stack(children: [
        Positioned.fill(
          child: widget.mapBackdrop ??
              (_style == null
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
                    )),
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
                    onTap:
                        widget.onBack ?? () => Navigator.of(context).maybePop(),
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
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
              child: Row(children: [
                if (_speedTestEnabled) _speedTestChip(),
                const Spacer(),
                TripNavChip(
                  onTap: point == null ? null : _openNavigation,
                ),
              ]),
            ),
            DeliveryTripSheet(
              job: widget.job,
              onProblem: widget.onProblem,
              onDelivered: widget.onDelivered ?? _openProof,
            ),
          ]),
        ),
      ]),
    );
  }
}
