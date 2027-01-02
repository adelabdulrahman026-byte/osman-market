import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';

/// مواعيد المحل والحد الأدنى للطلب.
///
/// المفتاح اليدوي اللي فوق (`store_settings.is_open`) بيفضل هو الحاكم: لو
/// اتقفل، المحل مقفول مهما كانت المواعيد. لو اتفتح والمواعيد مفعّلة، الوقت
/// هو اللي يحكم. الطلبات اللي بتتعمل والمحل مقفول بتتسجل مجدولة لوقت الفتح
/// الجاي، وبتتحرر لوحدها — أو فوراً لو التاجر فتح بإيده.
class MerchantStoreHoursPage extends StatefulWidget {
  const MerchantStoreHoursPage({super.key});

  @override
  State<MerchantStoreHoursPage> createState() => _MerchantStoreHoursPageState();
}

const _dayNames = [
  'الأحد',
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
];

class _DayRow {
  _DayRow(this.day);
  final int day;
  bool closed = false;
  TimeOfDay open = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay close = const TimeOfDay(hour: 23, minute: 0);
}

class _MerchantStoreHoursPageState extends State<MerchantStoreHoursPage> {
  final _minOrder = TextEditingController(text: '0');
  bool _hoursEnabled = false;
  final List<_DayRow> _days = [for (var i = 0; i < 7; i++) _DayRow(i)];
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _minOrder.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final supabase = SupabaseService.instance;
    final settings = await supabase.selectOrNull('store_settings',
        eqColumn: 'id', eqValue: 1, limit: 1);
    final hours = await supabase.selectOrNull('store_hours', limit: 7);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (settings != null && settings.isNotEmpty) {
        final row = settings.first;
        final min = (row['min_order_egp'] as num?)?.toDouble() ?? 0;
        _minOrder.text = min == min.roundToDouble()
            ? min.toStringAsFixed(0)
            : min.toStringAsFixed(2);
        _hoursEnabled = row['hours_enabled'] == true;
        final open = _parseTime(row['open_time']);
        final close = _parseTime(row['close_time']);
        for (final day in _days) {
          if (open != null) day.open = open;
          if (close != null) day.close = close;
        }
      }
      for (final raw in hours ?? const []) {
        final day = (raw['day'] as num?)?.toInt();
        if (day == null || day < 0 || day > 6) continue;
        final row = _days[day];
        row.closed = raw['closed'] == true;
        final open = _parseTime(raw['open_time']);
        final close = _parseTime(raw['close_time']);
        if (open != null) row.open = open;
        if (close != null) row.close = close;
      }
    });
  }

  TimeOfDay? _parseTime(Object? raw) {
    final text = raw?.toString() ?? '';
    final parts = text.split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  /// The database keeps 24-hour times; the shop reads them the way people
  /// say them: ٩:٠٠ ص / ١١:٠٠ م.
  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';

  String _label(TimeOfDay t) {
    final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
    final minute = t.minute.toString().padLeft(2, '0');
    return '${trNum('$hour:$minute')} ${t.hour < 12 ? 'ص' : 'م'}';
  }

  Future<void> _pick(_DayRow row, bool isOpen) async {
    // The picker itself must read ٩:٠٠ ص, not ٠٩:٠٠.
    final picked = await showTimePicker(
      context: context,
      initialTime: isOpen ? row.open : row.close,
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: false),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isOpen) {
        row.open = picked;
      } else {
        row.close = picked;
      }
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final supabase = SupabaseService.instance;
    final min = double.tryParse(_minOrder.text.trim()) ?? 0;
    var ok = await supabase.update(
      'store_settings',
      {
        'min_order_egp': min < 0 ? 0 : min,
        'hours_enabled': _hoursEnabled,
      },
      eqColumn: 'id',
      eqValue: 1,
    );
    for (final day in _days) {
      ok = await supabase.upsert(
            'store_hours',
            {
              'day': day.day,
              'closed': day.closed,
              'open_time': _fmt(day.open),
              'close_time': _fmt(day.close),
            },
            onConflict: 'day',
          ) &&
          ok;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(ok ? 'اتحفظت المواعيد ✅' : 'مقدرناش نحفظ. جرّب تاني.'),
        backgroundColor: ok ? kMint : kRose,
      ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text('مواعيد المحل والحد الأدنى',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('الحد الأدنى للطلب',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: kInk)),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 140,
                        child: TextField(
                          controller: _minOrder,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              isDense: true, labelText: 'بالجنيه'),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text('٠ = مفيش حد أدنى',
                          style: TextStyle(fontSize: 10.5, color: kMuted)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text('مواعيد العمل',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: kInk)),
                          ),
                          Switch(
                            value: _hoursEnabled,
                            activeThumbColor: kBlue,
                            onChanged: (v) =>
                                setState(() => _hoursEnabled = v),
                          ),
                        ],
                      ),
                      const Text(
                        'مقفول = المحل فاتح على طول. شغّله = الأيام والساعات '
                        'اللي تحت هي اللي تحكم.',
                        style: TextStyle(
                            fontSize: 10.5, height: 1.6, color: kMuted),
                      ),
                      const SizedBox(height: 10),
                      for (final day in _days) _dayRow(day),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SoftButton(
                  label: _saving ? 'بيتحفظ…' : 'احفظ',
                  icon: Icons.save_rounded,
                  color: kBlue,
                  onTap: _saving ? null : _save,
                ),
              ],
            ),
    );
  }

  Widget _dayRow(_DayRow day) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(_dayNames[day.day],
                style: const TextStyle(fontSize: 11.5, color: kInkSoft)),
          ),
          if (day.closed)
            const Expanded(
              child: Text('مقفول',
                  style: TextStyle(fontSize: 11.5, color: kRose)),
            )
          else ...[
            _timeChip(_label(day.open), () => _pick(day, true)),
            const Text('  →  ',
                style: TextStyle(fontSize: 11, color: kMuted)),
            _timeChip(_label(day.close), () => _pick(day, false)),
            const Spacer(),
          ],
          Checkbox(
            value: day.closed,
            visualDensity: VisualDensity.compact,
            onChanged: (v) => setState(() => day.closed = v ?? false),
          ),
        ],
      ),
    );
  }

  Widget _timeChip(String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F7FE),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(trNum(label),
            style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: kInk)),
      ),
    );
  }
}
