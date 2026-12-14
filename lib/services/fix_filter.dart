import 'dart:math' as math;

/// One position as the server hands it over: where, how well, and when.
class RawFix {
  const RawFix({
    required this.lat,
    required this.lng,
    required this.accuracyM,
    required this.at,
  });

  final double lat;
  final double lng;
  final double accuracyM;
  final DateTime at;
}

/// What to draw after the filter has had its say. A null from [FixFilter.add]
/// means "do not move the marker": the fix was not worth believing.
class FilteredFix {
  const FilteredFix({
    required this.lat,
    required this.lng,
    required this.rawLat,
    required this.rawLng,
    required this.at,
  });

  final double lat;
  final double lng;

  /// Where the fix actually said, before smoothing, so a caller can log how far
  /// the marker was pulled.
  final double rawLat;
  final double rawLng;

  /// When the fix behind this position was taken. A DateTime, not an elapsed
  /// duration, so a caller can also tell a stale fix from a fresh one.
  final DateTime at;
}

/// Turns the server's fixes into a position worth drawing.
///
/// It does three things, all of them about what is impossible rather than what
/// is merely unlikely: it throws away a fix too coarse to mean anything, throws
/// away a fix implying a speed no scooter can reach, and damps the wander of a
/// fix that barely moved so a parked driver's marker stops twitching.
///
/// It does NOT stop the marker snapping onto a parallel street, and it is not
/// meant to: with fixes 3, 5 or 10 seconds apart, a rule tight enough to catch
/// that also flags most good fixes (69.7% of them at 5 s in simulation), which
/// trades a wrong road for a marker that stutters.
class FixFilter {
  FixFilter({
    this.maxAccuracyM = 30,
    this.maxSpeedMps = 25,
  });

  /// A fix worse than this is not drawn at all. The server's own bound is
  /// 5000 m, which is only a sanity check; a door is a few metres wide.
  final double maxAccuracyM;

  /// 90 km/h. No scooter in Alexandria does this, so a fix implying it is a
  /// jump, not movement.
  final double maxSpeedMps;

  FilteredFix? _last;

  void reset() => _last = null;

  /// The position to draw, or null when this fix should not move the marker.
  FilteredFix? add(RawFix fix) {
    if (!_plausible(fix)) return null;

    final last = _last;
    if (last == null) {
      return _last = FilteredFix(
          lat: fix.lat,
          lng: fix.lng,
          rawLat: fix.lat,
          rawLng: fix.lng,
          at: fix.at);
    }

    final gap = fix.at.difference(last.at).inMilliseconds / 1000.0;
    final step = _metres(last.lat, last.lng, fix.lat, fix.lng);
    if (gap > 0 && step / gap > maxSpeedMps) return null;

    // Weight the new point by how far it is, and by how coarse the fix says it
    // is: a 3 m wobble is mostly noise, an 80 m step is a real move and is
    // taken whole.
    final alpha = (step / math.max(5, 2 * math.max(fix.accuracyM, 1)))
        .clamp(0.25, 1.0);
    final lat = last.lat + (fix.lat - last.lat) * alpha;
    final lng = last.lng + (fix.lng - last.lng) * alpha;
    return _last = FilteredFix(
        lat: lat, lng: lng, rawLat: fix.lat, rawLng: fix.lng, at: fix.at);
  }

  bool _plausible(RawFix fix) {
    if (!fix.lat.isFinite || !fix.lng.isFinite || !fix.accuracyM.isFinite) {
      return false;
    }
    if (fix.lat.abs() > 90 || fix.lng.abs() > 180) return false;
    if (fix.accuracyM < 0 || fix.accuracyM > maxAccuracyM) return false;
    return true;
  }

  static double _metres(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371000.0;
    final dLat = (lat2 - lat1) * math.pi / 180;
    final dLng = (lng2 - lng1) * math.pi / 180;
    final h = math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1 * math.pi / 180) *
            math.cos(lat2 * math.pi / 180) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * r * math.asin(math.sqrt(h.toDouble()));
  }
}
