import 'dart:async';

import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';

/// «فاضل نص ساعة والمحل يقفل»: a card the merchant sees half an hour before
/// his own closing time, and dismisses with «تمام».
///
/// It only exists while the hours setting is on; a shop that is open around
/// the clock has no closing time to warn about. The closing time is read
/// again every few minutes, so moving the hours moves the warning with them.
class ClosingSoonCard extends StatefulWidget {
  const ClosingSoonCard({super.key});

  @override
  State<ClosingSoonCard> createState() => _ClosingSoonCardState();
}

class _ClosingSoonCardState extends State<ClosingSoonCard> {
  static const _warnBefore = Duration(minutes: 30);

  bool _enabled = false;
  TimeOfDay? _close;
  bool _closedToday = false;
  bool _dismissed = false;
  Timer? _tick;
  DateTime _loadedAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    // The card has to appear on its own when the half hour arrives, without
    // the merchant touching anything.
    _tick = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) return;
      if (DateTime.now().difference(_loadedAt) > const Duration(minutes: 5)) {
        unawaited(_load());
      } else {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final supabase = SupabaseService.instance;
    final settings = await supabase.selectOrNull('store_settings',
        eqColumn: 'id', eqValue: 1, limit: 1);
    final hours = await supabase.selectOrNull('store_hours', limit: 7);
    if (!mounted) return;
    var enabled = false;
    TimeOfDay? close;
    if (settings != null && settings.isNotEmpty) {
      final row = settings.first;
      enabled = row['hours_enabled'] == true;
      close = _parse(row['close_time']);
    }
    var closedToday = false;
    final weekday = DateTime.now().weekday % 7; // Sunday is 0 here.
    for (final raw in hours ?? const []) {
      if ((raw['day'] as num?)?.toInt() != weekday) continue;
      closedToday = raw['closed'] == true;
      close = _parse(raw['close_time']) ?? close;
    }
    setState(() {
      _enabled = enabled;
      _close = close;
      _closedToday = closedToday;
      _loadedAt = DateTime.now();
    });
  }

  TimeOfDay? _parse(Object? raw) {
    final text = raw?.toString() ?? '';
    final parts = text.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  /// How long is left until today's closing time, or null when there is
  /// nothing to warn about right now.
  Duration? _left() {
    if (!_enabled || _dismissed || _closedToday) return null;
    final close = _close;
    if (close == null) return null;
    final now = DateTime.now();
    var at = DateTime(now.year, now.month, now.day, close.hour, close.minute);
    // A closing time after midnight belongs to tomorrow.
    if (at.isBefore(now) && close.hour < 12) {
      at = at.add(const Duration(days: 1));
    }
    final left = at.difference(now);
    if (left.isNegative || left > _warnBefore) return null;
    return left;
  }

  @override
  Widget build(BuildContext context) {
    final left = _left();
    if (left == null) return const SizedBox.shrink();
    final minutes = left.inMinutes < 1 ? 1 : left.inMinutes;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 0),
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4E5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFD8A8)),
      ),
      child: Row(
        children: [
          const Icon(Icons.schedule_rounded, size: 20, color: Color(0xFFE08A00)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              minutes <= 1
                  ? 'المحل بيقفل حالاً'
                  : 'فاضل ${trNum(minutes)} دقيقة والمحل يقفل',
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF7A4A00)),
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _dismissed = true),
            child: const Text('تمام',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: kBlue)),
          ),
        ],
      ),
    );
  }
}
