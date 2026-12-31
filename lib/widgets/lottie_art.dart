import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// A Lottie animation from the bundled assets.
///
/// Every animation is optional decoration: if the file is missing or the
/// player cannot decode it we paint [fallback] instead, so a broken asset can
/// never leave an empty hole in the UI.
class LottieArt extends StatefulWidget {
  const LottieArt(
    this.asset, {
    super.key,
    this.size,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.repeat = true,
    this.fallback,
  });

  final String asset;
  final double? size;
  final double? width;
  final double? height;
  final BoxFit fit;
  final bool repeat;
  final Widget? fallback;

  @override
  State<LottieArt> createState() => _LottieArtState();
}

class _LottieArtState extends State<LottieArt> {
  /// Set once the player refuses the file. The box then shrinks to the height
  /// of the fallback instead of holding open a hole the size of the artwork.
  bool _failed = false;

  @override
  Widget build(BuildContext context) {
    final w = widget.width ?? widget.size;
    final h = widget.height ?? widget.size;
    if (_failed) {
      final short = h == null ? null : (h * 0.42).clamp(56.0, 140.0);
      return SizedBox(
        width: w,
        height: short,
        child: Center(
          child: widget.fallback ?? const SizedBox.shrink(),
        ),
      );
    }
    return SizedBox(
      width: w,
      height: h,
      child: Lottie.asset(
        widget.asset,
        fit: widget.fit,
        repeat: widget.repeat,
        errorBuilder: (context, error, stack) {
          if (!_failed) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _failed = true);
            });
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
