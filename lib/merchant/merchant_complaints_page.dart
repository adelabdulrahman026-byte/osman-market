import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';

/// Complaints customers filed, newest first.
///
/// Two kinds arrive here: a complaint about one order, which carries the order
/// code so the store can open that order and answer it, and a general one about
/// the app or the store. Nothing is invented: the list is what customers sent,
/// and when there is nothing to show the screen says so instead of looking
/// broken.
/// How long ago the complaint arrived, in the words a shopkeeper reads.
String _whenLabel(Object? raw) {
  final at = DateTime.tryParse(raw?.toString() ?? '');
  if (at == null) return '';
  final diff = DateTime.now().difference(at.toLocal());
  if (diff.inMinutes < 60) return 'قبل ${diff.inMinutes} دقيقة';
  if (diff.inHours < 24) return 'قبل ${diff.inHours} ساعة';
  final days = diff.inDays;
  if (days < 30) return 'قبل $days يوم';
  return '${at.day}/${at.month}/${at.year}';
}

class MerchantComplaintsPage extends StatefulWidget {
  const MerchantComplaintsPage({super.key});

  @override
  State<MerchantComplaintsPage> createState() => _MerchantComplaintsPageState();
}

class _MerchantComplaintsPageState extends State<MerchantComplaintsPage> {
  List<Map<String, dynamic>> _rows = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (mounted) setState(() => _loading = true);
    // Newest first when the table can order by its timestamp; if that column
    // is not there the plain read still brings the complaints in.
    var rows = await SupabaseService.instance.select(
      'complaints',
      columns: 'kind,reason,note,order_code,phone,created_at',
      orderBy: 'created_at',
      ascending: false,
      limit: 100,
    );
    if (rows.isEmpty) {
      rows = await SupabaseService.instance.select(
        'complaints',
        limit: 100,
      );
    }
    if (!mounted) return;
    setState(() {
      _rows = rows;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlue,
        foregroundColor: Colors.white,
        title: const Text(
          'شكاوى العملاء',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        ),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              color: kBlue,
              onRefresh: _load,
              child: _rows.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 120),
                        EmptyState(
                          emoji: '📭',
                          title: 'مفيش شكاوى',
                          body: 'أي شكوى يبعتها العميل من التطبيق تظهر هنا، '
                              'ولو على أوردر معين هيجيلك كود الأوردر معاها.',
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                      itemCount: _rows.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) =>
                          _ComplaintCard(row: _rows[index]),
                    ),
            ),
    );
  }
}

class _ComplaintCard extends StatelessWidget {
  const _ComplaintCard({required this.row});

  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final orderCode = row['order_code']?.toString() ?? '';
    final onOrder = orderCode.trim().isNotEmpty;
    final reason = row['reason']?.toString() ?? 'شكوى';
    final note = row['note']?.toString() ?? '';
    final phone = row['phone']?.toString() ?? '';
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: (onOrder ? kAmber : kViolet).withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  onOrder
                      ? Icons.receipt_long_rounded
                      : Icons.report_problem_rounded,
                  size: 20,
                  color: onOrder ? kAmber : kViolet,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reason,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      onOrder ? 'على الأوردر $orderCode' : 'شكوى عامة',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: onOrder ? kAmber : kMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                _whenLabel(row['created_at']),
                style: const TextStyle(fontSize: 9.5, color: kMuted),
              ),
            ],
          ),
          if (note.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              note.trim(),
              style: const TextStyle(
                fontSize: 11.5,
                height: 1.6,
                color: kInkSoft,
              ),
            ),
          ],
          if (phone.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              phone.trim(),
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: kBlue,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
