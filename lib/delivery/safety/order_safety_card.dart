import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../services/supabase_service.dart';
import '../../widgets/ui.dart';
import 'safety_service.dart';
import 'safety_status.dart';

/// One safety record as it is stored on the order.
class OrderSafetyEvent {
  const OrderSafetyEvent({
    required this.trigger,
    required this.outcome,
    required this.occurredAt,
    this.pending = false,
    this.notifiedAt,
  });

  factory OrderSafetyEvent.fromRow(
    Map<String, dynamic> row, {
    bool pending = false,
  }) =>
      OrderSafetyEvent(
        trigger: row['trigger']?.toString() ?? 'stationary',
        outcome: row['outcome']?.toString() ?? 'no_answer',
        occurredAt: DateTime.tryParse(row['occurred_at']?.toString() ?? '')
                ?.toLocal() ??
            DateTime.now(),
        pending: pending,
        notifiedAt:
            DateTime.tryParse(row['notified_at']?.toString() ?? '')?.toLocal(),
      );

  final String trigger;
  final String outcome;
  final DateTime occurredAt;

  /// Still queued on the phone: the market has not been told yet.
  final bool pending;

  /// When the market was actually told, as the server recorded it.
  final DateTime? notifiedAt;

  String get triggerLabel => trigger == 'impact'
      ? 'ارتطام أو فرملة قوية'
      : 'مفيش حركة أكتر من ٥ دقايق';

  String get outcomeLabel => safetyOutcomeLabel(
        outcome: outcome,
        pending: pending,
        notifiedAt: notifiedAt,
      );

  bool get needsAttention => outcome == 'no_answer';

  String get timeLabel {
    final h = occurredAt.hour % 12 == 0 ? 12 : occurredAt.hour % 12;
    final m = occurredAt.minute.toString().padLeft(2, '0');
    return '$h:$m ${occurredAt.hour < 12 ? 'ص' : 'م'}';
  }
}

/// The safety rows recorded on one order. Shown in the delivery app; the same
/// rows are readable by the merchant (RLS on order_safety_events), so the
/// market side can render them with this widget unchanged.
class OrderSafetyCard extends StatefulWidget {
  const OrderSafetyCard({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderSafetyCard> createState() => _OrderSafetyCardState();
}

class _OrderSafetyCardState extends State<OrderSafetyCard> {
  List<OrderSafetyEvent> _server = const [];
  List<OrderSafetyEvent> _local = const [];

  @override
  void initState() {
    super.initState();
    DriverSafetyService.instance.addListener(_refresh);
    _refresh();
    _load();
  }

  @override
  void dispose() {
    DriverSafetyService.instance.removeListener(_refresh);
    super.dispose();
  }

  /// Records still in the outbox are shown straight away, before the server
  /// has them.
  void _refresh() {
    if (!mounted) return;
    final local = [
      for (final row
          in DriverSafetyService.instance.localRecordsFor(widget.orderId))
        OrderSafetyEvent.fromRow(row, pending: true),
    ];
    setState(() => _local = local);
  }

  Future<void> _load() async {
    final client = SupabaseService.instance.client;
    if (client == null) return;
    try {
      final rows = await client
          .from('order_safety_events')
          .select('trigger,outcome,occurred_at,notified_at')
          .eq('order_id', widget.orderId)
          .order('created_at', ascending: false)
          .limit(4);
      if (!mounted) return;
      setState(() {
        _server = [
          for (final row in (rows as List))
            if (row is Map)
              OrderSafetyEvent.fromRow(Map<String, dynamic>.from(row)),
        ];
      });
    } catch (error) {
      debugPrint('Safety records load failed: $error');
    }
  }

  List<OrderSafetyEvent> get _events {
    final all = [..._local, ..._server]
      ..sort((a, b) => b.occurredAt.compareTo(a.occurredAt));
    return all.take(4).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_events.isEmpty) return const SizedBox.shrink();
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.health_and_safety_rounded,
                  color: kRose, size: 18),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'تنبيهات السلامة على الطلب',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
              ),
              StatusChip(
                label: _events.any((e) => e.pending)
                    ? 'بيتبعت'
                    : _events.any((e) => e.needsAttention)
                        ? 'فيه تنبيه'
                        : 'متسجّل',
                color: _events.any((e) => e.pending)
                    ? kAmber
                    : _events.any((e) => e.needsAttention)
                        ? kRose
                        : kMint,
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final event in _events)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    event.pending
                        ? Icons.cloud_upload_rounded
                        : event.needsAttention
                            ? Icons.priority_high_rounded
                            : Icons.check_circle_outline_rounded,
                    size: 15,
                    color: event.pending
                        ? kAmber
                        : event.needsAttention
                            ? kRose
                            : kMint,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.triggerLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: kInk,
                          ),
                        ),
                        Text(
                          event.outcomeLabel,
                          style: const TextStyle(fontSize: 11, color: kMuted),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    event.timeLabel,
                    style: const TextStyle(fontSize: 10, color: kMuted),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
