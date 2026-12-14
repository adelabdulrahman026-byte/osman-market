import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:maplibre_gl/maplibre_gl.dart';
import '../core/theme.dart';
import '../models.dart';
import '../services/location_service.dart';
import '../services/route_service.dart';
import '../widgets/address_search.dart';
import '../widgets/map_canvas.dart';
import '../widgets/ui.dart';

class AddressMapPage extends StatefulWidget {
  const AddressMapPage({super.key, required this.address, required this.zones});
  final Address address;
  final List<Zone> zones;
  @override
  State<AddressMapPage> createState() => _AddressMapState();
}

class _AddressMapState extends State<AddressMapPage> {
  MapLibreMapController? _map;
  String? _style;
  GeoPoint? _point;
  Symbol? _pin;
  bool _locating = false;
  String? _error;
  bool _zonesDrawn = false;

  @override
  void initState() {
    super.initState();
    if (widget.address.hasPin)
      _point = GeoPoint(widget.address.lat, widget.address.lng);
    loadMapStyle().then((s) {
      if (mounted) setState(() => _style = s);
    });
  }

  Zone? get _zone => _point == null
      ? null
      : LocationService.instance.resolveZone(widget.zones, _point!);

  Future<void> _onStyleLoaded() async {
    final c = _map;
    if (c == null || _zonesDrawn) return;
    _zonesDrawn = true;
    final pin = await rootBundle.load('assets/map/pin.png');
    await c.addImage('pin', pin.buffer.asUint8List());
    for (final z in widget.zones.where((z) => z.isActive)) {
      if (z.polygon.length < 3) continue;
      final pts = [for (final p in z.polygon) LatLng(p.lat, p.lng)];
      await c.addFill(FillOptions(
          geometry: polygonGeometry(pts),
          fillColor: '#1F5EFF',
          fillOpacity: 0.10));
      await c.addLine(LineOptions(
          geometry: lineGeometry(pts),
          lineColor: '#1F5EFF',
          lineWidth: 2.5));
    }
    await _drawPin();
  }

  Future<void> _drawPin() async {
    final c = _map;
    if (c == null || !_zonesDrawn) return;
    if (_pin != null) {
      await c.removeSymbol(_pin!);
      _pin = null;
    }
    final p = _point;
    if (p == null) return;
    _pin = await c.addSymbol(SymbolOptions(
        geometry: LatLng(p.lat, p.lng),
        iconImage: 'pin',
        iconSize: 0.85,
        iconAnchor: 'bottom'));
  }

  /// The search sheet is a third way to place the same pin: tap and the GPS
  /// button keep working exactly as they did.
  Future<void> _openSearch() async {
    final picked = await showModalBottomSheet<GeoPoint>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddressSearchSheet(near: _point),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _point = picked;
      _error = null;
    });
    _drawPin();
  }

  Future<void> _gps() async {
    setState(() {
      _locating = true;
      _error = null;
    });
    final result = await LocationService.instance.getCurrentPosition();
    if (!mounted) return;
    setState(() {
      _locating = false;
      _error = result.error;
      if (result.point != null) _point = result.point;
    });
    final p = _point;
    if (p != null) {
      await _map?.animateCamera(
          CameraUpdate.newLatLngZoom(LatLng(p.lat, p.lng), 17));
      await _drawPin();
    }
  }

  @override
  Widget build(BuildContext context) {
    final zones = widget.zones.where((z) => z.isActive).toList();
    final center = _point ??
        (zones.isNotEmpty
            ? GeoPoint(zones.first.lat, zones.first.lng)
            : const GeoPoint(30.0444, 31.2357));
    final zone = _zone;
    return Scaffold(
      appBar: AppBar(title: const Text('حدد عنوانك على الخريطة')),
      body: Column(children: [
        Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              const Expanded(
                  child: Text('اضغط على مكان استلام الطلب',
                      style: TextStyle(fontSize: 12))),
              TextButton.icon(
                  onPressed: _openSearch,
                  icon: const Icon(Icons.search),
                  label: const Text('ابحث بالاسم')),
              TextButton.icon(
                  onPressed: _locating ? null : _gps,
                  icon: const Icon(Icons.my_location),
                  label: Text(_locating ? 'بنحدد موقعك' : 'موقعي الحالي')),
            ])),
        Expanded(
            child: _style == null
                ? const Center(child: CircularProgressIndicator())
                : MapLibreMap(
                    styleString: _style!,
                    initialCameraPosition: CameraPosition(
                        target: LatLng(center.lat, center.lng), zoom: 15),
                    minMaxZoomPreference: const MinMaxZoomPreference(4, 19),
                    compassEnabled: false,
                    rotateGesturesEnabled: false,
                    tiltGesturesEnabled: false,
                    trackCameraPosition: false,
                    onMapCreated: (c) => _map = c,
                    onStyleLoadedCallback: _onStyleLoaded,
                    onMapClick: (point, latLng) {
                      setState(() {
                        _point = GeoPoint(latLng.latitude, latLng.longitude);
                        _error = null;
                      });
                      _drawPin();
                    },
                  )),
        mapCreditLine(),
        SafeArea(
            top: false,
            child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(children: [
                  Text(
                      _error ??
                          (_point == null
                              ? 'لسه محددتش مكان الاستلام'
                              : zone == null
                                  ? 'المكان خارج نطاق التوصيل حاليًا'
                                  : '${zone.name} • التوصيل ${zone.deliveryFee} ج.م • ${zone.etaMinutes} دقيقة'),
                      style: TextStyle(
                          fontSize: 12, color: zone == null ? kRose : kInk),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                  PrimaryButton(
                      label: 'تأكيد المكان',
                      onTap: () async {
                        if (_point == null || zone == null) return;
                        // Warn, never block: a pin the map has not caught up
                        // with still saves after the customer confirms.
                        final check =
                            await RouteService.instance.checkPoint(_point!);
                        if (!mounted) return;
                        if (!await confirmUnmappedPin(context, check, _point!)) {
                          return;
                        }
                        if (mounted) Navigator.pop(context, _point);
                      }),
                ]))),
      ]),
    );
  }
}
