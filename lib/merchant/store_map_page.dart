import 'dart:math' show Point;

import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../core/maps_link.dart';
import '../core/theme.dart';
import '../widgets/map_canvas.dart';
import '../widgets/ui.dart';
import 'state.dart';
import 'store_point.dart';

/// Sets the shop's own point on the map. Every delivery starts from here, so
/// the screen says that in one line, shows the coordinate before it is saved,
/// treats "no pin yet" as its own state rather than a coordinate, and lets him
/// drag the pin after placing it, because a pin that lands on the wrong block
/// and cannot be nudged is worse than no pin.
class StoreMapPage extends StatefulWidget {
  const StoreMapPage({super.key, this.debugMapBuilder});

  /// Test seam: the real map is a device-only view, so renders draw a stand-in
  /// surface with the same tap-to-place and drag behaviour.
  final Widget Function(
    BuildContext context,
    LatLng? pin,
    void Function(LatLng point) onTap,
    void Function(LatLng point) onDrag,
  )? debugMapBuilder;

  @override
  State<StoreMapPage> createState() => _StoreMapPageState();
}

class _StoreMapPageState extends State<StoreMapPage> {
  MapLibreMapController? _map;
  String? _style;
  bool _ready = false;
  bool _busy = false;
  Circle? _pinCircle;
  LatLng? _pin;
  final _address = TextEditingController();
  final _mapsLink = TextEditingController();

  @override
  void initState() {
    super.initState();
    final state = MerchantState.instance;
    final store = state.store;
    if (store != null && store.hasPin) {
      _pin = LatLng(store.lat!, store.lng!);
      _address.text = store.address;
    }
    if (state.managedZones.isEmpty) {
      state.refreshZones().then((_) {
        if (mounted) setState(() {});
      });
    }
    loadMapStyle().then((value) {
      if (mounted) setState(() => _style = value);
    });
    if (store == null) {
      state.refreshStore().then((_) {
        if (!mounted) return;
        final loaded = MerchantState.instance.store;
        if (loaded != null && loaded.hasPin) {
          setState(() {
            _pin = LatLng(loaded.lat!, loaded.lng!);
            _address.text = loaded.address;
          });
          _drawPin();
        }
      });
    }
  }

  @override
  void dispose() {
    _map?.onFeatureDrag.remove(_onFeatureDrag);
    _address.dispose();
    super.dispose();
    _mapsLink.dispose();
  }

  /// Where the map opens when the shop has no point: the middle of his own
  /// delivery zones, which is at least his neighbourhood, so he is not hunting
  /// for the shop from the city centre.
  LatLng get _openAt {
    final pin = _pin;
    if (pin != null) return pin;
    final zones = StorePoint.zoneFocus(MerchantState.instance.managedZones);
    if (zones != null) return LatLng(zones.lat, zones.lng);
    return const LatLng(StorePoint.fallbackLat, StorePoint.fallbackLng);
  }

  Future<void> _drawPin() async {
    final controller = _map;
    if (controller == null || !_ready) return;
    if (_pinCircle != null) {
      await controller.removeCircle(_pinCircle!);
      _pinCircle = null;
    }
    final pin = _pin;
    if (pin == null) return;
    _pinCircle = await controller.addCircle(CircleOptions(
      geometry: pin,
      circleRadius: 11,
      circleColor: '#FF5470',
      circleStrokeColor: '#FFFFFF',
      circleStrokeWidth: 3,
      // Drag after placing: the point is the origin of every route, so it has
      // to be correctable by hand.
      draggable: true,
    ));
    if (!controller.onFeatureDrag.contains(_onFeatureDrag)) {
      controller.onFeatureDrag.add(_onFeatureDrag);
    }
  }

  void _onFeatureDrag(
    Point<double> point,
    LatLng origin,
    LatLng current,
    LatLng delta,
    String id,
    Annotation? annotation,
    DragEventType eventType,
  ) {
    if (annotation is! Circle) return;
    if (_pinCircle != null && annotation.id != _pinCircle!.id) return;
    if (!mounted) return;
    // The coordinate card follows the pin while it moves, not only when the
    // finger lifts.
    setState(() => _pin = current);
  }

  void _place(LatLng point) {
    setState(() => _pin = point);
    _drawPin();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// النقطة من لينك جوجل مابس: نفس اللي بتطلع من دوسة على الخريطة بالظبط،
  /// فالتوصيل ونطاق الزون بيحسبوا عليها زيها زي أي نقطة اتحطت بالإيد.
  void _placeFromLink() {
    final text = _mapsLink.text.trim();
    if (text.isEmpty) {
      _toast('الصق لينك المكان من جوجل مابس الأول');
      return;
    }
    final parsed = storePointFromMapsLink(text);
    if (parsed == null) {
      _toast('مقدرتش أقرأ النقطة من اللينك ده — افتح اللينك في جوجل مابس '
          'وخد «مشاركة» ← «نسخ اللينك» الطويل');
      return;
    }
    final point = LatLng(parsed.lat, parsed.lng);
    _place(point);
    _map?.animateCamera(CameraUpdate.newLatLngZoom(point, 17));
    FocusScope.of(context).unfocus();
    _toast('النقطة اتحددت من اللينك — راجعها على الخريطة واحفظ');
  }

  Future<void> _save() async {
    final pin = _pin;
    if (pin == null) {
      _toast('اضغط على مكان المحل على الخريطة الأول');
      return;
    }
    setState(() => _busy = true);
    final error = await MerchantState.instance.saveStorePoint(
      lat: pin.latitude,
      lng: pin.longitude,
      address: _address.text.trim(),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      _toast(error);
      return;
    }
    _toast('اتحفظ مكان المحل');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final store = MerchantState.instance.store;
    final pin = _pin;
    final warning = pin == null
        ? null
        : StorePoint.distanceWarning(pin.latitude, pin.longitude);
    final openAt = _openAt;
    // Opening on his own zones is worth saying: it explains why the map is
    // where it is, and that he still has to find the shop.
    final openedOnZones = pin == null &&
        StorePoint.zoneFocus(MerchantState.instance.managedZones) != null;
    final map = widget.debugMapBuilder != null
        ? widget.debugMapBuilder!(context, pin, _place, _place)
        : _style == null
            ? const Center(child: CircularProgressIndicator())
            : MapLibreMap(
                styleString: _style!,
                initialCameraPosition: CameraPosition(target: openAt, zoom: 13),
                minMaxZoomPreference: const MinMaxZoomPreference(4, 19),
                compassEnabled: false,
                rotateGesturesEnabled: false,
                tiltGesturesEnabled: false,
                onMapCreated: (controller) => _map = controller,
                onStyleLoadedCallback: () {
                  _ready = true;
                  _drawPin();
                },
                onMapClick: (point, latLng) => _place(latLng),
              );
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text(
          'مكان المحل',
          style: TextStyle(
              fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
        ),
      ),
      body: Column(
        children: [
          if (!(store?.hasPin ?? false))
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: AppCard(
                color: const Color(0xFFFFF7E8),
                border: Border.all(color: kAmber.withValues(alpha: 0.5)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pin == null
                          ? 'مكان المحل مش محدد'
                          : 'الدبوس اتحط، لسه محتاج تحفظ',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pin == null
                          ? 'لحد ما تحدد الدبوس، الخريطة عند الكابتن مش بتعرف تبدأ من '
                              'المحل، ومش بيقدر يشوف الطريق من المحل للعميل.'
                          : 'شوف الرقم اللي تحت، واسحب الدبوس لو مش على المحل بالظبط.',
                      style: const TextStyle(
                          fontSize: 11.5, color: kInk, height: 1.6),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      pin == null
                          ? (openedOnZones
                              ? 'الخريطة فتحت على وسط مناطق التوصيل بتاعتك. كبّر واسحب '
                                  'لحد المحل، أو دوس عليه.'
                              : 'اضغط على مكان المحل على الخريطة وحط الدبوس.')
                          : 'لحد ما تحفظ، الخريطة عند الكابتن لسه مش عارفة تبدأ من المحل.',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: kInk,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(child: map),
          mapCreditLine(),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'كل التوصيل بيبدأ من النقطة دي.',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (pin == null)
                    const Text(
                      'مفيش نقطة لسه. اضغط على الخريطة عند المحل.',
                      style: TextStyle(fontSize: 11.5, color: kMuted),
                    )
                  else ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: kBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: kLine),
                      ),
                      child: Text(
                        '${_sameAsSaved(pin, store) ? 'المحفوظ' : 'هيتحفظ'}: '
                        '${StorePoint.coordinateLineFor(pin.latitude, pin.longitude)}',
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: kInk,
                        ),
                      ),
                    ),
                    if (warning != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        warning,
                        style: const TextStyle(
                            fontSize: 11, color: kRose, height: 1.4),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _mapsLink,
                            style: const TextStyle(fontSize: 12.5),
                            textDirection: TextDirection.ltr,
                            decoration: const InputDecoration(
                              labelText: 'أو الصق لينك المحل من جوجل مابس',
                              hintText: 'https://maps.google.com/...',
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton(
                          onPressed: _placeFromLink,
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 10),
                          ),
                          child: const Text('خد النقطة',
                              style: TextStyle(fontSize: 11.5)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _address,
                      style: const TextStyle(fontSize: 13),
                      decoration: const InputDecoration(
                        labelText: 'اسم الشارع أو علامة جنب المحل (اختياري)',
                        isDense: true,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  PrimaryButton(
                    label: pin == null
                        ? 'حدد النقطة على الخريطة الأول'
                        : 'احفظ مكان المحل',
                    loading: _busy,
                    enabled: pin != null,
                    onTap: _save,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// True when the pin on screen is the point already saved for the shop, so
  /// the card can say what is stored rather than what is about to be.
  static bool _sameAsSaved(LatLng pin, StorePoint? store) {
    if (store == null || !store.hasPin) return false;
    return (store.lat! - pin.latitude).abs() < 0.0000001 &&
        (store.lng! - pin.longitude).abs() < 0.0000001;
  }
}
