import 'package:flutter/material.dart';

import '../core/save_error.dart';
import '../core/theme.dart';
import '../models.dart';
import '../services/supabase_service.dart';
import 'state.dart';

/// The merchant's «الأسماء» tab: the shop's own Arabic names beside the English
/// and French ones the customer reads.
///
/// The catalogue names live in the database, so translating them is data work,
/// not a build. This screen is where the owner fixes any name a generated
/// translation got wrong, and where he sees how much of the catalogue is done.
/// An empty field means "not translated": the customer app then shows the
/// Arabic name for that row, so leaving one blank never breaks a screen.
class NamesTab extends StatefulWidget {
  const NamesTab({super.key});

  @override
  State<NamesTab> createState() => _NamesTabState();
}

class _NamesTabState extends State<NamesTab> {
  String _search = '';
  bool _missingOnly = true;
  final Map<String, TextEditingController> _en = {};
  final Map<String, TextEditingController> _fr = {};
  final Set<String> _saving = {};
  String _counter = '';

  /// Active products with no name in at least one of the two languages.
  int _missing = 0;

  @override
  void initState() {
    super.initState();
    _loadCounter();
  }

  @override
  void dispose() {
    for (final c in _en.values) {
      c.dispose();
    }
    for (final c in _fr.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _loadCounter() async {
    final rows = await SupabaseService.instance
        .rpcRows('name_translation_counts', const {});
    if (!mounted || rows == null) return;
    String? find(String kind, String key) {
      for (final row in rows) {
        if ((row['kind'] ?? '').toString() == kind) {
          return row[key]?.toString() ?? '0';
        }
      }
      return null;
    }

    final total = find('products', 'total');
    final done = find('products', 'with_english');
    if (total != null && done != null) {
      setState(() => _counter = '$done من $total');
    }
    // The gap is the queue depth, the same number the stats tab shows: a row
    // leaves it when both names are written, whoever wrote them.
    final raw = await SupabaseService.instance.client
        ?.rpc('merchant_missing_names');
    final gap = raw is int ? raw : int.tryParse(raw?.toString() ?? '');
    if (!mounted || gap == null) return;
    setState(() => _missing = gap < 0 ? 0 : gap);
  }

  TextEditingController _controller(Map<String, TextEditingController> map,
      Product product, String initial) {
    return map.putIfAbsent(product.id, () {
      final c = TextEditingController(text: initial);
      return c;
    });
  }

  Future<void> _save(Product product) async {
    setState(() => _saving.add(product.id));
    final supabase = SupabaseService.instance;
    final wantedEn = _controller(_en, product, product.nameEn).text.trim();
    final wantedFr = _controller(_fr, product, product.nameFr).text.trim();
    // Through the merchant function, so the row is really written and the
    // answer carries what the database stored.
    final reply = await supabase.rpc('merchant_set_product_names', {
      'p_product': product.id,
      'p_en': wantedEn,
      'p_fr': wantedFr,
    });
    final ok = reply != null &&
        reply['ok'] == true &&
        (reply['name_en'] ?? '') == wantedEn &&
        (reply['name_fr'] ?? '') == wantedFr;
    if (!mounted) return;
    setState(() => _saving.remove(product.id));
    final message = ok
        ? 'اتحفظ ✅'
        : saveFailedText(
            serverMessage: supabase.lastServerMessage,
            serverCode: supabase.lastServerCode,
            action: 'نحفظ الأسماء',
          );
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    if (ok) _loadCounter();
  }

  List<Product> _rows() {
    final all = MerchantState.instance.products;
    final q = _search.trim().toLowerCase();
    return all.where((p) {
      if (_missingOnly &&
          p.nameEn.trim().isNotEmpty &&
          p.nameFr.trim().isNotEmpty) {
        return false;
      }
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.nameEn.toLowerCase().contains(q) ||
          p.nameFr.toLowerCase().contains(q) ||
          p.barcode.toLowerCase().contains(q);
    }).take(80).toList();
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  style: const TextStyle(fontSize: 13),
                  decoration: const InputDecoration(
                    isDense: true,
                    prefixIcon: Icon(Icons.search_rounded, size: 18),
                    labelText: 'دوّر باسم المنتج أو الباركود',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilterChip(
                selected: _missingOnly,
                onSelected: (v) => setState(() => _missingOnly = v),
                label: const Text('بدون ترجمة', style: TextStyle(fontSize: 11)),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  _counter.isEmpty
                      ? 'الأسماء اللي اتترجمت هتظهر هنا'
                      : 'اتترجم $_counter منتج للإنجليزي'
                          '${_missing > 0 ? ' • ناقص $_missing' : ''}',
                  style: const TextStyle(fontSize: 11, color: kMuted),
                ),
              ),
              Text(
                '${rows.length} ظاهر',
                style: const TextStyle(fontSize: 11, color: kMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: rows.isEmpty
              ? const Center(
                  child: Text(
                    'كل الأسماء متترجمة هنا 🎉',
                    style: TextStyle(fontSize: 13, color: kMuted),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                  itemCount: rows.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final product = rows[index];
                    final en = _controller(_en, product, product.nameEn);
                    final fr = _controller(_fr, product, product.nameFr);
                    return Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFE6EAF3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              color: kInk,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: en,
                                  style: const TextStyle(fontSize: 12),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    labelText: 'English',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: fr,
                                  style: const TextStyle(fontSize: 12),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    labelText: 'Français',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              IconButton(
                                onPressed: _saving.contains(product.id)
                                    ? null
                                    : () => _save(product),
                                icon: _saving.contains(product.id)
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2),
                                      )
                                    : const Icon(Icons.check_rounded,
                                        size: 20, color: kBlue),
                                tooltip: 'احفظ',
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
