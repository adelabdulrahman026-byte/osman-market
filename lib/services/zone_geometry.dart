import '../models.dart';

/// Geometry for local delivery zones. Coordinates use longitude as x.
class ZoneGeometry {
  static double _cross(GeoPoint a, GeoPoint b, GeoPoint c) =>
      (b.lng - a.lng) * (c.lat - a.lat) - (b.lat - a.lat) * (c.lng - a.lng);

  static bool _onSegment(GeoPoint a, GeoPoint b, GeoPoint p) =>
      _cross(a, b, p).abs() < 1e-10 &&
      p.lat >= (a.lat < b.lat ? a.lat : b.lat) - 1e-10 &&
      p.lat <= (a.lat > b.lat ? a.lat : b.lat) + 1e-10 &&
      p.lng >= (a.lng < b.lng ? a.lng : b.lng) - 1e-10 &&
      p.lng <= (a.lng > b.lng ? a.lng : b.lng) + 1e-10;

  static bool _intersects(GeoPoint a, GeoPoint b, GeoPoint c, GeoPoint d) {
    final abC = _cross(a, b, c), abD = _cross(a, b, d);
    final cdA = _cross(c, d, a), cdB = _cross(c, d, b);
    return (abC * abD < 0 && cdA * cdB < 0) ||
        _onSegment(a, b, c) ||
        _onSegment(a, b, d) ||
        _onSegment(c, d, a) ||
        _onSegment(c, d, b);
  }

  static String? validationError(List<GeoPoint> points) {
    if (points.length < 3) return 'ارسم ٣ نقاط مختلفة على الأقل';
    if (points.any((p) =>
        !p.lat.isFinite ||
        !p.lng.isFinite ||
        p.lat.abs() > 90 ||
        p.lng.abs() > 180)) {
      return 'إحداثيات المنطقة غير صحيحة';
    }
    for (var i = 0; i < points.length; i++) {
      for (var j = i + 1; j < points.length; j++) {
        if ((points[i].lat - points[j].lat).abs() < 1e-8 &&
            (points[i].lng - points[j].lng).abs() < 1e-8) {
          return 'فيه نقطة مكررة. اتراجع عنها وارسم نقطة مختلفة';
        }
      }
    }
    for (var i = 0; i < points.length; i++) {
      final nextI = (i + 1) % points.length;
      for (var j = i + 1; j < points.length; j++) {
        final nextJ = (j + 1) % points.length;
        if (nextI == j || nextJ == i) continue;
        if (_intersects(points[i], points[nextI], points[j], points[nextJ])) {
          return 'حدود المنطقة بتتقاطع. اتراجع وارسم الحدود من غير تقاطع';
        }
      }
    }
    var twiceArea = 0.0;
    for (var i = 0; i < points.length; i++) {
      final a = points[i], b = points[(i + 1) % points.length];
      twiceArea += a.lng * b.lat - b.lng * a.lat;
    }
    if (twiceArea.abs() < 1e-10) return 'النقاط على خط واحد. ارسم مساحة مقفولة';
    return null;
  }

  static bool contains(List<GeoPoint> points, GeoPoint point) {
    if (points.length < 3) return false;
    var inside = false;
    for (var i = 0, j = points.length - 1; i < points.length; j = i++) {
      final a = points[i], b = points[j];
      if (_onSegment(a, b, point)) return true;
      if ((a.lat > point.lat) != (b.lat > point.lat) &&
          point.lng <
              (b.lng - a.lng) * (point.lat - a.lat) / (b.lat - a.lat) + a.lng)
        inside = !inside;
    }
    return inside;
  }
}
