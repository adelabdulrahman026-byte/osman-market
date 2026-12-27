import 'dart:async';

import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../models.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';
import 'state.dart';

/// «إشعارات العملاء»: the shop writes a notification itself and picks where it
/// lands. Until now every notification the customer saw was about an order, so
/// there was nothing to write and nowhere to send it.
///
/// The screen is one page: what to say, who receives it, what it opens, then a
/// confirmation that says how many people and which screen before anything is
/// sent. The history under it is the proof it went.
///
/// Everything that decides who receives it and what it opens lives on the
/// server (merchant_send_notification), so the count on the confirmation is the
/// count that receives it and a deleted product cannot send anyone to a blank
/// screen.
class MerchantBroadcastPage extends StatefulWidget {
  const MerchantBroadcastPage({super.key});

  @override
  State<MerchantBroadcastPage> createState() => _MerchantBroadcastPageState();
}

enum _Audience { all, zones }

enum _Destination { home, product, category, offer, chat, link }

class _MerchantBroadcastPageState extends State<MerchantBroadcastPage> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _link = TextEditingController();
  final _search = TextEditingController();

  _Audience _audience = _Audience.all;
  _Destination _destination = _Destination.home;
  final Set<String> _zones = {};
  String? _productId;
  String? _productName;
  String? _categoryId;
  String? _categoryName;
  String? _offerId;
  String? _offerTitle;

  int? _reach;
  bool _reachBusy = false;
  bool _sending = false;
  String _note = '';

  List<Map<String, dynamic>> _history = const [];
  bool _historyLoading = true;

  @override
  void initState() {
    super.initState();
    _title.addListener(_onText);
    _body.addListener(_onText);
    unawaited(_loadHistory());
    unawaited(_refreshReach());
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _link.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onText() {
    // The send button and the confirmation read these, so the screen has to
    // redraw as they change.
    if (mounted) setState(() {});
  }

  Future<void> _refreshReach() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    setState(() => _reachBusy = true);
    final answer = await supabase.rpc('merchant_broadcast_reach', {
      'p_audience': _audience == _Audience.all ? 'all' : 'zones',
      'p_zones': _zones.toList(),
    });
    if (!mounted) return;
    setState(() {
      _reachBusy = false;
      _reach = (answer?['reach'] as num?)?.toInt();
    });
  }

  Future<void> _loadHistory() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) {
      if (mounted) setState(() => _historyLoading = false);
      return;
    }
    final rows = await supabase.select(
      'merchant_broadcasts',
      orderBy: 'created_at',
      limit: 30,
    );
    if (!mounted) return;
    setState(() {
      _history = rows;
      _historyLoading = false;
    });
  }

  List<String> get _zoneNames => [
        for (final zone in MerchantState.instance.managedZones)
          if ((zone['name'] ?? '').toString().trim().isNotEmpty)
            (zone['name']).toString().trim(),
      ];

  List<Product> get _products {
    final query = _search.text.trim();
    final all = MerchantState.instance.products;
    if (query.isEmpty) return all.take(12).toList();
    return all
        .where((p) => p.name.contains(query) || p.displayName.contains(query))
        .take(12)
        .toList();
  }

  List<Map<String, dynamic>> get _categories => MerchantState.instance.categories
      .map((c) => {'id': c.id, 'name': c.name})
      .toList();

  List<Map<String, dynamic>> get _offers => [
        for (final offer in MerchantState.instance.offers)
          if (offer['active'] != false) offer,
      ];

  /// Only a real http(s) address with a host. The server refuses anything else
  /// too; this is so he is told before the confirmation, not after.
  String? _linkProblem() {
    final value = _link.text.trim();
    if (value.isEmpty) return 'اكتب اللينك';
    final uri = Uri.tryParse(value);
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) {
      return 'اللينك لازم يبدأ بـ http:// أو https://';
    }
    if (uri.host.trim().isEmpty) return 'اللينك مش كامل';
    return null;
  }

  String? _blockingProblem() {
    if (_title.text.trim().length < 3) return 'اكتب عنوان الإشعار';
    if (_body.text.trim().length < 3) return 'اكتب نص الإشعار';
    if (_audience == _Audience.zones && _zones.isEmpty) {
      return 'اختار منطقة واحدة على الأقل';
    }
    if (_destination == _Destination.product && _productId == null) {
      return 'اختار الصنف';
    }
    if (_destination == _Destination.category && _categoryId == null) {
      return 'اختار القسم';
    }
    if (_destination == _Destination.offer && _offerId == null) {
      return 'اختار العرض';
    }
    if (_destination == _Destination.link) return _linkProblem();
    return null;
  }

  String get _destinationLabel => switch (_destination) {
        _Destination.home => 'الرئيسية',
        _Destination.product => 'الصنف: ${_productName ?? '—'}',
        _Destination.category => 'القسم: ${_categoryName ?? '—'}',
        _Destination.offer => 'العرض: ${_offerTitle ?? '—'}',
        _Destination.chat => 'الشات',
        _Destination.link => 'لينك: ${Uri.tryParse(_link.text.trim())?.host ?? '—'}',
      };

  Future<void> _confirmAndSend() async {
    final problem = _blockingProblem();
    if (problem != null) {
      setState(() => _note = problem);
      return;
    }
    setState(() => _note = '');
    if (_reach == null || _reachBusy) await _refreshReach();
    if (!mounted) return;

    final reach = _reach ?? 0;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تبعت الإشعار؟'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('العنوان: ${_title.text.trim()}',
                style: const TextStyle(fontSize: 12.5)),
            const SizedBox(height: 6),
            Text('النص: ${_body.text.trim()}',
                style: const TextStyle(fontSize: 12, color: kMuted)),
            const SizedBox(height: 10),
            Text(
              _audience == _Audience.all
                  ? 'هيوصل لكل العملاء: ${trNum(reach)} عميل'
                  : 'هيوصل لعملاء ${_zones.join('، ')}: ${trNum(reach)} عميل',
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text('هيفتح على: $_destinationLabel',
                style: const TextStyle(fontSize: 12, color: kMuted)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('لأ'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('ابعت'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _sending = true);
    final answer = await SupabaseService.instance.rpc(
      'merchant_send_notification',
      {
        'p_title': _title.text.trim(),
        'p_body': _body.text.trim(),
        'p_audience': _audience == _Audience.all ? 'all' : 'zones',
        'p_zones': _zones.toList(),
        'p_destination_kind': _destination.name,
        'p_destination_id': switch (_destination) {
          _Destination.product => _productId,
          _Destination.category => _categoryId,
          _Destination.offer => _offerId,
          _ => null,
        },
        'p_link': _destination == _Destination.link ? _link.text.trim() : null,
      },
    );
    if (!mounted) return;
    setState(() => _sending = false);

    if (answer == null || answer['ok'] != true) {
      final error = answer?['error']?.toString() ?? '';
      setState(() {
        _note = switch (error) {
          'bad_link' => 'اللينك مش صح. لازم يبدأ بـ http:// أو https://',
          'no_zones' => 'اختار منطقة واحدة على الأقل',
          'title_too_short' => 'اكتب عنوان الإشعار',
          'body_too_short' => 'اكتب نص الإشعار',
          'not_the_shop' => 'الحساب ده مش بتاع المتجر',
          _ => 'الإشعار ماتبعتش. جرّب تاني.',
        };
      });
      return;
    }

    final sent = (answer['reach'] as num?)?.toInt() ?? 0;
    final fellBack = answer['destination_kind']?.toString() ?? '';
    setState(() {
      _note = 'اتبعت لـ ${trNum(sent)} عميل'
          '${fellBack.isNotEmpty && fellBack != _destination.name ? ' — والوجهة بقت الرئيسية' : ''}';
      _title.clear();
      _body.clear();
      _link.clear();
      _productId = null;
      _productName = null;
      _categoryId = null;
      _categoryName = null;
      _offerId = null;
      _offerTitle = null;
      _destination = _Destination.home;
      _zones.clear();
      _audience = _Audience.all;
    });
    unawaited(_loadHistory());
    unawaited(_refreshReach());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text(
          'إشعارات العملاء',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        children: [
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('الإشعار',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                TextField(
                  controller: _title,
                  decoration: const InputDecoration(
                    labelText: 'العنوان',
                    hintText: 'مثال: عرض بكرة على الفاكهة',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _body,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'النص',
                    hintText: 'اكتب اللي عايز تقوله للعملاء',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('مين هيوصله',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    _choice('كل العملاء', _audience == _Audience.all, () {
                      setState(() => _audience = _Audience.all);
                      unawaited(_refreshReach());
                    }),
                    _choice('مناطق معينة', _audience == _Audience.zones, () {
                      setState(() => _audience = _Audience.zones);
                      unawaited(_refreshReach());
                    }),
                  ],
                ),
                if (_audience == _Audience.zones) ...[
                  const SizedBox(height: 10),
                  if (_zoneNames.isEmpty)
                    const Text('مفيش مناطق متسجلة',
                        style: TextStyle(fontSize: 11.5, color: kMuted))
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final zone in _zoneNames)
                          _choice(zone, _zones.contains(zone), () {
                            setState(() {
                              if (!_zones.remove(zone)) _zones.add(zone);
                            });
                            unawaited(_refreshReach());
                          }),
                      ],
                    ),
                ],
                const SizedBox(height: 10),
                Text(
                  _reach == null
                      ? 'بنحسب عدد العملاء...'
                      : 'هيوصل لـ ${trNum(_reach!)} عميل',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w900, color: kBlueDeep),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('يفتح على إيه لما يدوس عليه',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _choice('الرئيسية', _destination == _Destination.home,
                        () => setState(() => _destination = _Destination.home)),
                    _choice('صنف معين', _destination == _Destination.product,
                        () => setState(() => _destination = _Destination.product)),
                    _choice('قسم معين', _destination == _Destination.category,
                        () => setState(() => _destination = _Destination.category)),
                    _choice('العرض الحالي', _destination == _Destination.offer,
                        () => setState(() => _destination = _Destination.offer)),
                    _choice('الشات', _destination == _Destination.chat,
                        () => setState(() => _destination = _Destination.chat)),
                    _choice('لينك', _destination == _Destination.link,
                        () => setState(() => _destination = _Destination.link)),
                  ],
                ),
                if (_destination == _Destination.product) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'دوّر على الصنف',
                      prefixIcon: Icon(Icons.search_rounded, size: 18),
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final product in _products)
                    _pickRow(
                      product.displayName,
                      _productId == product.id,
                      () => setState(() {
                        _productId = product.id;
                        _productName = product.displayName;
                      }),
                    ),
                ],
                if (_destination == _Destination.category) ...[
                  const SizedBox(height: 10),
                  for (final category in _categories)
                    _pickRow(
                      '${category['name']}',
                      _categoryId == '${category['id']}',
                      () => setState(() {
                        _categoryId = '${category['id']}';
                        _categoryName = '${category['name']}';
                      }),
                    ),
                ],
                if (_destination == _Destination.offer) ...[
                  const SizedBox(height: 10),
                  if (_offers.isEmpty)
                    const Text('مفيش عروض شغالة دلوقتي',
                        style: TextStyle(fontSize: 11.5, color: kMuted))
                  else
                    for (final offer in _offers)
                      _pickRow(
                        '${offer['title'] ?? 'عرض'}',
                        _offerId == '${offer['id']}',
                        () => setState(() {
                          _offerId = '${offer['id']}';
                          _offerTitle = '${offer['title'] ?? 'عرض'}';
                        }),
                      ),
                ],
                if (_destination == _Destination.link) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: _link,
                    onChanged: (_) => setState(() {}),
                    keyboardType: TextInputType.url,
                    decoration: InputDecoration(
                      labelText: 'اللينك',
                      hintText: 'https://www.facebook.com/...',
                      errorText: _link.text.trim().isEmpty ? null : _linkProblem(),
                    ),
                  ),
                  if (_link.text.trim().isNotEmpty && _linkProblem() == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'العملاء هيفتحوا: ${Uri.parse(_link.text.trim()).host}',
                        style: const TextStyle(fontSize: 11.5, color: kMuted),
                      ),
                    ),
                ],
              ],
            ),
          ),
          if (_note.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(_note,
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w800, color: kRose)),
          ],
          const SizedBox(height: 12),
          PrimaryButton(
            label: _sending ? 'بيبعت...' : 'ابعت الإشعار',
            icon: Icons.send_rounded,
            height: 50,
            onTap: _sending ? null : _confirmAndSend,
          ),
          const SizedBox(height: 22),
          const SectionHeader(
            title: 'اللي اتبعت قبل كده',
            subtitle: 'كل إشعار بعتّه، ووقت إيه، ولكام واحد',
            emoji: '📨',
          ),
          if (_historyLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (_history.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('مفيش إشعارات اتبعتت لسه.',
                  style: TextStyle(fontSize: 12, color: kMuted)),
            )
          else
            for (final row in _history) _historyRow(row),
        ],
      ),
    );
  }

  Widget _choice(String label, bool active, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: active ? kBlueDeep : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: active ? kBlueDeep : kLine),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              color: active ? Colors.white : kInkSoft,
            ),
          ),
        ),
      );

  Widget _pickRow(String label, bool active, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              Icon(
                active
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 16,
                color: active ? kBlue : kMuted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: active ? FontWeight.w900 : FontWeight.w600,
                    color: kInk,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _historyRow(Map<String, dynamic> row) {
    final reach = (row['reach'] as num?)?.toInt() ?? 0;
    final when = row['created_at']?.toString() ?? '';
    final day = when.length >= 10 ? when.substring(0, 10) : when;
    final audience = row['audience']?.toString() ?? 'all';
    final zones = (row['zones'] as List?)?.map((z) => '$z').join('، ') ?? '';
    final kind = row['destination_kind']?.toString() ?? 'home';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${row['title'] ?? ''}',
                style: const TextStyle(
                    fontSize: 12.5, fontWeight: FontWeight.w900, color: kInk)),
            const SizedBox(height: 3),
            Text(
              '${audience == 'all' ? 'كل العملاء' : 'مناطق: $zones'} · '
              '${trNum(reach)} عميل · ${trNum(day)} · '
              '${switch (kind) {
                'product' => 'صنف',
                'category' => 'قسم',
                'offer' => 'عرض',
                'chat' => 'الشات',
                'link' => 'لينك',
                _ => 'الرئيسية',
              }}',
              style: const TextStyle(fontSize: 10.5, color: kMuted),
            ),
          ],
        ),
      ),
    );
  }
}
