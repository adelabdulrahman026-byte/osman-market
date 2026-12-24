import 'dart:async';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FileOptions;

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';
import '../pages/ask_media.dart';

/// One customer conversation in the shop's «اسأل عثمان» list.
class AskThread {
  AskThread.fromRow(Map<String, dynamic> row)
      : id = row['thread_id']?.toString() ?? '',
        customerId = row['customer_id']?.toString() ?? '',
        customerName = row['customer_name']?.toString() ?? '',
        customerPhone = row['customer_phone']?.toString() ?? '',
        isOpen = row['is_open'] == true,
        unread = (row['unread_count'] as num?)?.toInt() ?? 0,
        lastBody = row['last_body']?.toString() ?? '',
        lastKind = row['last_kind']?.toString() ?? 'text',
        lastRole = row['last_role']?.toString() ?? 'customer',
        lastAt = DateTime.tryParse(row['last_at']?.toString() ?? '')?.toLocal();

  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final bool isOpen;
  final int unread;
  final String lastBody;
  final String lastKind;
  final String lastRole;
  final DateTime? lastAt;

  String get preview => switch (lastKind) {
        'voice' => 'فويس نوت',
        'photo' => 'صورة',
        _ => lastBody,
      };
}

/// The shop's side of «اسأل عثمان»: the conversations customers started, the
/// messages in each, an answer box, and the one action the owner asked for —
/// closing the conversation, which empties it for the customer and the shop at
/// the same moment.
class MerchantAskPage extends StatefulWidget {
  const MerchantAskPage({super.key, this.debugThreads});

  /// Test seam: draw the list without a server.
  final List<AskThread>? debugThreads;

  @override
  State<MerchantAskPage> createState() => _MerchantAskPageState();
}

class _MerchantAskPageState extends State<MerchantAskPage> {
  List<AskThread> _threads = const [];
  bool _loading = true;
  /// 'open' or 'closed'. A closed conversation is the shop's record: the
  /// customer no longer sees it, the shop keeps it in full.
  String _status = 'open';

  @override
  void initState() {
    super.initState();
    final seed = widget.debugThreads;
    if (seed != null) {
      _threads = seed;
      _loading = false;
    } else {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    final rows = await SupabaseService.instance
        .rpcRows('merchant_ask_threads', {'p_status': _status});
    if (!mounted) return;
    setState(() {
      _threads = [
        for (final row in rows ?? const <Map<String, dynamic>>[]) AskThread.fromRow(row),
      ];
      _loading = false;
    });
  }

  Future<void> _open(AskThread thread) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => _AskThreadPage(thread: thread)),
    );
    if (mounted) unawaited(_load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: const Text(
          'اسأل عثمان',
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
        ),
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('مفتوحة'),
                    selected: _status == 'open',
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() => _status = 'open');
                      unawaited(_load());
                    },
                  ),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('مقفولة'),
                    selected: _status == 'closed',
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() => _status = 'closed');
                      unawaited(_load());
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
          onRefresh: _load,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _threads.isEmpty
                  ? ListView(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
                          child: Text(
                            _status == 'closed'
                                ? 'مفيش محادثات مقفولة.'
                                : 'مفيش رسايل من العملاء لسه.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12, color: kMuted),
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _threads.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final t = _threads[index];
                        return InkWell(
                          onTap: () => _open(t),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: kLine),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: kBlue.withValues(alpha: .12),
                                  child: const Icon(Icons.support_agent_rounded, color: kBlueDeep),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              t.customerName.isEmpty ? 'عميل' : t.customerName,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w900,
                                                color: kInk,
                                              ),
                                            ),
                                          ),
                                          if (!t.isOpen)
                                            const Text(
                                              'مقفولة',
                                              style: TextStyle(fontSize: 10, color: kMuted),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        t.preview,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 11, color: kMuted),
                                      ),
                                    ],
                                  ),
                                ),
                                if (t.unread > 0)
                                  Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: kRose,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      trNum(t.unread),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AskThreadPage extends StatefulWidget {
  const _AskThreadPage({required this.thread});

  final AskThread thread;

  @override
  State<_AskThreadPage> createState() => _AskThreadPageState();
}

class _AskThreadPageState extends State<_AskThreadPage> {
  final TextEditingController _reply = TextEditingController();
  final ScrollController _scroll = ScrollController();
  AudioRecorder? _recorder;
  bool _recording = false;
  DateTime? _recordingStarted;
  bool _sendingMedia = false;
  List<Map<String, dynamic>> _messages = const [];
  bool _loading = true;
  bool _sending = false;
  String _replyError = '';
  /// The conversation's state on this screen: the shop can open a closed one
  /// and answer it, and the close stays a deliberate act.
  late bool _open = widget.thread.isOpen;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _reply.dispose();
    _scroll.dispose();
    _recorder?.dispose();
    super.dispose();
  }

  /// A photo or a voice note from the shop lands in the customer's own folder,
  /// which is what lets him open it with a signed URL afterwards.
  Future<String?> _upload(String name, File file, String contentType) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return null;
    final folder = widget.thread.customerId.isEmpty
        ? (supabase.userId ?? '')
        : widget.thread.customerId;
    try {
      await supabase.client!.storage.from('chat-media').uploadBinary(
            '$folder/$name',
            await file.readAsBytes(),
            fileOptions: FileOptions(contentType: contentType),
          );
      return '$folder/$name';
    } catch (_) {
      return null;
    }
  }

  Future<void> _sendPhoto() async {
    if (_sendingMedia) return;
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    setState(() => _sendingMedia = true);
    final path = await _upload(
      'shop_${DateTime.now().millisecondsSinceEpoch}.jpg',
      File(picked.path),
      'image/jpeg',
    );
    if (path == null) {
      if (mounted) setState(() => _sendingMedia = false);
      return;
    }
    await _post(kind: 'photo', mediaPath: path);
  }

  /// The shop picks a product out of its own catalogue and sends the card.
  Future<void> _pickProduct() async {
    if (_sendingMedia) return;
    final picked = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (_) => const ProductPicker(),
    );
    if (picked == null || !mounted) return;
    setState(() => _sendingMedia = true);
    await _post(kind: 'product', productId: picked['id']?.toString() ?? '');
  }

  Future<void> _toggleRecording() async {
    if (_sendingMedia) return;
    if (!_recording) {
      final recorder = _recorder ??= AudioRecorder();
      if (!await recorder.hasPermission()) return;
      final path =
          '${Directory.systemTemp.path}/shop_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
      if (!mounted) return;
      setState(() {
        _recording = true;
        _recordingStarted = DateTime.now();
      });
      return;
    }
    final started = _recordingStarted;
    final path = await _recorder?.stop();
    if (!mounted) return;
    setState(() => _recording = false);
    if (path == null) return;
    final ms = started == null ? 0 : DateTime.now().difference(started).inMilliseconds;
    if (ms < 800) return;
    setState(() => _sendingMedia = true);
    final stored = await _upload(
      'shop_${DateTime.now().millisecondsSinceEpoch}.m4a',
      File(path),
      'audio/mp4',
    );
    if (stored == null) {
      if (mounted) setState(() => _sendingMedia = false);
      return;
    }
    await _post(kind: 'voice', mediaPath: stored, durationMs: ms);
  }

  Future<void> _post({
    String kind = 'text',
    String body = '',
    String mediaPath = '',
    int durationMs = 0,
    String productId = '',
  }) async {
    final id = await SupabaseService.instance.rpcRows('merchant_ask_reply', {
      'p_thread': widget.thread.id,
      'p_kind': kind,
      'p_body': body,
      'p_media_path': mediaPath,
      'p_duration_ms': durationMs == 0 ? null : durationMs,
      'p_product_id': productId.isEmpty ? null : productId,
    });
    if (!mounted) return;
    setState(() {
      _sending = false;
      _sendingMedia = false;
      if (id == null) {
        _replyError = askErrorText(SupabaseService.instance.lastServerMessage);
      } else {
        _replyError = '';
      }
    });
    if (id == null) return;
    await _load();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<void> _load() async {
    final rows = await SupabaseService.instance.rpcRows(
      'merchant_ask_messages',
      {
        'p_thread': widget.thread.id,
        // A closed conversation opens in full: the shop keeps the whole record
        // even though the customer's side is cleared.
        // The shop keeps the whole record, open or closed.
        'p_full': true,
      },
    );
    if (!mounted) return;
    setState(() {
      _messages = rows ?? const [];
      _loading = false;
    });
  }

  Future<void> _send() async {
    final body = _reply.text.trim();
    if (body.isEmpty || _sending) return;
    setState(() => _sending = true);
    _reply.clear();
    await _post(body: body);
  }

  /// A closed conversation is read-only until the shop opens it again: the
  /// close was deliberate, so undoing it is a deliberate press too.
  Future<void> _reopen() async {
    final done = await SupabaseService.instance.rpc(
      'merchant_open_thread',
      {'p_thread': widget.thread.id},
    );
    if (!mounted) return;
    if (done == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(SupabaseService.instance.lastServerMessage ?? 'مقدرناش نفتحها.'),
        ));
      return;
    }
    setState(() => _open = true);
    await _load();
  }

  Future<void> _close() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إغلاق المحادثة'),
        content: const Text(
          'المحادثة هتختفي من عند العميل ومن عندك. الرسايل بتفضل محفوظة عندنا '
          'في السجل، ولو العميل كتب تاني بتفتح محادثة جديدة.',
          style: TextStyle(height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('أيوه، اقفلها'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final done = await SupabaseService.instance.rpc(
      'close_ask_thread',
      {'p_thread': widget.thread.id},
    );
    if (!mounted) return;
    if (done == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(SupabaseService.instance.lastServerMessage ?? 'مقدرناش نقفلها.')));
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        title: Text(
          widget.thread.customerName.isEmpty ? 'محادثة عميل' : widget.thread.customerName,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
        ),
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        actions: [
          TextButton(
            onPressed: _open ? _close : _reopen,
            child: Text(
              _open ? 'إغلاق المحادثة' : 'فتح المحادثة',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (!_open)
              Container(
                width: double.infinity,
                color: kAmber.withValues(alpha: .12),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: const Text(
                  'محادثة مقفولة — العميل مش شايفها، وهي محفوظة عندك بالسجل كامل.',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: kInk),
                ),
              ),
            if (_loading) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                children: [
                  if (!_loading && _messages.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        'المحادثة فاضية — آخر رسايل اتقفلت.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: kMuted),
                      ),
                    ),
                  for (final row in _messages) _bubble(row),
                ],
              ),
            ),
            if (_replyError.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _replyError,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: kRose),
                ),
              ),
            if (_open)
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: kLine)),
                ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: _sendingMedia ? null : _pickProduct,
                    icon: const Icon(Icons.inventory_2_outlined, color: kBlueDeep),
                    tooltip: 'منتج',
                  ),
                  IconButton(
                    onPressed: _sendingMedia ? null : _sendPhoto,
                    icon: const Icon(Icons.photo_camera_outlined, color: kBlueDeep),
                    tooltip: 'صورة',
                  ),
                  IconButton(
                    onPressed: _sendingMedia ? null : _toggleRecording,
                    icon: Icon(
                      _recording ? Icons.stop_circle_rounded : Icons.mic_none_rounded,
                      color: _recording ? kRose : kBlueDeep,
                    ),
                    tooltip: _recording ? 'وقف التسجيل' : 'فويس نوت',
                  ),
                  Expanded(
                    child: TextField(
                      controller: _reply,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'رد على العميل…',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send_rounded, color: kMint),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(Map<String, dynamic> row) {
    final mine = row['sender_role']?.toString() != 'customer';
    final kind = row['kind']?.toString() ?? 'text';
    final body = row['body']?.toString() ?? '';
    final at = DateTime.tryParse(row['created_at']?.toString() ?? '')?.toLocal();
    final mediaPath = row['media_path']?.toString() ?? '';
    final productId = row['product_id']?.toString() ?? '';
    final durationMs = (row['duration_ms'] as num?)?.toInt() ?? 0;
    // The same three things the customer sees: the photo itself, a voice note
    // that plays, and a product card that opens the product.
    final content = switch (kind) {
      'photo' => AskRemotePhoto(path: mediaPath),
      'voice' => AskVoiceBubble(path: mediaPath, durationMs: durationMs, mine: mine),
      'product' => AskProductCard(productId: productId, mine: mine, opens: false),
      _ => Text(
          body,
          style: TextStyle(fontSize: 13, height: 1.5, color: mine ? Colors.white : kInk),
        ),
    };
    return Align(
      alignment: mine ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 290),
        decoration: BoxDecoration(
          color: mine ? kBlueDeep : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: mine ? null : Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            content,
            const SizedBox(height: 4),
            Text(
              at == null ? '' : clockText(at),
              style: TextStyle(fontSize: 9, color: mine ? Colors.white70 : kMuted),
            ),
          ],
        ),
      ),
    );
  }
}


/// The shop's catalogue in a sheet: type a few letters, tap the product, and
/// the card goes into the conversation.
class ProductPicker extends StatefulWidget {
  const ProductPicker({super.key, this.rowsForTest});

  /// Rows to show instead of asking the server, so the list can be rendered and
  /// inspected in a test without a session. Production passes nothing.
  final List<Map<String, dynamic>>? rowsForTest;

  @override
  State<ProductPicker> createState() => _ProductPickerState();
}

class _ProductPickerState extends State<ProductPicker> {
  final TextEditingController _q = TextEditingController();
  List<Map<String, dynamic>> _rows = const [];
  bool _loading = true;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    final seeded = widget.rowsForTest;
    if (seeded != null) {
      _loading = false;
      _applyRows(seeded);
      return;
    }
    unawaited(_search(''));
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _q.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    setState(() => _loading = true);
    final rows = await SupabaseService.instance.rpcRows(
      'merchant_search_products',
      {'q': query, 'lim': 30, 'off': 0},
    );
    if (!mounted) return;
    setState(() {
      // The send refuses a hidden product, so the list never offers one.
      _applyRows(rows ?? const []);
      _loading = false;
    });
  }

  /// Available first, out of stock after it, the same rule as the substitute
  /// picker: the shop sends what it actually has, and the empty rows are there
  /// to be seen rather than chosen.
  void _applyRows(List<Map<String, dynamic>> rows) {
    final live =
        rows.where((row) => row['is_active'] != false).toList(growable: false);
    double stockOf(Map<String, dynamic> row) =>
        (row['stock'] as num?)?.toDouble() ?? 0;
    _rows = [
      for (final row in live)
        if (stockOf(row) > 0) row,
      for (final row in live)
        if (stockOf(row) <= 0) row,
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: 460,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: TextField(
                controller: _q,
                autofocus: true,
                onChanged: (value) {
                  _debounce?.cancel();
                  _debounce = Timer(const Duration(milliseconds: 300), () => _search(value));
                },
                decoration: const InputDecoration(
                  hintText: 'دوّر على منتج…',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            if (_loading) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: ListView.builder(
                itemCount: _rows.length,
                itemBuilder: (context, index) {
                  final row = _rows[index];
                  final stock = (row['stock'] as num?)?.toDouble() ?? 0;
                  final out = stock <= 0;
                  final unit = (row['unit'] ?? '').toString();
                  final qty = stock == stock.roundToDouble()
                      ? stock.toStringAsFixed(0)
                      : stock.toString();
                  return ListTile(
                    // An empty product cannot be sent into the chat at all.
                    onTap: out ? null : () => Navigator.of(context).pop(row),
                    title: Text(
                      row['name']?.toString() ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: out ? kMuted : kInk),
                    ),
                    subtitle: Text(
                      out
                          ? 'مش متوفر • الكمية $qty${unit.isEmpty ? '' : ' $unit'}'
                          : '${money((row['price'] as num?)?.toDouble() ?? 0)}'
                              ' • متوفر $qty${unit.isEmpty ? '' : ' $unit'}',
                      style: TextStyle(
                        fontSize: 11,
                        color: out ? kRose : kMint,
                        fontWeight: out ? FontWeight.w600 : FontWeight.w700,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
