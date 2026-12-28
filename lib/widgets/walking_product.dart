import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models.dart';

/// The product that walks across the bottom of the home screen when it opens:
/// in along the top edge of the offers strip (or of the bottom bar when there
/// is no strip), stopping at the left end with a small pill beside it and an ×
/// above it.
///
/// The product photo is cut out of its white background on the device — the
/// catalogue's pictures are packs on white, and a white box sliding across the
/// screen looks pasted. The cutout is flood-filled from the border so a white
/// label inside the pack stays part of the product.
///
/// It plays once per open, never in a loop, and it never covers the strip's own
/// words: it walks on the strip's top edge, and its pill sits above that line.
class WalkingProduct extends StatefulWidget {
  const WalkingProduct({
    super.key,
    this.product,
    this.imageUrl,
    required this.pill,
    required this.bottomInset,
    required this.onOpen,
    required this.onClose,
    this.debugImage,
    this.debugCutImage,
    this.debugPhase,
  });

  /// The catalogue product, when the shop picked one. Its photo is cut out and
  /// walked. Null when the shop only uploaded a picture.
  final Product? product;

  /// A transparent PNG the shop uploaded. It wins over the product's photo and
  /// is drawn as it is, because it already has no background.
  final String? imageUrl;

  final String pill;

  /// How much of the bottom of the screen the bar and the strip take: the feet
  /// land on that line.
  final double bottomInset;

  final VoidCallback? onOpen;
  final VoidCallback onClose;

  /// Preview seam: draw this image instead of fetching the product's photo, and
  /// freeze the walk at this point. The app never sets either.
  final ui.Image? debugImage;

  /// Preview seam: an image already cut out, used as it is.
  final ui.Image? debugCutImage;
  final double? debugPhase;

  @override
  State<WalkingProduct> createState() => _WalkingProductState();
}

class _WalkingProductState extends State<WalkingProduct>
    with SingleTickerProviderStateMixin {
  // The walk starts when its picture is ready. Starting it at build time drew
  // the empty placeholder across the home screen for the first second, which
  // read as a giant pack shrinking into place.
  late final AnimationController _walk = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  );

  ui.Image? _cutout;
  bool _cutoutFailed = false;

  /// The badge and the × appear only once it has stopped.
  bool get _rested => _walk.value >= 0.92;

  @override
  void initState() {
    super.initState();
    final phase = widget.debugPhase;
    if (phase != null) {
      _walk.value = phase;
    }
    final ready = widget.debugCutImage;
    if (ready != null) {
      _cutout = ready;
      _start();
    } else {
      unawaited(_prepareCutout());
    }
  }

  @override
  void dispose() {
    _walk.dispose();
    super.dispose();
  }

  /// Runs the walk once there is something to walk with.
  void _start() {
    if (!mounted) return;
    if (_cutout == null) return;
    if (_walk.isAnimating || _walk.value > 0) return;
    _walk.forward();
  }

  Future<void> _prepareCutout() async {
    final seeded = widget.debugImage;
    if (seeded != null) {
      final cut = await _cutWhiteBackground(seeded);
      if (!mounted) return;
      setState(() => _cutout = cut);
      _start();
      return;
    }
    // An uploaded picture is already transparent: it is drawn as it is, with
    // no cut, and it is preferred over the product's photo.
    final uploaded = widget.imageUrl?.trim() ?? '';
    final productPhoto = widget.product?.imageUrl.trim() ?? '';
    final url = uploaded.isNotEmpty ? uploaded : productPhoto;
    final cut = uploaded.isEmpty;
    if (url.isEmpty || url.startsWith('asset:') || url.startsWith('data:')) {
      if (mounted) setState(() => _cutoutFailed = true);
      return;
    }
    try {
      final provider = NetworkImage(url);
      final stream = provider.resolve(const ImageConfiguration());
      final completer = Completer<ui.Image>();
      late final ImageStreamListener listener;
      listener = ImageStreamListener(
        (info, _) {
          if (!completer.isCompleted) completer.complete(info.image);
          stream.removeListener(listener);
        },
        onError: (error, stack) {
          if (!completer.isCompleted) completer.completeError(error);
          stream.removeListener(listener);
        },
      );
      stream.addListener(listener);
      final image = await completer.future.timeout(const Duration(seconds: 8));
      final ready = cut ? await _cutWhiteBackground(image) : image;
      if (!mounted) return;
      setState(() => _cutout = ready);
      _start();
    } catch (_) {
      // An upload that will not load falls back to the product's photo; with
      // nothing left to draw, nothing walks at all.
      if (uploaded.isNotEmpty && productPhoto.isNotEmpty) {
        try {
          final provider = NetworkImage(productPhoto);
          final stream = provider.resolve(const ImageConfiguration());
          final completer = Completer<ui.Image>();
          late final ImageStreamListener listener;
          listener = ImageStreamListener(
            (info, _) {
              if (!completer.isCompleted) completer.complete(info.image);
              stream.removeListener(listener);
            },
            onError: (error, stack) {
              if (!completer.isCompleted) completer.completeError(error);
              stream.removeListener(listener);
            },
          );
          stream.addListener(listener);
          final image =
              await completer.future.timeout(const Duration(seconds: 8));
          final ready = await _cutWhiteBackground(image);
          if (!mounted) return;
          setState(() => _cutout = ready);
          _start();
          return;
        } catch (_) {
          // fall through
        }
      }
      if (mounted) setState(() => _cutoutFailed = true);
    }
  }

  /// Isolates the pack the photo is of.
  ///
  /// The catalogue's pictures are packs on a white backdrop, and a white box
  /// sliding across the screen looks pasted on. Cutting along the background
  /// alone is not enough: a carton's own white body touches the backdrop with
  /// no edge between them, and a photo of two packs leaves the second one as a
  /// pale slab. So the pack is found by its coloured ink — where the label, cap
  /// and print are — the picture is cropped to that, and the outline follows
  /// the pack row by row, so its white body reads as the pack and no backdrop
  /// travels with it. Two packs side by side are cut apart at the quiet column
  /// between them.
  static Future<ui.Image> _cutWhiteBackground(ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) return image;
    final bytes = data.buffer.asUint8List();
    final width = image.width;
    final height = image.height;

    bool ink(int x, int y) {
      final o = (y * width + x) * 4;
      final r = bytes[o], g = bytes[o + 1], b = bytes[o + 2];
      final mx = math.max(r, math.max(g, b));
      final mn = math.min(r, math.min(g, b));
      final luma = (r + g + b) / 3;
      return (mx - mn) > 22 || luma < 212;
    }

    final columns = List<int>.filled(width, 0);
    for (var x = 0; x < width; x++) {
      var count = 0;
      for (var y = 0; y < height; y++) {
        if (ink(x, y)) count++;
      }
      columns[x] = count;
    }
    final sorted = List<int>.from(columns)..sort();
    final median = sorted[width ~/ 2];
    var from = 0;
    var to = width - 1;
    var valley = -1;
    var quietest = median;
    for (var x = (width * 0.3).round(); x < (width * 0.7).round(); x++) {
      if (columns[x] < quietest) {
        quietest = columns[x];
        valley = x;
      }
    }
    if (valley > 0 && quietest < median * 0.35) {
      // Two packs: keep the one facing the camera, leave the other out.
      to = valley - 1;
    }

    var left = to, top = height - 1, right = from, bottom = 0;
    for (var y = 0; y < height; y++) {
      for (var x = from; x <= to; x++) {
        if (!ink(x, y)) continue;
        if (x < left) left = x;
        if (x > right) right = x;
        if (y < top) top = y;
        if (y > bottom) bottom = y;
      }
    }
    if (right <= left || bottom <= top) return image;
    left = math.max(0, left - 2);
    top = math.max(0, top - 2);
    right = math.min(width - 1, right + 2);
    bottom = math.min(height - 1, bottom + 2);

    final cropWidth = right - left + 1;
    final cropHeight = bottom - top + 1;
    final spanLeft = List<int>.filled(cropHeight, -1);
    final spanRight = List<int>.filled(cropHeight, -1);
    for (var y = 0; y < cropHeight; y++) {
      for (var x = 0; x < cropWidth; x++) {
        if (!ink(left + x, top + y)) continue;
        if (spanLeft[y] < 0) spanLeft[y] = x;
        spanRight[y] = x;
      }
    }
    for (var y = 0; y < cropHeight; y++) {
      if (spanLeft[y] >= 0) continue;
      for (var up = y - 1; up >= 0; up--) {
        if (spanLeft[up] >= 0) {
          spanLeft[y] = spanLeft[up];
          spanRight[y] = spanRight[up];
          break;
        }
      }
    }
    for (var y = cropHeight - 2; y >= 0; y--) {
      if (spanLeft[y] >= 0) continue;
      spanLeft[y] = spanLeft[y + 1];
      spanRight[y] = spanRight[y + 1];
    }

    final cropped = Uint8List(cropWidth * cropHeight * 4);
    for (var y = 0; y < cropHeight; y++) {
      for (var x = 0; x < cropWidth; x++) {
        final to_ = (y * cropWidth + x) * 4;
        final from_ = ((top + y) * width + left + x) * 4;
        final l = spanLeft[y];
        final r = spanRight[y];
        var cover = 0;
        if (l >= 0 && x >= l && x <= r) {
          cover = 255;
        } else if (l >= 0 && (x == l - 1 || x == r + 1)) {
          cover = 90; // one soft pixel on each side
        }
        // The pixels are written premultiplied: a transparent pixel must carry
        // no colour, or the backdrop's white comes back with it.
        cropped[to_] = bytes[from_] * cover ~/ 255;
        cropped[to_ + 1] = bytes[from_ + 1] * cover ~/ 255;
        cropped[to_ + 2] = bytes[from_ + 2] * cover ~/ 255;
        cropped[to_ + 3] = cover;
      }
    }

    // decodeImageFromPixels keeps the alpha; an ImageDescriptor.raw round
    // trip hands back an opaque picture and the backdrop comes back with it.
    final completer = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      cropped,
      cropWidth,
      cropHeight,
      ui.PixelFormat.rgba8888,
      completer.complete,
    );
    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final screenWidth = size.width;
    final feet = size.height - widget.bottomInset;
    // One category tile's size, and the same for every picture: the box is
    // fixed and the photo is fitted inside it, so a square jar and a tall
    // carton end up the same height on screen. It used to be fitted by height
    // only, which made a wide pack twice the size of a thin one.
    const double width = 78;
    const double height = 118;

    return AnimatedBuilder(
      animation: _walk,
      builder: (context, _) {
        final t = Curves.easeOutCubic.transform(_walk.value.clamp(0.0, 1.0));
        // From just off the right edge to the left end of the strip.
        final startX = screenWidth + 10;
        final endX = 18.0;
        final x = startX + (endX - startX) * t;
        final walking = _walk.value < 0.92;
        final step = walking ? math.sin(_walk.value * math.pi * 26) : 0.0;

        return Positioned(
          left: 0,
          top: 0,
          child: IgnorePointer(
            ignoring: false,
            child: SizedBox(
              width: screenWidth,
              height: size.height,
              child: Stack(
                children: [
                  // The contact shadow: what makes the pack sit in the scene
                  // rather than float over it.
                  Positioned(
                    left: x + width * 0.10,
                    top: feet - 6,
                    width: width * 0.80,
                    height: 12,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(6)),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x38000000),
                            blurRadius: 7,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: x,
                    top: feet - height - (walking ? step.abs() * 3 : 0),
                    width: width,
                    height: height,
                    child: GestureDetector(
                      onTap: widget.onOpen,
                      behavior: HitTestBehavior.opaque,
                      child: CustomPaint(
                        painter: _WalkerPainter(
                          cutout: _cutout,
                          failed: _cutoutFailed,
                          phase: _walk.value,
                          walking: walking,
                          fallbackColor: kBlue,
                        ),
                      ),
                    ),
                  ),
                  if (_rested) ...[
                    // The × sits above the product itself, and the pill beside
                    // it — never over its legs, and never over the strip's own
                    // words.
                    Positioned(
                      left: x + width / 2 - 11,
                      top: feet - height - 26,
                      child: GestureDetector(
                        onTap: widget.onClose,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: kShadowSoft,
                          ),
                          child: const Icon(Icons.close_rounded,
                              size: 14, color: kInkSoft),
                        ),
                      ),
                    ),
                    Positioned(
                      left: x + width + 6,
                      // Above the strip's line, beside the pack: the strip's
                      // own words run along that line and must stay readable.
                      top: feet - height + 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 3),
                        decoration: BoxDecoration(
                          color: kBlue,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: kShadowSoft,
                        ),
                        child: Text(
                          widget.pill,
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Draws the pack with a soft shadow, two legs with knees and shoes, and two
/// arms with small hands that swing opposite the legs.
class _WalkerPainter extends CustomPainter {
  _WalkerPainter({
    required this.cutout,
    required this.failed,
    required this.phase,
    required this.walking,
    required this.fallbackColor,
  });

  final ui.Image? cutout;
  final bool failed;
  final double phase;
  final bool walking;
  final Color fallbackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final feetY = size.height;
    final bodyBottom = feetY - 14;
    final swing = walking ? math.sin(phase * math.pi * 26) : 0.0;
    final bob = walking ? swing.abs() * 2.2 : 0.0;
    final boxHeight = bodyBottom - bob;

    const limb = Color(0xFF20305C);
    const shoe = Color(0xFF0A1433);

    final image = cutout;
    // Nothing to walk with yet (or the picture failed): draw nothing at all. A
    // placeholder block sliding across the home screen is worse than no walk.
    if (image == null) return;
    late final Rect dst;
    {
      // The pack keeps its own proportions; it is never stretched to the box.
      final aspect = image.width / image.height;
      var drawWidth = size.width;
      var drawHeight = drawWidth / aspect;
      if (drawHeight > boxHeight) {
        drawHeight = boxHeight;
        drawWidth = boxHeight * aspect;
      }
      dst = Rect.fromLTWH((size.width - drawWidth) / 2,
          bodyBottom - drawHeight, drawWidth, drawHeight);
      // A soft shadow of the pack itself, so it stands off the page.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          dst.translate(2.5, 4).deflate(1),
          Radius.circular(math.min(dst.width, dst.height) * 0.14),
        ),
        Paint()
          ..color = Colors.black.withValues(alpha: .18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }
    final footprint = dst.width;

    void leg(double side, double s) {
      final hip = Offset(cx + side * footprint * 0.22, bodyBottom - 6);
      final knee = Offset(hip.dx + s * 4.5, (hip.dy + feetY) / 2);
      final ankle = Offset(knee.dx + s * 3.5, feetY - 4);
      canvas.drawPath(
        Path()
          ..moveTo(hip.dx, hip.dy)
          ..lineTo(knee.dx, knee.dy)
          ..lineTo(ankle.dx, ankle.dy),
        Paint()
          ..color = limb
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );
      canvas.drawCircle(Offset(knee.dx, knee.dy), 4.0, Paint()..color = limb);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(ankle.dx - 1.5, feetY - 3.5),
              width: 17,
              height: 9),
          const Radius.circular(4.5),
        ),
        Paint()..color = shoe,
      );
    }

    leg(-1, -swing);
    leg(1, swing);

    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      dst,
      Paint(),
    );

    void arm(double side, double s) {
      final shoulder = Offset(
          cx + side * (footprint / 2 - 2), bob + boxHeight * 0.52);
      final elbow = Offset(shoulder.dx + s * 5 + side * 1.5, shoulder.dy + 16);
      final hand = Offset(elbow.dx + s * 4 + side * 0.5, elbow.dy + 12);
      canvas.drawPath(
        Path()
          ..moveTo(shoulder.dx, shoulder.dy)
          ..lineTo(elbow.dx, elbow.dy)
          ..lineTo(hand.dx, hand.dy),
        Paint()
          ..color = limb
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke,
      );
      canvas.drawCircle(hand, 5.0, Paint()..color = limb);
    }

    arm(-1, swing);
    arm(1, -swing);
  }

  @override
  bool shouldRepaint(_WalkerPainter old) =>
      old.phase != phase || old.cutout != cutout || old.walking != walking;
}
