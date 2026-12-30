import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../services/supabase_service.dart';

Map<String, dynamic> driverReviewParams({
  required String driverId,
  required String status,
  required int papersVersion,
  String? reason,
}) {
  if (papersVersion < 1 || (status != 'approved' && status != 'rejected')) {
    throw ArgumentError('Invalid review');
  }
  final text = reason?.trim() ?? '';
  if (status == 'rejected' && (text.isEmpty || text.length > 500)) {
    throw ArgumentError('Rejection requires a reason');
  }
  return {
    'p_driver_id': driverId,
    'p_status': status,
    'p_reason': status == 'approved' ? null : text,
    'p_expected_papers_version': papersVersion,
  };
}

final _client = SupabaseService.instance;

String _status(Object? status) => switch (status) {
      'approved' => 'معتمد',
      'rejected' => 'مرفوض',
      _ => 'مستني المراجعة',
    };

String _name(Object? value) {
  final name = value?.toString().trim() ?? '';
  return name.isEmpty ? 'كابتن من غير اسم' : name;
}

class DriverReviewsTab extends StatefulWidget {
  const DriverReviewsTab({super.key, this.loadDrivers, this.loadReview});

  final Future<List<Map<String, dynamic>>> Function()? loadDrivers;
  final Future<Map<String, dynamic>> Function(String id)? loadReview;

  @override
  State<DriverReviewsTab> createState() => _DriverReviewsTabState();
}

class _DriverReviewsTabState extends State<DriverReviewsTab> {
  late Future<List<Map<String, dynamic>>> _drivers = _load();

  Future<List<Map<String, dynamic>>> _load() async {
    if (widget.loadDrivers case final read?) return read();
    final client = _client.client;
    if (client == null) throw StateError('No session');
    final raw = await client
        .rpc('merchant_driver_accounts')
        .timeout(const Duration(seconds: 15));
    return ((raw as Map)['drivers'] as List)
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList();
  }

  void _reload() => setState(() => _drivers = _load());

  @override
  Widget build(
    BuildContext context,
  ) =>
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _drivers,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: _reload,
                child: const Text('مش قادرين نحمّل الحسابات. جرّب تاني.'),
              ),
            );
          }
          final rows = snapshot.data;
          if (rows == null)
            return const Center(child: CircularProgressIndicator());
          return RefreshIndicator(
            onRefresh: () async {
              _reload();
              try {
                await _drivers;
              } catch (_) {}
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                if (rows.isEmpty)
                  const ListTile(title: Text('مفيش حسابات كباتن.')),
                for (final row in rows)
                  ListTile(
                    title: Text(_name(row['name'])),
                    subtitle: Text(
                      row['suspended'] == true
                          ? 'موقوف'
                          : _status(row['status']),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _DriverReviewPage(
                            driverId: row['driver_id'] as String,
                            loadReview: widget.loadReview,
                          ),
                        ),
                      );
                      if (mounted) _reload();
                    },
                  ),
              ],
            ),
          );
        },
      );
}

class _DriverReviewPage extends StatefulWidget {
  const _DriverReviewPage({required this.driverId, this.loadReview});
  final Future<Map<String, dynamic>> Function(String id)? loadReview;
  final String driverId;
  @override
  State<_DriverReviewPage> createState() => _DriverReviewPageState();
}

class _DriverReviewPageState extends State<_DriverReviewPage> {
  static const _kinds = {
    'photo': 'صورة الكابتن',
    'selfie_right': 'صورة يمين',
    'selfie_left': 'صورة شمال',
    'id_front': 'البطاقة من الوش',
    'id_back': 'البطاقة من الضهر',
    'licence': 'رخصة القيادة',
    'vehicle': 'المركبة',
    'plate': 'لوحة الأرقام',
    'moto_licence': 'رخصة الموتوسيكل',
    'insurance': 'التأمين',
  };

  /// What the captain wrote that the profile row has no column for: the
  /// English name, the second number and the national number travel in the
  /// note of the ID row.
  Map<String, String> get _application {
    final note = _papers['id_front']?['note'];
    if (note is! String || note.trim().isEmpty) return const {};
    try {
      final raw = jsonDecode(note);
      if (raw is! Map) return const {};
      return {
        for (final e in raw.entries)
          if (e.value is String && (e.value as String).trim().isNotEmpty)
            e.key.toString(): (e.value as String).trim(),
      };
    } catch (_) {
      return const {};
    }
  }

  /// Every photo he actually sent has to be opened before an approval. A
  /// captain who applied earlier without some of them is not blocked by the
  /// ones he never had.
  bool get _allSeen =>
      _papers.keys.where(_kinds.containsKey).every(_checked.contains);
  Map<String, dynamic>? _review;
  final Set<String> _checked = {};
  String? _error;
  bool _busy = false, _loading = true, _photoOpen = false, _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final raw = widget.loadReview != null
          ? await widget.loadReview!(widget.driverId)
          : await _client.client!.rpc(
              'merchant_driver_account',
              params: {'p_driver_id': widget.driverId},
            ).timeout(const Duration(seconds: 15));
      if (!mounted) return;
      setState(() {
        _review = Map<String, dynamic>.from(raw as Map);
        _checked.clear();
        _error = null;
        _loading = false;
        _failed = false;
      });
    } catch (_) {
      if (mounted)
        setState(() {
          _loading = false;
          _failed = true;
          _review = null;
        });
    }
  }

  Map<String, Map> get _papers => {
        for (final row in (_review?['documents'] as List? ?? const []))
          if (row is Map &&
              row['kind'] is String &&
              row['storage_path'] is String)
            row['kind'] as String: row,
      };

  int? get _version {
    final value = _review?['papers_version'];
    return value is int && value >= 1 ? value : null;
  }

  Future<void> _openPaper(String kind, String path) async {
    if (_photoOpen || _busy || !path.startsWith('${widget.driverId}/')) return;
    setState(() => _photoOpen = true);
    try {
      // Short-lived and read only; never copied to a log, preview, or message.
      final signed = await _client.client!.storage
          .from('driver-documents')
          .createSignedUrl(path, 60)
          .timeout(const Duration(seconds: 15));
      final response = await http
          .get(Uri.parse(signed))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) throw StateError('Document unavailable');
      final bytes = response.bodyBytes;
      if (!mounted) return;
      final image = await decodeImageFromList(bytes);
      image.dispose();
      if (!mounted) return;
      final reviewed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(_kinds[kind]!),
          content: SizedBox(
            width: 520,
            height: 380,
            child: InteractiveViewer(
              child: Image.memory(bytes, fit: BoxFit.contain),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('إغلاق'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('راجعت الصورة'),
            ),
          ],
        ),
      );
      if (mounted && reviewed == true) setState(() => _checked.add(kind));
    } catch (_) {
      if (mounted)
        setState(() => _error = 'مش قادرين نفتح المستند. جرّب تاني.');
    } finally {
      if (mounted) setState(() => _photoOpen = false);
    }
  }

  Future<void> _decide(String status) async {
    final version = _version;
    if (_busy || _photoOpen || version == null) return;
    final approve = status == 'approved';
    if (approve && !_allSeen) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final reason = await showDialog<String>(
        context: context,
        builder: (_) => _ReviewConfirm(approve: approve),
      );
      if (reason == null || !mounted) return;
      final raw = await _client.client!
          .rpc(
            'merchant_set_driver_status',
            params: driverReviewParams(
              driverId: widget.driverId,
              status: status,
              papersVersion: version,
              reason: reason,
            ),
          )
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;
      final saved = Map<String, dynamic>.from(raw as Map);
      if (saved['ok'] == true &&
          saved['driver_id'] == widget.driverId &&
          saved['status'] == status) {
        await _notifyCaptain(status);
        await _load();
      } else {
        final nested = saved['error'];
        await _showDecisionError(
          saved['code'] ?? (nested is Map ? nested['code'] : nested),
        );
      }
    } on PostgrestException catch (e) {
      final known = const [
        'papers_changed',
        'reason_required',
        'driver_not_found',
        'not_merchant',
        'bad_status',
      ];
      final codes = [e.hint, e.code, e.message, '${e.details}'];
      await _showDecisionError(
        known.cast<String?>().firstWhere(
              (code) => codes.any((value) => value?.contains(code!) == true),
              orElse: () => null,
            ),
      );
    } catch (_) {
      await _showDecisionError(null);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }


  /// The decision is saved; this only tells his phone. A push that cannot be
  /// sent never undoes or hides the decision the store just made.
  Future<void> _notifyCaptain(String status) async {
    try {
      await _client.client!.functions.invoke('driver-notify', body: {
        'driver_id': widget.driverId,
        'status': status,
      }).timeout(const Duration(seconds: 20));
    } catch (_) {
      // Nothing to say to the store: the captain still sees the decision the
      // next time the app asks.
    }
  }

  Future<void> _showDecisionError(Object? code) async {
    if (code == 'papers_changed' && mounted) await _load();
    if (!mounted) return;
    setState(
      () => _error = switch (code) {
        'papers_changed' => 'ورق الكابتن اتغيّر. راجع آخر نسخة قبل القرار.',
        'reason_required' => 'اكتب سبب الرفض الأول.',
        'driver_not_found' => 'حساب الكابتن مش موجود.',
        'not_merchant' => 'الحساب ده معندوش صلاحية اعتماد الكباتن.',
        'bad_status' => 'القرار ده مش متاح. حدّث بيانات الحساب.',
        _ => 'مقدرناش نأكد حفظ القرار. حدّث البيانات وراجع الحالة.',
      },
    );
  }

  String _value(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? 'مش مسجل' : text;
  }

  @override
  Widget build(BuildContext context) {
    final review = _review;
    final driver = review?['driver'] as Map?;
    final vehicle = review?['vehicle'] as Map?;
    final papers = review?['papers'] as Map?;
    return Scaffold(
      appBar: AppBar(title: const Text('مراجعة حساب الكابتن')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _failed || review == null
              ? Center(
                  child: TextButton(
                    onPressed: _load,
                    child: const Text('مش قادرين نقرأ الحساب. جرّب تاني.'),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      _name(driver?['name']),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text('الحساب: ${_status(driver?['status'])}'),
                    if (driver?['suspended'] == true)
                      const Text('الكابتن موقوف عن الشغل.'),
                    Text('رقم الموبايل: ${_value(driver?['phone'])}'),
                    Text(
                      'المركبة: ${switch (vehicle?['vehicle_type']) {
                        'motorcycle' => 'موتوسيكل',
                        'bicycle' => 'عجلة',
                        'foot' => 'على رجليه',
                        _ => 'مش مسجلة',
                      }}',
                    ),
                    if (vehicle != null) ...[
                      Text('الموديل: ${_value(vehicle['model'])}'),
                      Text('اللوحة: ${_value(vehicle['plate_number'])}'),
                      Text('رقم الشاسيه: ${_value(vehicle['chassis_number'])}'),
                    ],
                    Text(
                      'انتهاء رخصة القيادة: ${_value(papers?['licence_expiry'])}',
                    ),
                    Text(
                      'انتهاء رخصة الموتوسيكل: ${_value(papers?['moto_licence_expiry'])}',
                    ),
                    Text(
                        'انتهاء التأمين: ${_value(papers?['insurance_expiry'])}'),
                    if (driver?['status_reason'] != null)
                      Text('سبب الرفض: ${driver?['status_reason']}'),
                    const Divider(),
                    if (_application.isNotEmpty) ...[
                      const Divider(),
                      Text('الاسم بالإنجليزي: ${_application['name_en'] ?? '—'}'),
                      Text('رقم تاني: ${_application['phone2'] ?? '—'}'),
                      Text(
                          'الرقم القومي: ${_application['national_id'] ?? '—'}'),
                    ],
                    for (final entry in _kinds.entries)
                      ListTile(
                        title: Text(entry.value),
                        subtitle: Text(
                          _checked.contains(entry.key)
                              ? 'تمت المراجعة'
                              : _papers.containsKey(entry.key)
                                  ? 'افتح الصورة وراجعها'
                                  : 'لسه ما اترفعتش',
                        ),
                        enabled: _papers.containsKey(entry.key) &&
                            !_busy &&
                            !_photoOpen,
                        onTap: _papers.containsKey(entry.key) &&
                                !_busy &&
                                !_photoOpen
                            ? () => _openPaper(
                                  entry.key,
                                  _papers[entry.key]!['storage_path'] as String,
                                )
                            : null,
                      ),
                    if (_error != null)
                      Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    if (!_allSeen)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('افتح كل صورة وراجعها قبل ما تعتمد الحساب.'),
                      ),
                    if (_busy || _photoOpen) const LinearProgressIndicator(),
                    FilledButton(
                      onPressed: _busy ||
                              _photoOpen ||
                              _version == null ||
                              !_allSeen
                          ? null
                          : () => _decide('approved'),
                      child: const Text('اعتمد الحساب'),
                    ),
                    OutlinedButton(
                      onPressed: _busy || _photoOpen || _version == null
                          ? null
                          : () => _decide('rejected'),
                      child: const Text('ارفض الحساب بسبب'),
                    ),
                    TextButton(
                      onPressed: _busy || _photoOpen ? null : _load,
                      child: const Text('حدّث البيانات'),
                    ),
                  ],
                ),
    );
  }
}

class _ReviewConfirm extends StatefulWidget {
  const _ReviewConfirm({required this.approve});
  final bool approve;
  @override
  State<_ReviewConfirm> createState() => _ReviewConfirmState();
}

class _ReviewConfirmState extends State<_ReviewConfirm> {
  String _reason = '';
  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.approve ? 'تأكيد اعتماد الحساب' : 'سبب رفض الحساب'),
        content: widget.approve
            ? const Text('بعد الاعتماد الكابتن يقدر يبدأ الشغل ويستلم طلبات.')
            : TextField(
                maxLength: 500,
                maxLines: 3,
                autofocus: true,
                onChanged: (text) => setState(() => _reason = text.trim()),
                decoration:
                    const InputDecoration(hintText: 'السبب هيظهر للكابتن'),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: widget.approve || _reason.isNotEmpty
                ? () => Navigator.pop(context, _reason)
                : null,
            child: Text(widget.approve ? 'تأكيد الاعتماد' : 'تأكيد الرفض'),
          ),
        ],
      );
}
