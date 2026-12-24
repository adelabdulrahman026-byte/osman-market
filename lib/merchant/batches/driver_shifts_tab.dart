import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../services/supabase_service.dart';
import '../../widgets/ui.dart';
import '../../core/l10n.dart';

/// Shifts come from the driver turning availability on and off. This is the
/// merchant's view of that: who worked, how long, and any shift left open.
class DriverShiftsTab extends StatefulWidget {
  const DriverShiftsTab({super.key});
  @override
  State<DriverShiftsTab> createState() => _DriverShiftsTabState();
}

class _DriverShiftsTabState extends State<DriverShiftsTab> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _rows = [];
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<dynamic> _rpc(String fn, [Map<String, dynamic>? params]) async {
    final client = SupabaseService.instance.client;
    if (client == null) return null;
    return await client.rpc(fn, params: params ?? const <String, dynamic>{});
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    if (AppConfig.isDemo) {
      setState(() => _loading = false);
      return;
    }
    try {
      final raw = await _rpc('merchant_shifts_report');
      if (!mounted) return;
      final drivers = (raw is Map ? raw['drivers'] : null) as List?;
      setState(() {
        _rows = (drivers ?? const [])
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'مقدرناش نحمّل الشيفتات.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _closeShift(Map<String, dynamic> row) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تقفل الشيفت؟'),
        content:
            Text('${row['name']} فاتح شيفت من ${_when(row['open_since'])}. '
                'لو قافله من هنا، الوقت بيتحسب لحد دلوقتي.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('سيبها')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('اقفل الشيفت')),
        ],
      ),
    );
    if (ok != true) return;
    final shiftId = row['open_shift_id'];
    if (shiftId == null) return;
    setState(() => _busy = true);
    try {
      await _rpc('merchant_close_shift', {'p_shift_id': shiftId});
      await _load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('مقدرناش نقفل الشيفت')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static String _when(Object? iso) {
    if (iso == null) return '—';
    final t = DateTime.tryParse(iso.toString());
    if (t == null) return '—';
    return '${clockText(t.toLocal())} • ${dateText(t.toLocal())}';
  }

  static String _duration(num minutes) {
    final m = minutes.round();
    if (m < 60) return '$m دقيقة';
    final h = m ~/ 60;
    final rest = m % 60;
    return rest == 0 ? '$h ساعة' : '$h س $rest د';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (AppConfig.isDemo) {
      return const EmptyState(
        emoji: '⏱️',
        title: 'وضع التجربة',
        body: 'الشيفتات بتتحسب من الكابتن وهو بيفتح الاستلام ويقفله.',
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_error!, style: const TextStyle(color: kRose)),
            ),
          AppCard(
            gradient: kBlueGradient,
            padding: const EdgeInsets.all(18),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text('شيفتات الكباتن',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w900)),
                  SizedBox(height: 6),
                  Text(
                    'الشيفت بيفتح لما الكابتن يخلي حالته «متاح» ويقفل لما يخليها «غير متاح». '
                    'الحضور في الدرجة بيتحسب من الأيام اللي اشتغل فيها فعلًا.',
                    style: TextStyle(
                        color: Colors.white70, fontSize: 12, height: 1.6),
                  ),
                ]),
          ),
          const SizedBox(height: 16),
          if (_rows.isEmpty)
            const EmptyState(
              emoji: '⏱️',
              title: 'مفيش كباتن',
              body: 'ضيف كابتن الأول.',
            ),
          for (final row in _rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                          child: Text(row['name']?.toString() ?? 'كابتن',
                              style: const TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w900)),
                        ),
                        if (row['open_since'] != null)
                          const TagChip(
                              label: 'شيفت مفتوح',
                              emoji: '🟢',
                              bg: Color(0xFFE8F8F1),
                              fg: kMint),
                      ]),
                      const SizedBox(height: 8),
                      Row(children: [
                        _stat('أيام', '${row['attended_days'] ?? 0}'),
                        _stat('شيفتات', '${row['shifts_count'] ?? 0}'),
                        _stat('ساعات',
                            _duration((row['worked_minutes'] as num?) ?? 0)),
                      ]),
                      if (row['open_since'] != null) ...[
                        const SizedBox(height: 8),
                        Text('مفتوح من ${_when(row['open_since'])}',
                            style:
                                const TextStyle(fontSize: 11, color: kAmber)),
                        const SizedBox(height: 6),
                        SoftButton(
                          label: 'اقفل الشيفت',
                          icon: Icons.lock_clock_outlined,
                          color: kAmber,
                          onTap: _busy ? null : () => _closeShift(row),
                        ),
                      ],
                    ]),
              ),
            ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) => Expanded(
        child: Column(children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w900, color: kInk)),
          Text(label, style: const TextStyle(fontSize: 10.5, color: kMuted)),
        ]),
      );
}
