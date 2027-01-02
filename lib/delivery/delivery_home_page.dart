import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../core/theme.dart';
import '../widgets/map_canvas.dart';
import '../widgets/ui.dart' show AppCard;
import 'delivery_pickup_page.dart';
import 'delivery_bottom_bar.dart';
import 'delivery_earnings_page.dart';
import 'delivery_trip_screen.dart';
import 'driver_papers_banner.dart';
import 'offer_card.dart';
import 'state.dart';

/// The main screen: the map, the switch that decides whether work comes in,
/// the day's money, and the trip he is on right now.
///
/// It is the whole app in one look: where he is, what he is carrying, and what
/// comes after it. The offer, when there is one, sits above the sheet in its
/// own slot, because that is a sixty-second decision and must not look like
/// part of the list underneath it.
class DeliveryHomePage extends StatefulWidget {
  const DeliveryHomePage({super.key, this.showMap = true, this.mapBackdrop});

  /// Drawn instead of the map when it is set. The platform view cannot paint in
  /// a widget test, so a render hands in a picture of the city here. Null in the
  /// app, where the map is the map.
  final Widget? mapBackdrop;

  /// The map is a platform view and cannot paint in a widget test, so a render
  /// harness turns it off and looks at the chrome around an empty map area.
  final bool showMap;

  @override
  State<DeliveryHomePage> createState() => _DeliveryHomePageState();
}

class _DeliveryHomePageState extends State<DeliveryHomePage> {
  String? _style;
  MapLibreMapController? _map;
  String? _pinnedJobId;

  /// Every symbol this screen has put on the map. They are removed before the
  /// next one is added: the old code added a pin on every rebuild and never
  /// took one off, so the map carried a duplicate pin for every state change
  /// and got slower the longer the app stayed open.
  final List<Symbol> _pins = [];
  bool _cameraBusy = false;

  @override
  void initState() {
    super.initState();
    loadMapStyle().then((s) {
      if (mounted) setState(() => _style = s);
      _pinCurrentTrip();
    });
    // The camera and the pin follow the state, not the build. Doing this from
    // build meant every notification (the poll, a push, any action) started a
    // camera animation and an addSymbol, which is what made every tap feel slow.
    DeliveryState.instance.addListener(_pinCurrentTrip);
  }

  @override
  void dispose() {
    DeliveryState.instance.removeListener(_pinCurrentTrip);
    super.dispose();
  }

  /// Only an order he is still carrying is the current one. A delivered order
  /// stays in `mine` on purpose, so the empty sheet can say what he just
  /// finished, and the old `mine.first` fallback picked that delivered row
  /// straight back up: the home sheet then showed the order he had just closed
  /// as «جاري التوصيل» with an «افتح التوصيلة» button until the next poll
  /// dropped it. The status is the whole test, not the position in the list.
  DeliveryJob? _current(DeliveryState s) {
    for (final j in s.mine) {
      if (j.status == 'onTheWay') return j;
    }
    return null;
  }

  DeliveryJob? _next(DeliveryState s, DeliveryJob? current) {
    for (final j in s.mine) {
      if (j.status != 'onTheWay') continue;
      if (current == null || j.id != current.id) return j;
    }
    return null;
  }

  double? _lat(DeliveryJob? j) {
    final v = j?.address['lat'];
    return v is num ? v.toDouble() : null;
  }

  double? _lng(DeliveryJob? j) {
    final v = j?.address['lng'];
    return v is num ? v.toDouble() : null;
  }

  /// Moves the camera to the trip he is on and leaves exactly one pin there.
  /// Runs when the state changes or the style finishes loading, never from
  /// build. A job with no pin is remembered as pinned so nothing retries it on
  /// every change.
  Future<void> _pinCurrentTrip() async {
    final c = _map;
    if (c == null || _style == null || _cameraBusy) return;
    final current = _current(DeliveryState.instance);
    if (_pinnedJobId == current?.id) return;
    _cameraBusy = true;
    try {
      _pinnedJobId = current?.id;
      final lat = _lat(current), lng = _lng(current);
      for (final pin in List<Symbol>.from(_pins)) {
        try {
          await c.removeSymbol(pin);
        } catch (_) {}
      }
      _pins.clear();
      if (lat == null || lng == null) return;
      await c.animateCamera(CameraUpdate.newLatLngZoom(LatLng(lat, lng), 15));
      final pin = await c.addSymbol(SymbolOptions(
        geometry: LatLng(lat, lng),
        iconImage: 'marker-15',
        iconSize: 1.6,
        iconColor: kInk.toString(),
      ));
      _pins.add(pin);
    } catch (_) {
      // A map that is not ready yet: the next change or the style callback
      // will try again.
    } finally {
      _cameraBusy = false;
    }
  }

  /// The three problem buttons on the trip sheet write one complaints row.
  /// The sheet waits on this: null means the row landed, a sentence means the
  /// branch was not told and is what he sees in red.
  Future<String?> _reportProblem(String orderId, String problem) =>
      DeliveryState.instance.reportProblem(orderId, problem);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DeliveryState.instance,
      builder: (context, _) {
        final s = DeliveryState.instance;
        final current = _current(s);
        final next = _next(s, current);
        final lat = _lat(current) ?? 31.2001;
        final lng = _lng(current) ?? 29.9187;
        return Scaffold(
          backgroundColor: kBg,
          body: Stack(
            children: [
              Positioned.fill(
                child: widget.mapBackdrop ??
                    (!widget.showMap
                        ? const ColoredBox(color: Color(0xFFE8EDF5))
                        : _style == null
                            ? const ColoredBox(color: Color(0xFFE8EDF5))
                            : MapLibreMap(
                                styleString: _style!,
                                initialCameraPosition: CameraPosition(
                                    target: LatLng(lat, lng), zoom: 15),
                                minMaxZoomPreference:
                                    const MinMaxZoomPreference(4, 19),
                                compassEnabled: false,
                                rotateGesturesEnabled: false,
                                tiltGesturesEnabled: false,
                                onMapCreated: (c) => _map = c,
                                onStyleLoadedCallback: _pinCurrentTrip,
                              )),
              ),
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: Align(
                    alignment: Alignment.topCenter,
                    heightFactor: 1,
                    child: Column(children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _earningsPill(s),
                          const Spacer(),
                          _onlinePill(s),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (s.workApprovalMessage case final String message)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AppCard(
                            padding: const EdgeInsets.all(12),
                            child: Text(message,
                                style:
                                    const TextStyle(color: kInk, height: 1.4)),
                          ),
                        ),
                      DriverPapersBanner(
                        licenceExpiry: s.licenceExpiry,
                        motoLicenceExpiry: s.motoLicenceExpiry,
                        insuranceExpiry: s.insuranceExpiry,
                        onCall: null,
                      ),
                    ]),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (s.offer != null) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                        child:
                            DriverOfferCard(offer: s.offer!, bottomRadius: 28),
                      ),
                      // While he is deciding on an offer the trip he is already
                      // on gets one slim line, not a second full card: two full
                      // cards at once is two things to read in sixty seconds.
                      _slimBar(current),
                    ] else
                      _sheet(current: current, next: next),
                    // The bar belongs to the screen, not to the sheet: he is on
                    // a trip most of the day, and his money and his papers are
                    // not things he should lose access to until the trip ends.
                    // It is the last child, so the sheet sits on top of it and
                    // never covers it.
                    _navBar(s),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _onlinePill(DeliveryState s) => Container(
        padding: const EdgeInsets.fromLTRB(10, 6, 14, 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
                color: Color(0x1A0A1433), blurRadius: 14, offset: Offset(0, 5))
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: s.isOnline,
              onChanged: s.changingDuty
                  ? null
                  : (value) async {
                      final error = await s.setOnline(value);
                      if (!mounted || error == null) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(error)),
                      );
                    },
              activeThumbColor: Colors.white,
              activeTrackColor: kMint,
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFFD6DEEB),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: 2),
            Text(
                s.isOnline
                    ? 'متصل'
                    : s.workApprovalMessage != null
                        ? 'غير متاح'
                        : 'مشغول',
                style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: kInk)),
          ],
        ),
      );

  Widget _earningsPill(DeliveryState s) => Container(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
                color: Color(0x1A0A1433), blurRadius: 14, offset: Offset(0, 5))
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text('أرباح اليوم',
                style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: kMuted)),
            Text('${s.todayEarnings.toStringAsFixed(0)} ج.م',
                style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: kInk)),
          ],
        ),
      );

  Widget _sheet({DeliveryJob? current, DeliveryJob? next}) => Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
                color: Color(0x140A1433), blurRadius: 24, offset: Offset(0, -6))
          ],
        ),
        // No bottom inset: the nav bar under this sheet owns the bottom edge.
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F3),
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 12),
            if (current == null)
              _emptySheet()
            else ...[
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: const Color(0xFFE4F8F0),
                        borderRadius: BorderRadius.circular(20)),
                    child: const Text('جاري التوصيل',
                        style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF08795A))),
                  ),
                  const Spacer(),
                  const Text('التوصيلة الحالية',
                      style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: kMuted)),
                ],
              ),
              const SizedBox(height: 8),
              Text('${current.zone} — ${current.addressText}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: kInk)),
              const SizedBox(height: 8),
              Row(
                children: [
                  _metric(Icons.payments_rounded,
                      'تحصيل ${current.cashToCollect.toStringAsFixed(0)} ج.م'),
                  const SizedBox(width: 14),
                  _metric(Icons.receipt_long_rounded, current.code),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: kBlue,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => current.dispatched
                          ? DeliveryTripScreen(
                              job: current,
                              onProblem: (problem) =>
                                  _reportProblem(current.id, problem),
                            )
                          : DeliveryPickupPage(
                              jobId: current.id,
                              onDispatched: (job) => Navigator.of(context)
                                  .pushReplacement(MaterialPageRoute(
                                      builder: (_) => DeliveryTripScreen(
                                          job: job,
                                          onProblem: (problem) =>
                                              _reportProblem(
                                                  job.id, problem)))),
                            ))),
                  child: Text(
                      current.dispatched ? 'افتح التوصيلة' : 'استلم من الفرع',
                      style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ),
              ),
              if (next != null) ...[
                const SizedBox(height: 12),
                const Divider(height: 1, color: kLine),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('بعدها',
                        style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: kMuted)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('${next.zone} — ${next.code}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: kInkSoft)),
                    ),
                    Text('${next.total.toStringAsFixed(0)} ج.م',
                        style: const TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: kInkSoft)),
                  ],
                ),
              ],
            ],
          ],
        ),
      );

  Widget _slimBar(DeliveryJob? current) => Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
                color: Color(0x140A1433), blurRadius: 18, offset: Offset(0, -4))
          ],
        ),
        // No bottom inset: the nav bar under this bar owns the bottom edge.
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: current == null
            ? const Text('مفيش توصيلة شغالة',
                style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: kMuted))
            : Row(
                children: [
                  Text(current.code,
                      style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: kInk)),
                  const SizedBox(width: 10),
                  Icon(Icons.payments_rounded, size: 14, color: kAmber),
                  const SizedBox(width: 4),
                  Text('تحصيل ${current.cashToCollect.toStringAsFixed(0)} ج.م',
                      style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: kInkSoft)),
                  const Spacer(),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => current.dispatched
                                ? DeliveryTripScreen(
                                    job: current,
                                    onProblem: (problem) =>
                                        _reportProblem(current.id, problem),
                                  )
                                : DeliveryPickupPage(jobId: current.id))),
                    style: TextButton.styleFrom(
                        foregroundColor: kBlue,
                        minimumSize: const Size(0, 30),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                    child: const Text('افتح التوصيلة',
                        style: TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: kBlue)),
                  ),
                ],
              ),
      );

  Widget _metric(IconData icon, String label) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: kMuted),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: kInkSoft)),
        ],
      );

  Widget _emptySheet() {
    final s = DeliveryState.instance;
    final done = [
      for (final j in s.mine)
        if (j.status == 'delivered' || j.deliveredAt != null) j
    ]..sort((a, b) =>
        (b.deliveredAt ?? b.createdAt).compareTo(a.deliveredAt ?? a.createdAt));
    final last = done.isEmpty ? null : done.first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
      child: Column(children: [
        Container(
          width: 74,
          height: 74,
          decoration: const BoxDecoration(
              color: Color(0xFFEAF1FF), shape: BoxShape.circle),
          child: const Icon(Icons.inventory_2_outlined, color: kBlue, size: 32),
        ),
        const SizedBox(height: 14),
        const Text('مفيش طلبات دلوقتي',
            style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: kInk)),
        const SizedBox(height: 6),
        Text(
            s.isOnline
                ? 'إنت متصل - أول ما يجيلك طلب هيوصلك إشعار'
                : 'إنت مش متصل - شغّل الزرار فوق عشان يوصلك طلب',
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 13,
                height: 1.5,
                fontWeight: FontWeight.w500,
                color: kMuted)),
        const SizedBox(height: 18),
        Container(height: 1, color: kLine),
        const SizedBox(height: 12),
        if (last != null)
          Text(
              'آخر طلب خلص ${_clock(last.deliveredAt ?? last.createdAt)} • ${last.total == last.total.roundToDouble() ? last.total.toStringAsFixed(0) : last.total.toStringAsFixed(2)} ج.م',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: kMuted)),
      ]),
    );
  }

  static String _clock(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m ${t.hour < 12 ? 'ص' : 'م'}';
  }

  /// One bar, shared with the account and earnings pages. Its destinations are
  /// decided in DeliveryNav, so no page can be built with a dead tab.
  Widget _navBar(DeliveryState s) =>
      const DeliveryBottomBar(current: DeliveryTab.trips);
}
