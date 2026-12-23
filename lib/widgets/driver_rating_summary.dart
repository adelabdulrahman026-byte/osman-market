import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../core/l10n.dart';
import '../services/supabase_service.dart';

class DriverRatingSummary extends StatefulWidget {
  const DriverRatingSummary({super.key, required this.orderId});
  final String orderId;
  @override
  State<DriverRatingSummary> createState() => _SummaryState();
}

class _SummaryState extends State<DriverRatingSummary> {
  late final Future<dynamic> _summary;
  @override
  void initState() {
    super.initState();
    _summary = SupabaseService.instance.client?.rpc('order_driver_rating',
            params: {'p_order_id': widget.orderId}).then((value) => value) ??
        Future.value(null);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<dynamic>(
      future: _summary,
      builder: (context, s) {
        final row = s.data;
        final count = row is Map ? (row['count'] as num?)?.toInt() ?? 0 : 0;
        final average =
            row is Map ? (row['average'] as num?)?.toDouble() : null;
        return Row(children: [
          const Icon(Icons.star_rounded, color: kAmber, size: 18),
          const SizedBox(width: 4),
          Flexible(
              child: Text(
                  average != null && count > 0
                      ? tr('rate.summary', vars: {
                          'a': average.toStringAsFixed(1),
                          'n': trNum(count)
                        })
                      : tr('rate.summaryNone'),
                  style: const TextStyle(fontSize: 11, color: kInkSoft)))
        ]);
      });
}
