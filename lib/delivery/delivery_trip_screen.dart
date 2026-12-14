import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../core/theme.dart';
import '../models.dart';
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
                // No route on this screen yet, so the pill stays hidden rather
                // than showing a zero.
                const TripRoutePill(),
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
