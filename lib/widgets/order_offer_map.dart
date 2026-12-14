import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:maplibre_gl/maplibre_gl.dart';

import '../core/theme.dart';
import '../models.dart';
import 'map_canvas.dart';

/// The three points of an offer, on one small map, before the driver accepts.
///
/// The market, the customer and the driver, with the route between them when
/// the route function has one, and how far it is. Built to sit inside a card in
/// a scrolling list: fixed height, every gesture off, one camera move on open
/// and never again, no streams, no timers, no location puck.
///
/// Everything is optional except the two ends of the trip, and the widget says
/// what it knows instead of going blank when something is missing.
class OrderOfferMap extends StatefulWidget {
  const OrderOfferMap({
    super.key,
    this.market,
    this.customer,
    this.driver,
    this.route = const [],
  });

  /// Where the order is picked up.
  final GeoPoint? market;

  /// Where it is going.
  final GeoPoint? customer;

  /// Where the driver is now, if the phone has a fix yet.
  final GeoPoint? driver;

  /// The road route market to customer, in order, when the route function
  /// returned one. Empty means the card shows the two ends and a straight-line
  /// distance instead.
  final List<GeoPoint> route;

  @override
  State<OrderOfferMap> createState() => _OfferMapState();
}

class _OfferMapState extends State<OrderOfferMap> {
  static const double _height = 140;
  static const double _pad = 34;

  MapLibreMapController? _map;
  String? _style;
  bool _drawn = false;

  @override
  void initState() {
    super.initState();
    loadMapStyle().then((s) {
      if (mounted) setState(() => _style = s);
    });
  }

  List<GeoPoint> get _points => [
        if (widget.market != null) widget.market!,
        if (widget.customer != null) widget.customer!,
        if (widget.driver != null) widget.driver!,
      ];

  /// The distance the card prints: the road route when there is one, the
  /// straight line otherwise, and nothing at all when there is no way to know.
  String get _distanceLabel {
    if (widget.route.length > 1) {
      var metres = 0.0;
      for (var i = 1; i < widget.route.length; i++) {
        metres += _metres(widget.route[i - 1], widget.route[i]);
      }
      return 'الطريق ${_short(metres)}';
    }
    final from = widget.market;
    final to = widget.customer;
    if (from == null || to == null) return '';
    return 'بخط مستقيم ${_short(_metres(from, to))}';
  }

  static String _short(double metres) => metres >= 1000
      ? '${(metres / 1000).toStringAsFixed(1)} كم'
      : '${metres.round()} متر';

  Future<void> _onStyleLoaded() async {
    final c = _map;
    if (c == null || _drawn) return;
    _drawn = true;
    try {
      final pin = await rootBundle.load('assets/map/pin.png');
      await c.addImage('pin', pin.buffer.asUint8List());
    } catch (_) {
      // No pin image: the customer marker falls back to a ring below.
    }

    final market = widget.market;
    final customer = widget.customer;
    final driver = widget.driver;

    // The route first, so the markers sit on top of it.
    if (widget.route.length > 1) {
      await c.addLine(LineOptions(
        geometry: [for (final p in widget.route) LatLng(p.lat, p.lng)],
        lineColor: '#1F5EFF',
        lineWidth: 4,
      ));
    }

    if (market != null) {
      await c.addCircle(CircleOptions(
        geometry: LatLng(market.lat, market.lng),
        circleRadius: 9,
        circleColor: '#16233A',
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 3,
      ));
    }

    if (customer != null) {
      await c.addSymbol(SymbolOptions(
        geometry: LatLng(customer.lat, customer.lng),
        iconImage: 'pin',
        iconSize: 0.75,
        iconAnchor: 'bottom',
      ));
    }

    if (driver != null) {
      await c.addCircle(CircleOptions(
        geometry: LatLng(driver.lat, driver.lng),
        circleRadius: 7,
        circleColor: '#1F5EFF',
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 3,
      ));
    }

    await _fitOnce();
  }

  /// One move, no animation, then the camera is never touched again. A card
  /// that pans or follows under the driver's thumb is worse than no map.
  Future<void> _fitOnce() async {
    final c = _map;
    if (c == null) return;
    final points = _points;
    if (points.isEmpty) return;
    if (points.length == 1) {
      await c.moveCamera(CameraUpdate.newLatLngZoom(
          LatLng(points.first.lat, points.first.lng), 15));
      return;
    }
    var minLat = points.first.lat, maxLat = points.first.lat;
    var minLng = points.first.lng, maxLng = points.first.lng;
    for (final p in points) {
      minLat = p.lat < minLat ? p.lat : minLat;
      maxLat = p.lat > maxLat ? p.lat : maxLat;
      minLng = p.lng < minLng ? p.lng : minLng;
      maxLng = p.lng > maxLng ? p.lng : maxLng;
    }
    if ((maxLat - minLat).abs() < 0.0002 && (maxLng - minLng).abs() < 0.0002) {
      await c.moveCamera(CameraUpdate.newLatLngZoom(
          LatLng(minLat, minLng), 15));
      return;
    }
    await c.moveCamera(CameraUpdate.newLatLngBounds(
      LatLngBounds(
          southwest: LatLng(minLat, minLng), northeast: LatLng(maxLat, maxLng)),
      left: _pad,
      top: _pad,
      right: _pad,
      bottom: _pad,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final start = widget.market ?? widget.customer ?? widget.driver;
    final distance = _distanceLabel;

    // Nothing to draw: say so in the same space, so the card keeps its shape.
    if (start == null) {
      return Container(
        height: _height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: const Color(0xFFF2F4F7),
            borderRadius: BorderRadius.circular(12)),
        child: const Text(
          'مفيش إحداثيات للطلب ده على الخريطة',
          style: TextStyle(fontSize: 11, color: kMuted),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: _height,
        child: Stack(children: [
          Positioned.fill(
            child: RepaintBoundary(
              child: _style == null
                  ? Container(color: const Color(0xFFF2F4F7))
                  : MapLibreMap(
                      styleString: _style!,
                      initialCameraPosition: CameraPosition(
                        target: LatLng(start.lat, start.lng),
                        zoom: 14,
                      ),
                      minMaxZoomPreference: const MinMaxZoomPreference(4, 19),
                      // A card in a list takes no gestures at all, so the list
                      // keeps its scroll and the map never moves under a thumb.
                      scrollGesturesEnabled: false,
                      zoomGesturesEnabled: false,
                      rotateGesturesEnabled: false,
                      tiltGesturesEnabled: false,
                      doubleClickZoomEnabled: false,
                      dragEnabled: false,
                      compassEnabled: false,
                      trackCameraPosition: false,
                      // No puck, no heading cone, no accuracy circle.
                      myLocationEnabled: false,
                      myLocationRenderMode: MyLocationRenderMode.normal,
                      myLocationTrackingMode: MyLocationTrackingMode.none,
                      onMapCreated: (c) => _map = c,
                      onStyleLoadedCallback: _onStyleLoaded,
                    ),
            ),
          ),
          // Attribution stays visible in the card, the same line the other
          // maps use, so the tiles are credited even at this size.
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              color: const Color(0xCCFFFFFF),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              child: mapCreditLine(),
            ),
          ),
          if (distance.isNotEmpty)
            Positioned(
              left: 6,
              top: 6,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: const Color(0xE6FFFFFF),
                    borderRadius: BorderRadius.circular(10)),
                child: Text(distance,
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: kInk)),
              ),
            ),
        ]),
      ),
    );
  }
}

double _metres(GeoPoint a, GeoPoint b) {
  const r = 6371000.0;
  final dLat = (b.lat - a.lat) * math.pi / 180;
  final dLng = (b.lng - a.lng) * math.pi / 180;
  final h = math.pow(math.sin(dLat / 2), 2) +
      math.cos(a.lat * math.pi / 180) *
          math.cos(b.lat * math.pi / 180) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * r * math.asin(math.sqrt(h.toDouble()));
}
