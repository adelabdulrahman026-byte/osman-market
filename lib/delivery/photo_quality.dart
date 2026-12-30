import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

/// What is wrong with a photo he just took, in one sentence, or null when it is
/// good enough to send.
///
/// The checks run on a downscaled copy of the shot so a mid-range phone does
/// not stall: brightness, glare and shake are measured on the pixels, and the
/// card's four edges are compared with the card's own middle to tell whether
/// it sits inside the frame.
///
/// It is a screen for the obvious failures, not a judgement of the document:
/// a card on a white table can still read as "inside" when it is not. The
/// reader in the sign-up is what proves the national number is legible.
class PhotoCheck {
  const PhotoCheck._(this.problem);

  /// Null means the shot passed.
  final String? problem;

  bool get ok => problem == null;

  static const shake = 'الصورة مهزوزة، ثبّت إيدك وصوّر تاني';
  static const dark = 'الإضاءة ضعيفة، صوّر في مكان منوّر';
  static const bright = 'الصورة مضوّية زيادة، ابعد عن النور المباشر';
  static const glare = 'في انعكاس على الصورة، غيّر الزاوية وصوّر تاني';
  static const outside = 'مش جوه الإطار، حطها كاملة جوه الإطار وصوّر تاني';
  static const faceOutside = 'خلي وشك جوه الدايرة وصوّر تاني';
}

/// Reads [bytes] and answers with the first problem worth telling him about.
/// Order matters: light first, then shake, then glare, then framing.
Future<PhotoCheck> checkPhoto(Uint8List bytes, {required bool card}) async {
  final ui.Image image;
  try {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 640);
    image = (await codec.getNextFrame()).image;
  } catch (_) {
    return const PhotoCheck._(PhotoCheck.shake);
  }
  final w = image.width, h = image.height;
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose();
  if (data == null || w < 8 || h < 8) {
    return const PhotoCheck._(PhotoCheck.shake);
  }
  final px = data.buffer.asUint8List();
  final lum = Float32List(w * h);
  var sum = 0.0;
  var blown = 0;
  for (var i = 0, p = 0; i < lum.length; i++, p += 4) {
    final l = 0.299 * px[p] + 0.587 * px[p + 1] + 0.114 * px[p + 2];
    lum[i] = l;
    sum += l;
    if (l > 246) blown++;
  }
  final mean = sum / lum.length;

  if (mean < 52) return const PhotoCheck._(PhotoCheck.dark);
  if (mean > 222) return const PhotoCheck._(PhotoCheck.bright);
  if (blown / lum.length > 0.55) {
    return const PhotoCheck._(PhotoCheck.bright);
  }

  // Shake: the variance of the Laplacian on the middle of the picture, where
  // the document or the face is, not on the corners.
  final x0 = (w * .12).round(), x1 = (w * .88).round();
  final y0 = (h * .18).round(), y1 = (h * .82).round();
  var lapSum = 0.0, lapSq = 0.0;
  var n = 0;
  for (var y = y0 + 1; y < y1 - 1; y++) {
    for (var x = x0 + 1; x < x1 - 1; x++) {
      final i = y * w + x;
      final lap =
          4 * lum[i] - lum[i - 1] - lum[i + 1] - lum[i - w] - lum[i + w];
      lapSum += lap;
      lapSq += lap * lap;
      n++;
    }
  }
  if (n > 0) {
    final lapMean = lapSum / n;
    final variance = lapSq / n - lapMean * lapMean;
    if (variance < 95) return const PhotoCheck._(PhotoCheck.shake);
  }

  // Glare: a run of pure white inside the frame area, which is what a flash
  // bouncing off a laminated card looks like.
  final rx0 = (w * .08).round(), rx1 = (w * .92).round();
  final ry0 = (h * .22).round(), ry1 = (h * .78).round();
  var white = 0, area = 0;
  for (var y = ry0; y < ry1; y++) {
    for (var x = rx0; x < rx1; x++) {
      if (lum[y * w + x] > 249) white++;
      area++;
    }
  }
  if (area > 0 && white / area > 0.16) {
    return const PhotoCheck._(PhotoCheck.glare);
  }

  if (!card) {
    // The face: nothing more can be measured without a face detector, so a
    // lit, steady picture passes and the store judges the rest.
    return const PhotoCheck._(null);
  }

  // Framing: the card is expected to fill the middle of the shot. Each of the
  // four bands just inside that rectangle should look like the card, so a band
  // that is mostly a different brightness means the card runs off the edge.
  final cx0 = (w * .09).round(), cx1 = (w * .91).round();
  final cy0 = (h * .30).round(), cy1 = (h * .70).round();
  final midLum = _median(lum, w, cx0 + 8, cx1 - 8, cy0 + 8, cy1 - 8);
  if (midLum == null) return const PhotoCheck._(PhotoCheck.outside);
  var outsideBands = 0;
  void band(int bx0, int bx1, int by0, int by1) {
    var off = 0, total = 0;
    for (var y = by0; y < by1; y++) {
      for (var x = bx0; x < bx1; x++) {
        if ((lum[y * w + x] - midLum).abs() > 48) off++;
        total++;
      }
    }
    if (total > 0 && off / total > 0.6) outsideBands++;
  }

  const bandW = 5;
  band(cx0, cx1, cy0, cy0 + bandW); // top
  band(cx0, cx1, cy1 - bandW, cy1); // bottom
  band(cx0, cx0 + bandW, cy0, cy1); // one side
  band(cx1 - bandW, cx1, cy0, cy1); // the other
  if (outsideBands >= 2) {
    return const PhotoCheck._(PhotoCheck.outside);
  }
  return const PhotoCheck._(null);
}

double? _median(Float32List lum, int w, int x0, int x1, int y0, int y1) {
  if (x1 <= x0 || y1 <= y0) return null;
  final values = <double>[];
  for (var y = y0; y < y1; y += 2) {
    for (var x = x0; x < x1; x += 2) {
      values.add(lum[y * w + x]);
    }
  }
  if (values.isEmpty) return null;
  values.sort();
  return values[values.length ~/ 2];
}

/// A rough "is anything in the middle" check used by the live warning, which
/// only needs to know whether the middle differs from the edges.
bool looksEmpty(Uint8List rgba, int w, int h) {
  if (w < 4 || h < 4) return true;
  double mean(int x0, int x1, int y0, int y1) {
    var s = 0.0;
    var n = 0;
    for (var y = y0; y < y1; y++) {
      for (var x = x0; x < x1; x++) {
        final p = (y * w + x) * 4;
        s += 0.299 * rgba[p] + 0.587 * rgba[p + 1] + 0.114 * rgba[p + 2];
        n++;
      }
    }
    return n == 0 ? 0 : s / n;
  }

  final centre = mean(
      (w * .3).round(), (w * .7).round(), (h * .3).round(), (h * .7).round());
  final edge = mean(0, w, 0, math.max(1, (h * .08).round()));
  return (centre - edge).abs() < 6;
}
