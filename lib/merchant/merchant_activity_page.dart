import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/othman_logo.dart';
import '../widgets/ui.dart';
import 'data_export.dart';
import 'merchant_art.dart';
import 'state.dart';

/// سجل الحركة: كل اللي اتعمل في التطبيق، مقسّم بالأيام، وكل صف بيقول مين
/// عمل الحركة وصلاحيته وإيه اللي عمله على أنهي حاجة وامتى.
///
/// الشكل ده هو اللي المستخدم اختاره: شريط لون على جنب كل صف حسب نوع الحركة،
/// وعناوين أيام (النهاردة / أمس / التاريخ) — أسرع في «إيه اللي حصل النهاردة».
class MerchantActivityPage extends StatefulWidget {
  const MerchantActivityPage({super.key});

  @override
  State<MerchantActivityPage> createState() => _MerchantActivityPageState();
}

class _MerchantActivityPageState extends State<MerchantActivityPage> {
  @override
  void initState() {
    super.initState();
    MerchantState.instance.loadActivity();
  }

  bool _exporting = false;

  /// تصدير اللي على الشاشة بالفلتر الحالي، بما فيه حركات الموظفين.
  Future<void> _export() async {
    final rows = MerchantState.instance.activity;
    if (_exporting || rows.isEmpty) return;
    setState(() => _exporting = true);
    try {
      final path = await exportActivityToFile(rows);
    if (!mounted) return;
    if (path == null) return; // cancelled
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
          content: Text(path.isEmpty ? 'مفيش حركة في الفترة دي' : 'تم التصدير لإكسيل — $path')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('مقدرناش نصدّر: $error')));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        leading: const Padding(
            padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text(
          'سجل الحركة',
          style: TextStyle(
              fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
        ),
        actions: [
          AnimatedBuilder(
            animation: MerchantState.instance,
            builder: (context, _) => IconButton(
              tooltip: 'تصدير لإكسيل',
              icon: const Icon(Icons.table_view_rounded),
              onPressed: _exporting || MerchantState.instance.activity.isEmpty
                  ? null
                  : _export,
            ),
          ),
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => MerchantState.instance.loadActivity(),
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: MerchantState.instance,
        builder: (context, _) {
          final rows = MerchantState.instance.activity;
          if (rows.isEmpty) {
            return const MerchantArtEmpty(
              art: MerchantArt.activity,
              title: 'مفيش حركة مسجّلة لسه',
              body: 'أول ما حد يعمل حركة في التطبيق هتظهر هنا باسمه، '
                  'بالوقت والتفصيل.',
            );
          }
          final groups = _groupByDay(rows);
          return RefreshIndicator(
            onRefresh: () => MerchantState.instance.loadActivity(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              children: [
                MerchantArtHeader(
                  art: MerchantArt.activity,
                  title: 'كل حركة باسم صاحبها',
                  body: 'تأكيد طلب، تعديل سعر، صلاحية، كوبون — مين عملها وامتى',
                  stats: [
                    MerchantArtStat('${trNum(rows.length)} حركة', kBlue),
                  ],
                ),
                const SizedBox(height: 4),
                for (final group in groups) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 10, 4, 7),
                    child: Text(
                      group.$1,
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: kMuted),
                    ),
                  ),
                  for (final row in group.$2) _ActivityRow(row: row),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  /// (عنوان اليوم، حركاته) — الأيام بالترتيب من الأحدث.
  List<(String, List<Map<String, dynamic>>)> _groupByDay(
      List<Map<String, dynamic>> rows) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final out = <(String, List<Map<String, dynamic>>)>[];
    for (final row in rows) {
      final stamp = DateTime.tryParse(row['created_at']?.toString() ?? '')
          ?.toLocal();
      final day = stamp == null
          ? today
          : DateTime(stamp.year, stamp.month, stamp.day);
      final label = day == today
          ? 'النهاردة'
          : day == today.subtract(const Duration(days: 1))
              ? 'أمس'
              : '${trNum(day.day)}/${trNum(day.month)}/${trNum(day.year)}';
      if (out.isNotEmpty && out.last.$1 == label) {
        out.last.$2.add(row);
      } else {
        out.add((label, [row]));
      }
    }
    return out;
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.row});

  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final entity = row['entity']?.toString() ?? '';
    final color = _colorFor(entity);
    final name = row['actor_name']?.toString().trim() ?? '';
    final role = _roleLabel(row['actor_role']?.toString() ?? '');
    final when = _timeLabel(row['created_at']?.toString() ?? '');
    final what = _describe(row);
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 6,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name.isEmpty
                              ? role
                              : (role.isEmpty ? name : '$name · $role'),
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w900,
                            color: kInk,
                          ),
                        ),
                      ),
                      Text(
                        when,
                        style:
                            const TextStyle(fontSize: 10, color: kMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    what,
                    style: const TextStyle(
                        fontSize: 11.5, color: kInk, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Color _colorFor(String entity) => switch (entity) {
        'order' => kBlue,
        'product' => const Color(0xFF0E8A4F),
        'staff' => kAmber,
        'settings' => const Color(0xFF5B3FD6),
        'coupon' => const Color(0xFF1F8FE0),
        'discount' => kRose,
        _ => kMuted,
      };

  static String _roleLabel(String role) => switch (role) {
        'owner' => 'المالك',
        'staff' => 'موظف',
        '' => '',
        _ => role,
      };

  static String _timeLabel(String iso) {
    final stamp = DateTime.tryParse(iso)?.toLocal();
    if (stamp == null) return '';
    final hour = stamp.hour % 12 == 0 ? 12 : stamp.hour % 12;
    final suffix = stamp.hour < 12 ? 'ص' : 'م';
    final minute = stamp.minute.toString().padLeft(2, '0');
    return '${trNum(hour)}:${trNum(int.parse(minute))} $suffix';
  }

  /// الجملة اللي بتوصف الحركة: فعل + الحاجة + التفصيل.
  static String _describe(Map<String, dynamic> row) {
    final action = row['action']?.toString() ?? '';
    final label = row['entity_label']?.toString().trim() ?? '';
    final details = row['details']?.toString().trim() ?? '';
    final verb = switch (action) {
      'order.confirm' => 'أكد الطلب',
      'order.status' => 'غيّر حالة الطلب',
      'order.cancel' => 'ألغى الطلب',
      'product.edit' => 'عدّل منتج',
      'product.price' => 'عدّل سعر',
      'product.remove' => 'شال منتج',
      'staff.permission' => 'غيّر صلاحية',
      'settings.points' => 'عدّل سعر النقاط',
      'settings.fee' => 'عدّل رسوم طريقة دفع',
      'settings.tip' => 'عدّل الإكراميات',
      'settings.pay' => 'عدّل أجور الكباتن',
      'coupon.save' => 'حفظ كوبون',
      'discount.save' => 'حفظ خصم',
      _ => action.isEmpty ? 'حركة' : action,
    };
    final buffer = StringBuffer(verb);
    if (label.isNotEmpty) buffer.write(' «$label»');
    if (details.isNotEmpty) buffer.write(' — $details');
    return buffer.toString();
  }
}

/// «مين كان شايل الطلب» — آخر حركة على الطلب من سجل الحركة، بتظهر جوه تفاصيل
/// الطلب عشان لو حصل غلط في الأوردر يتعرف مين اللي عمله.
class OrderHandledByCard extends StatefulWidget {
  const OrderHandledByCard({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderHandledByCard> createState() => _OrderHandledByCardState();
}

class _OrderHandledByCardState extends State<OrderHandledByCard> {
  Map<String, dynamic>? _row;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final supabase = SupabaseService.instance;
    final client = supabase.client;
    if (!supabase.isReady || client == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final rows = await client
          .from('merchant_activity')
          .select('actor_name,actor_role,action,details,created_at')
          .eq('entity', 'order')
          .eq('entity_id', widget.orderId)
          .order('created_at', ascending: false)
          .limit(1);
      if (!mounted) return;
      setState(() {
        _row = rows.isEmpty ? null : Map<String, dynamic>.from(rows.first);
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const SizedBox.shrink();
    final row = _row;
    if (row == null) return const SizedBox.shrink();
    final name = row['actor_name']?.toString().trim() ?? '';
    final role = _ActivityRow._roleLabel(row['actor_role']?.toString() ?? '');
    final when = _ActivityRow._timeLabel(row['created_at']?.toString() ?? '');
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: kBlue.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBlue.withValues(alpha: .18)),
      ),
      child: Row(
        children: [
          const Icon(Icons.history_rounded, size: 18, color: kBlue),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'آخر حركة على الطلب: ${name.isEmpty ? role : '$name${role.isEmpty ? '' : ' · $role'}'}'
              ' — ${_ActivityRow._describe(row)} · $when',
              style: const TextStyle(fontSize: 11.5, color: kInk, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
