import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'state.dart';

/// Panel 6 on the approved board: the trip is closed.
///
/// Nothing on this screen is a promise the app has not kept. It is shown after
/// the photo was accepted by the server and the order was closed, so the green
/// check, the saved time and the closed code all describe something that
/// already happened.
class DeliveryDonePage extends StatefulWidget {
  const DeliveryDonePage({
    super.key,
    required this.job,
    this.photo,
    this.savedLabel = '',
    this.secondsLeft,
    this.onDone,
  });

  final DeliveryJob job;

  /// The proof photo the server stored. Null shows an empty frame rather than
  /// a stock picture.
  final Widget? photo;

  /// «اتحفظت 10:26», from the time the upload finished.
  final String savedLabel;

  /// Seconds until the screen returns home by itself. Null hides the line and
  /// leaves the return to the button, which is what a screen with no timer
  /// behind it must do rather than print a countdown that never moves.
  final int? secondsLeft;

  final VoidCallback? onDone;

  @override
  State<DeliveryDonePage> createState() => _DoneState();
}

class _DoneState extends State<DeliveryDonePage> {
  Timer? _timer;
  int? _left;

  @override
  void initState() {
    super.initState();
    _left = widget.secondsLeft;
    // The countdown starts whenever there is a number to count, and it does not
    // depend on a caller supplying a callback: the screen can always leave on
    // its own, so a captain is never parked here.
    if (_left != null && _left! > 0) {
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        final next = (_left ?? 0) - 1;
        setState(() => _left = next < 0 ? 0 : next);
        if (next <= 0) {
          t.cancel();
          _finish();
        }
      });
    }
  }

  /// «تمام» and the countdown end in the same place: back to the map, past the
  /// trip, proof and done screens this order left behind.
  void _finish() {
    if (!mounted) return;
    final cb = widget.onDone;
    if (cb != null) {
      cb();
      return;
    }
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    final cash = job.cashToCollect;
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
          child: Column(children: [
            const SizedBox(height: 26),
            Container(
              width: 116,
              height: 116,
              decoration: const BoxDecoration(
                  color: kMint, shape: BoxShape.circle),
              child: const Icon(Icons.check_rounded,
                  color: Colors.white, size: 62),
            ),
            const SizedBox(height: 18),
            const Text('التوصيلة خلصت',
                style: TextStyle(
                    color: kInk,
                    fontSize: 23,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(job.code,
                  style: const TextStyle(
                      color: kMuted,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .5)),
              const SizedBox(width: 10),
              Text(job.customerName,
                  style: const TextStyle(
                      color: kMuted,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
            ]),
            const SizedBox(height: 22),
            _card(cash),
            if (_left != null) ...[
              const SizedBox(height: 22),
              Text(_autoBack(_left!),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: kMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w500)),
            ],
            const SizedBox(height: 26),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _finish,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('تمام',
                    style: TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _card(double cash) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
                color: Color(0x14101828),
                blurRadius: 26,
                offset: Offset(0, 12))
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 1.62,
              child: Stack(fit: StackFit.expand, children: [
                widget.photo ??
                    const ColoredBox(
                      color: Color(0xFFEDF0F5),
                      child: Center(
                        child: Icon(Icons.image_outlined,
                            color: Color(0xFFAEB7C6), size: 34),
                      ),
                    ),
                if (widget.savedLabel.isNotEmpty)
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 6),
                      decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.check_circle_rounded,
                            color: kMint, size: 15),
                        const SizedBox(width: 6),
                        Text('اتحفظت ${widget.savedLabel}',
                            style: const TextStyle(
                                color: kInk,
                                fontSize: 12,
                                fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: kLine),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('التوصيلة اتقفلت',
                    style: TextStyle(
                        color: kMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 3),
                Text(widget.job.code,
                    style: const TextStyle(
                        color: kInk,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .5)),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('الكاش اللي اتحصل',
                  style: TextStyle(
                      color: kMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 3),
              Text(cash > 0 ? '${_money(cash)} ج.م' : 'مدفوع أونلاين',
                  style: const TextStyle(
                      color: kInk,
                      fontSize: 19,
                      fontWeight: FontWeight.w800)),
            ]),
          ]),
          const SizedBox(height: 4),
        ]),
      );

  static String _money(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  /// «كمان ثانيتين», «كمان 3 ثواني», «كمان ثانية». Arabic counts 1, 2 and 3-10
  /// differently, and a wrong one here reads like a machine wrote it.
  static String _autoBack(int seconds) {
    if (seconds <= 0) return 'بترجع للرئيسية دلوقتي';
    if (seconds == 1) return 'بترجع للرئيسية لوحدك كمان ثانية';
    if (seconds == 2) return 'بترجع للرئيسية لوحدك كمان ثانيتين';
    if (seconds <= 10) return 'بترجع للرئيسية لوحدك كمان $seconds ثواني';
    return 'بترجع للرئيسية لوحدك كمان $seconds ثانية';
  }
}
