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
    required this.product,
    required this.pill,
    required this.bottomInset,
    required this.onOpen,
    required this.onClose,
    this.debugImage,
    this.debugCutImage,
    this.debugPhase,
  });

  final Product product;
  final String pill;

  /// How much of the bottom of the screen the bar and the strip take: the feet
  /// land on that line.
  final double bottomInset;

  final VoidCallback onOpen;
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
  late final AnimationController _walk = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  )..forward();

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
    } else {
      unawaited(_prepareCutout());
    }
  }

  @override
  void dispose() {
    _walk.dispose();
    super.dispose();
  }

  Future<void> _prepareCutout() async {
    final seeded = widget.debugImage;
    if (seeded != null) {
      final cut = await _cutWhiteBackground(seeded);
      if (mounted) setState(() => _cutout = cut);
      return;
    }
    final url = widget.product.imageUrl.trim();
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
      final cut = await _cutWhiteBackground(image);
      if (!mounted) return;
      setState(() => _cutout = cut);
    } catch (_) {
      if (mounted) setState(() => _cutoutFailed = true);
    }
  }

  /// Removes the white the pack sits on, starting from the border and stopping
  /// at anything that is not near-white, so the pack's own white label survives.
  static Future<ui.Image> _cutWhiteBackground(ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (data == null) return image;
    final bytes = data.buffer.asUint8List();
    final width = image.width;
    final height = image.height;
    final visited = Uint8List(width * height);
    final queue = <int>[];

    bool nearWhite(int index) {
      final o = index * 4;
      return bytes[o] > 236 && bytes[o + 1] > 236 && bytes[o + 2] > 236;
    }

    void push(int x, int y) {
      if (x < 0 || y < 0 || x >= width || y >= height) return;
      final index = y * width + x;
      if (visited[index] == 1) return;
      visited[index] = 1;
      if (!nearWhite(index)) return;
      queue.add(index);
    }

    for (var x = 0; x < width; x++) {
      push(x, 0);
      push(x, height - 1);
    }
    for (var y = 0; y < height; y++) {
      push(0, y);
      push(width - 1, y);
    }
    while (queue.isNotEmpty) {
      final index = queue.removeLast();
      final x = index % width;
      final y = index ~/ width;
      push(x + 1, y);
      push(x - 1, y);
      push(x, y + 1);
      push(x, y - 1);
    }

    for (var i = 0; i < visited.length; i++) {
      if (visited[i] == 1 && nearWhite(i)) {
        bytes[i * 4 + 3] = 0;
      }
    }

    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final descriptor = ui.ImageDescriptor.raw(
      buffer,
      width: width,
      height: height,
      pixelFormat: ui.PixelFormat.rgba8888,
    );
    final codec = await descriptor.instantiateCodec();
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final screenWidth = size.width;
    final feet = size.height - widget.bottomInset;
    final height = 124.0;
    final width = height * 0.86;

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

/// Draws the cutout with a soft shadow, two legs and two arms that swing as it
/// walks and hang at its sides when it stops.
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
    final bodyBottom = size.height - 16;
    final swing = walking ? math.sin(phase * math.pi * 26) : 0.0;

    // shadow on the strip, so the feet read as planted
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(size.width / 2, bodyBottom + 12),
          width: size.width * .7,
          height: 10),
      Paint()..color = Colors.black.withValues(alpha: .16)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    void leg(double dx, double lift, Color color) {
      final hip = Offset(size.width / 2 + dx, bodyBottom - 4);
      final knee = Offset(hip.dx + lift * 4, hip.dy + 7);
      final foot = Offset(knee.dx + lift * 3, bodyBottom + 11);
      final paint = Paint()
        ..color = color
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final path = Path()
        ..moveTo(hip.dx, hip.dy)
        ..lineTo(knee.dx, knee.dy)
        ..lineTo(foot.dx, foot.dy);
      canvas.drawPath(path, paint);
      canvas.drawCircle(foot, 3.6, Paint()..color = color);
    }

    void arm(double dx, double swingAmount, Color color) {
      final shoulder = Offset(size.width / 2 + dx, bodyBottom - 52);
      final hand = Offset(
        shoulder.dx + swingAmount * 10,
        shoulder.dy + 26 + swingAmount.abs() * 2,
      );
      canvas.drawLine(
        shoulder,
        hand,
        Paint()
          ..color = color
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(hand, 3.2, Paint()..color = color);
    }

    const skin = Color(0xFF2B3A67);
    arm(-size.width * 0.30, -swing, skin);
    arm(size.width * 0.30, swing, skin);

    final image = cutout;
    if (image != null) {
      final dst = Rect.fromLTWH(
        0,
        walking ? (swing.abs() * 2) : 0,
        size.width,
        bodyBottom,
      );
      final src = Rect.fromLTWH(
          0, 0, image.width.toDouble(), image.height.toDouble());
      // a soft drop shadow under the pack, then the pack itself
      canvas.save();
      canvas.translate(2, 6);
      canvas.drawImageRect(
        image,
        src,
        dst,
        Paint()
          ..color = Colors.black.withValues(alpha: .18)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
      canvas.restore();
      canvas.drawImageRect(image, src, dst, Paint());
      // Legs last: they start at the pack's bottom edge and land on the strip.
      leg(-9, swing, skin);
      leg(9, -swing, skin);
      return;
    }

    // No cutout (offline, or the photo is not a pack on white): a plain block
    // in the app's blue, so the walk still reads and nothing looks broken.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(6, 6, size.width - 12, bodyBottom - 12),
        const Radius.circular(14),
      ),
      Paint()..color = failed ? fallbackColor.withValues(alpha: .85) : fallbackColor,
    );
  }

  @override
  bool shouldRepaint(_WalkerPainter old) =>
      old.phase != phase || old.cutout != cutout || old.walking != walking;
}
