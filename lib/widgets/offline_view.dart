import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../core/theme.dart';

/// The whole page when the market cannot be reached.
///
/// The background is his own clip, muted and looping: the illustration drifting
/// exactly the way he wanted it. The headline, the sub-line and the retry
/// button are real widgets over it, so the words are sharp at every screen size
/// and the button really is a button.
///
/// A soft wash of the page's own colour rises from the bottom so the words sit
/// on clean ground rather than over the cart. Reduce motion, or a device with
/// no video decoder, gets the poster frame instead and nothing moves.
class OfflineView extends StatefulWidget {
  const OfflineView({
    super.key,
    required this.onRetry,
    this.retrying = false,
  });

  final Future<void> Function() onRetry;
  final bool retrying;

  /// The drawing's own size, so the words and the button can be placed on the
  /// numbers the artwork was measured with.
  static const double artWidth = 941;
  static const double artHeight = 1672;

  /// Where the words sit in the drawing, and where the button sat.
  static const Rect wordsRect = Rect.fromLTWH(60, 900, 821, 445);
  static const Rect buttonRect = Rect.fromLTWH(174, 1353, 592, 118);

  @override
  State<OfflineView> createState() => _OfflineViewState();
}

class _OfflineViewState extends State<OfflineView>
    with SingleTickerProviderStateMixin {
  /// The page arriving.
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
  );

  /// The looping background clip, and whether it is actually painting. When it
  /// is not (no platform decoder, or reduce motion) the poster carries the
  /// page instead.
  VideoPlayerController? _video;
  bool _videoReady = false;

  bool _busy = false;
  bool _calm = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _enter.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final calm = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_started && calm == _calm) return;
    _started = true;
    _calm = calm;
    if (calm) {
      _stopVideo();
    } else {
      unawaited(_startVideo());
    }
  }

  /// Starts the background clip. Any failure leaves the poster in place: the
  /// page must never be blank because a decoder was missing.
  Future<void> _startVideo() async {
    if (_video != null) return;
    try {
      final c = VideoPlayerController.asset('assets/offline/offline_loop.mp4');
      _video = c;
      await c.initialize();
      await c.setLooping(true);
      await c.setVolume(0);
      await c.play();
      if (!mounted) return;
      setState(() => _videoReady = true);
    } catch (_) {
      _video = null;
      if (mounted && _videoReady) setState(() => _videoReady = false);
    }
  }

  void _stopVideo() {
    final c = _video;
    _video = null;
    _videoReady = false;
    if (c != null) unawaited(c.dispose());
  }

  @override
  void dispose() {
    _video?.dispose();
    _enter.dispose();
    super.dispose();
  }

  Future<void> _retry() async {
    if (_busy) return;
    setState(() => _busy = true);
    await widget.onRetry();
    if (!mounted) return;
    setState(() => _busy = false);
  }

  /// The page's words: two lines exactly, as his drawing had them. They never
  /// wrap further; on a narrow screen the whole block shrinks instead, so the
  /// words can never push the button off the page.
  Widget _block(String text, double size, Color color,
      {FontWeight weight = FontWeight.w900}) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 2,
        softWrap: false,
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontSize: size,
          height: 1.18,
          fontWeight: weight,
          color: color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = _busy || widget.retrying;
    return Material(
      color: kBg,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          // The drawing's grid, so the words and the button land where the
          // artwork had them on any screen.
          final scale = w / OfflineView.artWidth > h / OfflineView.artHeight
              ? w / OfflineView.artWidth
              : h / OfflineView.artHeight;
          final dh = OfflineView.artHeight * scale;
          final dy = (h - dh) / 2;
          Rect place(Rect r) => Rect.fromLTWH(
                (w - OfflineView.artWidth * scale) / 2 + r.left * scale,
                dy + r.top * scale,
                r.width * scale,
                r.height * scale,
              );

          final button = place(OfflineView.buttonRect);
          final words = place(OfflineView.wordsRect);

          return Semantics(
            label: 'لا يوجد اتصال بالإنترنت. يرجى التحقق من اتصالك '
                'بالإنترنت وحاول مرة أخرى.',
            child: Stack(
              children: [
                Positioned.fill(
                  child: FadeTransition(
                    opacity: _enter,
                    child: _Backdrop(video: _video, ready: _videoReady),
                  ),
                ),
                // A wash of the page colour so the words sit on clean ground.
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0.33, 0.52, 1.0],
                          colors: [
                            kBg.withValues(alpha: 0.0),
                            kBg.withValues(alpha: 0.97),
                            kBg,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // The words, held still while the picture drifts behind them.
                Positioned(
                  left: 24,
                  right: 24,
                  top: words.top,
                  bottom: h - button.top + 66 * scale,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _block('لا يوجد اتصال\nبالإنترنت', 100 * scale, kBlueDeep),
                      SizedBox(height: 30 * scale),
                      _block('يرجى التحقق من اتصالك بالإنترنت\nوحاول مرة أخرى',
                          47 * scale, kMuted,
                          weight: FontWeight.w700),
                    ],
                  ),
                ),
                // The retry button, where the drawing had it, as a real one.
                Positioned.fromRect(
                  rect: button,
                  child: Semantics(
                    button: true,
                    label: 'إعادة المحاولة',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(button.height / 2),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF3D8BFF), Color(0xFF0E62D8)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                const Color(0xFF0E62D8).withValues(alpha: 0.35),
                            blurRadius: 18,
                            offset: Offset(0, 8 * scale),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius:
                              BorderRadius.circular(button.height / 2),
                          splashColor: Colors.white.withValues(alpha: 0.22),
                          highlightColor: Colors.white.withValues(alpha: 0.12),
                          onTap: busy ? null : _retry,
                          child: Center(
                            child: busy
                                ? SizedBox(
                                    width: button.height * 0.42,
                                    height: button.height * 0.42,
                                    child: const CircularProgressIndicator(
                                      strokeWidth: 2.6,
                                      valueColor:
                                          AlwaysStoppedAnimation(Colors.white),
                                    ),
                                  )
                                : FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      textDirection: TextDirection.ltr,
                                      children: [
                                        Text(
                                          'إعادة المحاولة',
                                          style: TextStyle(
                                            fontSize: button.height * 0.36,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(width: button.height * 0.18),
                                        Icon(
                                          Icons.refresh_rounded,
                                          size: button.height * 0.46,
                                          color: Colors.white,
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// His clip when it is running, with the poster frame underneath so the first
/// paint is never empty and there is no black flash while the decoder starts.
class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.video, required this.ready});

  final VideoPlayerController? video;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    final c = video;
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/offline/offline_bg.webp',
          fit: BoxFit.cover,
          gaplessPlayback: true,
          excludeFromSemantics: true,
        ),
        if (ready && c != null && c.value.isInitialized)
          FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: c.value.size.width,
              height: c.value.size.height,
              child: VideoPlayer(c),
            ),
          ),
      ],
    );
  }
}
