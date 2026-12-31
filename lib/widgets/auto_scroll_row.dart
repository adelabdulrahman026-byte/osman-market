import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:flutter/material.dart';

/// A horizontal strip that drifts on its own and loops.
///
/// The list draws its items three times over and the controller jumps back by
/// exactly one cycle once it reaches the second copy, which lands on an
/// identical card, so the loop has no visible seam. A drag pauses the drift and
/// it picks up again a few seconds after the finger leaves.
class AutoScrollRow extends StatefulWidget {
  const AutoScrollRow({
    super.key,
    required this.height,
    required this.itemCount,
    required this.itemWidth,
    required this.itemBuilder,
    this.gap = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
    this.pixelsPerSecond = 22,
  });

  final double height;
  final int itemCount;
  final double itemWidth;
  final IndexedWidgetBuilder itemBuilder;
  final double gap;
  final EdgeInsets padding;
  final double pixelsPerSecond;

  @override
  State<AutoScrollRow> createState() => _AutoScrollRowState();
}

class _AutoScrollRowState extends State<AutoScrollRow> {
  static const Duration _frame = Duration(milliseconds: 16);

  final ScrollController _controller = ScrollController();
  Timer? _timer;
  Timer? _resume;
  double _carry = 0;
  bool _paused = false;

  double get _cycle => widget.itemCount * (widget.itemWidth + widget.gap);

  /// A strip that never stops moving would make every widget test that waits
  /// for the screen to settle wait forever, so the drift only runs on a real
  /// device.
  static bool get _driftEnabled {
    if (kIsWeb) return true;
    final env = Platform.environment;
    return env['FLUTTER_TEST'] == null || env['FLUTTER_TEST'] == 'false';
  }

  @override
  void initState() {
    super.initState();
    if (!_driftEnabled) return;
    _timer = Timer.periodic(_frame, (_) => _tick());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _resume?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _tick() {
    if (!mounted || _paused) return;
    if (!_controller.hasClients) return;
    final position = _controller.position;
    if (!position.hasContentDimensions) return;
    final cycle = _cycle;
    // Only loop when there is a full cycle to travel; a strip that already
    // fits on the screen stays still instead of twitching.
    if (cycle <= 0 || position.maxScrollExtent < cycle) return;
    _carry += widget.pixelsPerSecond / 62.5;
    final step = _carry.floorToDouble();
    if (step < 1) return;
    _carry -= step;
    var next = _controller.offset + step;
    if (next >= cycle) next -= cycle;
    _controller.jumpTo(next);
  }

  bool _onScroll(ScrollNotification note) {
    if (note is ScrollStartNotification && note.dragDetails != null) {
      _paused = true;
      _resume?.cancel();
    } else if (note is ScrollEndNotification) {
      _resume?.cancel();
      _resume = Timer(const Duration(seconds: 3), () {
        if (mounted) _paused = false;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final repeats = widget.itemCount <= 1 ? 1 : 3;
    return SizedBox(
      height: widget.height,
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: ListView.separated(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: widget.padding,
          itemCount: widget.itemCount * repeats,
          separatorBuilder: (_, __) => SizedBox(width: widget.gap),
          itemBuilder: (context, index) => SizedBox(
            width: widget.itemWidth,
            child: widget.itemBuilder(context, index % widget.itemCount),
          ),
        ),
      ),
    );
  }
}
