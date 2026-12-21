import 'dart:async';

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../models.dart';
import '../services/supabase_service.dart';
import '../widgets/othman_logo.dart';
import '../widgets/ui.dart';
import 'merchant_products_page.dart';
import 'state.dart';

/// The market's shortage count, kept in one place so the bell badge and the
/// shortage screen always show the same number.
///
/// This is silent on purpose: it never rings, vibrates or raises a system
/// notification. The list is the whole alert.
class MerchantLowStockFeed extends ChangeNotifier {
  MerchantLowStockFeed._();
  static final MerchantLowStockFeed instance = MerchantLowStockFeed._();

  int total = 0;
  int outOfStock = 0;
  bool loaded = false;
  String? error;

  Future<void> refresh() async {
    final client = SupabaseService.instance.client;
    if (client == null) return;
    try {
      final res = await client
          .rpc('merchant_low_stock_count')
          .timeout(const Duration(seconds: 15));
      final map = res is Map ? Map<String, dynamic>.from(res) : null;
      if (map == null) return;
      total = (map['total'] as num?)?.toInt() ?? 0;
      outOfStock = (map['out_of_stock'] as num?)?.toInt() ?? 0;
      loaded = true;
      error = null;
    } catch (_) {
      // A badge that cannot be read stays as it was; the screen itself
      // reports the failure.
    }
    notifyListeners();
  }

  void applyCounts(int? t, int? o) {
    if (t != null) total = t;
    if (o != null) outOfStock = o;
    loaded = true;
    notifyListeners();
  }
}

/// Every product at or below its alert threshold, in one paged list.
class MerchantStockShortagePage extends StatefulWidget {
  const MerchantStockShortagePage({super.key});

  @override
  State<MerchantStockShortagePage> createState() =>
      MerchantStockShortagePageState();
}

class MerchantStockShortagePageState
    extends State<MerchantStockShortagePage> {
  static const _pageSize = 60;

  final _search = TextEditingController();
  final _scroll = ScrollController();
  final List<Map<String, dynamic>> _rows = [];
  Timer? _debounce;
  bool _loading = false;
  bool _loadingMore = false;
  bool _done = false;
  String? _error;
  int _total = 0;
  int _out = 0;
  int _matched = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _search.addListener(_onSearchChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load(reset: true));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _search.removeListener(_onSearchChanged);
    _search.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) _load(reset: true);
    });
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels >=
        _scroll.position.maxScrollExtent - 400) {
      _load();
    }
  }

  /// Re-reads the first page. Also used by pull-to-refresh and by QA
  /// harnesses that drive the screen without a live gesture.
  Future<void> reload() {
    _loading = false;
    return _load(reset: true);
  }

  Future<void> _load({bool reset = false}) async {
    if (reset) {
      if (_loading) return;
      _loading = true;
      setState(() {
        _error = null;
        _rows.clear();
        _done = false;
      });
    } else {
      if (_loading || _loadingMore || _done) return;
      _loadingMore = true;
    }
    final client = SupabaseService.instance.client;
    if (client == null) {
      setState(() {
        _loading = false;
        _loadingMore = false;
        _error = 'مفيش اتصال بالسيرفر';
      });
      return;
    }
    try {
      final res = await client.rpc('merchant_low_stock', params: {
        'p_limit': _pageSize,
        'p_offset': reset ? 0 : _rows.length,
        'p_q': _search.text.trim(),
      }).timeout(const Duration(seconds: 25));
      final map = res is Map ? Map<String, dynamic>.from(res) : null;
      if (map == null) throw StateError('bad response');
      final rows = (map['rows'] as List? ?? const [])
          .whereType<Map>()
          .map((r) => Map<String, dynamic>.from(r))
          .toList();
      if (!mounted) return;
      setState(() {
        _rows.addAll(rows);
        _total = (map['total'] as num?)?.toInt() ?? 0;
        _out = (map['out_of_stock'] as num?)?.toInt() ?? 0;
        _matched = (map['matched'] as num?)?.toInt() ?? 0;
        _done = rows.length < _pageSize;
        _error = null;
      });
      MerchantLowStockFeed.instance.applyCounts(_total, _out);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'مش قادر أجيب النواقص دلوقتي');
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  Product _product(Map<String, dynamic> row) =>
      productFromServer(Map<String, dynamic>.from(row));

  Future<void> _openProduct(Map<String, dynamic> row) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) =>
            MerchantProductsPage(initialProduct: _product(row))));
    if (mounted) _load(reset: true);
  }

  Future<void> _snooze(Map<String, dynamic> row) async {
    final client = SupabaseService.instance.client;
    if (client == null) return;
    final id = row['id'].toString();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await client
          .rpc('merchant_snooze_stock', params: {'p_id': id})
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;
      setState(() => _rows.removeWhere((r) => r['id'].toString() == id));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
            content: const Text('اتشال من القائمة لحد ما الكمية تتغير'),
            action: SnackBarAction(
                label: 'رجّعه',
                onPressed: () async {
                  await client
                      .rpc('merchant_unsnooze_stock', params: {'p_id': id});
                  if (mounted) _load(reset: true);
                })));
      _load(reset: true);
    } catch (_) {
      if (!mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
            const SnackBar(content: Text('مش قادر أخبّيه دلوقتي، جرّب تاني')));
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
        centerTitle: true,
        title: const Text('نواقص المخزون',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: Colors.white)),
        actions: [
          IconButton(
            tooltip: 'تحديث',
            onPressed: () => _load(reset: true),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
            child: Row(children: [
              _CountPill(
                  label: 'خلص من المخزون',
                  value: '$_out',
                  color: kRose,
                  icon: Icons.remove_shopping_cart_outlined),
              const SizedBox(width: 8),
              _CountPill(
                  label: 'قرب يخلص',
                  value: '${_total - _out}',
                  color: kAmber,
                  icon: Icons.inventory_2_outlined),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'دوّر على منتج بالاسم أو الباركود',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                isDense: true,
                filled: true,
                fillColor: kCard,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: kLine)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: kLine)),
              ),
            ),
          ),
          if (_search.text.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 6),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text('$_matched نتيجة',
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: kMuted)),
              ),
            ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _rows.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.cloud_off_rounded, size: 40, color: kMuted),
          const SizedBox(height: 10),
          Text(_error!, style: const TextStyle(fontSize: 13, color: kMuted)),
          const SizedBox(height: 10),
          SoftButton(
              label: 'جرّب تاني',
              icon: Icons.refresh_rounded,
              onTap: () => _load(reset: true)),
        ]),
      );
    }
    if (_rows.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
                color: kMint.withValues(alpha: 0.12), shape: BoxShape.circle),
            child: const Icon(Icons.check_circle_outline_rounded,
                size: 34, color: kMint),
          ),
          const SizedBox(height: 12),
          Text(_search.text.trim().isEmpty ? 'مفيش نواقص' : 'مفيش نتيجة للبحث',
              style: const TextStyle(
                  fontSize: 15, fontWeight: FontWeight.w900, color: kInk)),
          const SizedBox(height: 4),
          Text(
              _search.text.trim().isEmpty
                  ? 'كل المنتجات فوق حد التنبيه'
                  : 'جرّب اسم تاني أو باركود',
              style: const TextStyle(fontSize: 12, color: kMuted)),
        ]),
      );
    }
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
      itemCount: _rows.length + (_done ? 0 : 1),
      itemBuilder: (_, i) {
        if (i >= _rows.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Center(
                child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.4))),
          );
        }
        final row = _rows[i];
        return _ShortageRow(
          row: row,
          onEdit: () => _openProduct(row),
          onSnooze: () => _snooze(row),
        );
      },
    );
  }
}

/// Small square photo for a shortage row. Falls back to a neutral box with
/// the product's emoji, never to a squeezed name tile.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: kBg,
      alignment: Alignment.center,
      child: const Icon(Icons.inventory_2_outlined, size: 20, color: kMuted),
    );
    return SizedBox(
      width: 48,
      height: 48,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: url.isEmpty
            ? placeholder
            : Image.network(url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => placeholder,
                loadingBuilder: (_, child, progress) =>
                    progress == null ? child : placeholder),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill(
      {required this.label,
      required this.value,
      required this.color,
      required this.icon});
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withValues(alpha: 0.25))),
        child: Row(children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: color)),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10.5, color: kMuted)),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _ShortageRow extends StatelessWidget {
  const _ShortageRow(
      {required this.row, required this.onEdit, required this.onSnooze});

  final Map<String, dynamic> row;
  final VoidCallback onEdit;
  final VoidCallback onSnooze;

  @override
  Widget build(BuildContext context) {
    final name = (row['name'] ?? '').toString();
    final stock = (row['stock'] as num?)?.toInt() ?? 0;
    final threshold = (row['low_stock_threshold'] as num?)?.toInt() ?? 0;
    final unit = (row['unit'] ?? '').toString();
    final out = stock <= 0;
    final color = out ? kRose : kAmber;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: kLine)),
      child: Row(children: [
        _Thumb(url: (row['image_url'] ?? '').toString()),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: kInk)),
              const SizedBox(height: 4),
              Row(children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8)),
                  child: Text(
                      out
                          ? 'خلص من المخزون'
                          : 'المتبقي $stock ${unit.isEmpty ? 'قطعة' : unit}',
                      style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: color)),
                ),
                const SizedBox(width: 6),
                Text('حد التنبيه $threshold',
                    style: const TextStyle(fontSize: 10, color: kMuted)),
              ]),
            ],
          ),
        ),
        IconButton(
          onPressed: onEdit,
          tooltip: 'عدّل الكمية',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.edit_rounded, size: 18, color: kBlue),
        ),
        IconButton(
          onPressed: onSnooze,
          tooltip: 'خبّيه من القائمة',
          visualDensity: VisualDensity.compact,
          icon: const Icon(Icons.visibility_off_outlined,
              size: 18, color: kMuted),
        ),
      ]),
    );
  }
}
