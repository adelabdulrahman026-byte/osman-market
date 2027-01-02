import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/theme.dart';
import 'state.dart';
import '../core/ar_count.dart';

/// What he takes from the branch before he rides.
///
/// One screen, one job: the shop he is standing in, every item that should be
/// in the bag, the cash he is about to carry, and one button that says he has
/// counted it. Nothing here changes an order's status: the exit is the photos
/// and the dispatch, and those stay where they are until that screen exists.
class DeliveryPickupPage extends StatefulWidget {
  const DeliveryPickupPage({super.key, required this.jobId, this.onDispatched});

  final String jobId;

  /// Called with the order once the server has stamped dispatched_at. The home
  /// screen uses it to put the trip screen in front of him instead of dropping
  /// him back on the map.
  final void Function(DeliveryJob job)? onDispatched;

  @override
  State<DeliveryPickupPage> createState() => _DeliveryPickupPageState();
}

class _DeliveryPickupPageState extends State<DeliveryPickupPage> {
  final Set<String> _checked = {};
  bool _busy = false;
  String _error = '';

  /// Kept between attempts: if the selfie fails, the pickup photo he already
  /// took is not taken again.
  String? _photoUrl;
  String? _selfiePath;

  Future<Uint8List?> _shoot({required bool front}) async {
    try {
      final f = await ImagePicker().pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: front ? CameraDevice.front : CameraDevice.rear,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (f == null) return null;
      return await f.readAsBytes();
    } catch (_) {
      _fail('مقدرناش نفتح الكاميرا. راجع الإذن وجرب تاني');
      return null;
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = message;
    });
  }

  /// «أكّد الاستلام» really leaves the shop: the pickup photo, then the selfie,
  /// then delivery/dispatch-order, which is the same path the order detail
  /// screen uses. That function also captures the customer's authorised hold
  /// before the order moves, so a failure here keeps the order and the captain
  /// where they are.
  Future<void> _confirm(DeliveryJob job) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = '';
    });
    final state = DeliveryState.instance;

    if (_photoUrl == null) {
      final bytes = await _shoot(front: false);
      if (bytes == null) {
        // The camera closed without a photo. The button has to come back, or
        // it sits on «بيسجل خروج الطلب…» for good.
        if (mounted) {
          setState(() {
            _busy = false;
            if (_error.isEmpty) _error = 'مفيش صورة اتاخدت. جرّب تاني.';
          });
        }
        return;
      }
      final url = await state.uploadOrderPhoto(bytes, 'jpg', widget.jobId);
      if (!mounted) return;
      if (url == null) {
        _fail(state.lastError ?? 'رفع صورة الطلب فشل');
        return;
      }
      _photoUrl = url;
    }

    if (_selfiePath == null) {
      final bytes = await _shoot(front: true);
      if (bytes == null) {
        if (mounted) {
          setState(() {
            _busy = false;
            if (_error.isEmpty) _error = 'مفيش صورة اتاخدت. جرّب تاني.';
          });
        }
        return;
      }
      final path =
          await state.uploadPrivateProof(bytes, 'jpg', widget.jobId, 'selfie');
      if (!mounted) return;
      if (path == null) {
        _fail(state.lastError ?? 'رفع السيلفي فشل');
        return;
      }
      _selfiePath = path;
    }

    final error =
        await state.dispatchOrder(widget.jobId, _photoUrl!, _selfiePath!);
    if (!mounted) return;
    if (error != null) {
      _fail(error);
      return;
    }
    setState(() => _busy = false);
    final refreshed =
        state.mine.firstWhere((j) => j.id == widget.jobId, orElse: () => job);
    final next = widget.onDispatched;
    if (next != null) {
      next(refreshed);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  DeliveryJob? _job(DeliveryState s) {
    for (final j in s.mine) {
      if (j.id == widget.jobId) return j;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: DeliveryState.instance,
      builder: (context, _) {
        final job = _job(DeliveryState.instance);
        if (job == null) {
          return Scaffold(
            backgroundColor: kBg,
            appBar: AppBar(
              backgroundColor: Colors.white,
              foregroundColor: kInk,
              elevation: 0,
              title: const Text('استلام الطلب',
                  style: TextStyle(
                      fontFamily: 'Tajawal',
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: kInk)),
            ),
            body: const Center(
                child: Text('التوصيلة دي مش موجودة في قائمتك',
                    style: TextStyle(
                        fontFamily: 'Tajawal', fontSize: 13, color: kMuted))),
          );
        }
        final lines = job.lines;
        final allChecked = lines.isNotEmpty && _checked.length == lines.length;
        final branchBar = _branchBar(job);
        return Scaffold(
          backgroundColor: kBg,
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: kInk,
            elevation: 0,
            centerTitle: true,
            title: const Text('استلام الطلب',
                style: TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: kInk)),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            children: [
              _branchCard(job),
              const SizedBox(height: 12),
              _itemsCard(lines),
              if (job.cashToCollect > 0) ...[
                const SizedBox(height: 12),
                _cashCard(job),
              ],
              if (branchBar != null) ...[
                const SizedBox(height: 12),
                branchBar,
              ],
              if (_error.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(_error,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12.5,
                        height: 1.4,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFB3352B))),
              ],
              const SizedBox(height: 18),
              SizedBox(
                height: 54,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        allChecked ? kMint : const Color(0xFFCFE7DF),
                    disabledBackgroundColor: const Color(0xFFCFE7DF),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: allChecked && !_busy ? () => _confirm(job) : null,
                  child: Text(
                    _busy
                        ? 'بنسجل خروج الطلب…'
                        : lines.isEmpty
                            ? 'مفيش أصناف في التوصيلة'
                            : job.dispatched
                                ? 'افتح التوصيلة'
                                : 'أكّد الاستلام — ${itemsCount(lines.length)}',
                    style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: allChecked
                            ? Colors.white
                            : const Color(0xFF8FB3A6)),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(
                child: Text(
                    'بعد كده صور الطلب، وساعتها يبدأ عداد التوصيلة للعميل.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: kMuted)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _branchCard(DeliveryJob job) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                      job.storeName.isEmpty ? 'الفرع' : 'فرع ${job.storeName}',
                      style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: kInk)),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: const Color(0xFFE4F8F0),
                      borderRadius: BorderRadius.circular(20)),
                  child: const Text('جاهز للاستلام',
                      style: TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF08795A))),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1, color: kLine),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(job.code,
                    style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: kMuted)),
                const Spacer(),
                Text('التوصيلة لـ ${job.zone}',
                    style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: kMuted)),
              ],
            ),
          ],
        ),
      );

  Widget _itemsCard(List<DeliveryLine> lines) => Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kLine),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('اللي هتشيله من الفرع',
                    style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: kInk)),
                const Spacer(),
                Text(itemsCount(lines.length),
                    style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: kMuted)),
              ],
            ),
            const SizedBox(height: 6),
            for (final line in lines) _lineRow(line),
          ],
        ),
      );

  Widget _lineRow(DeliveryLine line) {
    final done = _checked.contains(line.id);
    return InkWell(
      onTap: () => setState(() {
        if (done) {
          _checked.remove(line.id);
        } else {
          _checked.add(line.id);
        }
      }),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: done ? kMint : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: done ? kMint : const Color(0xFFCBD5E6), width: 1.5),
              ),
              child: done
                  ? const Icon(Icons.check_rounded,
                      size: 18, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: kInk)),
                  Text('${line.quantity} × ${line.unit}',
                      style: const TextStyle(
                          fontFamily: 'Tajawal',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: kMuted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cashCard(DeliveryJob job) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: kLine),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: const Color(0xFFE8EFFF),
                  borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.payments_rounded, color: kBlue, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('تحصيل من العميل',
                    style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: kMuted)),
                Text('كاش عند التسليم',
                    style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: kInk)),
              ],
            ),
            const Spacer(),
            Text('${job.cashToCollect.toStringAsFixed(0)} ج.م',
                style: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: kInk)),
          ],
        ),
      );

  /// «فيه حاجة ناقصة؟ بلّغ الفرع قبل ما تمشي»: the branch's own number, dialed.
  ///
  /// The number is store.phone, which every order already carries. A shop with
  /// no number on its row draws nothing here: the line exists to make a call,
  /// and a line that cannot make one is the dead control this replaces.
  Widget? _branchBar(DeliveryJob job) {
    final phone = job.storePhone.trim();
    if (phone.isEmpty) return null;
    return Material(
      color: const Color(0xFFEAF1FF),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _callBranch(phone),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.call_rounded, size: 18, color: kBlue),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('فيه حاجة ناقصة؟ بلّغ الفرع قبل ما تمشي',
                    style: TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: kInkSoft)),
              ),
              const SizedBox(width: 8),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(phone,
                    style: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: kBlue)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Dials the branch. Nothing claims the call landed unless the dialer opened:
  /// when it does not, he gets the number in the error line and can dial it
  /// himself, which is the only honest thing to show at that point.
  Future<void> _callBranch(String phone) async {
    final uri = Uri.tryParse('tel:$phone');
    var opened = false;
    if (uri != null) {
      try {
        // Same rule as the call button on the trip sheet: a dialer that never
        // answers is a failure, not a wait he has to sit through.
        opened = await launchUrl(uri).timeout(const Duration(seconds: 4));
      } catch (_) {
        opened = false;
      }
    }
    if (!mounted || opened) return;
    _fail('مقدرناش نفتح الاتصال. رقم الفرع: $phone');
  }
}
