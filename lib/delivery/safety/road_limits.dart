import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

/// The road's own speed limit, read from an asset that ships inside the app.
///
/// Why an asset: the alternative is a lookup per position against some server,
/// which costs money, needs a key, and stops working in a dead zone. Alexandria
/// is 449 ways and 9,115 points, 52 KB gzipped, so it rides in the bundle and
/// answers offline in microseconds.
///
/// What is in the asset (built by `tool/road_limits/build_road_limits.py`):
/// every car road in the city box that carries a signed `maxspeed`, plus the
/// motorway and trunk roads that do not, because those are the roads where a
/// wrong default would nudge a driver who is doing nothing wrong. Untagged
/// local streets are left out and resolve to the city default.
///
/// The lookup is a grid of 0.005° cells (about 500 m), built once on first use.
/// A position is matched to the nearest segment inside [matchRadiusMeters];
/// nothing matched means nothing is mapped there, and the caller falls back.
class RoadLimits {
  RoadLimits._();

  static final RoadLimits instance = RoadLimits._();

  /// The city bundle. Adding a city is one more asset and one more entry in
  /// [assetPaths].
  static const List<String> assetPaths = <String>[
    'assets/road_limits/alexandria.json',
  ];

  /// How far from a mapped road a fix may sit and still take that road's limit.
  static const double matchRadiusMeters = 40;

  /// Cell size of the lookup grid, in degrees.
  static const double _cellDegrees = 0.005;

  bool _ready = false;
  Future<void>? _loading;
  int _cityDefault = 60;
  final Map<String, int> _classDefaults = <String, int>{};
  final List<_Segment> _segments = <_Segment>[];
  final Map<int, List<int>> _grid = <int, List<int>>{};

  bool get ready => _ready;

  int get cityDefaultKmh => _cityDefault;

  @visibleForTesting
  int get segmentCount => _segments.length;

  /// Loads the bundle once. Safe to call on every order start.
  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    try {
      for (final path in assetPaths) {
        final raw = await rootBundle.loadString(path);
        _absorb(json.decode(raw));
      }
      _ready = _segments.isNotEmpty;
    } catch (error) {
      // No bundle, no problem: the detector keeps the city default.
      debugPrint('Road limits unavailable: $error');
      _ready = false;
    }
  }

  void _absorb(Object? decoded) {
    if (decoded is! Map) return;
    final cityDefault = decoded['city_default_kmh'];
    if (cityDefault is num) _cityDefault = cityDefault.round();
    final classes = decoded['class_defaults'];
    if (classes is Map) {
      classes.forEach((key, value) {
        if (key is String && value is num) _classDefaults[key] = value.round();
      });
    }
    final ways = decoded['ways'];
    if (ways is! List) return;
    for (final way in ways) {
      if (way is! Map) continue;
      final className = way['c'] is String ? way['c'] as String : null;
      final signed = way['l'];
      final limit = signed is num ? signed.round() : defaultFor(className);
      final points = way['p'];
      if (points is! List || points.length < 2) continue;
      double? previousLat;
      double? previousLng;
      for (final point in points) {
        if (point is! List || point.length < 2) continue;
        final lat = point[0];
        final lng = point[1];
        if (lat is! num || lng is! num) continue;
        if (previousLat != null && previousLng != null) {
          _index(_Segment(
            lat1: previousLat,
            lng1: previousLng,
            lat2: lat.toDouble(),
            lng2: lng.toDouble(),
            limitKmh: limit,
          ));
        }
        previousLat = lat.toDouble();
        previousLng = lng.toDouble();
      }
    }
  }

  void _index(_Segment segment) {
    final index = _segments.length;
    _segments.add(segment);
    final latFrom =
        _cell(segment.lat1 < segment.lat2 ? segment.lat1 : segment.lat2);
    final latTo =
        _cell(segment.lat1 < segment.lat2 ? segment.lat2 : segment.lat1);
    final lngFrom =
        _cell(segment.lng1 < segment.lng2 ? segment.lng1 : segment.lng2);
    final lngTo =
        _cell(segment.lng1 < segment.lng2 ? segment.lng2 : segment.lng1);
    for (var latCell = latFrom; latCell <= latTo; latCell++) {
      for (var lngCell = lngFrom; lngCell <= lngTo; lngCell++) {
        _grid.putIfAbsent(_key(latCell, lngCell), () => <int>[]).add(index);
      }
    }
  }

  /// The signed or class-default limit for the road under this position, or
  /// null when no mapped road is within [matchRadiusMeters].
  int? limitAt(double lat, double lng) {
    if (_segments.isEmpty || !lat.isFinite || !lng.isFinite) return null;
    final latCell = _cell(lat);
    final lngCell = _cell(lng);
    var best = double.infinity;
    int? bestLimit;
    for (var dLat = -1; dLat <= 1; dLat++) {
      for (var dLng = -1; dLng <= 1; dLng++) {
        final bucket = _grid[_key(latCell + dLat, lngCell + dLng)];
        if (bucket == null) continue;
        for (final index in bucket) {
          final distance = _segments[index].distanceTo(lat, lng);
          if (distance < best) {
            best = distance;
            bestLimit = _segments[index].limitKmh;
          }
        }
      }
    }
    if (best > matchRadiusMeters) return null;
    return bestLimit;
  }

  /// The class default for a highway tag, falling back to the city default.
  int defaultFor(String? highwayClass) =>
      _classDefaults[highwayClass] ?? _cityDefault;

  static int _cell(double degrees) => (degrees / _cellDegrees).floor();

  static int _key(int latCell, int lngCell) => latCell * 100000 + lngCell;
}

@immutable
class _Segment {
  const _Segment({
    required this.lat1,
    required this.lng1,
    required this.lat2,
    required this.lng2,
    required this.limitKmh,
  });

  final double lat1;
  final double lng1;
  final double lat2;
  final double lng2;
  final int limitKmh;

  /// Metres from the point to this segment, flat-earth at this latitude. The
  /// numbers involved are tens of metres, so the approximation is far below
  /// GPS noise.
  double distanceTo(double lat, double lng) {
    const metersPerDegreeLat = 110540.0;
    final metersPerDegreeLng = 111320.0 * math.cos(lat * math.pi / 180.0);
    final ax = (lng1 - lng) * metersPerDegreeLng;
    final ay = (lat1 - lat) * metersPerDegreeLat;
    final bx = (lng2 - lng) * metersPerDegreeLng;
    final by = (lat2 - lat) * metersPerDegreeLat;
    final dx = bx - ax;
    final dy = by - ay;
    final lengthSquared = dx * dx + dy * dy;
    var t = 0.0;
    if (lengthSquared > 0) {
      t = -(ax * dx + ay * dy) / lengthSquared;
      if (t < 0) t = 0;
      if (t > 1) t = 1;
    }
    final closestX = ax + dx * t;
    final closestY = ay + dy * t;
    return math.sqrt(closestX * closestX + closestY * closestY);
  }
}
