import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/theme.dart';
import 'state.dart';
import '../core/ar_count.dart';

/// The bottom sheet of the trip screen (panel 4 on the approved board): the
/// customer, what he ordered, the cash on the doorstep, and the three things
/// that can go wrong on the way.
///
/// It is a sheet and not a page so the map keeps the top of the screen. Nothing
/// in this file talks to the network, so a render of it is the real thing and
/// not a mock. The two things it does do are the two the captain needs at a
/// door: dial the number printed on the button, and report a problem. Both are
/// absent rather than inert when the order gives them nothing to act on.
///
/// The problem buttons are the one part that waits on an answer. They are a
/// write, so the section owns its own sending state: it locks itself the moment
/// a row lands so a second tap cannot write twice, and it says in red when the
/// branch was not told. With no onProblem the whole section is not drawn, since
/// a button that does nothing is worse than no button.
class DeliveryTripSheet extends StatelessWidget {
  const DeliveryTripSheet({
    super.key,
    required this.job,
    this.onProblem,
    this.onDelivered,
    this.statusLabel = 'في الطريق للعميل',
  });

  final DeliveryJob job;

  /// «العميل مش بيرد», «العنوان غلط», «مش لاقي المكان». The screen decides what
  /// each one does. Null means the branch was told and the row is written; a
  /// sentence means it was not, and that sentence is what the sheet shows.
  final Future<String?> Function(String problem)? onProblem;
  final VoidCallback? onDelivered;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    // On a split order he carries his own load, never the whole basket.
    final lines = job.split?.loadOf(job.lines) ?? job.lines;
    final shown = lines.take(3).toList();
    final rest = lines.length - shown.length;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
              color: Color(0x1A000000), blurRadius: 24, offset: Offset(0, -6))
        ],
      ),
      padding: EdgeInsets.fromLTRB(
          18, 10, 18, 14 + MediaQuery.of(context).viewPadding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                  color: const Color(0xFFDDE3EC),
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 14),
          _statusRow(),
          const SizedBox(height: 12),
          _customerRow(context),
          if (job.note.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            _noteBox(),
          ],
          const SizedBox(height: 14),
          const Divider(height: 1, color: kLine),
          const SizedBox(height: 12),
          _orderHeader(shown.length + rest),
          const SizedBox(height: 6),
          for (final line in shown) _lineRow(line),
          if (rest > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('+ ${moreItems(rest)}',
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      color: kMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ),
          if (job.cashToCollect > 0) ...[
            const SizedBox(height: 14),
            _cashBox(),
          ],
          if (onProblem != null) ...[
            const SizedBox(height: 14),
            _ProblemChips(onProblem: onProblem!),
          ],
          const SizedBox(height: 14),
          _deliverButton(),
        ],
      ),
    );
  }

  Widget _statusRow() => Row(children: [
        Expanded(
          child: Text(
            job.code,
            textAlign: TextAlign.left,
            style: const TextStyle(
                color: kMuted,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                letterSpacing: .5),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
              color: const Color(0xFFE7F7EF),
              borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
                width: 8,
                height: 8,
                decoration:
                    const BoxDecoration(color: kMint, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(statusLabel,
                style: const TextStyle(
                    color: Color(0xFF0B6B4F),
                    fontSize: 13,
                    fontWeight: FontWeight.w700)),
          ]),
        ),
      ]);

  /// The customer, and the one control that always works: the number he will
  /// dial, on the button that dials it. With no number on the order neither the
  /// button nor the number is drawn, because a call button with nothing behind
  /// it is the bug this build is fixing.
  Widget _customerRow(BuildContext context) {
    final phone = job.customerPhone.trim();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (phone.isNotEmpty) ...[
          _callButton(context, phone),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(job.customerName,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      color: kInk,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      height: 1.2)),
              const SizedBox(height: 4),
              Text(job.addressText,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      color: kMuted,
                      fontSize: 14,
                      height: 1.45,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _callButton(BuildContext context, String phone) => Material(
        color: const Color(0xFFF1F4FA),
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _callCustomer(context, phone),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.call_outlined, color: kBlue, size: 20),
              const SizedBox(width: 8),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(phone,
                    style: const TextStyle(
                        color: kInk,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: .4)),
              ),
            ]),
          ),
        ),
      );

  /// Dials the number printed on the button. Nothing claims the call happened
  /// unless the dialer actually opened: when it did not, he gets the number in
  /// a snack bar and can dial it from the phone himself.
  Future<void> _callCustomer(BuildContext context, String phone) async {
    final uri = Uri.tryParse('tel:$phone');
    var opened = false;
    if (uri != null) {
      try {
        // A dialer that never answers must not leave the button looking like it
        // worked. The wait is bounded, and running out of it is the same
        // failure as a dialer that refused to open.
        opened = await launchUrl(uri).timeout(const Duration(seconds: 4));
      } catch (_) {
        opened = false;
      }
    }
    if (opened || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('مقدرناش نفتح الاتصال. رقم العميل: $phone'),
    ));
  }

  Widget _noteBox() => Container(
        padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
        decoration: BoxDecoration(
            color: const Color(0xFFF4F6FA),
            borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Icon(Icons.copy_rounded, color: kMuted, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(job.note,
                textAlign: TextAlign.right,
                style: const TextStyle(
                    color: kInk,
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w600)),
          ),
        ]),
      );

  Widget _orderHeader(int count) => Row(children: [
        const Text('الطلب',
            style: TextStyle(
                color: kInk, fontSize: 15, fontWeight: FontWeight.w800)),
        const Spacer(),
        Text(itemsCount(count),
            style: const TextStyle(
                color: kMuted, fontSize: 13, fontWeight: FontWeight.w600)),
      ]);

  Widget _lineRow(DeliveryLine line) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text('×${line.quantity}',
                style: const TextStyle(
                    color: kMuted, fontSize: 13, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(line.name,
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    color: kInk, fontSize: 14, fontWeight: FontWeight.w600)),
          ),
        ]),
      );

  Widget _cashBox() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
            color: const Color(0xFFE8EFFF),
            borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          const Icon(Icons.account_balance_wallet_outlined,
              color: kBlue, size: 22),
          const Spacer(),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Text('تحصيل كاش',
                style: TextStyle(
                    color: Color(0xFF5A6B8C),
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text('${_money(job.cashToCollect)} ج.م',
                style: const TextStyle(
                    color: kInk, fontSize: 21, fontWeight: FontWeight.w800)),
          ]),
        ]),
      );

  Widget _deliverButton() => SizedBox(
        height: 56,
        child: ElevatedButton(
          onPressed: onDelivered,
          style: ElevatedButton.styleFrom(
            backgroundColor: kBlue,
            foregroundColor: Colors.white,
            elevation: 0,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_rounded, size: 22),
              SizedBox(width: 8),
              Text('تم التسليم',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      );

  static String _money(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
}

/// The floating «12 دقيقة · 2.4 كم» pill over the map. Distance and time come
/// from the route the screen holds; the pill shows nothing rather than a zero
/// when there is no route yet.
class TripRoutePill extends StatelessWidget {
  const TripRoutePill({super.key, this.minutes, this.km});

  final int? minutes;
  final double? km;

  @override
  Widget build(BuildContext context) {
    final parts = <Widget>[];
    if (minutes != null) {
      parts.add(const Icon(Icons.schedule_rounded, color: kBlue, size: 17));
      parts.add(const SizedBox(width: 5));
      parts.add(Text('$minutes دقيقة',
          style: const TextStyle(
              color: kInk, fontSize: 14.5, fontWeight: FontWeight.w800)));
    }
    if (minutes != null && km != null) {
      parts.add(const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: Text('•',
            style:
                TextStyle(color: Color(0xFFB9C2D2), fontSize: 16, height: 1)),
      ));
    }
    if (km != null) {
      parts.add(Text(
          km == km!.roundToDouble()
              ? '${km!.toStringAsFixed(0)} كم'
              : '${km!.toStringAsFixed(1)} كم',
          style: const TextStyle(
              color: kInk, fontSize: 14.5, fontWeight: FontWeight.w800)));
    }
    if (parts.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
              color: Color(0x1F000000), blurRadius: 18, offset: Offset(0, 6))
        ],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: parts),
    );
  }
}

/// «الملاحة»: opens the driver's own navigation app. The screen supplies the
/// action; this is only the chip.
class TripNavChip extends StatelessWidget {
  const TripNavChip({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 18,
                    offset: Offset(0, 6))
              ],
            ),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.navigation_rounded, color: kBlue, size: 19),
              SizedBox(width: 8),
              Text('الملاحة',
                  style: TextStyle(
                      color: kInk,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
      );
}

/// The three things that can go wrong on the doorstep, and the one write in
/// this sheet.
///
/// It is its own widget so the sheet stays a render: the sending state, the
/// lock after a successful row and the red line after a failed one live here,
/// next to the buttons that cause them.
class _ProblemChips extends StatefulWidget {
  const _ProblemChips({required this.onProblem});

  final Future<String?> Function(String problem) onProblem;

  @override
  State<_ProblemChips> createState() => _ProblemChipsState();
}

class _ProblemChipsState extends State<_ProblemChips> {
  /// The labels are the whole reason the merchant can read a complaint: they
  /// go to complaints.reason exactly as he sees them here.
  static const _problems = <(String, IconData)>[
    ('العميل مش بيرد', Icons.call_outlined),
    ('العنوان غلط', Icons.place_outlined),
    ('مش لاقي المكان', Icons.my_location_rounded),
  ];

  bool _sending = false;
  bool _sent = false;
  String? _error;

  static const _red = Color(0xFFB3352B);
  static const _green = Color(0xFF08795A);

  Future<void> _send(String problem) async {
    // A tap that arrives while the first one is in flight, or after a row has
    // already been written, does nothing at all.
    if (_sending || _sent) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    String? error;
    try {
      error = await widget.onProblem(problem);
    } catch (_) {
      error = 'مقدرناش نبلّغ الفرع — البلاغ ماوصلش.';
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (error == null) {
        _sent = true;
      } else {
        _error = error;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final locked = _sending || _sent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('حاجة غلط؟',
            textAlign: TextAlign.right,
            style: TextStyle(
                color: kMuted, fontSize: 12, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < _problems.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(child: _chip(i, locked)),
            ],
          ],
        ),
        if (_sending) ...[
          const SizedBox(height: 8),
          const Text('بنبلّغ الفرع…',
              textAlign: TextAlign.right,
              style: TextStyle(
                  color: kMuted, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
        if (_sent) ...[
          const SizedBox(height: 8),
          const Text('الفرع اتبلّغ.',
              textAlign: TextAlign.right,
              style: TextStyle(
                  color: _green, fontSize: 12.5, fontWeight: FontWeight.w700)),
        ],
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!,
              textAlign: TextAlign.right,
              style: const TextStyle(
                  color: _red,
                  fontSize: 12.5,
                  height: 1.4,
                  fontWeight: FontWeight.w700)),
        ],
      ],
    );
  }

  Widget _chip(int i, bool locked) {
    final (label, icon) = _problems[i];
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: locked ? null : () => _send(label),
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
              border: Border.all(color: kLine),
              borderRadius: BorderRadius.circular(14)),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon,
                    color: locked ? const Color(0xFFB9C2D2) : kMuted, size: 15),
                const SizedBox(width: 5),
                Text(label,
                    maxLines: 1,
                    style: TextStyle(
                        color: locked ? kMuted : kInk,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
