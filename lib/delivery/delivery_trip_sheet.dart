import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'state.dart';

/// The bottom sheet of the trip screen (panel 4 on the approved board): the
/// customer, what he ordered, the cash on the doorstep, and the three things
/// that can go wrong on the way.
///
/// It is a sheet and not a page so the map keeps the top of the screen. Every
/// action here is a callback the screen owns; nothing in this file talks to the
/// network, so a render of it is the real thing and not a mock.
class DeliveryTripSheet extends StatelessWidget {
  const DeliveryTripSheet({
    super.key,
    required this.job,
    this.onCall,
    this.onChat,
    this.onCopyNote,
    this.onProblem,
    this.onDelivered,
    this.statusLabel = 'في الطريق للعميل',
  });

  final DeliveryJob job;
  final VoidCallback? onCall;
  final VoidCallback? onChat;
  final VoidCallback? onCopyNote;

  /// «العميل مش بيرد», «العنوان غلط», «مش لاقي المكان». The screen decides what
  /// each one does; the sheet only reports which was tapped.
  final void Function(String problem)? onProblem;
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
          _customerRow(),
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
              child: Text('+ $rest أصناف تانية',
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      color: kMuted, fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          if (job.cashToCollect > 0) ...[
            const SizedBox(height: 14),
            _cashBox(),
          ],
          const SizedBox(height: 14),
          Text('حاجة غلط؟',
              textAlign: TextAlign.right,
              style: const TextStyle(
                  color: kMuted, fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          _problemChips(),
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
                decoration: const BoxDecoration(
                    color: kMint, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(statusLabel,
                style: const TextStyle(
                    color: Color(0xFF0B6B4F),
                    fontSize: 13,
                    fontWeight: FontWeight.w700)),
          ]),
        ),
      ]);

  Widget _customerRow() => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _roundButton(Icons.call_outlined, onCall),
          const SizedBox(width: 8),
          _roundButton(Icons.chat_bubble_outline_rounded, onChat),
          const SizedBox(width: 12),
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
                if (job.customerPhone.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(job.customerPhone,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                            color: kInkSoft,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: .5)),
                  ),
                ],
              ],
            ),
          ),
        ],
      );

  Widget _roundButton(IconData icon, VoidCallback? onTap) => Material(
        color: const Color(0xFFF1F4FA),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
              width: 46,
              height: 46,
              child: Icon(icon, color: kBlue, size: 22)),
        ),
      );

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
        Text('$count أصناف',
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

  Widget _problemChips() {
    const problems = <(String, IconData)>[
      ('العميل مش بيرد', Icons.call_outlined),
      ('العنوان غلط', Icons.place_outlined),
      ('مش لاقي المكان', Icons.my_location_rounded),
    ];
    return Row(
      children: [
        for (var i = 0; i < problems.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: onProblem == null
                    ? null
                    : () => onProblem!(problems[i].$1),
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
                        Icon(problems[i].$2, color: kMuted, size: 15),
                        const SizedBox(width: 5),
                        Text(problems[i].$1,
                            maxLines: 1,
                            style: const TextStyle(
                                color: kInk,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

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
            style: TextStyle(
                color: Color(0xFFB9C2D2), fontSize: 16, height: 1)),
      ));
    }
    if (km != null) {
      parts.add(Text(km == km!.roundToDouble()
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
