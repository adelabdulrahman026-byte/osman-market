import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FileOptions;

import '../core/theme.dart';
import '../services/supabase_service.dart';
import 'state.dart';

/// One row of driver_documents, as the merchant side reads it.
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

  bool get approved => status == 'approved';
  bool get rejected => status == 'rejected';
  bool get uploaded => path.isNotEmpty;
}

/// His papers: a picture, a licence, a moto licence and an insurance.
///
/// One card each, its state exactly as the database has it, and one way in for
/// each: shoot it or pick it. Nothing here can approve anything, because the
/// database refuses a driver approving his own paper; all this screen can do is
/// put it in the queue.
class DeliveryDocumentsPage extends StatefulWidget {
  const DeliveryDocumentsPage({super.key, this.now});

  /// Fixed clock for a render; the app leaves it null.
  final DateTime? now;

  @override
  State<DeliveryDocumentsPage> createState() => _DeliveryDocumentsPageState();
}

class _DeliveryDocumentsPageState extends State<DeliveryDocumentsPage> {
  static const String _bucket = 'driver-documents';

  /// In the order he meets them, with the photo first.
  static const List<(String, String, String)> _kinds = [
    ('photo', 'صورتك', 'صورة واضحة لوشك، هي اللي بتتعرض على العميل'),
    ('licence', 'رخصة القيادة', 'الوش اللي فيه الصورة وتاريخ الانتهاء'),
    ('moto_licence', 'رخصة الموتوسيكل', 'رخصة الموتوسيكل اللي بتروح بيها'),
    ('insurance', 'التأمين', 'شهادة تأمين الموتوسيكل'),
  ];

  static const Map<String, String> _dateColumns = {
    'licence': 'licence_expiry',
    'moto_licence': 'moto_licence_expiry',
    'insurance': 'insurance_expiry',
  };

  bool _loading = true;
  String _error = '';
  String _busyKind = '';
  final Map<String, _Doc> _docs = {};

  /// The picked picture, kept with its own path so a retry sends the same file
  /// with the extension it actually had. A PNG retried as jpg would be stored
  /// with the wrong name and the wrong content type, and it would be the kind of
  /// thing that only shows up months later when someone needs the paper.
  final Map<String, ({Uint8List bytes, String path})> _kept = {};
  DateTime? _licence;
  DateTime? _motoLicence;
  DateTime? _insurance;

  DateTime get _today {
    final t = widget.now ?? DateTime.now();
    return DateTime(t.year, t.month, t.day);
  }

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

  /// Picks a picture and holds it. Nothing is uploaded until he confirms, and a
  /// failed upload keeps the bytes so he does not have to shoot it again.
  Future<void> _pick(String kind, {required bool camera}) async {
    if (_busyKind.isNotEmpty) return;
    try {
      final file = await ImagePicker().pickImage(
        source: camera ? ImageSource.camera : ImageSource.gallery,
        preferredCameraDevice:
            kind == 'photo' ? CameraDevice.front : CameraDevice.rear,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _kept[kind] = (bytes: bytes, path: file.path));
      await _upload(kind, bytes, file.path);
    } catch (error) {
      debugPrint('driver document pick failed: $error');
      if (!mounted) return;
      setState(() => _error = 'مقدرناش نفتح الكاميرا. راجع الإذن وجرّب تاني.');
    }
  }

  /// Uploads to <driver_id>/<kind>-<epoch_ms>.<ext> and records the row.
  ///
  /// The first folder has to be his own uid: the storage policy keys off it, and
  /// anything else is refused. The row upserts on (driver_id, kind), so a
  /// re-upload replaces the paper instead of piling up a second one.
  Future<void> _upload(String kind, Uint8List bytes, String pickedPath) async {
    final client = SupabaseService.instance.client;
    final uid = _uid;
    if (client == null || uid == null) {
      setState(
          () => _error = 'السيرفر مش متصل. الصورة معاك، جرّب ترفعها تاني.');
      return;
    }
    final ext = _extension(pickedPath);
    setState(() {
      _busyKind = kind;
      _error = '';
    });
    try {
      final path = '$uid/$kind-${DateTime.now().millisecondsSinceEpoch}.$ext';
      await client.storage.from(_bucket).uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: _mimeFor(ext)),
          );
      await client.from('driver_documents').upsert({
        'driver_id': uid,
        'kind': kind,
        'storage_path': path,
        'status': 'pending',
        'note': null,
        'uploaded_at': DateTime.now().toUtc().toIso8601String(),
      }, onConflict: 'driver_id,kind');
      _kept.remove(kind);
      await _load();
      await DeliveryState.instance.refresh();
    } catch (error) {
      debugPrint('driver document upload failed: $error');
      if (!mounted) return;
      setState(() {
        _busyKind = '';
        _error = 'الرفع ما كملش. الصورة لسه معاك، دوس ارفع تاني.';
      });
      return;
    }
    if (!mounted) return;
    setState(() => _busyKind = '');
  }

  /// The real extension of the picked file. Anything that is not one of the
  /// three the bucket accepts, or a path with no extension at all, falls back to
  /// jpg rather than guessing: a wrong extension is worse than a plain one.
  static String _extension(String path) {
    final raw = path.contains('.') ? path.split('.').last.toLowerCase() : '';
    final ext = raw.replaceAll('jpeg', 'jpg');
    if (ext == 'jpg' || ext == 'png' || ext == 'webp') return ext;
    return 'jpg';
  }

  static String _mimeFor(String ext) => switch (ext) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        _ => 'image/jpeg',
      };

  /// Replacing a paper that is already approved puts it back in the queue, so
  /// he is told before it happens rather than after he cannot work.
  Future<void> _confirmReplace(String kind) async {
    final doc = _docs[kind];
    if (doc == null || !doc.approved) return;
    final label = _labelFor(kind);
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$label معتمدة'),
        content: const Text(
            'الرخصة دي معتمدة. لو رفعت صورة جديدة هترجع للمراجعة تاني، وممكن متقدرش تشتغل لحد ما تتعتمد.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('سيبها زي ما هي')),
          TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('ارفع صورة جديدة')),
        ],
      ),
    );
    if (go != true || !mounted) return;
    await _pick(kind, camera: true);
  }

  String _labelFor(String kind) {
    for (final k in _kinds) {
      if (k.$1 == kind) return k.$2;
    }
    return kind;
  }

  Future<void> _editDate(String kind) async {
    final current = _dateFor(kind) ?? _today;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(_today) ? _today : current,
      firstDate: DateTime(_today.year - 3),
      lastDate: DateTime(_today.year + 12),
    );
    if (picked == null || !mounted) return;
    await _saveDate(kind, picked);
  }

  Future<void> _saveDate(String kind, DateTime date) async {
    final client = SupabaseService.instance.client;
    final uid = _uid;
    final column = _dateColumns[kind];
    if (client == null || uid == null || column == null) return;
    setState(() {
      _busyKind = kind;
      _error = '';
    });
    try {
      final value = '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';
      await client.from('profiles').update({column: value}).eq('id', uid);
      if (!mounted) return;
      setState(() {
        if (kind == 'licence') _licence = date;
        if (kind == 'moto_licence') _motoLicence = date;
        if (kind == 'insurance') _insurance = date;
        _busyKind = '';
      });
      // The banner on the home and account screens reads these from the state.
      await DeliveryState.instance.refresh();
    } catch (error) {
      debugPrint('driver expiry save failed: $error');
      if (!mounted) return;
      setState(() {
        _busyKind = '';
        _error = 'التاريخ ما اتحفظش. جرّب تاني.';
      });
    }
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
                  _card(kind.$1, kind.$2, kind.$3),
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

  Widget _card(String kind, String title, String hint) {
    final doc = _docs[kind];
    final busy = _busyKind == kind;
    final kept = _kept[kind];
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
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
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                      color: kInk)),
            ),
            _stateChip(doc),
          ]),
          const SizedBox(height: 4),
          Text(hint,
              textAlign: TextAlign.right,
              style: const TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: kMuted)),
          if (doc?.rejected == true && doc!.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('ملاحظة المراجعة: ${doc.note}',
                textAlign: TextAlign.right,
                style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 12,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB3352B))),
          ],
          if (doc?.url != null) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(doc!.url!,
                  height: 130,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink()),
            ),
          ],
          if (_dateColumns.containsKey(kind)) ...[
            const SizedBox(height: 10),
            _dateRow(kind, busy),
          ],
          const SizedBox(height: 12),
          Row(children: [
            if (kept != null)
              Expanded(
                child: OutlinedButton(
                  onPressed:
                      busy ? null : () => _upload(kind, kept.bytes, kept.path),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: kBlue,
                      side: const BorderSide(color: kBlue),
                      minimumSize: const Size(0, 44)),
                  child: const Text('ارفع تاني',
                      style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800)),
                ),
              )
            else ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: busy
                      ? null
                      : () => doc?.approved == true
                          ? _confirmReplace(kind)
                          : _pick(kind, camera: true),
                  icon: const Icon(Icons.photo_camera_outlined, size: 18),
                  label: Text(doc?.uploaded == true ? 'صوّرها تاني' : 'صوّرها',
                      style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800)),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: kBlue,
                      side: const BorderSide(color: kBlue),
                      minimumSize: const Size(0, 44)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: busy
                      ? null
                      : () => doc?.approved == true
                          ? _confirmReplace(kind)
                          : _pick(kind, camera: false),
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: const Text('من المعرض',
                      style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800)),
                  style: OutlinedButton.styleFrom(
                      foregroundColor: kInkSoft,
                      side: const BorderSide(color: kLine),
                      minimumSize: const Size(0, 44)),
                ),
              ),
            ],
          ]),
          if (busy) ...[
            const SizedBox(height: 8),
            const LinearProgressIndicator(minHeight: 2),
          ],
        ],
      ),
    );
  }

  Widget _stateChip(_Doc? doc) {
    late String label;
    late Color bg;
    late Color fg;
    if (doc == null || !doc.uploaded) {
      label = 'مش مرفوعة';
      bg = const Color(0xFFF1F4FA);
      fg = kMuted;
    } else if (doc.approved) {
      label = 'معتمدة';
      bg = const Color(0xFFDDF4E8);
      fg = const Color(0xFF0B6B4F);
    } else if (doc.rejected) {
      label = 'مرفوضة';
      bg = const Color(0xFFFCE3E1);
      fg = const Color(0xFFB3352B);
    } else {
      label = 'تحت المراجعة';
      bg = const Color(0xFFFCF0DA);
      fg = const Color(0xFF8A5A12);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label,
          style: TextStyle(
              fontFamily: 'Tajawal',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg)),
    );
  }

  Widget _dateRow(String kind, bool busy) {
    final date = _dateFor(kind);
    final days = date == null
        ? null
        : DateTime(date.year, date.month, date.day).difference(_today).inDays;
    final expired = days != null && days < 0;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: busy ? null : () => _editDate(kind),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          const Icon(Icons.edit_calendar_outlined, size: 17, color: kBlue),
          const SizedBox(width: 8),
          Text(
              date == null
                  ? 'حدّد تاريخ الانتهاء'
                  : 'بينتهي ${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
              style: TextStyle(
                  fontFamily: 'Tajawal',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: expired ? const Color(0xFFB3352B) : kInkSoft)),
          const Spacer(),
          if (expired)
            const Text('منتهية',
                style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFB3352B))),
        ]),
      ),
    );
  }

  Widget _note() => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: const Color(0xFFEAF1FF),
            borderRadius: BorderRadius.circular(14)),
        child: const Text(
            'المراجعة بتاخد يوم شغل. لو ورقة اترفضت، هتلاقي سببها مكتوب فوق، وصوّرها تاني من نفس المكان.',
            textAlign: TextAlign.right,
            style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 12,
                height: 1.5,
                fontWeight: FontWeight.w600,
                color: kInkSoft)),
      );
}
