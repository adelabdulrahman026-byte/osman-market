import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:maplibre_gl/maplibre_gl.dart';
import '../core/theme.dart';

const String kMapStyleAsset = 'assets/map/bright_ar.json';
const String kMapCredit = '© OpenStreetMap · OpenFreeMap';

String? _cachedStyle;

/// Bundled OpenFreeMap "Bright" style, labels in Arabic first, city labels
/// removed so nothing sits under the pin.
Future<String> loadMapStyle() async =>
    _cachedStyle ??= await rootBundle.loadString(kMapStyleAsset);

Widget mapCreditLine() => Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: const Text(kMapCredit,
          textDirection: TextDirection.ltr,
          style: TextStyle(fontSize: 10, color: kInk)),
    );

List<List<LatLng>> polygonGeometry(List<LatLng> points) => [
      [
        for (final p in points) p,
        points.first,
      ]
    ];

List<LatLng> lineGeometry(List<LatLng> points) => [
      for (final p in points) p,
    ];
