import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../models.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';

/// إكراميات الطيارين: العدد والإجمالي لكل طيار، وتفصيل كل إكرامية.
///
/// الأرقام بتتقري من view `driver_tips` اللي بتبني نفسها من الطلبات
/// (orders.tip_egp) — مفيش صف تاني ممكن يختلف مع الوقت، والإكرامية ملهاش
/// علاقة بالأجر ولا بالكاش اللي بيترجع للفرع.
class MerchantDriverTipsPage extends StatefulWidget {
  const MerchantDriverTipsPage({super.key});

  @override
  State<MerchantDriverTipsPage> createState() => _MerchantDriverTipsPageState();
}

class _MerchantDriverTipsPageState extends State<MerchantDriverTipsPage> {
  List<Map<String, dynamic>> _rows = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await SupabaseService.instance.selectOrNull(
      'driver_tips',
      orderBy: 'delivered_at',
      ascending: false,
      limit: 200,
    );
    if (!mounted) return;
    setState(() {
      _rows = rows ?? const [];
      _loading = false;
    });
  }

  Map<String, List<Map<String, dynamic>>> _byDriver() {
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final row in _rows) {
      final name = (row['driver_name']?.toString().trim().isNotEmpty ?? false)
          ? row['driver_name'].toString()
          : (row['driver_id']?.toString() ?? 'طيار');
      grouped.putIfAbsent(name, () => []).add(row);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _byDriver();
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text('إكراميات الطيارين',
            style: TextStyle(
                fontSize: 16,
                height: 1.3,
                fontWeight: FontWeight.w900,
                color: Colors.white)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : grouped.isEmpty
              ? const Center(
                  child: Text('مفيش إكراميات لسه',
                      style: TextStyle(fontSize: 13, color: kMuted)))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    for (final entry in grouped.entries) ...[
                      _driverCard(entry.key, entry.value),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
    );
  }

  Widget _driverCard(String name, List<Map<String, dynamic>> tips) {
    final total = tips.fold<double>(
        0, (sum, t) => sum + ((t['amount_egp'] as num?)?.toDouble() ?? 0));
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.volunteer_activism_rounded,
                  size: 18, color: kMint),
              const SizedBox(width: 8),
              Expanded(
                child: Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: kInk)),
              ),
              Text('إجمالي ${egp(total)} · العدد: ${trNum(tips.length)}',
                  style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: kMint)),
            ],
          ),
          const SizedBox(height: 8),
          for (final tip in tips.take(20))
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Text('طلب ${tip['order_code'] ?? ''}',
                      style: const TextStyle(fontSize: 11, color: kInkSoft)),
                  const Spacer(),
                  Text(_when(tip['delivered_at'] ?? tip['created_at']),
                      style: const TextStyle(fontSize: 10.5, color: kMuted)),
                  const SizedBox(width: 8),
                  Text(egp((tip['amount_egp'] as num?)?.toDouble() ?? 0),
                      style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: kInk)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  static const _months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  /// «٢ يناير · ٦:٠٠ ص»: the day written as a word, and a 12-hour clock, so
  /// the line reads the same way he says it instead of "٢/١ · ٦:٠٠".
  String _when(Object? raw) {
    final at = DateTime.tryParse(raw?.toString() ?? '')?.toLocal();
    if (at == null) return '';
    final minute = at.minute.toString().padLeft(2, '0');
    final hour12 = at.hour % 12 == 0 ? 12 : at.hour % 12;
    final suffix = at.hour < 12 ? 'ص' : 'م';
    return '${trNum(at.day)} ${_months[at.month - 1]} · '
        '${trNum('$hour12:$minute')} $suffix';
  }
}
