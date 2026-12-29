import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

/// His own opening, played once, in front of the sign-in screen.
///
/// The clip is his: the mascot walking the store, the jump, then his badge. It
/// is shown as it is, filling the screen, with no sound. Nothing here can keep
/// the customer out of the app: if the file will not open, if the decoder
/// refuses it, or if the clip never reports that it ended, the sign-in screen
/// appears anyway, after the clip's own length at the latest.
class OpeningGate extends StatefulWidget {
  const OpeningGate({super.key, required this.child});

  final Widget child;

  /// The opening belongs to the app being opened, not to each visit to the
  /// sign-in screen: it plays on launch and not again when he signs out.
  static bool played = false;

  @override
  State<OpeningGate> createState() => _OpeningGateState();
}

class _OpeningGateState extends State<OpeningGate> {
  static const String asset = 'assets/opening_customer.mp4';

  /// Longer than the clip (5.2 s). Whatever happens, the sign-in screen comes.
  static const Duration _ceiling = Duration(seconds: 7);

  VideoPlayerController? _controller;
  Timer? _ceilingTimer;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    if (OpeningGate.played) {
      _finished = true;
      return;
    }
    _ceilingTimer = Timer(_ceiling, _finish);
    _start();
  }

  Future<void> _start() async {
    try {
      final controller = VideoPlayerController.asset(asset);
      _controller = controller;
      await controller.initialize();
      await controller.setVolume(0);
      await controller.setLooping(false);
      controller.addListener(() {
        final value = controller.value;
        if (value.isInitialized &&
            !value.isPlaying &&
            value.position >= value.duration &&
            value.duration > Duration.zero) {
          _finish();
        }
      });
      if (!mounted) return;
      setState(() {});
      await controller.play();
    } catch (_) {
      // A missing asset, a codec the phone will not decode, or a plugin that
      // is not there: the opening is skipped, never a black screen.
      _finish();
    }
  }

  void _finish() {
    if (_finished || !mounted) return;
    _ceilingTimer?.cancel();
    OpeningGate.played = true;
    setState(() => _finished = true);
  }

  @override
  void dispose() {
    _ceilingTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return widget.child;
    final controller = _controller;
    final ready = controller != null && controller.value.isInitialized;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: Colors.white,
        child: SizedBox.expand(
          child: ready
              // The clip is 9:16 and the phone is close to it: cover fills the
              // screen without letterboxing and without stretching him.
              ? FittedBox(
                  fit: BoxFit.cover,
                  child: SizedBox(
                    width: controller.value.size.width,
                    height: controller.value.size.height,
                    child: VideoPlayer(controller),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}
