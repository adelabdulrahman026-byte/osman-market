import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/supabase_service.dart';

/// One row of driver_documents, as the store reads it.
class _Doc {
  _Doc({
    required this.kind,
    required this.status,
    required this.note,
    this.path = '',
    this.url,
  });

  final String kind;

  /// 'pending', 'approved' or 'rejected'. Anything else is treated as pending,
  /// because an unknown state must never read as approved.
  final String status;
  final String note;
  final String path;

  /// A signed URL, never a public one: the bucket is private and a public link
  /// would simply not work.
  final String? url;

  bool get uploaded => path.isNotEmpty;
}

/// His papers, read-only.
///
/// One row each: the picture he sent at sign-up, whether it is registered, and
/// its date. Nothing here edits, re-uploads or deletes: a captain's documents
/// are changed by the store, not by the captain, so the screen has no control
/// that could change them and says who to ask instead.
class DeliveryDocumentsPage extends StatefulWidget {
  const DeliveryDocumentsPage({super.key});

  @override
  State<DeliveryDocumentsPage> createState() => _DeliveryDocumentsPageState();
}

class _DeliveryDocumentsPageState extends State<DeliveryDocumentsPage> {
  static const String _bucket = 'driver-documents';

  /// In the order he meets them, with the photo first.
  static const List<(String, String)> _kinds = [
    ('photo', 'صورتك'),
    ('licence', 'رخصة القيادة'),
    ('moto_licence', 'رخصة الموتوسيكل'),
    ('insurance', 'التأمين'),
  ];

  static const Map<String, String> _dateColumns = {
    'licence': 'licence_expiry',
    'moto_licence': 'moto_licence_expiry',
    'insurance': 'insurance_expiry',
  };

  bool _loading = true;
  String _error = '';
  final Map<String, _Doc> _docs = {};
  DateTime? _licence;
  DateTime? _motoLicence;
  DateTime? _insurance;

  String? get _uid => SupabaseService.instance.userId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final client = SupabaseService.instance.client;
    final uid = _uid;
    if (client == null || uid == null) {
      setState(() {
        _loading = false;
        _error = 'السيرفر مش متصل. جرّب تاني بعد ما النت يرجع.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = '';
    });
    try {
      final profile = await client
          .from('profiles')
          .select('licence_expiry, moto_licence_expiry, insurance_expiry')
          .eq('id', uid)
          .maybeSingle();
      final rows = await client
          .from('driver_documents')
          .select('kind, storage_path, status, note')
          .eq('driver_id', uid);
      final loaded = <String, _Doc>{};
      for (final raw in (rows as List? ?? const [])) {
        if (raw is! Map) continue;
        final kind = (raw['kind'] ?? '').toString();
        if (kind.isEmpty) continue;
        final path = (raw['storage_path'] ?? '').toString();
        String? url;
        if (path.isNotEmpty) {
          // Private bucket: a signed link, good for an hour, is the only way
          // to show it. A /object/public/ string would 400 on this bucket.
          try {
            url =
                await client.storage.from(_bucket).createSignedUrl(path, 3600);
          } catch (_) {
            url = null;
          }
        }
        loaded[kind] = _Doc(
          kind: kind,
          status: (raw['status'] ?? 'pending').toString(),
          note: (raw['note'] ?? '').toString(),
          path: path,
          url: url,
        );
      }
      if (!mounted) return;
      setState(() {
        _docs
          ..clear()
          ..addAll(loaded);
        _licence = _date(profile?['licence_expiry']);
        _motoLicence = _date(profile?['moto_licence_expiry']);
        _insurance = _date(profile?['insurance_expiry']);
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'مقدرناش نجيب مستنداتك. جرّب تاني.';
      });
      debugPrint('driver documents load failed: $error');
    }
  }

  static DateTime? _date(Object? value) {
    final raw = (value ?? '').toString().trim();
    if (raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  DateTime? _dateFor(String kind) => switch (kind) {
        'licence' => _licence,
        'moto_licence' => _motoLicence,
        'insurance' => _insurance,
        _ => null,
      };

  String _dateText(DateTime d) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${d.day}/${two(d.month)}/${d.year}';
  }

  /// The state of the paper in one word, in the colour that matches it.
  (String, Color, Color) _stateOf(_Doc? doc) {
    if (doc == null || !doc.uploaded) {
      return ('مش مسجّل', const Color(0xFF7A8AA6), const Color(0xFFF0F3FA));
    }
    return switch (doc.status) {
      'approved' => (
          'معتمد',
          const Color(0xFF147A4B),
          const Color(0xFFE4F6EC)
        ),
      'rejected' => (
          'مرفوض',
          const Color(0xFFB3352B),
          const Color(0xFFFDECEA)
        ),
      _ => ('قيد المراجعة', const Color(0xFF8A5B00), const Color(0xFFFDF3E0)),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: kInk,
        elevation: 0,
        centerTitle: true,
        title: const Text('مستنداتي',
            style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: kInk)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              children: [
                for (final kind in _kinds) ...[
                  _card(kind.$1, kind.$2),
                  const SizedBox(height: 12),
                ],
                if (_error.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(_error,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 12.5,
                            height: 1.4,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFB3352B))),
                  ),
                _note(),
              ],
            ),
    );
  }

  Widget _card(String kind, String title) {
    final doc = _docs[kind];
    final (label, fg, bg) = _stateOf(doc);
    final date = _dateFor(kind);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: kLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: kInk)),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  color: bg, borderRadius: BorderRadius.circular(99)),
              child: Text(label,
                  style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: fg)),
            ),
          ]),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: doc?.url == null
                ? Container(
                    height: 150,
                    color: const Color(0xFFF0F3FA),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.image_not_supported_outlined,
                            size: 28, color: Color(0xFF9AA8C0)),
                        const SizedBox(height: 6),
                        Text(doc == null || !doc.uploaded
                                ? 'مفيش صورة مرفوعة'
                                : 'الصورة مش متاحة دلوقتي',
                            style: const TextStyle(
                                fontFamily: 'Tajawal',
                                fontSize: 12,
                                color: Color(0xFF9AA8C0))),
                      ],
                    ),
                  )
                : Image.network(doc!.url!,
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stack) => Container(
                          height: 150,
                          color: const Color(0xFFF0F3FA),
                          alignment: Alignment.center,
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.image_not_supported_outlined,
                                  size: 28, color: Color(0xFF9AA8C0)),
                              SizedBox(height: 6),
                              Text('الصورة مش ظاهرة دلوقتي',
                                  style: TextStyle(
                                      fontFamily: 'Tajawal',
                                      fontSize: 12,
                                      color: Color(0xFF9AA8C0))),
                            ],
                          ),
                        )),
          ),
          if (_dateColumns.containsKey(kind)) ...[
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.event_outlined, size: 16, color: kMuted),
              const SizedBox(width: 6),
              Text(date == null
                      ? 'مفيش تاريخ مسجّل'
                      : 'ينتهي في ${_dateText(date)}',
                  style: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 12.5,
                      color: kMuted)),
            ]),
          ],
          if (doc != null && doc.status == 'rejected' && doc.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('ملاحظة الإدارة: ${doc.note}',
                style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 12,
                    height: 1.5,
                    color: Color(0xFFB3352B))),
          ],
        ],
      ),
    );
  }

  Widget _note() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFEAF1FE),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(children: [
          Icon(Icons.lock_outline_rounded, size: 18, color: kBlue),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'المستندات دي بتتغير من إدارة المتجر. لو محتاج تعدّل حاجة كلّم الإدارة.',
              style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 12,
                  height: 1.6,
                  color: Color(0xFF16233F)),
            ),
          ),
        ]),
      );
}
