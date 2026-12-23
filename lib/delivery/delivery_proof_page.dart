import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/theme.dart';
import 'delivery_done_page.dart';
import 'state.dart';

/// Panel 5 on the approved board: one photo at the customer's door, and the
/// trip closes.
///
/// The camera itself is not opened here. [preview] is whatever the screen has
/// to show behind the frame: the live camera on a phone, the photo just taken
/// after the shutter, and nothing at all before either exists. That keeps this
/// widget honest in a test and keeps the capture out of the layout.
class DeliveryProofPage extends StatefulWidget {
  const DeliveryProofPage({
    super.key,
    required this.job,
    this.preview,
    this.onShutter,
    this.onBack,
    this.busy = false,
    this.message = '',
    this.onPhoto,
  });

  final DeliveryJob job;
  final Widget? preview;
  final VoidCallback? onShutter;
  final VoidCallback? onBack;

  /// True while the photo is uploading: the shutter dims and stops taking taps
  /// so a second tap cannot start a second upload.
  final bool busy;

  /// A line under the shutter when something went wrong, empty otherwise.
  final String message;

  /// Called with the bytes the phone camera returned, so the screen can upload
  /// them. The photo stays on screen behind the frame either way, because the
  /// driver has to see what he shot before the trip closes.
  final void Function(Uint8List bytes)? onPhoto;

  @override
  State<DeliveryProofPage> createState() => _ProofState();
}

class _ProofState extends State<DeliveryProofPage> {
  Uint8List? _shot;
  bool _opening = false;

  /// The phone's own camera, through image_picker: the driver gets the camera
  /// app he already knows, and the app does not have to keep a preview alive.
  Future<void> _shoot() async {
    if (_opening || widget.busy) return;
    setState(() => _opening = true);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1600,
        imageQuality: 70,
      );
      if (!mounted) return;
      if (file == null) {
        setState(() => _opening = false);
        return;
      }
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _shot = bytes;
        _opening = false;
      });
      final handler = widget.onPhoto;
      if (handler != null) {
        handler(bytes);
      } else {
        await _deliver(bytes);
      }
    } catch (_) {
      if (mounted) setState(() => _opening = false);
    }
  }

  bool get busy => widget.busy || _opening || _sending;
  bool _sending = false;
  String _error = '';

  /// The real path: the photo goes to private storage, then the order closes.
  /// The done screen only opens when the server answered both times, so its
  /// green check always describes something that already happened.
  Future<void> _deliver(Uint8List bytes) async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = '';
    });
    final state = DeliveryState.instance;
    final path =
        await state.uploadPrivateProof(bytes, 'jpg', widget.job.id, 'delivery');
    if (!mounted) return;
    if (path == null) {
      setState(() {
        _sending = false;
        final why = state.lastError ?? '';
        _error = why.isEmpty ? 'رفع الصورة فشل' : why;
      });
      return;
    }
    final error = await state.completeOrder(widget.job.id, path);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _sending = false;
        _error = error;
      });
      return;
    }
    setState(() => _sending = false);
    final now = DateTime.now();
    await Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => DeliveryDonePage(
        job: widget.job,
        photo: Image.memory(bytes, fit: BoxFit.cover),
        savedLabel: _clock(now),
        secondsLeft: 2,
      ),
    ));
  }

  static String _clock(DateTime t) {
    final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
    return '$h:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'ص' : 'م'}';
  }

  @override
  Widget build(BuildContext context) {
    final job = widget.job;
    return Scaffold(
      backgroundColor: const Color(0xFF0E1116),
      body: Stack(children: [
        Positioned.fill(
          child: _shot != null
              ? Image.memory(_shot!, fit: BoxFit.cover)
              : widget.preview ??
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF1B2028), Color(0xFF0B0E12)],
                      ),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.photo_camera_outlined,
                              color: Color(0xFF4A5364), size: 54),
                          SizedBox(height: 10),
                          Text('الكاميرا لسه ما فتحتش',
                              style: TextStyle(
                                  color: Color(0xFF6D7789),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
        ),
        // A soft shade top and bottom so the white copy stays readable over a
        // bright photo of a bag in daylight.
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: .45),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withValues(alpha: .55),
                  ],
                  stops: const [0, .22, .58, 1],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: _topBar(),
            ),
            const Spacer(),
            _frameCorners(context),
            const Spacer(),
            _instructions(),
            const SizedBox(height: 18),
            _shutter(),
            const SizedBox(height: 26),
          ]),
        ),
      ]),
    );
  }

  Widget _topBar() => Row(children: [
        Material(
          color: Colors.black.withValues(alpha: .38),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: widget.onBack ?? () => Navigator.of(context).maybePop(),
            child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(Icons.chevron_left_rounded,
                    color: Colors.white, size: 26)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: .38),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(widget.job.code,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .5)),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text('•',
                      style: TextStyle(
                          color: Color(0xFF9AA4B6), fontSize: 15, height: 1)),
                ),
                Flexible(
                  child: Text(widget.job.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
          ),
        ),
      ]);

  /// The four brackets that tell the driver where to put the bag. Drawn rather
  /// than imaged so they land on the same place on every screen size.
  Widget _frameCorners(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26),
        child: AspectRatio(
          aspectRatio: 1.05,
          child: CustomPaint(painter: _CornersPainter()),
        ),
      );

  Widget _instructions() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(children: [
          const Text('صوّر الطلب وهو عند الباب',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Color(0xFFC7CEDB),
                  fontSize: 14,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          const Text('الصورة دي بتقفل التوصيلة',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text('صورة واحدة بس، وبعدها التوصيلة تخلص',
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Color(0xFF9AA4B6),
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
          if ((widget.message.isNotEmpty ? widget.message : _error)
              .isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(widget.message.isNotEmpty ? widget.message : _error,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Color(0xFFFFB4A6),
                    fontSize: 13,
                    fontWeight: FontWeight.w700)),
          ],
        ]),
      );

  Widget _shutter() => Semantics(
        button: true,
        label: 'صوّر',
        child: GestureDetector(
          onTap: busy ? null : _shoot,
          child: Container(
            width: 78,
            height: 78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              color: Colors.black.withValues(alpha: .18),
            ),
            child: Center(
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: busy ? const Color(0xFFB9C2D2) : Colors.white,
                ),
                child: busy
                    ? const Padding(
                        padding: EdgeInsets.all(18),
                        child: CircularProgressIndicator(
                            strokeWidth: 2.4, color: Color(0xFF2F5BFF)),
                      )
                    : null,
              ),
            ),
          ),
        ),
      );
}

class _CornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .92)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    const arm = 34.0;
    final w = size.width;
    final h = size.height;
    // top-left
    canvas.drawLine(const Offset(0, 0), const Offset(arm, 0), paint);
    canvas.drawLine(const Offset(0, 0), const Offset(0, arm), paint);
    // top-right
    canvas.drawLine(Offset(w, 0), Offset(w - arm, 0), paint);
    canvas.drawLine(Offset(w, 0), Offset(w, arm), paint);
    // bottom-left
    canvas.drawLine(Offset(0, h), Offset(arm, h), paint);
    canvas.drawLine(Offset(0, h), Offset(0, h - arm), paint);
    // bottom-right
    canvas.drawLine(Offset(w, h), Offset(w - arm, h), paint);
    canvas.drawLine(Offset(w, h), Offset(w, h - arm), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// The small card the driver sees while the photo uploads, then the line that
/// says the trip is closed. Copy only appears after the server answered.
class ProofResultSheet extends StatelessWidget {
  const ProofResultSheet({
    super.key,
    required this.ok,
    required this.message,
    this.onDone,
  });

  final bool ok;
  final String message;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        clipBehavior: Clip.antiAlias,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                  color: ok ? const Color(0xFFE7F7EF) : const Color(0xFFFDECEA),
                  shape: BoxShape.circle),
              child: Icon(
                  ok ? Icons.check_rounded : Icons.priority_high_rounded,
                  color: ok ? kMint : const Color(0xFFD64545),
                  size: 30),
            ),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: kInk, fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: onDone,
                style: ElevatedButton.styleFrom(
                  backgroundColor: ok ? kBlue : const Color(0xFFF1F4FA),
                  foregroundColor: ok ? Colors.white : kInk,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
                child: Text(ok ? 'تمام' : 'حاول تاني',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ),
          ]),
        ),
      );
}
