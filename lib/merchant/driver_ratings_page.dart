import 'package:flutter/material.dart';
import '../core/config.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import 'state.dart';
import '../widgets/ui.dart';

class DriverRatingsPage extends StatefulWidget {
  const DriverRatingsPage({super.key});
  @override
  State<DriverRatingsPage> createState() => _RatingsState();
}

class _RatingsState extends State<DriverRatingsPage> {
  List<Map<String, dynamic>> _rows = [];
  Map<String, String> _names = {};
  bool _loading = true;
  String? _error;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    if (AppConfig.isDemo) {
      setState(() {
        _loading = false;
        _rows = [];
      });
      return;
    }
    try {
      final client = SupabaseService.instance.client!;
      final rows = await client
          .from('driver_ratings')
          .select()
          .order('created_at', ascending: false)
          .limit(200);
      // Driver names come from the merchant scoreboard: a plain profiles read
      // only returns the signed-in account for a merchant, which left every
      // rating card showing a bare «كابتن».
      final names = await MerchantState.instance.driverNamesById();
      if (mounted) {
        setState(() {
          _rows = rows;
          _names = {
            for (final entry in names.entries)
              entry.key: entry.value.isEmpty ? 'كابتن' : entry.value,
          };
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error =
            'مقدرناش نحمّل التقييمات. راجع الاتصال وتحديث قاعدة البيانات');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('تقييمات الكباتن')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(padding: const EdgeInsets.all(16), children: [
                if (_error != null)
                  Text(_error!, style: const TextStyle(color: kRose)),
                const Text('أحدث ٢٠٠ تقييم. المتوسط المعروض للعينة دي فقط.',
                    style: TextStyle(color: kMuted, fontSize: 11)),
                if (_rows.isEmpty)
                  Padding(
                      padding: const EdgeInsets.only(top: 32),
                      child: Text(
                          AppConfig.isDemo
                              ? 'مفيش تقييمات حقيقية في وضع التجربة'
                              : 'لسه مفيش تقييمات توصيل',
                          textAlign: TextAlign.center)),
                for (final id
                    in _rows.map((r) => r['driver_id'].toString()).toSet()) ...[
                  const SizedBox(height: 12),
                  AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_names[id] ?? 'كابتن',
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.bold)),
                            Builder(builder: (_) {
                              final rows = _rows
                                  .where((r) => r['driver_id'].toString() == id)
                                  .toList();
                              final average = rows.fold<double>(
                                      0,
                                      (sum, r) =>
                                          sum +
                                          (r['stars'] as num).toDouble()) /
                                  rows.length;
                              return Text(
                                  '⭐ ${average.toStringAsFixed(1)} من 5 • ${rows.length} تقييم',
                                  style: const TextStyle(color: kAmber));
                            }),
                            for (final r in _rows
                                .where((r) => r['driver_id'].toString() == id)
                                .take(5))
                              Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                      '${r['stars']} / 5 • ${r['comment']?.toString().isNotEmpty == true ? r['comment'] : 'بدون تعليق'}',
                                      style: const TextStyle(
                                          fontSize: 12, color: kInkSoft))),
                          ])),
                ]
              ])));
}
