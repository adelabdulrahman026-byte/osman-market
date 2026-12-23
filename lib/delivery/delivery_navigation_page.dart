import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme.dart';
import '../models.dart';
import '../services/location_service.dart';
import '../widgets/map_canvas.dart';

class DeliveryNavigationPage extends StatefulWidget {
  const DeliveryNavigationPage(
      {super.key, required this.destination, required this.addressText});
  final GeoPoint destination;
  final String addressText;
  @override
  State<DeliveryNavigationPage> createState() => _NavigationState();
}

class _NavigationState extends State<DeliveryNavigationPage> {
  MapLibreMapController? _map;
  String? _style;
  bool _ready = false;
  GeoPoint? _current;
  Circle? _me;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    loadMapStyle().then((s) {
      if (mounted) setState(() => _style = s);
    });
  }

  Future<void> _onStyleLoaded() async {
    final c = _map;
    if (c == null || _ready) return;
    _ready = true;
    final pin = await rootBundle.load('assets/map/pin.png');
    await c.addImage('pin', pin.buffer.asUint8List());
    await c.addSymbol(SymbolOptions(
        geometry: LatLng(widget.destination.lat, widget.destination.lng),
        iconImage: 'pin',
        iconSize: 0.85,
        iconAnchor: 'bottom'));
    await _drawMe();
  }

  Future<void> _drawMe() async {
    final c = _map;
    final p = _current;
    if (c == null || !_ready || p == null) return;
    if (_me != null) await c.removeCircle(_me!);
    _me = await c.addCircle(CircleOptions(
        geometry: LatLng(p.lat, p.lng),
        circleRadius: 7,
        circleColor: '#1F5EFF',
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 3));
  }

  Future<void> _locate() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await LocationService.instance.getCurrentPosition();
    if (!mounted) return;
    setState(() {
      _current = result.point;
      _error = result.error;
      _loading = false;
    });
    await _drawMe();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('مكان تسليم الطلب')),
      body: Column(children: [
        Padding(
            padding: const EdgeInsets.all(14),
            child:
                Text(widget.addressText, style: const TextStyle(fontSize: 13))),
        Expanded(
            child: _style == null
                ? const Center(child: CircularProgressIndicator())
                : MapLibreMap(
                    styleString: _style!,
                    initialCameraPosition: CameraPosition(
                        target: LatLng(
                            widget.destination.lat, widget.destination.lng),
                        zoom: 16),
                    minMaxZoomPreference: const MinMaxZoomPreference(4, 19),
                    compassEnabled: false,
                    rotateGesturesEnabled: false,
                    tiltGesturesEnabled: false,
                    onMapCreated: (c) => _map = c,
                    onStyleLoadedCallback: _onStyleLoaded,
                  )),
        mapCreditLine(),
        if (_error != null)
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(_error!,
                  style: const TextStyle(fontSize: 11, color: kRose))),
        const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
                'دي خريطة مكان التسليم، مش ملاحة خطوة بخطوة. افتح تطبيق الخرائط للمسار.',
                style: TextStyle(fontSize: 11, color: kMuted))),
        SafeArea(
            top: false,
            child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  Expanded(
                      child: TextButton.icon(
                          onPressed: _loading ? null : _locate,
                          icon: const Icon(Icons.my_location),
                          label:
                              Text(_loading ? 'بنحدد موقعك' : 'موقعي الحالي'))),
                  Expanded(
                      child: FilledButton.icon(
                          onPressed: () => launchUrl(
                              Uri.https('www.google.com', '/maps/dir/', {
                                'api': '1',
                                'destination':
                                    '${widget.destination.lat},${widget.destination.lng}',
                                'travelmode': 'driving'
                              }),
                              mode: LaunchMode.externalApplication),
                          icon: const Icon(Icons.navigation),
                          label: const Text('ابدأ الملاحة'))),
                ]))),
      ]));
}
