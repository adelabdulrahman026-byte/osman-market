import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FileOptions;
import 'package:video_player/video_player.dart';

import '../chat/chat_page.dart';
import '../core/l10n.dart';
import '../models.dart';
import '../state/app_scope.dart';
import '../core/theme.dart';
import '../services/supabase_service.dart';
import '../widgets/ui.dart';
import 'ask_media.dart';
import 'product_page.dart';

/// One message in the customer's conversation with the shop.
class AskMessage {
  AskMessage({
    required this.id,
    required this.role,
    required this.kind,
    required this.body,
    required this.createdAt,
    this.mediaPath = '',
    this.durationMs = 0,
    this.productId = '',
    this.source = 'ask',
    this.orderId = '',
    this.orderCode = '',
    this.payload,
    this.lineId = '',
  });

  factory AskMessage.fromRow(Map<String, dynamic> row) => AskMessage(
        id: row['message_id']?.toString() ?? '',
        role: row['sender_role']?.toString() ?? 'customer',
        kind: row['kind']?.toString() ?? 'text',
        body: row['body']?.toString() ?? '',
        mediaPath: row['media_path']?.toString() ?? '',
        productId: row['product_id']?.toString() ?? '',
        durationMs: (row['duration_ms'] as num?)?.toInt() ?? 0,
        source: row['source']?.toString() ?? 'ask',
        orderId: row['order_id']?.toString() ?? '',
        orderCode: row['order_code']?.toString() ?? '',
        payload: row['payload'] is Map
            ? Map<String, dynamic>.from(row['payload'] as Map)
            : null,
        lineId: row['line_id']?.toString() ?? '',
        createdAt:
            DateTime.tryParse(row['created_at']?.toString() ?? '')?.toLocal() ??
                DateTime.now(),
      );

  final String id;
  final String role;
  final String kind;
  final String body;
  final String mediaPath;
  final int durationMs;
  final String productId;
  final DateTime createdAt;

  /// Where the line came from: 'ask' (this conversation), 'order' (an order's
  /// chat, carrying its order) or 'complaint'.
  final String source;
  final String orderId;
  final String orderCode;

  /// A substitution card's data: the sold-out item and the alternatives.
  final Map<String, dynamic>? payload;

  /// The order line a substitution card or its answer settles.
  final String lineId;

  /// A complaint is something he wrote, even though its sender is the record's
  /// own 'complaint' role: it belongs on his side of the conversation.
  bool get mine => role == 'customer' || role == 'complaint';
  bool get isPhoto => kind == 'photo';
  bool get isVoice => kind == 'voice';
  bool get isProduct => kind == 'product';
  bool get isOrderCard => source == 'order' && kind == 'substitute_offer';
  bool get isComplaint => source == 'complaint';

  /// The same line as the order chat's own message, so a card on an order
  /// draws with the order chat's card instead of a sentence about one.
  ChatMessage asChat() => ChatMessage(
        id: id,
        senderId: '',
        senderRole: role,
        body: body,
        createdAt: createdAt,
        kind: kind,
        payload: payload,
        lineId: lineId,
      );
}

/// «اسأل عثمان» — one screen for questions, complaints and support.
///
/// There is no assistant answering here: the customer writes, and the message
/// goes to the shop on the same inbox and notification the per-order chat
/// already uses. The conversation stays on his screen until the shop closes it
/// from its side; when it does, both sides go back to an empty conversation.
///
/// The smart price answers did not move here — they stay in the search bar.
class AskOsmanPage extends StatefulWidget {
  const AskOsmanPage({super.key, this.debugMessages, this.debugWaitingSince});

  /// Test seam: draw the conversation without a server.
  final List<AskMessage>? debugMessages;
  final DateTime? debugWaitingSince;

  @override
  State<AskOsmanPage> createState() => _AskOsmanPageState();
}

class _AskOsmanPageState extends State<AskOsmanPage> {
  static const String waitingLine =
      'هيتم توجيهك لأحد ممثلي خدمة العملاء في عثمان ماركت، برجاء الانتظار، '
      'قد يكونوا مشغولين مع عملاء آخرين.';

  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  // Built on the first recording, not on open: the recorder talks to a
  // platform channel, and a page that never records should never touch one.
  AudioRecorder? _recorder;
  final List<AskMessage> _messages = [];

  Timer? _poll;
  Timer? _tick;
  bool _loading = true;
  bool _sending = false;
  bool _recording = false;
  String _busyLineId = '';
  DateTime? _recordingStarted;
  DateTime? _waitingSince;
  String _error = '';

  @override
  void initState() {
    super.initState();
    final seed = widget.debugMessages;
    if (seed != null) {
      _messages.addAll(seed);
      _waitingSince = widget.debugWaitingSince;
      _loading = false;
    } else {
      unawaited(_load());
      // Realtime is not needed for a conversation this quiet: a poll keeps the
      // screen honest without a channel per visit.
      _poll = Timer.periodic(const Duration(seconds: 5), (_) => _load(silent: true));
    }
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_waitingSince != null && mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    _tick?.cancel();
    _input.dispose();
    _scroll.dispose();
    _recorder?.dispose();
    super.dispose();
  }

  /// Waiting means the customer has written and the shop has not answered
  /// since: the timer runs from his first message of this stretch.
  void _workOutWaiting() {
    DateTime? firstMine;
    var answered = false;
    // Only this conversation counts: an answer on an order is not an answer to
    // the question he asked here, and a complaint is not a reply either.
    for (final m in _messages) {
      if (m.source != 'ask') continue;
      if (m.mine) {
        firstMine ??= m.createdAt;
      } else if (firstMine != null) {
        answered = true;
      }
    }
    _waitingSince = answered ? null : firstMine;
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent && mounted && _messages.isEmpty) {
      setState(() => _loading = true);
    }
    // One conversation: his «اسأل عثمان» thread, every order chat he has, and
    // his complaints, merged by the database in time order. Opening this screen
    // from the home pill, from an order or from a complaint shows the same
    // conversation, because there is only one.
    var rows = await SupabaseService.instance
        .rpcRows('my_messages_timeline', const {});
    // The merged timeline is a newer server function than the app: if it is not
    // there yet, the conversation he already had is still readable instead of
    // the screen failing on him. This fallback goes away once the migration is
    // applied everywhere.
    if (rows == null) {
      rows = await SupabaseService.instance.rpcRows('my_ask_thread', const {});
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _messages
        ..clear()
        ..addAll([
          for (final row in rows ?? const <Map<String, dynamic>>[])
            AskMessage.fromRow(row),
        ]);
      _workOutWaiting();
      _error = rows == null ? 'مش عارفين نوصل للسيرفر دلوقتي.' : '';
    });
    if (!silent) _scrollToEnd();
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  Future<void> _sendText() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final id = await SupabaseService.instance
        .rpcRows('send_ask_message', {'p_kind': 'text', 'p_body': text});
    if (!mounted) return;
    setState(() => _sending = false);
    if (id == null) {
      setState(() => _error = SupabaseService.instance.lastServerMessage ??
          'الرسالة ماوصلتش. جرّب تاني.');
      return;
    }
    _input.clear();
    await _load(silent: true);
    _scrollToEnd();
  }

  /// Photos and voice notes go to the private bucket first, then the message
  /// row carries the path. A failed upload never writes a message.
  Future<String?> _upload(String path, File file, String contentType) async {
    final supabase = SupabaseService.instance;
    final uid = supabase.userId;
    if (!supabase.isReady || uid == null) return null;
    try {
      await supabase.client!.storage.from('chat-media').uploadBinary(
            path,
            await file.readAsBytes(),
            fileOptions: FileOptions(contentType: contentType),
          );
      return path;
    } catch (error) {
      if (mounted) setState(() => _error = 'الملف ماوصلش. جرّب تاني.');
      return null;
    }
  }

  Future<void> _sendPhoto() async {
    if (_sending) return;
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    final uid = SupabaseService.instance.userId;
    if (uid == null) return;
    setState(() => _sending = true);
    final path = 'chat-media/$uid/${DateTime.now().millisecondsSinceEpoch}.jpg'
        .replaceFirst('chat-media/', '');
    final stored = await _upload(path, File(picked.path), 'image/jpeg');
    if (stored == null) {
      if (mounted) setState(() => _sending = false);
      return;
    }
    final id = await SupabaseService.instance.rpcRows('send_ask_message', {
      'p_kind': 'photo',
      'p_media_path': stored,
    });
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (id == null) _error = 'الصورة ماوصلتش. جرّب تاني.';
    });
    await _load(silent: true);
    _scrollToEnd();
  }

  Future<void> _toggleRecording() async {
    if (_sending) return;
    if (!_recording) {
      final recorder = _recorder ??= AudioRecorder();
      if (!await recorder.hasPermission()) {
        if (mounted) {
          setState(() => _error = 'التطبيق محتاج إذن الميكروفون عشان يبعت فويس.');
        }
        return;
      }
      final path =
          '${Directory.systemTemp.path}/ask_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
      if (!mounted) return;
      setState(() {
        _recording = true;
        _recordingStarted = DateTime.now();
        _error = '';
      });
      return;
    }

    final started = _recordingStarted;
    final path = await _recorder?.stop();
    if (!mounted) return;
    setState(() => _recording = false);
    if (path == null) return;
    final ms = started == null ? 0 : DateTime.now().difference(started).inMilliseconds;
    if (ms < 800) {
      setState(() => _error = 'الفويس قصير أوي، جرّب تاني.');
      return;
    }
    final uid = SupabaseService.instance.userId;
    if (uid == null) return;
    setState(() => _sending = true);
    final stored = await _upload(
      '$uid/${DateTime.now().millisecondsSinceEpoch}.m4a',
      File(path),
      'audio/mp4',
    );
    if (stored == null) {
      if (mounted) setState(() => _sending = false);
      return;
    }
    final id = await SupabaseService.instance.rpcRows('send_ask_message', {
      'p_kind': 'voice',
      'p_media_path': stored,
      'p_duration_ms': ms,
    });
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (id == null) _error = 'الفويس ماوصلش. جرّب تاني.';
    });
    await _load(silent: true);
    _scrollToEnd();
  }

  String get _waitingLabel {
    final since = _waitingSince;
    if (since == null) return '';
    final d = DateTime.now().difference(since);
    final minutes = d.inMinutes;
    final seconds = d.inSeconds % 60;
    return 'مستني من ${trNum(minutes)}:${trNum(seconds.toString().padLeft(2, '0'))}';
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
            if (_loading) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                children: [
                  if (_messages.isEmpty && !_loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Text(
                        'اكتب سؤالك أو شكوتك هنا، وهيتبعت لعثمان ماركت على طول.\n'
                        'كل اللي بينك وبين المتجر — الأسئلة والشكاوى وشات كل طلب — بيتجمع هنا.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: kMuted),
                      ),
                    ),
                  for (var i = 0; i < _messages.length; i++) ...[
                    if (_waitingSince != null && _messages[i].mine && _isFirstMine(i))
                      _waitingCard(),
                    _bubble(_messages[i]),
                  ],
                  if (_waitingSince != null && !_messages.any((m) => m.mine))
                    _waitingCard(),
                ],
              ),
            ),
            if (_error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  _error,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: kRose),
                ),
              ),
            _composer(),
          ],
        ),
      ),
    );
  }

  bool _isFirstMine(int index) {
    for (var i = 0; i < index; i++) {
      if (_messages[i].mine) return false;
    }
    return true;
  }

  /// The system line the customer sees the moment he sends his first message,
  /// with the clock that runs until the shop answers.
  Widget _waitingCard() => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: kBlue.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kBlue.withValues(alpha: 0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                waitingLine,
                style: TextStyle(fontSize: 12, height: 1.6, color: kInk, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 14, color: kBlue),
                  const SizedBox(width: 4),
                  Text(
                    _waitingLabel,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: kBlue),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

  /// The customer's answer to a card, sent through the same server call the
  /// order chat uses: one place decides a substitute, whichever screen it is
  /// answered from.
  AskMessage? _answerFor(String lineId) {
    if (lineId.isEmpty) return null;
    for (final m in _messages) {
      if (m.kind == 'substitute_answer' && m.lineId == lineId) return m;
    }
    return null;
  }

  Future<void> _answerCard(
    AskMessage card, {
    required bool accept,
    int optionIndex = 0,
    String productId = '',
  }) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || card.lineId.isEmpty || card.orderId.isEmpty) return;
    setState(() => _busyLineId = card.lineId);
    final response = await supabase.invoke('respond-substitution', {
      'order_id': card.orderId,
      'line_id': card.lineId,
      'accept': accept,
      if (accept && productId.isNotEmpty)
        'option_product_id': productId
      else if (accept)
        'option_index': optionIndex,
    });
    if (!mounted) return;
    setState(() => _busyLineId = '');
    if (response == null) {
      setState(() => _error = supabase.lastServerMessage ?? 'الرد ماوصلش. جرّب تاني.');
      return;
    }
    await _load(silent: true);
    _scrollToEnd();
  }

  /// The order or complaint a line belongs to, on the line itself.
  Widget _sourceChip(AskMessage message) => Container(
        margin: const EdgeInsets.only(bottom: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: message.isComplaint ? kRose.withValues(alpha: .1) : kBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: message.isComplaint ? kRose.withValues(alpha: .35) : kLine,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              message.isComplaint
                  ? Icons.report_gmailerrorred_rounded
                  : Icons.receipt_long_rounded,
              size: 11,
              color: message.isComplaint ? kRose : kBlueDeep,
            ),
            const SizedBox(width: 4),
            Text(
              message.isComplaint
                  ? (message.orderCode.isEmpty
                      ? 'شكوى'
                      : 'شكوى · طلب ${message.orderCode}')
                  : 'طلب ${message.orderCode}',
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w900,
                color: message.isComplaint ? kRose : kBlueDeep,
              ),
            ),
          ],
        ),
      );

  Widget _bubble(AskMessage message) {
    // A split check is the app talking to the shop about how the delivery was
    // priced; the customer never acts on it and never saw it.
    if (message.source == 'order' && message.kind == 'split_check') {
      return const SizedBox.shrink();
    }
    // The substitution card: the sold-out item, each alternative with its
    // price, and one answer. It is the order chat's own card, drawn here.
    if (message.isOrderCard) {
      final answer = _answerFor(message.lineId);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (message.orderCode.isNotEmpty) _sourceChip(message),
          OrderChatBubble(
            message: message.asChat(),
            mine: message.mine,
            answer: answer?.asChat(),
            busy: _busyLineId == message.lineId,
            onAccept: (index, productId) =>
                _answerCard(message, accept: true, optionIndex: index, productId: productId),
            onReject: answer != null ? null : () => _answerCard(message, accept: false),
          ),
        ],
      );
    }
    final mine = message.mine;
    final bubble = Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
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
            if (message.isProduct)
              AskProductCard(productId: message.productId, mine: mine)
            else if (message.isPhoto)
              _RemotePhoto(path: message.mediaPath)
            else if (message.isVoice)
              _VoiceBubble(path: message.mediaPath, durationMs: message.durationMs, mine: mine)
            else
              Text(
                message.body,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: mine ? Colors.white : kInk,
                ),
              ),
            const SizedBox(height: 4),
            Text(
              clockText(message.createdAt),
              style: TextStyle(
                fontSize: 9,
                color: mine ? Colors.white70 : kMuted,
              ),
            ),
          ],
        ),
      ),
    );
    if (message.orderCode.isEmpty && !message.isComplaint) return bubble;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [_sourceChip(message), bubble],
    );
  }

  Widget _composer() => Container(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: kLine)),
        ),
        child: Row(
          children: [
            IconButton(
              onPressed: _sending ? null : _sendPhoto,
              icon: const Icon(Icons.photo_camera_outlined, color: kBlueDeep),
              tooltip: 'صورة',
            ),
            IconButton(
              onPressed: _sending ? null : _toggleRecording,
              icon: Icon(
                _recording ? Icons.stop_circle_rounded : Icons.mic_none_rounded,
                color: _recording ? kRose : kBlueDeep,
              ),
              tooltip: _recording ? 'وقف التسجيل' : 'فويس نوت',
            ),
            Expanded(
              child: TextField(
                controller: _input,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendText(),
                decoration: const InputDecoration(
                  hintText: 'اكتب رسالتك…',
                  isDense: true,
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              onPressed: _sending ? null : _sendText,
              icon: const Icon(Icons.send_rounded, color: kMint),
              tooltip: 'ابعت',
            ),
          ],
        ),
      );
}

class _RemotePhoto extends StatefulWidget {
  const _RemotePhoto({required this.path});

  final String path;

  @override
  State<_RemotePhoto> createState() => _RemotePhotoState();
}

class _RemotePhotoState extends State<_RemotePhoto> {
  String? _url;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final client = SupabaseService.instance.client;
    if (client == null || widget.path.isEmpty) return;
    try {
      final url = await client.storage.from('chat-media').createSignedUrl(widget.path, 3600);
      if (mounted) setState(() => _url = url);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final url = _url;
    if (url == null) {
      return const SizedBox(
        width: 180,
        height: 120,
        child: Center(child: Icon(Icons.image_outlined, color: kMuted)),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(url, width: 200, fit: BoxFit.cover),
    );
  }
}

/// A voice note: play it in place, no download step.
class _VoiceBubble extends StatefulWidget {
  const _VoiceBubble({required this.path, required this.durationMs, required this.mine});

  final String path;
  final int durationMs;
  final bool mine;

  @override
  State<_VoiceBubble> createState() => _VoiceBubbleState();
}

class _VoiceBubbleState extends State<_VoiceBubble> {
  VideoPlayerController? _player;
  bool _loading = false;

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    final player = _player;
    if (player != null) {
      if (player.value.isPlaying) {
        await player.pause();
      } else {
        await player.play();
      }
      if (mounted) setState(() {});
      return;
    }
    final client = SupabaseService.instance.client;
    if (client == null || widget.path.isEmpty) return;
    setState(() => _loading = true);
    try {
      final url = await client.storage.from('chat-media').createSignedUrl(widget.path, 3600);
      final created = VideoPlayerController.networkUrl(Uri.parse(url));
      await created.initialize();
      await created.play();
      if (!mounted) {
        await created.dispose();
        return;
      }
      setState(() {
        _player = created;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  String get _label {
    final seconds = (widget.durationMs / 1000).round();
    final m = seconds ~/ 60;
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '${trNum(m)}:${trNum(s)}';
  }

  @override
  Widget build(BuildContext context) {
    final playing = _player?.value.isPlaying ?? false;
    final color = widget.mine ? Colors.white : kBlueDeep;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: _loading ? null : _toggle,
          icon: Icon(
            _loading
                ? Icons.hourglass_empty_rounded
                : playing
                    ? Icons.pause_circle_filled_rounded
                    : Icons.play_circle_fill_rounded,
            color: color,
          ),
        ),
        Text(
          'فويس · $_label',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color),
        ),
      ],
    );
  }
}
