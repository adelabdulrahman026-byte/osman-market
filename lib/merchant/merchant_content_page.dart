import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../widgets/ui.dart';
import '../widgets/othman_logo.dart';
import 'state.dart';
import 'zone_map_page.dart';
import 'driver_ratings_page.dart';
import 'merchant_complaints_page.dart';
import 'create_driver_page.dart';

/// Market control center: popup offers, home banners and delivery zones,
/// all managed from the merchant app and reflected in the customer app.
class MerchantContentPage extends StatelessWidget {
  const MerchantContentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: MerchantState.instance,
      builder: (context, _) {
        final state = MerchantState.instance;
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            backgroundColor: kBg,
            appBar: AppBar(
              leading: const Padding(
                  padding: EdgeInsets.all(8), child: OthmanLogo(size: 40)),
              backgroundColor: kBlueDeep,
              foregroundColor: Colors.white,
              title: const Text(
                'محتوى التطبيق',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
              ),
              actions: [
                IconButton(
                    tooltip: 'إنشاء حساب كابتن',
                    icon: const Icon(Icons.person_add_alt_1),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CreateDriverPage()))),
                IconButton(
                    tooltip: 'شكاوى العملاء',
                    icon: const Icon(Icons.report_problem_outlined),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const MerchantComplaintsPage()))),
                IconButton(
                    tooltip: 'تقييمات الكباتن',
                    icon: const Icon(Icons.star_rounded),
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const DriverRatingsPage())))
              ],
              bottom: const TabBar(
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white54,
                indicatorColor: kAmber,
                tabs: [
                  Tab(text: 'العروض'),
                  Tab(text: 'البانرات'),
                  Tab(text: 'الزونات'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _ContentList(
                  rows: state.offers,
                  table: 'offers',
                  titleOf: (r) => r['title']?.toString() ?? '',
                  subtitleOf: (r) =>
                      '${r['emoji'] ?? '🎁'} ${r['promo_code'] ?? ''}'.trim(),
                  emptyLabel: 'مفيش عروض — أضف أول عرض بوب-أب للعملاء',
                  fields: const [
                    ('title', 'عنوان العرض', true),
                    ('body', 'نص العرض', false),
                    ('emoji', 'إيموجي', false),
                    ('promo_code', 'كود الخصم (اختياري)', false),
                    ('cta', 'نص الزر', false),
                    ('gradient_from', 'لون البداية (#RRGGBB)', false),
                    ('gradient_to', 'لون النهاية (#RRGGBB)', false),
                  ],
                ),
                _ContentList(
                  rows: state.banners,
                  table: 'banners',
                  titleOf: (r) => r['title']?.toString() ?? '',
                  subtitleOf: (r) => r['subtitle']?.toString() ?? '',
                  emptyLabel: 'مفيش بانرات — أضف بانر للصفحة الرئيسية',
                  fields: const [
                    ('title', 'عنوان البانر', true),
                    ('subtitle', 'النص الفرعي', false),
                    ('emoji', 'إيموجي', false),
                    ('cta', 'نص الزر', false),
                    ('slot', 'المكان (top/middle/bottom)', false),
                    ('sort', 'الترتيب (رقم)', false),
                    ('gradient_from', 'لون البداية (#RRGGBB)', false),
                    ('gradient_to', 'لون النهاية (#RRGGBB)', false),
                  ],
                ),
                Column(children: [
                  Padding(
                      padding: const EdgeInsets.all(12),
                      child: SoftButton(
                          label: 'ارسم زون على الخريطة',
                          icon: Icons.map_outlined,
                          color: kBlue,
                          expand: true,
                          onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const ZoneMapPage())))),
                  Expanded(
                      child: _ContentList(
                    rows: state.managedZones,
                    table: 'zones',
                    titleOf: (r) => r['name']?.toString() ?? '',
                    subtitleOf: (r) =>
                        'ETA ${r['eta_minutes'] ?? 30} دقيقة • نطاق ${r['radius_km'] ?? 3} كم',
                    emptyLabel: 'مفيش زونات — أضف منطقة توصيل',
                    fields: const [
                      ('name', 'اسم الزون', true),
                      ('lat', 'خط العرض (رقم)', true),
                      ('lng', 'خط الطول (رقم)', true),
                      ('radius_km', 'نطاق التغطية بالكم (رقم)', false),
                      ('eta_minutes', 'وقت التوصيل بالدقائق (رقم)', false),
                      ('delivery_fee', 'سعر التوصيل بالجنيه', false),
                    ],
                  ))
                ]),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ContentList extends StatelessWidget {
  const _ContentList({
    required this.rows,
    required this.table,
    required this.titleOf,
    required this.subtitleOf,
    required this.emptyLabel,
    required this.fields,
  });

  final List<Map<String, dynamic>> rows;
  final String table;
  final String Function(Map<String, dynamic>) titleOf;
  final String Function(Map<String, dynamic>) subtitleOf;
  final String emptyLabel;

  /// (field key, field label, required)
  final List<(String, String, bool)> fields;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: rows.isEmpty
          ? EmptyState(emoji: '🧩', title: emptyLabel, body: '')
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: rows.length,
              itemBuilder: (context, i) {
                final row = rows[i];
                final active = row['active'] != false;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                titleOf(row),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: kInk,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitleOf(row),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: kMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: active,
                          activeColor: kMint,
                          onChanged: (value) => _toggle(context, row, value),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.edit_rounded,
                            color: kBlue,
                            size: 20,
                          ),
                          onPressed: () => _edit(context, row),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: kRose,
                            size: 20,
                          ),
                          onPressed: () => _delete(context, row),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kBlue,
        onPressed: () => _edit(context, null),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Future<void> _toggle(
    BuildContext context,
    Map<String, dynamic> row,
    bool active,
  ) async {
    final error = await MerchantState.instance.saveContentRow(table, {
      'id': row['id'],
      'active': active,
    });
    if (error != null && context.mounted) _showError(context, error);
  }

  Future<void> _delete(BuildContext context, Map<String, dynamic> row) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('مسح نهائي؟'),
        content: Text('«${titleOf(row)}» هيترمسح من التطبيق.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('رجوع'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('امسح'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final error = await MerchantState.instance
        .deleteContentRow(table, row['id']?.toString() ?? '');
    if (error != null && context.mounted) _showError(context, error);
  }

  Future<void> _edit(BuildContext context, Map<String, dynamic>? row) async {
    if (table == 'zones') {
      await Navigator.push(
          context, MaterialPageRoute(builder: (_) => ZoneMapPage(zone: row)));
      return;
    }

    final controllers = {
      for (final (key, _, __) in fields)
        key: TextEditingController(text: row?[key]?.toString() ?? ''),
    };
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  row == null ? 'إضافة جديد' : 'تعديل',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
                const SizedBox(height: 14),
                for (final (key, label, _) in fields)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(
                      controller: controllers[key],
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        labelText: label,
                        isDense: true,
                      ),
                    ),
                  ),
                const SizedBox(height: 6),
                PrimaryButton(
                  label: 'احفظ',
                  height: 44,
                  onTap: () async {
                    final payload = <String, dynamic>{
                      if (row?['id'] != null) 'id': row!['id'],
                    };
                    var invalid = false;
                    for (final (key, _, required) in fields) {
                      final value = controllers[key]!.text.trim();
                      if (required && value.isEmpty) {
                        invalid = true;
                        break;
                      }
                      if (value.isNotEmpty) payload[key] = value;
                    }
                    if (invalid) {
                      ScaffoldMessenger.of(sheetContext)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          const SnackBar(
                            content: Text('كمل الحقول المطلوبة الأول'),
                          ),
                        );
                      return;
                    }
                    // Numeric columns: parse or drop invalid input.
                    for (final key in ['sort', 'eta_minutes']) {
                      if (payload[key] is String) {
                        final parsed = int.tryParse(payload[key] as String);
                        if (parsed != null) {
                          payload[key] = parsed;
                        } else {
                          payload.remove(key);
                        }
                      }
                    }
                    for (final key in [
                      'lat',
                      'lng',
                      'radius_km',
                      'delivery_fee'
                    ]) {
                      if (payload[key] is String) {
                        final parsed = double.tryParse(payload[key] as String);
                        if (parsed != null) {
                          payload[key] = parsed;
                        } else {
                          payload.remove(key);
                        }
                      }
                    }
                    final error = await MerchantState.instance
                        .saveContentRow(table, payload);
                    if (!sheetContext.mounted) return;
                    if (error != null) {
                      ScaffoldMessenger.of(sheetContext)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(SnackBar(content: Text(error)));
                      return;
                    }
                    Navigator.of(sheetContext).pop(true);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
    for (final controller in controllers.values) {
      controller.dispose();
    }
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('اتحفظ ✅')));
    }
  }

  void _showError(BuildContext context, String error) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(error)));
  }
}
