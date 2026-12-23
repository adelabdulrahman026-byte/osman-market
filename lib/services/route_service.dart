import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models.dart';
import 'supabase_service.dart';

/// One manoeuvre of a route: what to do, where, and how far it lasts.
///
/// [type] is the routing engine's own machine-readable manoeuvre name
/// (Right, Left, SlightRight, Roundabout, Finish, ...). The Arabic sentence
/// the driver reads is built from it in [arabicInstruction], never taken
/// from the engine: the engine has no Arabic output.
class RouteStep {
  const RouteStep({
    required this.type,
    required this.street,
    required this.distanceM,
    required this.timeS,
    required this.fromIndex,
    required this.toIndex,
  });

  final String type;
  final String street;
  final int distanceM;
  final int timeS;
  final int fromIndex;
  final int toIndex;

  factory RouteStep.fromJson(Map<String, dynamic> j) => RouteStep(
        type: (j['type'] as String?) ?? 'Straight',
        street: (j['street'] as String?) ?? '',
        distanceM: (j['distance_m'] as num?)?.round() ?? 0,
        timeS: (j['time_s'] as num?)?.round() ?? 0,
        fromIndex: (j['from_index'] as num?)?.round() ?? 0,
        toIndex: (j['to_index'] as num?)?.round() ?? 0,
      );

  bool get isArrival => type == 'Finish' || type == 'Arrive';

  /// The sentence the card shows, in our own words.
  String get arabicInstruction {
    final to = street.isEmpty ? '' : ' إلى $street';
    switch (type) {
      case 'Right':
      case 'TurnRight':
      case 'StartAtRight':
        return 'اتجه يمينًا$to';
      case 'Left':
      case 'TurnLeft':
      case 'StartAtLeft':
        return 'اتجه يسارًا$to';
      case 'SlightRight':
        return 'خد ميل بسيط يمين$to';
      case 'SlightLeft':
        return 'خد ميل بسيط شمال$to';
      case 'SharpRight':
        return 'لفة حادة يمين$to';
      case 'SharpLeft':
        return 'لفة حادة شمال$to';
      case 'Roundabout':
      case 'ExitRoundabout':
        return 'خد الدوران$to';
      case 'UTurn':
        return 'لفة كاملة$to';
      case 'Finish':
      case 'Arrive':
        return 'وصلت';
      default:
        return street.isEmpty ? 'كمّل على نفس الطريق' : 'كمّل على $street';
    }
  }
}

/// A planned route: the line to draw, the manoeuvres, and the totals.
class RoutePlan {
  const RoutePlan({
    required this.geometry,
    required this.steps,
    required this.distanceM,
    required this.timeS,
  });

  final List<GeoPoint> geometry;
  final List<RouteStep> steps;
  final double distanceM;
  final int timeS;

  factory RoutePlan.fromJson(Map<String, dynamic> j) {
    final raw = (j['geometry'] as List?) ?? const [];
    final geometry = <GeoPoint>[
      for (final p in raw)
        if (p is List && p.length >= 2)
          GeoPoint((p[1] as num).toDouble(), (p[0] as num).toDouble())
    ];
    final steps = <RouteStep>[
      for (final s in (j['steps'] as List?) ?? const [])
        RouteStep.fromJson(Map<String, dynamic>.from(s as Map))
    ];
    return RoutePlan(
      geometry: geometry,
      steps: steps,
      distanceM: (j['distance_m'] as num?)?.toDouble() ?? 0,
      timeS: (j['time_s'] as num?)?.round() ?? 0,
    );
  }

  bool get isUsable => geometry.length >= 2 && steps.isNotEmpty;

  /// Cumulative distance in metres from the first geometry point to each point.
  List<double> get cumulative {
    final out = <double>[0];
    for (var i = 1; i < geometry.length; i++) {
      out.add(out[i - 1] + _haversine(geometry[i - 1], geometry[i]));
    }
    return out;
  }

  static double _haversine(GeoPoint a, GeoPoint b) {
    const r = 6371000.0;
    final dLat = (b.lat - a.lat) * math.pi / 180;
    final dLng = (b.lng - a.lng) * math.pi / 180;
    final s = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(a.lat * math.pi / 180) *
            math.cos(b.lat * math.pi / 180) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return 2 * r * math.asin(math.sqrt(s));
  }
}

/// One address the customer can pick. The district matters: Alexandria has
/// more than one شارع جمال عبد الناصر, so the district is what tells them apart.
class PlaceResult {
  const PlaceResult({
    required this.formatted,
    required this.district,
    required this.street,
    required this.point,
  });

  final String formatted;
  final String district;
  final String street;
  final GeoPoint point;

  String get title => street.isNotEmpty ? street : formatted.split(',').first;

  factory PlaceResult.fromJson(Map<String, dynamic> j) => PlaceResult(
        formatted: (j['formatted'] as String?) ?? '',
        district: (j['district'] as String?) ?? '',
        street: (j['street'] as String?) ?? '',
        point: GeoPoint(
          (j['lat'] as num?)?.toDouble() ?? 0,
          (j['lng'] as num?)?.toDouble() ?? 0,
        ),
      );
}

/// Reads routes from our own backend function. The map key lives on the
/// server; nothing here can leak it, and the app works without a key at all.
class RouteService {
  RouteService._();

  static final RouteService instance = RouteService._();

  RoutePlan? _last;
  String? _lastKey;
  DateTime? _lastAt;

  /// A short-lived cache so a screen rebuild does not spend another credit.
  static const _ttl = Duration(minutes: 3);

  Future<RoutePlan?> plan(GeoPoint origin, GeoPoint destination,
      {bool force = false}) async {
    final key =
        '${origin.lat.toStringAsFixed(5)},${origin.lng.toStringAsFixed(5)}'
        '|${destination.lat.toStringAsFixed(5)},${destination.lng.toStringAsFixed(5)}';
    final at = _lastAt;
    if (!force && _last != null && _lastKey == key && at != null) {
      if (DateTime.now().difference(at) < _ttl) return _last;
    }
    final client = SupabaseService.instance.client;
    if (client == null) return null;
    try {
      final res = await client.functions.invoke('route', body: {
        'action': 'route',
        'origin': [origin.lat, origin.lng],
        'destination': [destination.lat, destination.lng],
      }).timeout(const Duration(seconds: 15));
      final data = res.data;
      if (data is! Map) return null;
      final plan = RoutePlan.fromJson(Map<String, dynamic>.from(data));
      if (!plan.isUsable) return null;
      _last = plan;
      _lastKey = key;
      _lastAt = DateTime.now();
      return plan;
    } on FunctionException catch (error) {
      debugPrint('Route failed: ${error.status} ${error.details}');
      return null;
    } catch (error) {
      debugPrint('Route failed: $error');
      return null;
    }
  }

  /// Arabic address search. One credit per call, so the caller debounces.
  Future<List<PlaceResult>> search(String query, {GeoPoint? near}) async {
    final text = query.trim();
    if (text.length < 3) return const [];
    final client = SupabaseService.instance.client;
    if (client == null) return const [];
    try {
      final res = await client.functions.invoke('route', body: {
        'action': 'search',
        'query': text,
        if (near != null) 'near': [near.lat, near.lng],
      }).timeout(const Duration(seconds: 12));
      final data = res.data;
      if (data is! Map) return const [];
      final rows = (data['results'] as List?) ?? const [];
      return [
        for (final r in rows)
          PlaceResult.fromJson(Map<String, dynamic>.from(r as Map))
      ];
    } catch (error) {
      debugPrint('Address search failed: $error');
      return const [];
    }
  }

  /// The nearest known address for a point, with how far it is from that
  /// address. Used to warn about a pin that sits on water or in an empty plot.
  Future<PlaceCheck?> checkPoint(GeoPoint point) async {
    final client = SupabaseService.instance.client;
    if (client == null) return null;
    try {
      final res = await client.functions.invoke('route', body: {
        'action': 'reverse',
        'point': [point.lat, point.lng],
      }).timeout(const Duration(seconds: 12));
      final data = res.data;
      if (data is! Map) return null;
      return PlaceCheck(
        formatted: (data['formatted'] as String?) ?? '',
        district: (data['district'] as String?) ?? '',
        distanceM: (data['distance_m'] as num?)?.toDouble() ?? 0,
      );
    } catch (error) {
      debugPrint('Point check failed: $error');
      return null;
    }
  }
}

class PlaceCheck {
  const PlaceCheck(
      {required this.formatted,
      required this.district,
      required this.distanceM});

  final String formatted;
  final String district;

  /// Metres between the dropped pin and the nearest mapped address or road.
  final double distanceM;

  /// A pin this far from anything is worth a second look, never a refusal:
  /// new buildings and unmapped compounds are normal in a growing city.
  bool get needsConfirmation => distanceM > 40;
}
