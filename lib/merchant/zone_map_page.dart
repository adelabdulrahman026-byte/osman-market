import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import '../models.dart';
import '../services/zone_geometry.dart';
import '../core/theme.dart';
import '../widgets/map_canvas.dart';
import '../widgets/ui.dart';
import 'state.dart';

class ZoneMapPage extends StatefulWidget {
  const ZoneMapPage({super.key, this.zone});
  final Map<String, dynamic>? zone;
  @override
  State<ZoneMapPage> createState() => _ZoneMapState();
}

class _ZoneMapState extends State<ZoneMapPage> {
  MapLibreMapController? _map;
  String? _style;
  bool _ready = false;
  Fill? _fill;
  Line? _line;
  final _dots = <Circle>[];
  final _name = TextEditingController(),
      _fee = TextEditingController(text: '12'),
      _eta = TextEditingController(text: '30');
  final _points = <LatLng>[];
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_style == null)
      loadMapStyle().then((v) {
        if (mounted) setState(() => _style = v);
      });
  }

  Future<void> _redraw() async {
    final c = _map;
    if (c == null || !_ready) return;
    if (_fill != null) {
      await c.removeFill(_fill!);
      _fill = null;
    }
    if (_line != null) {
      await c.removeLine(_line!);
      _line = null;
    }
    for (final d in _dots) {
      await c.removeCircle(d);
    }
    _dots.clear();
    if (_points.length >= 3) {
      _fill = await c.addFill(FillOptions(
          geometry: polygonGeometry(_points),
          fillColor: '#1F5EFF',
          fillOpacity: 0.22));
      _line = await c.addLine(LineOptions(
          geometry: lineGeometry(_points), lineColor: '#1F5EFF', lineWidth: 3));
    }
    for (final p in _points) {
      _dots.add(await c.addCircle(CircleOptions(
          geometry: p,
          circleRadius: 9,
          circleColor: '#1F5EFF',
          circleStrokeColor: '#FFFFFF',
          circleStrokeWidth: 3)));
    }
  }

  bool _drawing = true, _busy = false;
  @override
  void initState() {
    super.initState();
    final z = widget.zone;
    if (z != null) {
      _name.text = z['name']?.toString() ?? '';
      _fee.text = z['delivery_fee']?.toString() ?? '12';
      _eta.text = z['eta_minutes']?.toString() ?? '30';
      for (final p in z['polygon'] as List? ?? []) {
        if (p is Map && p['lat'] is num && p['lng'] is num)
          _points.add(LatLng(
              (p['lat'] as num).toDouble(), (p['lng'] as num).toDouble()));
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _fee.dispose();
    _eta.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final fee = double.tryParse(_fee.text), eta = int.tryParse(_eta.text);
    if (_name.text.trim().isEmpty ||
        _points.length < 3 ||
        fee == null ||
        !fee.isFinite ||
        fee < 0 ||
        eta == null ||
        eta <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('اكتب اسم وسعر صحيح وارسم ٣ نقاط على الأقل')));
      return;
    }
    final geometryError = ZoneGeometry.validationError(
        _points.map((p) => GeoPoint(p.latitude, p.longitude)).toList());
    if (geometryError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(geometryError)));
      return;
    }
    setState(() => _busy = true);
    final error = await MerchantState.instance.saveContentRow('zones', {
      if (widget.zone?['id'] != null) 'id': widget.zone!['id'],
      'name': _name.text.trim(),
      'delivery_fee': fee,
      'eta_minutes': eta,
      'lat': _points.map((p) => p.latitude).reduce((a, b) => a + b) /
          _points.length,
      'lng': _points.map((p) => p.longitude).reduce((a, b) => a + b) /
          _points.length,
      'radius_km': 3,
      'active': widget.zone?['active'] ?? true,
      'polygon': [
        for (final p in _points) {'lat': p.latitude, 'lng': p.longitude}
      ]
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final center = _points.isNotEmpty
        ? LatLng(
            _points.map((p) => p.latitude).reduce((a, b) => a + b) /
                _points.length,
            _points.map((p) => p.longitude).reduce((a, b) => a + b) /
                _points.length)
        : LatLng((widget.zone?['lat'] as num?)?.toDouble() ?? 30.0444,
            (widget.zone?['lng'] as num?)?.toDouble() ?? 31.2357);
    return Scaffold(
        appBar: AppBar(title: const Text('ارسم منطقة التوصيل')),
        body: Column(children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Column(children: [
                TextField(
                    controller: _name,
                    decoration: const InputDecoration(labelText: 'اسم الزون')),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                      child: TextField(
                          controller: _fee,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'سعر التوصيل ج.م'))),
                  const SizedBox(width: 8),
                  Expanded(
                      child: TextField(
                          controller: _eta,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              labelText: 'وقت التوصيل دقيقة')))
                ])
              ])),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(children: [
                Expanded(
                    child: Text(
                        _drawing
                            ? 'اضغط على الخريطة لرسم الحدود'
                            : 'حرّك الخريطة لاختيار المنطقة',
                        style: const TextStyle(fontSize: 11, color: kMuted))),
                FilterChip(
                    label: Text('رسم ${_points.length} نقاط'),
                    selected: _drawing,
                    onSelected: (v) => setState(() => _drawing = v)),
                IconButton(
                    tooltip: 'تراجع',
                    onPressed: _points.isEmpty
                        ? null
                        : () {
                            setState(() => _points.removeLast());
                            _redraw();
                          },
                    icon: const Icon(Icons.undo_rounded))
              ])),
          Expanded(
              child: _style == null
                  ? const Center(child: CircularProgressIndicator())
                  : MapLibreMap(
                      styleString: _style!,
                      initialCameraPosition:
                          CameraPosition(target: center, zoom: 14),
                      minMaxZoomPreference: const MinMaxZoomPreference(4, 19),
                      compassEnabled: false,
                      rotateGesturesEnabled: false,
                      tiltGesturesEnabled: false,
                      onMapCreated: (c) => _map = c,
                      onStyleLoadedCallback: () {
                        _ready = true;
                        _redraw();
                      },
                      onMapClick: (point, latLng) {
                        if (!_drawing) return;
                        setState(() => _points.add(latLng));
                        _redraw();
                      },
                    )),
          mapCreditLine(),
          SafeArea(
              top: false,
              child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: PrimaryButton(
                      label: 'حفظ منطقة التوصيل',
                      loading: _busy,
                      onTap: _save))),
        ]));
  }
}
