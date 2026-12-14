import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

import '../core/format.dart';
import '../models.dart';
import 'zone_geometry.dart';

class LocationResult {
  const LocationResult({
    this.point,
    this.error,
    this.permissionDenied = false,
    this.serviceDisabled = false,
    this.accuracyM,
    this.fixTime,
  });

  final GeoPoint? point;
  final String? error;
  final bool permissionDenied;
  final bool serviceDisabled;

  /// How wide the fix was, in metres, straight from the phone. Null when the
  /// device does not report it; the address page treats that as "cannot say".
  final double? accuracyM;

  /// When the fix was taken. The address page refuses to treat an old fix as
  /// where the customer is standing.
  final DateTime? fixTime;

  bool get success => point != null;
}

class LocationService {
  LocationService._();

  static final LocationService instance = LocationService._();


  String? _placeCache;
  GeoPoint? _placeFor;

  /// Human readable place name for [point] (neighbourhood and city), Arabic.
  /// Uses OpenStreetMap Nominatim: free, no key, light use only. Returns null
  /// when the lookup fails so callers can fall back to the delivery zone name.
  Future<String?> placeName(GeoPoint point) async {
    final cached = _placeFor;
    if (cached != null &&
        _placeCache != null &&
        distanceKm(cached.lat, cached.lng, point.lat, point.lng) < .3) {
      return _placeCache;
    }
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': point.lat.toString(),
        'lon': point.lng.toString(),
        'zoom': '16',
        'accept-language': 'ar',
      });
      final response = await http.get(uri, headers: {
        'User-Agent': 'OthmanMarket/1.5 (customer app)',
      }).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) return null;
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      final a = (data is Map ? data['address'] : null) as Map?;
      if (a == null) return null;
      final parts = <String>[];
      for (final key in [
        'neighbourhood',
        'suburb',
        'quarter',
        'city_district',
        'village',
        'town',
        'city',
        'state'
      ]) {
        final v = a[key]?.toString().trim();
        if (v != null && v.isNotEmpty && !parts.contains(v)) parts.add(v);
        if (parts.length == 2) break;
      }
      if (parts.isEmpty) return null;
      _placeCache = parts.join('، ');
      _placeFor = point;
      return _placeCache;
    } catch (error) {
      debugPrint('Place lookup failed');
      return null;
    }
  }

  Future<LocationResult> getCurrentPosition() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        return const LocationResult(
          serviceDisabled: true,
          error: 'خدمة الموقع مقفولة. افتح GPS من إعدادات الموبايل وجرب تاني.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        return const LocationResult(
          permissionDenied: true,
          error: 'محتاجين إذن الموقع علشان نحدد الزون والتوصيل بدقة.',
        );
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(
          permissionDenied: true,
          error: 'إذن الموقع متقفل نهائيًا. افتح إعدادات التطبيق وفعّل الموقع.',
        );
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 14),
        ),
      );
      return LocationResult(
          point: GeoPoint(position.latitude, position.longitude),
          accuracyM: position.accuracy,
          fixTime: position.timestamp);
    } catch (error) {
      debugPrint('Location failed: $error');
      return const LocationResult(
        error: 'مقدرناش نحدد موقعك. جرّب تاني أو اختار منطقتك يدوي.',
      );
    }
  }

  /// The nearest active zone whose polygon or fallback radius contains the point.
  Zone? resolveZone(List<Zone> zones, GeoPoint point) {
    Zone? best;
    var bestDistance = double.infinity;
    for (final zone in zones) {
      if (!zone.isActive) continue;
      final distance = distanceKm(point.lat, point.lng, zone.lat, zone.lng);
      final contains = zone.polygon.length >= 3
          ? containsPolygon(zone.polygon, point)
          : distance <= zone.radiusKm;
      if (contains && distance < bestDistance) {
        best = zone;
        bestDistance = distance;
      }
    }
    return best;
  }

  bool containsPolygon(List<GeoPoint> vertices, GeoPoint point) =>
      ZoneGeometry.contains(vertices, point);

  Zone? nearestZone(List<Zone> zones, GeoPoint point) {
    Zone? best;
    var bestDistance = double.infinity;
    for (final zone in zones) {
      final distance = distanceKm(point.lat, point.lng, zone.lat, zone.lng);
      if (distance < bestDistance) {
        best = zone;
        bestDistance = distance;
      }
    }
    return best;
  }
}
