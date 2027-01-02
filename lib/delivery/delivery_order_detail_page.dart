import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../chat/chat_page.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../merchant/scan_page.dart';
import '../widgets/ui.dart';
import 'power_settings_page.dart';
import '../services/order_tracking_service.dart';
import 'delivery_invoice.dart';
import 'state.dart';
import 'delivery_trip_page.dart';
import 'safety/order_safety_card.dart';
import '../models.dart';
import '../core/ar_count.dart';

/// One delivery: scan every line's barcode before leaving the market, take
/// the proof-of-pickup photo, dispatch, chat/call the customer, deliver.
class DeliveryOrderDetailPage extends StatefulWidget {
  const DeliveryOrderDetailPage({super.key, required this.jobId});

  final String jobId;

  @override
  State<DeliveryOrderDetailPage> createState() => _DeliveryOrderDetailState();
}

class _DeliveryOrderDetailState extends State<DeliveryOrderDetailPage>
    with WidgetsBindingObserver {
  final _tracking = OrderTrackingService.instance;
  bool _sharing = false;
  bool _trackingAttempted = false;
  String? _trackingError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _trackingAttempted = false;
      if (mounted) setState(() {});
    }
  }

  Future<void> _toggleTracking(bool enabled) async {
    if (!enabled) {
      await _tracking.stop(reason: 'driver_stopped_sharing');
      if (mounted) setState(() => _sharing = false);
      return;
    }
    setState(() => _trackingError = null);
    try {
      await _tracking.start(widget.jobId, (error) {
        if (mounted)
          setState(() {
            _sharing = false;
            _trackingError = error;
          });
      }, reason: 'detail_opened');
      if (mounted) setState(() => _sharing = true);
    } catch (error) {
      if (mounted)
        setState(() {
          _sharing = false;
          _trackingError = error.toString().replaceFirst('Bad state: ', '');
        });
    }
  }

  final Set<String> _scanned = {};
  String? _selfiePath, _deliveryPath;
  Uint8List? _selfieBytes, _deliveryBytes;
  Uint8List? _photoBytes;
  String? _photoUrl;
  bool _busy = false;

  bool get _allScanned {
    final job = DeliveryState.instance.jobById(widget.jobId);
    if (job == null) return false;
    // Lines without a barcode on the product can't be scanned; they count
    // as verified (same leniency as the merchant's manual confirm).
    return _loadLines(job).every(
      (l) => l.barcode.isEmpty || _scanned.contains(l.id),
    );
  }

  Future<void> _scanLine(DeliveryLine line) async {
    final scanned = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ScanPage()),
    );
    if (scanned == null || !mounted) return;
    if (line.barcode.isEmpty || scanned == line.barcode) {
      setState(() => _scanned.add(line.id));
    } else {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'الباركود ($scanned) مش مطابق لـ ${line.name} '
              '(المطلوب: ${line.barcode})',
            ),
          ),
        );
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _busy = true;
        _photoBytes = bytes;
      });
      final ext =
          picked.name.contains('.') ? picked.name.split('.').last : 'jpg';
      final url = await DeliveryState.instance
          .uploadOrderPhoto(bytes, ext, widget.jobId);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _photoUrl = url;
      });
      if (url == null) {
        _showResult(
            DeliveryState.instance.lastError ?? 'رفع الصورة فشل. جرّب تاني');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        _showResult('مقدرناش نفتح الكاميرا. راجع الإذن وجرب تاني');
      }
    }
  }

  Future<void> _captureProof(String kind) async {
    try {
      final file = await ImagePicker().pickImage(
          source: ImageSource.camera,
          preferredCameraDevice:
              kind == 'selfie' ? CameraDevice.front : CameraDevice.rear,
          maxWidth: 1600,
          imageQuality: 80);
      if (file == null || !mounted) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _busy = true);
      final ext = file.name.contains('.') ? file.name.split('.').last : 'jpg';
      final path = await DeliveryState.instance
          .uploadPrivateProof(bytes, ext, widget.jobId, kind);
      if (!mounted) return;
      setState(() {
        _busy = false;
        if (path != null) {
          if (kind == 'selfie') {
            _selfiePath = path;
            _selfieBytes = bytes;
          } else {
            _deliveryPath = path;
            _deliveryBytes = bytes;
          }
        }
      });
      if (path == null)
        _showResult(DeliveryState.instance.lastError ?? 'رفع الصورة فشل');
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        _showResult('مقدرناش نفتح الكاميرا. راجع الإذن وجرب تاني');
      }
    }
  }

  Future<void> _dispatch() async {
    if (!_allScanned || _photoUrl == null || _selfiePath == null) return;
    try {
      await _tracking.ensurePermission();
    } catch (e) {
      _showResult(e.toString());
      return;
    }
    setState(() => _busy = true);
    final error = await DeliveryState.instance
        .dispatchOrder(widget.jobId, _photoUrl!, _selfiePath!);
    if (!mounted) return;
    setState(() => _busy = false);
    _showResult(error ?? 'سجلنا خروج الطلب من المتجر 🛵');
  }

  Future<void> _complete() async {
    if (_deliveryPath == null) return;
    await _tracking.stop(reason: 'delivered');
    if (!mounted) return;
    setState(() {
      _sharing = false;
      _busy = true;
    });
    final error = await DeliveryState.instance
        .completeOrder(widget.jobId, _deliveryPath!);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) {
      _trackingAttempted = false;
      _showResult(error);
    } else {
      _showResult('الطلب اتسلّم ✅ شكرًا!');
      Navigator.of(context).maybePop();
    }
  }

  void _showResult(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _call(String phone) async {
    final uri = Uri.tryParse('tel:$phone');
    if (uri != null) await launchUrl(uri);
  }

  void _openChat(DeliveryJob job) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OrderChatPage(
          orderId: job.id,
          title: 'محادثة طلب ${job.code}',
          myRole: 'driver',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DeliveryState.instance,
      builder: (context, _) {
        final job = DeliveryState.instance.jobById(widget.jobId);
        if (job == null) {
          return const Scaffold(
            backgroundColor: kBg,
            body: EmptyState(
              emoji: '🧾',
              title: 'الطلب مش موجود',
              body: 'ارجع لقائمة التوصيلات وجرب تاني.',
            ),
          );
        }
        final delivered = job.status == 'delivered';
        if (job.dispatched && !delivered && !_trackingAttempted) {
          _trackingAttempted = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _toggleTracking(true);
          });
        }
        if (delivered && _sharing) {
          unawaited(_tracking.stop(reason: 'delivered'));
          _sharing = false;
        }

        return Scaffold(
          backgroundColor: kBg,
          appBar: AppBar(
            backgroundColor: kBlueDeep,
            foregroundColor: Colors.white,
            title: Text(
              'توصيلة ${job.code}',
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: Colors.white),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _customerCard(job),
              const SizedBox(height: 12),
              // نسخة الفاتورة معاه في إيده: لو ورقة المحل ضاعت، الفاتورة
              // موجودة في التطبيق.
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => DeliveryInvoicePage(job: job),
                  ),
                ),
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(children: [
                    const Icon(Icons.receipt_long_rounded, color: kBlue),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text('فاتورة الطلب',
                          style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                              color: kInk)),
                    ),
                    Text(egp(job.total),
                        style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w900,
                            color: kBlue)),
                    const Icon(Icons.chevron_left_rounded,
                        size: 18, color: kMuted),
                  ]),
                ),
              ),
              OrderSafetyCard(orderId: widget.jobId),
              if (job.split != null) ...[
                const SizedBox(height: 12),
                _splitCard(job),
              ],
              if (job.dispatched && !delivered) ...[
                const SizedBox(height: 12),
                AppCard(
                    padding: const EdgeInsets.all(12),
                    child: Column(children: [
                      ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                              _sharing ? Icons.location_on : Icons.location_off,
                              color: _sharing ? kMint : kAmber),
                          title: const Text(
                              'مشاركة الموقع إلزامية أثناء التوصيل',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                          subtitle: Text(
                              _sharing
                                  ? 'موقعك ظاهر للعميل والمتجر أثناء الطلب النشط'
                                  : 'لازم GPS وإذن الموقع يكونوا شغالين. التتبع متوقف حاليًا',
                              style: const TextStyle(fontSize: 11))),
                      if (!_sharing)
                        TextButton(
                            onPressed: () => _toggleTracking(true),
                            child: const Text('فعّل الموقع وأعد المحاولة')),
                      if (_trackingError != null)
                        Text(_trackingError!,
                            style: const TextStyle(color: kRose, fontSize: 11)),
                      const Divider(height: 18),
                      // Its own Material: the card paints a white DecoratedBox,
                      // which would hide the tile's ink splash, and Flutter
                      // asserts on that in a debug build.
                      Material(
                        type: MaterialType.transparency,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.battery_saver_outlined,
                              color: kBlue),
                          title: const Text(
                              'خلي المشاركة تكمل وانت بره التطبيق',
                              style: TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13)),
                          subtitle: const Text(
                              'لو الموبايل قفل التطبيق، العميل مش هيشوفك بتتحرك',
                              style: TextStyle(fontSize: 11)),
                          trailing: const Icon(Icons.chevron_left, size: 18),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const PowerSettingsPage()),
                          ),
                        ),
                      ),
                    ])),
              ],
              const SizedBox(height: 12),
              _scanCard(job),
              const SizedBox(height: 12),
              _photoCard(job),
              if (!delivered) ...[
                const SizedBox(height: 12),
                _proofCard(job.dispatched ? 'delivery' : 'selfie'),
              ],
              const SizedBox(height: 12),
              _actions(job, delivered),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  /// The lines this driver actually carries: his own load when the order is
  /// split across drivers, otherwise the whole order.
  List<DeliveryLine> _loadLines(DeliveryJob job) =>
      job.split?.loadOf(job.lines) ?? job.lines;

  /// One order can be carried by more than one driver. A captain has to know
  /// which load is his, and what is on it, before he walks into the shop and
  /// finds half an order at the counter.
  Widget _splitCard(DeliveryJob job) {
    final split = job.split!;
    final load = split.loadOf(job.lines);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.call_split_rounded, color: kAmber, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  split.hasLoad
                      ? 'الطلبية متقسمة على ${split.of} كباتن — دي الحملة ${split.slot}'
                      : 'الطلبية كبيرة ومتقسمة على ${split.of} كباتن',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            split.hasLoad
                ? 'اللي عليك ${itemsCount(load.length)} بس. الباقي مع كابتن تاني، متشلش حاجة مش بتاعتك.'
                : 'اتأكد من المتجر إيه الحملة اللي عليك قبل ما تتحرك.',
            style: const TextStyle(fontSize: 11, color: kInkSoft),
          ),
          const SizedBox(height: 8),
          for (final line in load)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Text(line.emoji, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      line.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12, color: kInk),
                    ),
                  ),
                  Text(
                    '×${line.quantity}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: kBlueDeep,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _customerCard(DeliveryJob job) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  job.customerName.isEmpty ? 'العميل' : job.customerName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: kInk,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chat_bubble_rounded, color: kBlue),
                tooltip: 'محادثة مع العميل',
                onPressed: () => _openChat(job),
              ),
              IconButton(
                icon: const Icon(Icons.call_rounded, color: kMint),
                tooltip: 'اتصل بالعميل',
                onPressed: job.customerPhone.isEmpty
                    ? null
                    : () => _call(job.customerPhone),
              ),
            ],
          ),
          if (job.address['has_pin'] == true &&
              job.address['lat'] is num &&
              job.address['lng'] is num)
            TextButton.icon(
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => DeliveryTripPage(
                              destination: GeoPoint(
                                  (job.address['lat'] as num).toDouble(),
                                  (job.address['lng'] as num).toDouble()),
                              addressText: job.addressText,
                              customerPhone: job.customerPhone,
                              orderCreatedAt: job.createdAt,
                              driverAssignedAt: job.driverAssignedAt,
                              market: job.hasStorePoint
                                  ? GeoPoint(job.storeLat!, job.storeLng!)
                                  : null)));
                },
                icon: const Icon(Icons.map),
                label: const Text('خريطة مكان التسليم والملاحة'))
          else
            const Text(
                'العميل لسه محددش نقطة على الخريطة. اتأكد من العنوان معاه.',
                style: TextStyle(fontSize: 11, color: kAmber)),
          Text(
            job.addressText,
            style: const TextStyle(fontSize: 12, color: kInkSoft),
          ),
          if (job.note.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'ملاحظة: ${job.note}',
              style: const TextStyle(fontSize: 11, color: kMuted),
            ),
          ],
          const SizedBox(height: 6),
          Text(
            job.cashToCollect > 0
                ? 'تحصّل كاش: ${egp(job.cashToCollect)}'
                : 'مدفوع أونلاين — مفيش تحصيل',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: job.cashToCollect > 0 ? kAmber : kMint,
            ),
          ),
        ],
      ),
    );
  }

  Widget _scanCard(DeliveryJob job) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'تحقق من الطلب قبل الخروج من المتجر',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: kInk,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'امسح باركود كل صنف علشان تتأكد إنك واخد الطلب الصح.',
            style: TextStyle(fontSize: 10.5, color: kMuted),
          ),
          const SizedBox(height: 10),
          for (final line in _loadLines(job))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: line.imageUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: line.imageUrl,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) =>
                                  const Icon(Icons.image_outlined))
                          : const SizedBox(
                              width: 40,
                              height: 40,
                              child:
                                  Icon(Icons.image_outlined, color: kMuted))),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          line.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: kInk,
                          ),
                        ),
                        Text(
                          '${line.unit} • ×${line.quantity}'
                          '${line.barcode.isNotEmpty ? ' • ${line.barcode}' : ''}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (line.barcode.isNotEmpty)
                    IconButton(
                      icon: Icon(
                        _scanned.contains(line.id)
                            ? Icons.check_circle_rounded
                            : Icons.qr_code_scanner_rounded,
                        color: _scanned.contains(line.id) ? kMint : kBlue,
                      ),
                      tooltip: 'امسح الباركود',
                      onPressed: job.dispatched ? null : () => _scanLine(line),
                    )
                  else
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      color: kMint,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _photoCard(DeliveryJob job) {
    final existingUrl = _photoUrl ??
        (job.pickupPhotoUrl.isNotEmpty ? job.pickupPhotoUrl : null);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'صورة الطلب قبل الخروج',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: kInk,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'صوّر الأوردر كامل قبل ما تخرج من المتجر — الصورة بتظهر للعميل.',
            style: TextStyle(fontSize: 10.5, color: kMuted),
          ),
          const SizedBox(height: 10),
          if (_photoBytes != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.memory(
                _photoBytes!,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            )
          else if (existingUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: CachedNetworkImage(
                imageUrl: existingUrl,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          const SizedBox(height: 10),
          SoftButton(
            label:
                _photoUrl == null ? 'التقط الصورة 📷' : 'اتخزّنت ✅ صوّر تاني',
            icon: Icons.photo_camera_rounded,
            color: _photoUrl == null ? kBlue : kMint,
            expand: true,
            onTap: _busy || job.dispatched ? null : _pickPhoto,
          ),
        ],
      ),
    );
  }

  Widget _proofCard(String kind) {
    final selfie = kind == 'selfie';
    final bytes = selfie ? _selfieBytes : _deliveryBytes;
    return AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(selfie ? 'سيلفي الكابتن قبل التحرك' : 'صورة تسليم الطلب',
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(
              selfie
                  ? 'الصورة خاصة بالكابتن وإدارة المتجر، مش بتظهر للعميل'
                  : 'صوّر الطلب وقت التسليم. تجنب ظهور وجه العميل أو بياناته الخاصة.',
              style: const TextStyle(fontSize: 11, color: kMuted)),
          if (bytes != null)
            Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Image.memory(bytes, height: 140, fit: BoxFit.cover)),
          SoftButton(
              label: bytes == null
                  ? 'التقط الصورة'
                  : 'الصورة اترفعت. إعادة التصوير',
              icon: selfie ? Icons.face : Icons.photo_camera,
              expand: true,
              onTap: _busy ? null : () => _captureProof(kind)),
        ]));
  }

  Widget _actions(DeliveryJob job, bool delivered) {
    if (delivered) {
      return const Center(
        child: Text(
          'التوصيلة دي اتسلّمت ✅',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: kMint,
          ),
        ),
      );
    }
    if (!job.dispatched) {
      final missing = <String>[
        if (!_allScanned) 'امسح باركود الأصناف',
        if (_selfiePath == null) 'التقط السيلفي',
        if (_photoUrl == null && job.pickupPhotoUrl.isEmpty) 'التقط صورة الطلب',
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (missing.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'قبل الخروج: ${missing.join(' + ')}',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: kAmber,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          PrimaryButton(
            label: 'خرجت من المتجر — ابدأ التوصيل 🛵',
            icon: Icons.delivery_dining_rounded,
            gradient: kMintGradient,
            loading: _busy,
            enabled: missing.isEmpty,
            onTap: _dispatch,
          ),
        ],
      );
    }
    return PrimaryButton(
      label: _deliveryPath == null
          ? 'التقط صورة التسليم الأول'
          : 'سلّمت الطلب للعميل ✅',
      enabled: _deliveryPath != null,
      icon: Icons.task_alt_rounded,
      gradient: kMintGradient,
      loading: _busy,
      onTap: _complete,
    );
  }
}
