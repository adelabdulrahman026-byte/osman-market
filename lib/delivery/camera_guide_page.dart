import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'photo_quality.dart';

/// The camera as the captain needs it for one job: a frame drawn over the live
/// preview so he knows what to put inside it.
///
/// The overlay is a widget on top of the preview and never part of the picture:
/// what goes to the server is the camera's own capture, so no guide line is
/// ever baked into a card or a face.
///
/// Two shapes: a card-proportioned rectangle for the ID (85.6 × 54 mm, the same
/// ratio as every Egyptian national ID) and a circle for the selfie. Nothing
/// here reads or judges the picture; the green "looks flat" hint is not built.
class CameraGuidePage extends StatefulWidget {
  const CameraGuidePage({
    super.key,
    this.card = false,
    this.face = false,
    required this.front,
    required this.caption,
    this.title = '',
  });

  /// True draws the card rectangle over the preview.
  final bool card;

  /// True draws the face circle over the preview. Both false draws no frame,
  /// which is what a licence, a vehicle or a plate needs.
  final bool face;

  /// The front camera for a selfie, the rear one for a card or a paper.
  final bool front;

  /// The line under the frame: what to put inside it.
  final String caption;

  /// What this shot is, named at the top of the screen.
  final String title;

  /// Test hooks. [previewForTests] paints a still picture where the live
  /// preview would be, and [captureForTests] is the file the shutter returns,
  /// so a render can be judged without a camera. Both are null in the app.
  static Widget? previewForTests;
  static XFile? captureForTests;

  /// Paints the held shot in a render, where a file image cannot be decoded
  /// inside the test's frame budget.
  static Widget? shotForTests;

  /// Forces a verdict in a render, so the refusal can be looked at without a
  /// camera that is genuinely out of focus.
  static String? problemForTests;

  @override
  State<CameraGuidePage> createState() => _CameraGuidePageState();
}

class _CameraGuidePageState extends State<CameraGuidePage> {
  CameraController? _camera;
  bool _booting = true;
  bool _busy = false;
  String _error = '';

  /// The shot he just took, held until he says he wants it.
  XFile? _taken;

  /// Why the shot cannot be used, or null when it passed.
  String? _problem;

  /// Checks the shot before he can keep it: light, shake, glare, and whether a
  /// card sits inside the frame.
  Future<void> _judge(XFile shot) async {
    final forced = CameraGuidePage.problemForTests;
    if (forced != null) {
      setState(() {
        _busy = false;
        _taken = shot;
        _problem = forced;
      });
      return;
    }
    String? problem;
    try {
      problem = (await checkPhoto(await shot.readAsBytes(), card: widget.card))
          .problem;
    } catch (_) {
      problem = null;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _taken = shot;
      _problem = problem == PhotoCheck.outside
          ? (widget.card
              ? 'البطاقة مش جوه الإطار، حطها كاملة جوه الإطار وصوّر تاني'
              : 'الصورة مش جوه الإطار، حطها كاملة جوه الإطار وصوّر تاني')
          : problem;
    });
  }

  bool get _testMode => CameraGuidePage.previewForTests != null;

  @override
  void initState() {
    super.initState();
    if (_testMode) {
      _booting = false;
    } else {
      _boot();
    }
  }

  Future<void> _boot() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _fail('مفيش كاميرا متاحة على الجهاز.');
        return;
      }
      final wanted =
          widget.front ? CameraLensDirection.front : CameraLensDirection.back;
      final pick = cameras.firstWhere(
        (c) => c.lensDirection == wanted,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        pick,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _camera = controller;
        _booting = false;
      });
    } catch (_) {
      _fail('مقدرناش نفتح الكاميرا. راجع صلاحية الكاميرا في الإعدادات.');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _booting = false;
      _busy = false;
      _error = message;
    });
  }

  @override
  void dispose() {
    _camera?.dispose();
    super.dispose();
  }

  Future<void> _shoot() async {
    if (_busy) return;
    final fixed = CameraGuidePage.captureForTests;
    if (fixed != null) {
      await _judge(fixed);
      return;
    }
    final camera = _camera;
    if (camera == null || !camera.value.isInitialized) return;
    setState(() => _busy = true);
    try {
      final shot = await camera.takePicture();
      if (!mounted) return;
      await _judge(shot);
    } catch (_) {
      _fail('التصوير فشل. جرّب تاني.');
    }
  }

  /// He is happy with it: hand the file back to the sign-up.
  void _use() {
    final shot = _taken;
    if (shot == null) return;
    Navigator.of(context).pop(shot);
  }

  /// Not good enough: back to the live preview, nothing kept.
  void _retake() => setState(() {
        _taken = null;
        _problem = null;
        _error = '';
      });

  /// The phone's own camera, for a device where the plugin will not start.
  Future<void> _systemCamera() async {
    try {
      final shot = await ImagePicker().pickImage(
        source: ImageSource.camera,
        preferredCameraDevice:
            widget.front ? CameraDevice.front : CameraDevice.rear,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (shot == null || !mounted) return;
      Navigator.of(context).pop(shot);
    } catch (_) {
      _fail('مقدرناش نفتح الكاميرا.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final cardWidth = size.width * .84;
    final faceSize = size.width * .62;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_taken != null)
            CameraGuidePage.shotForTests ??
                Image.file(File(_taken!.path), fit: BoxFit.contain)
          else if (_testMode)
            CameraGuidePage.previewForTests!
          else if (_camera != null)
            CameraPreview(_camera!)
          else
            const ColoredBox(color: Color(0xFF10141C)),
          // The guide sits above the preview and takes no taps.
          if (_taken == null)
            IgnorePointer(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.card)
                      Container(
                        width: cardWidth,
                        height: cardWidth / 1.586,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: Colors.white.withValues(alpha: .95),
                              width: 3),
                          boxShadow: const [
                            BoxShadow(color: Color(0x66000000), blurRadius: 18)
                          ],
                        ),
                      )
                    else if (widget.face)
                      Container(
                        width: faceSize,
                        height: faceSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white.withValues(alpha: .95),
                              width: 3),
                          boxShadow: const [
                            BoxShadow(color: Color(0x66000000), blurRadius: 18)
                          ],
                        ),
                      ),
                    if (widget.card || widget.face) const SizedBox(height: 14),
                    if (widget.card || widget.face)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xCC0B1120),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          widget.caption,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontFamily: 'Tajawal',
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          SafeArea(
            child: Column(
              children: [
                SizedBox(
                  height: 58,
                  child: Stack(children: [
                    PositionedDirectional(
                      top: 8,
                      start: 10,
                      child: Material(
                        color: const Color(0x99000000),
                        shape: const CircleBorder(),
                        child: IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.close_rounded,
                              color: Colors.white),
                        ),
                      ),
                    ),
                    if (widget.title.isNotEmpty)
                      PositionedDirectional(
                        top: 12,
                        start: 66,
                        end: 66,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 9),
                          decoration: BoxDecoration(
                            color: const Color(0x99000000),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Text(
                            widget.title,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontFamily: 'Tajawal',
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Colors.white),
                          ),
                        ),
                      ),
                  ]),
                ),
                const Spacer(),
                if (_error.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
                    child: Column(
                      children: [
                        Text(_error,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontFamily: 'Tajawal',
                                fontSize: 13,
                                color: Colors.white)),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _systemCamera,
                          child: const Text('افتح كاميرا الموبايل',
                              style: TextStyle(
                                  fontFamily: 'Tajawal',
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF8FB4FF))),
                        ),
                      ],
                    ),
                  ),
                if (_problem != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xE6B3261E),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        _problem!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontFamily: 'Tajawal',
                            fontSize: 14,
                            height: 1.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white),
                      ),
                    ),
                  ),
                if (_taken != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 26),
                    child: Row(children: [
                      Expanded(
                        flex: _problem == null ? 1 : 2,
                        child: OutlinedButton(
                          onPressed: _retake,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white54),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('صوّر تاني',
                              style: TextStyle(
                                  fontFamily: 'Tajawal',
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15)),
                        ),
                      ),
                      if (_problem == null) const SizedBox(width: 12),
                      if (_problem == null)
                        Expanded(
                          child: FilledButton(
                            onPressed: _use,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF2E7BE6),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            child: const Text('استخدم الصورة',
                                style: TextStyle(
                                    fontFamily: 'Tajawal',
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15)),
                          ),
                        ),
                    ]),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(bottom: 26, top: 6),
                    child: GestureDetector(
                      onTap: _busy || _booting ? null : _shoot,
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0x66000000),
                          border: Border.all(color: Colors.white, width: 4),
                          boxShadow: const [
                            BoxShadow(color: Color(0x66000000), blurRadius: 14)
                          ],
                        ),
                        child: Center(
                          child: Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white
                                  .withValues(alpha: _busy ? .5 : 1),
                            ),
                            child: _busy || _booting
                                ? const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The caption each job gets under its frame.
String guideCaption(String kind) => switch (kind) {
      'id_front' || 'id_back' => 'حط البطاقة جوه الإطار',
      'photo' || 'selfie_right' || 'selfie_left' => 'خلي وشك جوه الدايرة',
      'licence' => 'صوّر رخصة القيادة كاملة جوه الكادر',
      'vehicle' => 'صوّر المركبة كلها جوه الكادر',
      'plate' => 'قرّب على اللوحة وخليها في النص',
      _ => '',
    };

/// What the top of the screen calls this shot.
String guideTitle(String kind) => switch (kind) {
      'id_front' => 'وش البطاقة',
      'id_back' => 'ضهر البطاقة',
      'photo' => 'صورة من قدام',
      'selfie_right' => 'صورة يمين',
      'selfie_left' => 'صورة شمال',
      'licence' => 'الرخصة',
      'vehicle' => 'المركبة',
      'plate' => 'اللوحة',
      _ => '',
    };

/// The card jobs, which get the card rectangle.
bool cardShot(String kind) => kind == 'id_front' || kind == 'id_back';

/// True when the job is a face, which is the front camera.
bool faceShot(String kind) =>
    kind == 'photo' || kind == 'selfie_right' || kind == 'selfie_left';
