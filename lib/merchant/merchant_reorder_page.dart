import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/reorder.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'state.dart';

/// Arrange what the customer sees first.
///
/// One screen for both lists: the categories of the shop and the brands. Search
/// by name, send a name to the top or to the bottom, and the order is saved the
/// moment the move happens - the first ten and the last ten are always on
/// screen, so the merchant sees the result without scrolling the whole list.
class MerchantReorderPage extends StatefulWidget {
  const MerchantReorderPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.table,
    required this.items,
    this.loadBrands = false,
    this.save,
  });

  /// «ترتيب الأقسام» or «ترتيب الماركات».
  final String title;
  final String subtitle;

  /// The table the server numbers: `categories` or `brands`.
  final String table;

  /// The list as it stands, already in the merchant's order.
  final List<({String id, String name})> items;

  /// The brands list is read from the catalogue when the screen opens.
  final bool loadBrands;

  /// Where the order goes. The app uses the merchant API; a test can pass its
  /// own and watch the ids.
  final Future<String?> Function(List<String> ids)? save;

  @override
  State<MerchantReorderPage> createState() => _MerchantReorderPageState();
}

class _MerchantReorderPageState extends State<MerchantReorderPage> {
  final TextEditingController _search = TextEditingController();
  late List<({String id, String name})> _items = [...widget.items];
  String _query = '';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.loadBrands) {
      MerchantState.instance.loadBrandOrder().then((_) {
        if (!mounted) return;
        setState(() => _items = [...MerchantState.instance.brandOrder]);
      });
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message),
        duration: const Duration(milliseconds: 1600),
      ));
  }

  /// Saves the order that is on screen right now. The list only moves after
  /// the server has taken it, so what the merchant sees is what is stored.
  Future<void> _save(List<({String id, String name})> next) async {
    if (_busy) return;
    final before = _items;
    setState(() {
      _busy = true;
      _items = next;
    });
    final ids = [for (final i in next) i.id];
    final error = widget.save != null
        ? await widget.save!(ids)
        : await MerchantState.instance.reorder(widget.table, ids);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      setState(() => _items = before);
      _toast(error);
      return;
    }
    _toast('اتحفظ الترتيب ✅');
  }

  /// «خليه رابع»: the number the merchant types is the place the name takes,
  /// and everything under it slides down by one. The list is renumbered 1..n
  /// when it is saved.
  Future<void> _moveTo(({String id, String name}) item, int position) async {
    final current = _items.indexWhere((i) => i.id == item.id);
    if (current < 0) return;
    final target = position.clamp(1, _items.length);
    if (current == target - 1) {
      _toast('«${item.name}» في المركز ${toArabicDigits('$target')} بالفعل');
      return;
    }
    await _save(moveToPlace(_items, current, target));
  }

  Future<void> _moveToTop(({String id, String name}) item) async {
    if (_items.isNotEmpty && _items.first.id == item.id) {
      _toast('«${item.name}» هو الأول بالفعل');
      return;
    }
    final next = [
      item,
      ..._items.where((i) => i.id != item.id),
    ];
    await _save(next);
  }

  Future<void> _moveToBottom(({String id, String name}) item) async {
    if (_items.isNotEmpty && _items.last.id == item.id) {
      _toast('«${item.name}» هو الآخر بالفعل');
      return;
    }
    final next = [
      ..._items.where((i) => i.id != item.id),
      item,
    ];
    await _save(next);
  }

  List<({String id, String name})> get _matches {
    final q = normalizeDigits(_query).trim();
    if (q.isEmpty) return _items;
    return [
      for (final item in _items)
        if (item.name.contains(q) ||
            item.name.replaceAll('ة', 'ه').contains(q.replaceAll('ة', 'ه')))
          item,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final matches = _matches;
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          children: [
            AppPageHeader(title: widget.title, subtitle: widget.subtitle),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: kCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kLine),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, size: 19, color: kMuted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _search,
                        onChanged: (value) => setState(() => _query = value),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: kInk,
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          hintText: 'دوّر بالاسم',
                          hintStyle:
                              TextStyle(fontSize: 12.5, color: kMuted),
                        ),
                      ),
                    ),
                    if (_query.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(6),
                          child: Icon(Icons.close_rounded,
                              size: 17, color: kMuted),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                children: [
                  if (_query.isEmpty) ...[
                    _previewCard('أول ١٠ في الترتيب', _items.take(10).toList(),
                        startAt: 1),
                    const SizedBox(height: 10),
                    _previewCard(
                      'آخر ١٠ في الترتيب',
                      _items.length <= 10
                          ? _items.skip(1).toList()
                          : _items.skip(_items.length - 10).toList(),
                      startAt: _items.length <= 10 ? 2 : _items.length - 9,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'اكتب رقم المركز اللي عايزه، أو استخدم الزرارين',
                      style: TextStyle(fontSize: 10.5, color: kMuted),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'كل الأسماء (${toArabicDigits('${_items.length}')})',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ] else ...[
                    Text(
                      'النتايج (${toArabicDigits('${matches.length}')})',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (matches.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          'مفيش اسم بالشكل ده',
                          style: TextStyle(fontSize: 12, color: kMuted),
                        ),
                      ),
                    ),
                  for (final item in matches) _row(item),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _previewCard(String label, List<({String id, String name})> items,
      {required int startAt}) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              color: kBlue,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: [
                  SizedBox(
                    width: 24,
                    child: Text(
                      toArabicDigits('${startAt + i}'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: kMuted,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      items[i].name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: kInk,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(({String id, String name}) item) {
    final place = _items.indexWhere((i) => i.id == item.id) + 1;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kLine),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _placeField(item, place),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: kInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Spacer(),
              _moveButton('خليه الأول', Icons.vertical_align_top_rounded,
                  () => _moveToTop(item)),
              const SizedBox(width: 6),
              _moveButton('خليه الآخر', Icons.vertical_align_bottom_rounded,
                  () => _moveToBottom(item)),
            ],
          ),
        ],
      ),
    );
  }

  /// The place this name sits in, editable: type 4 and it takes the fourth
  /// place, with the numbers under it sliding down.
  Widget _placeField(({String id, String name}) item, int place) {
    return SizedBox(
      width: 52,
      child: TextFormField(
        key: ValueKey('place-${item.id}-$place'),
        initialValue: toArabicDigits('$place'),
        enabled: !_busy,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w900,
          color: kBlue,
        ),
        decoration: InputDecoration(
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          filled: true,
          fillColor: kBlue.withValues(alpha: .07),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
        onFieldSubmitted: (value) {
          final number = int.tryParse(normalizeDigits(value).trim());
          if (number == null || number < 1) {
            _toast('اكتب رقم من ١ لـ ${toArabicDigits('${_items.length}')}');
            setState(() {});
            return;
          }
          _moveTo(item, number);
        },
      ),
    );
  }

  Widget _moveButton(String label, IconData icon, VoidCallback onTap) {
    return PressableScale(
      onTap: _busy ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
        decoration: BoxDecoration(
          color: kBlue.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: kBlue),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: kBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
