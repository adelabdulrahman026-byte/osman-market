import 'dart:async';

import 'package:flutter/material.dart';

import '../chat/chat_page.dart';
import '../core/theme.dart';
import '../services/ringtone_player.dart';
import '../widgets/othman_logo.dart';

/// The screen the customer lands on when the shop nudges them about a
/// substitution offer.
///
/// It is deliberately not a chat: it is one question with one way forward, the
/// same shape as an incoming call, because a customer who has ignored the offer
/// push twice is not going to read a paragraph. The only things it does are
/// open that order's chat on the offer and get out of the way.
///
/// There is no answer and no decline here. The offer itself is answered inside
/// the chat, where the alternative, its price and the order's other lines are
/// all in front of them; a button here that answered blind would let someone
/// accept a substitute without ever seeing what it costs.
class RingingNudgePage extends StatefulWidget {
  const RingingNudgePage({
    super.key,
    required this.orderId,
    this.orderCode,
    this.alternative,
  });

  final String orderId;

  /// The order's own code, when the app already knows it.
  final String? orderCode;

  /// The substitute the shop is offering, when the push carried it.
  final String? alternative;

  @override
  State<RingingNudgePage> createState() => _RingingNudgePageState();
}

class _RingingNudgePageState extends State<RingingNudgePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  /// The only way out that is not the chat: the same 60 seconds the
  /// notification itself times out after. There is no dismiss button on
  /// purpose, so the screen cannot be swiped away without a decision and
  /// cannot sit there forever either.
  Timer? _timeout;

  @override
  void initState() {
    super.initState();
    // The screen is the ring: the phone's own ringtone plays while it is up,
    // so a channel that stays silent cannot leave the customer with a quiet
    // notification and no idea the shop is waiting.
    unawaited(RingtonePlayer.play());
    _timeout = Timer(const Duration(seconds: 60), () {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  void dispose() {
    unawaited(RingtonePlayer.stop());
    _timeout?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  void _openChat() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => OrderChatPage(
          orderId: widget.orderId,
          title: widget.orderCode == null
              ? 'الشات'
              : 'شات طلب ${widget.orderCode}',
          myRole: 'customer',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.orderCode;
    return Scaffold(
      backgroundColor: kBlueDeep,
      body: Container(
        decoration: const BoxDecoration(gradient: kBlueGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: Column(
              children: [
                const Spacer(flex: 2),
                // Two rings breathing out of the logo, the way a call screen
                // moves, so the screen reads as live rather than a page.
                SizedBox(
                  width: 200,
                  height: 200,
                  child: AnimatedBuilder(
                    animation: _pulse,
                    builder: (_, child) => Stack(
                      alignment: Alignment.center,
                      children: [
                        for (final lag in [0.0, 0.5])
                          _ring(lag),
                        child!,
                      ],
                    ),
                    child: Container(
                      width: 108,
                      height: 108,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .18),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(14),
                      child: const OthmanLogo(),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                const Text(
                  'عثمان ماركت',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  code == null ? 'بيسألك على طلبك' : 'بيسألك على طلب $code',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .92),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'فيه بديل مستني ردك',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (widget.alternative != null &&
                          widget.alternative!.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          widget.alternative!.trim(),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .85),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Spacer(flex: 3),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton(
                    onPressed: _openChat,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: kBlueDeep,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'شوف البديل',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),

              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _ring(double lag) {
    final t = (_pulse.value + lag) % 1.0;
    final size = 108 + 92 * t;
    return Opacity(
      opacity: (1 - t) * .35,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
      ),
    );
  }
}
