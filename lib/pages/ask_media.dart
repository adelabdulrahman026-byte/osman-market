import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/server_catalog.dart';
import '../models.dart';
import '../services/supabase_service.dart';
import '../state/app_scope.dart';
import 'product_page.dart';

/// A product the shop sent, as the card it was meant to be: picture, name,
/// price, and the card itself opens the product's page.
///
/// The catalogue is paged now, so the product is often not in memory when a
/// thread opens. Looking only at the loaded pages is what turned every card
/// into the line «منتج من الكتالوج»; when it is not in memory it is fetched by
/// id instead.
class AskProductCard extends StatefulWidget {
  const AskProductCard({
    super.key,
    required this.productId,
    this.mine = false,
    this.opens = true,
    this.debugProduct,
  });

  final String productId;
  final bool mine;

  /// The customer taps the card and lands on the product; the shop's own copy
  /// is a card to recognise, not a shop to buy from.
  final bool opens;

  /// Test seam: draw the card for this product without a server.
  final Product? debugProduct;

  @override
  State<AskProductCard> createState() => _AskProductCardState();
}

class _AskProductCardState extends State<AskProductCard> {
  Product? _product;
  bool _looking = true;

  @override
  void initState() {
    super.initState();
    unawaited(_find());
  }

  Future<void> _find() async {
    if (widget.debugProduct != null) {
      if (mounted) setState(() {
        _product = widget.debugProduct;
        _looking = false;
      });
      return;
    }
    final id = widget.productId;
    if (id.isEmpty) {
      if (mounted) setState(() => _looking = false);
      return;
    }
    // The shop's app has no customer catalogue in scope, so the lookup is
    // optional and the fetch below is the path that always works.
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    for (final candidate in scope?.notifier?.products ?? const <Product>[]) {
      if (candidate.id == id) {
        if (mounted) setState(() {
          _product = candidate;
          _looking = false;
        });
        return;
      }
    }
    final rows = await SupabaseService.instance.selectOrNull(
      'products',
      eqColumn: 'id',
      eqValue: id,
      notFalseColumn: 'is_active',
      limit: 1,
    );
    if (!mounted) return;
    setState(() {
      if (rows != null && rows.isNotEmpty) _product = productFromRow(rows.first);
      _looking = false;
    });
  }

  void _open() {
    final product = _product;
    if (product == null || !widget.opens) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ProductPage(product: product)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = _product;
    if (product == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(
          _looking ? 'بنجيب المنتج…' : 'المنتج مش متاح دلوقتي.',
          style: TextStyle(
            fontSize: 12,
            color: widget.mine ? Colors.white70 : kMuted,
          ),
        ),
      );
    }
    return InkWell(
      onTap: _open,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 240,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kLine),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: product.imageUrl.isEmpty
                  ? Container(
                      width: 48,
                      height: 48,
                      color: kBg,
                      child: const Icon(Icons.shopping_bag_outlined, color: kMuted),
                    )
                  : Image.network(product.imageUrl, width: 48, height: 48, fit: BoxFit.cover),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.displayName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: kInk),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    money(product.price),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: kMint),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A photo in the thread: the picture itself, not the word «صورة».
class AskRemotePhoto extends StatefulWidget {
  const AskRemotePhoto({super.key, required this.path, this.debugImage});

  final String path;

  /// Test seam: draw this image instead of fetching the file, so a widget
  /// test can show the frame the shop will see.
  final ImageProvider? debugImage;

  @override
  State<AskRemotePhoto> createState() => _AskRemotePhotoState();
}

class _AskRemotePhotoState extends State<AskRemotePhoto> {
  String? _url;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (widget.debugImage != null) return;
    final client = SupabaseService.instance.client;
    if (client == null || widget.path.isEmpty) return;
    try {
      final url = await client.storage.from('chat-media').createSignedUrl(widget.path, 3600);
      if (mounted) setState(() => _url = url);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final debug = widget.debugImage;
    if (debug != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image(image: debug, width: 200, height: 150, fit: BoxFit.cover),
      );
    }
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

/// A voice note: play it in place, with its length, on both sides of the
/// conversation.
class AskVoiceBubble extends StatefulWidget {
  const AskVoiceBubble({
    super.key,
    required this.path,
    required this.durationMs,
    required this.mine,
  });

  final String path;
  final int durationMs;
  final bool mine;

  @override
  State<AskVoiceBubble> createState() => _AskVoiceBubbleState();
}

class _AskVoiceBubbleState extends State<AskVoiceBubble> {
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

/// What the database says in English, said in Arabic on the screen.
///
/// The rules live in the migrations and raise short English sentences; the
/// screen he reads is Arabic, so every one of them is translated here rather
/// than shown raw.
String askErrorText(String? server) {
  final message = (server ?? '').trim().toLowerCase();
  if (message.contains('pick an active product')) {
    return 'اختار منتج متاح من الكتالوج.';
  }
  if (message.contains('only the shop can answer')) {
    return 'التاجر بس اللي يرد هنا.';
  }
  if (message.contains('write something first')) {
    return 'اكتب رسالة الأول.';
  }
  if (message.contains('the file did not arrive')) {
    return 'الملف ماوصلش، جرّب تاني.';
  }
  if (message.contains('voice note carries its length')) {
    return 'الفويس من غير مدة، جرّب تسجله تاني.';
  }
  if (message.contains('only a voice note carries a length')) {
    return 'المدة بتتسجل للفويس بس.';
  }
  if (message.contains('carries no file')) {
    return 'الرسالة دي من غير ملف.';
  }
  if (message.contains('a message is text')) {
    return 'الرسالة لازم تكون كلام أو فويس أو صورة أو منتج.';
  }
  if (message.contains('closed')) {
    return 'المحادثة دي مقفولة.';
  }
  return 'الرسالة ماوصلتش. جرّب تاني.';
}
