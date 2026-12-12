import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// A Lottie animation from the bundled assets.
///
/// Every animation is optional decoration: if the file is missing or the
/// player cannot decode it we paint [fallback] instead, so a broken asset can
/// never leave an empty hole in the UI.
class LottieArt extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? size,
      height: height ?? size,
      child: Lottie.asset(
        asset,
        fit: fit,
        repeat: repeat,
        errorBuilder: (context, error, stack) =>
            fallback ?? const SizedBox.shrink(),
      ),
    );
  }
}
