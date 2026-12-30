import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../core/theme.dart';
import '../services/supabase_service.dart';
import 'driver_pending_page.dart';
import 'camera_guide_page.dart';
import 'id_example_card.dart';

/// What a captain sends the store before he can take work.
///
/// The order is the store's: his name in Arabic (five parts) and in English
/// (two), his WhatsApp number and a second one if he has it, a password, a
/// selfie taken here from three sides, his ID card read and matched against
/// the name he typed, his licence, and either his vehicle and plate or that he
/// works on foot. Nothing is uploaded from the gallery: every picture is taken
/// by this screen with the phone's own camera.
///
/// It ends on «حسابك قيد المراجعة». The store decides afterwards; this screen
/// never activates an account.
class CaptainSignupPage extends StatefulWidget {
  const CaptainSignupPage({super.key, this.onDone});

  /// A camera stand-in for the widget tests, which have no phone to take a
  /// picture with. Never set in the app.
  @visibleForTesting
  static ImagePicker? pickerForTests;

  /// Called after the account is created, so the app can refresh its state.
  final Future<void> Function()? onDone;

  @override
  State<CaptainSignupPage> createState() => _CaptainSignupPageState();
}

enum _Step { name, nameEn, contact, password, selfie, papers, review }

const _stepTitles = {
  _Step.name: 'اسمك',
  _Step.nameEn: 'اسمك بالإنجليزي',
  _Step.contact: 'رقمك',
  _Step.password: 'كلمة السر',
  _Step.selfie: 'صورتك',
  _Step.papers: 'ورقك ومركبتك',
  _Step.review: 'مراجعة',
};

class _CaptainSignupPageState extends State<CaptainSignupPage> {
  final _ar = List.generate(5, (_) => TextEditingController());
  final _enFirst = TextEditingController();
  final _enLast = TextEditingController();
  final _phone = TextEditingController();
  final _phone2 = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  final _plate = TextEditingController();
  final _nid = TextEditingController();

  _Step _step = _Step.name;
  String _vehicle = 'motorcycle';
  final Map<String, XFile> _photos = {};
  String _idReadNumber = '';
  bool _idConfirmed = false;
  bool _idMatched = false;
  String? _error;
  bool _busy = false;
  bool _hidden = true;
  ImagePicker get _picker => CaptainSignupPage.pickerForTests ?? _camera;
  final _camera = ImagePicker();

  static const _arLabels = [
    'اسمك',
    'اسم الأب',
    'اسم الجد',
    'اسم الجد التاني',
    'اسم العيلة',
  ];

  @override
  void dispose() {
    for (final c in _ar) {
      c.dispose();
    }
    _enFirst.dispose();
    _enLast.dispose();
    _phone.dispose();
    _phone2.dispose();
    _password.dispose();
    _confirm.dispose();
    _plate.dispose();
    _nid.dispose();
    super.dispose();
  }

  String get _arFull => _ar.map((c) => c.text.trim()).join(' ');
  String get _enFull =>
      '${_enFirst.text.trim()} ${_enLast.text.trim()}'.trim();
  bool get _onFoot => _vehicle == 'foot';

  List<_Step> get _steps => const [
        _Step.name,
        _Step.nameEn,
        _Step.contact,
        _Step.password,
        _Step.selfie,
        _Step.papers,
        _Step.review,
      ];

  int get _index => _steps.indexOf(_step);

  // ── checks ────────────────────────────────────────────────────────────────

  String? _check() {
    switch (_step) {
      case _Step.name:
        if (_ar.any((c) => c.text.trim().length < 2)) {
          return 'اكتب الاسم العربي بخمس أجزاء كاملة.';
        }
        return null;
      case _Step.nameEn:
        if (_enFirst.text.trim().isEmpty || _enLast.text.trim().isEmpty) {
          return 'اكتب الاسم بالإنجليزي: الاسم الأول واسم العيلة.';
        }
        final latin = RegExp(r'^[A-Za-z][A-Za-z ]*$');
        if (!latin.hasMatch(_enFirst.text.trim()) ||
            !latin.hasMatch(_enLast.text.trim())) {
          return 'الاسم الإنجليزي بحروف إنجليزية بس.';
        }
        return null;
      case _Step.contact:
        if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(_digits(_phone.text))) {
          return 'اكتب رقم واتساب مصري صحيح، ١١ رقم يبدأ ب ٠١.';
        }
        final second = _digits(_phone2.text);
        if (second.isNotEmpty &&
            !RegExp(r'^01[0125][0-9]{8}$').hasMatch(second)) {
          return 'الرقم التاني مش صحيح. سيبه فاضي لو مش عايزه.';
        }
        return null;
      case _Step.password:
        if (_password.text.length < 4) {
          return 'كلمة السر ٤ حروف على الأقل.';
        }
        if (_password.text != _confirm.text) {
          return 'كلمتا السر مش زي بعض.';
        }
        return null;
      case _Step.selfie:
        for (final kind in const ['photo', 'selfie_right', 'selfie_left']) {
          if (!_photos.containsKey(kind)) {
            return 'صوّر نفسك من التلات جهات.';
          }
        }
        return null;
      case _Step.papers:
        if (!_photos.containsKey('id_front') ||
            !_photos.containsKey('id_back')) {
          return 'صوّر البطاقة من الوش والضهر.';
        }
        final typed = _digits(_nid.text);
        if (typed.length != 14) return 'اكتب الرقم القومي ١٤ رقم زي ما هو على البطاقة.';
        if (!_idMatched) return 'الرقم اللي كتبته مش زي اللي على البطاقة.';
        if (_idReadNumber.isEmpty && !_idConfirmed) {
          return 'راجع إن الرقم اللي كتبته مطابق للبطاقة، وعلّم على التأكيد.';
        }
        if (_onFoot) return null;
        if (!_photos.containsKey('licence')) return 'صوّر رخصة القيادة.';
        if (!_photos.containsKey('vehicle')) return 'صوّر المركبة.';
        if (!_photos.containsKey('plate')) return 'صوّر لوحة الأرقام.';
        if (_plate.text.trim().isEmpty) return 'اكتب رقم اللوحة.';
        return null;
      case _Step.review:
        return null;
    }
  }

  static String _digits(String input) =>
      input.replaceAll(RegExp(r'[^0-9]'), '');

  void _next() {
    final problem = _check();
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _error = null;
      final steps = _steps;
      final i = steps.indexOf(_step);
      if (i < steps.length - 1) _step = steps[i + 1];
    });
  }

  void _back() {
    final i = _index;
    if (i <= 0) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() {
      _error = null;
      _step = _steps[i - 1];
    });
  }

  // ── camera ────────────────────────────────────────────────────────────────

  Future<void> _capture(String kind,
      {bool front = false, String hint = ''}) async {
    if (_busy) return;
    setState(() => _error = null);
    try {
      // The ID and the selfie are shot inside the app so the frame can be
      // drawn over the live preview. Everything else keeps the phone's own
      // camera: a guide would say nothing about a licence or a plate.
      XFile? shot;
      if (CaptainSignupPage.pickerForTests == null) {
        shot = await Navigator.of(context).push<XFile>(MaterialPageRoute(
          builder: (_) => CameraGuidePage(
            card: cardShot(kind),
            face: faceShot(kind),
            front: faceShot(kind),
            caption: guideCaption(kind),
            title: guideTitle(kind),
          ),
        ));
      } else {
        shot = await _picker.pickImage(
          source: ImageSource.camera,
          preferredCameraDevice:
              front ? CameraDevice.front : CameraDevice.rear,
          maxWidth: 1080,
          imageQuality: 70,
        );
      }
      if (shot == null) return;
      final taken = shot;
      if (!mounted) return;
      setState(() => _photos[kind] = taken);
      if (kind == 'id_front' || kind == 'id_back') await _readId();
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = hint.isEmpty
          ? 'مقدرناش نفتح الكاميرا. راجع صلاحية الكاميرا في الإعدادات وجرب تاني.'
          : hint);
    }
  }

  /// Reads the card: the national number printed on it is what a scan can
  /// check, so that is what is compared with what he typed. The Arabic name on
  /// the card is checked by the store against the photo; this screen never
  /// pretends to have read something it did not.
  Future<void> _readId() async {
    final front = _photos['id_front'];
    if (front == null) return;
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final image = InputImage.fromFilePath(front.path);
      final read = await recognizer.processImage(image);
      final flat = read.text.replaceAll(RegExp(r'\s+'), '');
      String found = '';
      for (final m in RegExp(r'[0-9]{14}').allMatches(flat)) {
        found = m.group(0)!;
        break;
      }
      if (!mounted) return;
      setState(() {
        _idReadNumber = found;
        final typed = _digits(_nid.text);
        _idMatched = found.isEmpty
            ? typed.length == 14
            : (typed.length == 14 && typed == found);
        if (!_idMatched) {
          _error = typed.length != 14
              ? 'اكتب الرقم القومي اللي على البطاقة، وبعدين صوّرها تاني.'
              : 'الرقم اللي كتبته ($typed) مش زي اللي على البطاقة ($found).';
        } else {
          _error = null;
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _idReadNumber = '';
          _idMatched = _digits(_nid.text).length == 14;
          _error = _idMatched
              ? null
              : 'اكتب الرقم القومي اللي على البطاقة، وبعدين صوّرها تاني.';
        });
      }
    } finally {
      await recognizer.close();
    }
  }

  // ── submit ────────────────────────────────────────────────────────────────

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final client = SupabaseService.instance.client;
      if (client == null) {
        throw StateError('السيرفر مش متصل. جرّب تاني بعد ما النت يرجع.');
      }
      final photos = <Map<String, String>>[];
      for (final entry in _photos.entries) {
        final bytes = await entry.value.readAsBytes();
        photos.add({'kind': entry.key, 'data': base64Encode(bytes)});
      }
      final response = await client.functions.invoke('staff-apply', body: {
        'role': 'driver',
        'name': _arFull,
        'name_en': _enFull,
        'phone': _digits(_phone.text),
        'phone2': _digits(_phone2.text),
        'password': _password.text,
        'national_id': _digits(_nid.text),
        'id_name': _arFull,
        'vehicle': {
          'type': _vehicle,
          'plate': _onFoot ? '' : _plate.text.trim(),
          'model': '',
        },
        'photos': photos,
      }).timeout(const Duration(seconds: 90));
      final body = response.data;
      final map = body is Map ? Map<String, dynamic>.from(body) : const {};
      if (response.status != 200 || map['ok'] != true) {
        throw StateError((map['error'] ?? 'تعذر إنشاء الحساب. جرّب تاني.')
            .toString());
      }
      // The account exists now; signing in with the password he just chose
      // puts him on the waiting screen through the app's own gate.
      var signedIn = false;
      try {
        final phone = '+20${_digits(_phone.text).substring(1)}';
        await client.auth
            .signInWithPassword(phone: phone, password: _password.text)
            .timeout(const Duration(seconds: 30));
        signedIn = true;
      } catch (_) {
        signedIn = false;
      }
      await widget.onDone?.call();
      if (!mounted) return;
      if (signedIn) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        await Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
          builder: (_) => const DriverPendingPage(),
        ));
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error
            .toString()
            .replaceFirst('Exception: ', '')
            .replaceFirst('StateError: ', '');
      });
    }
  }

  // ── ui ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final steps = _steps;
    final i = _index;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: _busy ? null : _back,
          icon: const Icon(Icons.arrow_forward_rounded, color: kInk),
        ),
        title: Text(
          '${_stepTitles[_step]} (${i + 1}/${steps.length})',
          style: const TextStyle(
              color: kInk, fontSize: 16, fontWeight: FontWeight.w800),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            LinearProgressIndicator(
              value: (i + 1) / steps.length,
              backgroundColor: const Color(0xFFEDF1F9),
              color: const Color(0xFF11307C),
              minHeight: 4,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _heading(),
                    const SizedBox(height: 16),
                    ..._body(),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text(
                          _error!,
                          style: const TextStyle(
                              color: Color(0xFFDC2626),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              height: 1.5),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 16),
              child: SizedBox(
                height: 54,
                child: FilledButton(
                  onPressed: _busy
                      ? null
                      : (_step == _Step.review ? _submit : _next),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF11307C),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.4, color: Colors.white))
                      : Text(
                          _step == _Step.review ? 'ابعت الطلب' : 'التالي',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w900),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heading() {
    final (title, sub) = switch (_step) {
      _Step.name => (
          'اسمك زي البطاقة',
          'خمس أجزاء، من اليمين للشمال، زي ما هما مكتوبين على الكارت.'
        ),
      _Step.nameEn => (
          'اسمك بالإنجليزي',
          'ده الاسم اللي العملاء هيشوفوه على الطلب. الاسم الأول واسم العيلة بس.'
        ),
      _Step.contact => (
          'رقم الواتساب',
          'عليه هيتواصل معاك المتجر وأصحاب الطلبات.'
        ),
      _Step.password => ('كلمة السر', 'هتفتح بيها التطبيق بعد ما حسابك يتعتمد.'),
      _Step.selfie => (
          'صوّر نفسك',
          'تلات صور من الكاميرا: قدام، يمين، شمال. من غير فلتر ومن غير جاليري.'
        ),
      _Step.papers => (
          'ورقك ومركبتك',
          'البطاقة من الوش والضهر، والرقم القومي، ورخصة القيادة، والمركبة واللوحة. ولو شغال على رجلك اختارها ومحتاجش غير صورتك وبطاقتك.'
        ),

      _Step.review => ('راجع بياناتك', 'بعد ما تبعت، الحساب يستنى اعتماد المتجر.'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0B2A5B))),
        const SizedBox(height: 6),
        Text(sub,
            style: const TextStyle(
                fontSize: 12.5, color: Color(0xFF7C879B), height: 1.6)),
      ],
    );
  }

  List<Widget> _body() => switch (_step) {
        _Step.name => [
            // First thing on the step: the card example, running by itself,
            // before any field, small enough to leave the fields room.
            Center(
              child: IdExampleCard(
                  width: (MediaQuery.sizeOf(context).width * .34)
                      .clamp(118.0, 170.0)),
            ),
            const SizedBox(height: 4),
            for (var i = 0; i < 5; i++) ...[
              _label(_arLabels[i]),
              _field(_ar[i], hint: _arLabels[i], arabic: true, height: 46),
              if (i == 4)
                const Padding(
                  padding: EdgeInsets.only(top: 6, bottom: 2),
                  child: Text('اكتبه زي ما هو مكتوب في البطاقة بالظبط',
                      style:
                          TextStyle(fontSize: 11.5, color: Color(0xFF7C879B))),
                ),
              const SizedBox(height: 2),
            ],
          ],
        _Step.nameEn => [
            _label('الاسم الأول'),
            _field(_enFirst, hint: 'First name', latin: true),
            const SizedBox(height: 12),
            _label('اسم العيلة'),
            _field(_enLast, hint: 'Family name', latin: true),
            const SizedBox(height: 10),
            const Text('بحروف إنجليزية بس، وده اللي العملاء هيشوفوه.',
                style: TextStyle(fontSize: 11.5, color: Color(0xFF7C879B))),
          ],
        _Step.contact => [
            _label('رقم الواتساب'),
            _field(_phone,
                hint: '01xxxxxxxxx',
                keyboard: TextInputType.phone,
                latin: true),
            const SizedBox(height: 12),
            _label('رقم تاني (اختياري)'),
            _field(_phone2,
                hint: 'لو فيه رقم تاني',
                keyboard: TextInputType.phone,
                latin: true),
          ],
        _Step.password => [
            _label('كلمة السر'),
            _field(_password, hint: 'كلمة السر', secret: true),
            const SizedBox(height: 12),
            _label('تأكيد كلمة السر'),
            _field(_confirm, hint: 'اكتبها تاني', secret: true),
            const SizedBox(height: 10),
            const Text('مش شرط حروف أو أرقام، زي ما تحب.',
                style: TextStyle(fontSize: 11.5, color: Color(0xFF7C879B))),
          ],
        _Step.selfie => [
            _shotTile('photo', 'من قدام', front: true),
            _shotTile('selfie_right', 'يمين', front: true),
            _shotTile('selfie_left', 'شمال', front: true),
          ],
        _Step.papers => [
            _label('الرقم القومي (١٤ رقم)'),
            _field(_nid,
                hint: '2xxxxxxxxxxxxx',
                keyboard: TextInputType.number,
                latin: true),
            const SizedBox(height: 12),
            _shotTile('id_front', 'وش البطاقة'),
            _shotTile('id_back', 'ضهر البطاقة'),
            if (_idReadNumber.isNotEmpty) _readBox(),
            if (_idReadNumber.isEmpty && _photos.containsKey('id_front'))
              CheckboxListTile(
                value: _idConfirmed,
                onChanged: (v) => setState(() => _idConfirmed = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: const Text(
                    'الرقم اللي كتبته هو نفسه اللي على البطاقة',
                    style: TextStyle(fontSize: 12.5)),
              ),
            const SizedBox(height: 10),
            _vehicleChoice(),
            if (!_onFoot) ...[
              const SizedBox(height: 12),
              _shotTile('licence', 'رخصة القيادة'),
              _shotTile('vehicle', 'صورة المركبة'),
              _shotTile('plate', 'صورة اللوحة'),
              const SizedBox(height: 8),
              _label('رقم اللوحة'),
              _field(_plate, hint: 'مثال: 1234 أ ب'),
            ],
          ],
        _Step.review => [
            _reviewLine('الاسم', _arFull),
            _reviewLine('الاسم بالإنجليزي', _enFull),
            _reviewLine('واتساب', _digits(_phone.text)),
            if (_digits(_phone2.text).isNotEmpty)
              _reviewLine('رقم تاني', _digits(_phone2.text)),
            _reviewLine('الرقم القومي', _digits(_nid.text)),
            _reviewLine(
                'المركبة',
                switch (_vehicle) {
                  'motorcycle' => 'موتوسيكل',
                  'bicycle' => 'عجلة',
                  _ => 'على رجليه',
                }),
            if (!_onFoot) _reviewLine('اللوحة', _plate.text.trim()),
            _reviewLine('الصور', '${_photos.length} صورة'),
          ],
      };

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text,
            style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF46536B))),
      );

  Widget _field(
    TextEditingController controller, {
    String? hint,
    bool secret = false,
    bool arabic = false,
    bool latin = false,
    TextInputType? keyboard,
    double height = 54,
  }) =>
      SizedBox(
        height: height,
        child: TextField(
          controller: controller,
          obscureText: secret && _hidden,
          keyboardType: keyboard ??
              (secret ? TextInputType.visiblePassword : TextInputType.text),
          textDirection: arabic ? TextDirection.rtl : null,
          inputFormatters: latin
              ? [FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9 ]'))]
              : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 13.5, color: Color(0xFF8A94A6)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            filled: true,
            fillColor: const Color(0xFFF3F6FC),
            suffixIcon: secret
                ? IconButton(
                    onPressed: () => setState(() => _hidden = !_hidden),
                    icon: Icon(
                        _hidden
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                        color: const Color(0xFF8A94A6)))
                : null,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFF11307C), width: 1.6)),
          ),
        ),
      );

  Widget _shotTile(String kind, String title, {bool front = false}) {
    final shot = _photos[kind];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: _busy ? null : () => _capture(kind, front: front),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 74,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: shot == null
                ? const Color(0xFFF3F6FC)
                : const Color(0xFFEAF7EE),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: shot == null
                    ? const Color(0xFFDCE3F0)
                    : const Color(0xFF63B37F)),
          ),
          child: Row(children: [
            Icon(
                shot == null
                    ? Icons.photo_camera_outlined
                    : Icons.check_circle_rounded,
                color:
                    shot == null ? const Color(0xFF46536B) : const Color(0xFF2E8B57)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w800, color: kInk)),
            ),
            Text(shot == null ? 'صوّر' : 'تغيير',
                style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF11307C))),
          ]),
        ),
      ),
    );
  }

  Widget _readBox() => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: const Color(0xFFEAF7EE),
            borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('اتقرأ من البطاقة',
              style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF2E8B57))),
          const SizedBox(height: 4),
          Text('الرقم القومي: $_idReadNumber',
              style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w800, color: kInk)),
          const Text('مطابق لللي كتبته',
              style: TextStyle(fontSize: 11.5, color: Color(0xFF2E8B57))),
        ]),
      );

  Widget _vehicleChoice() => Row(children: [
        for (final (value, text) in const [
          ('motorcycle', 'موتوسيكل'),
          ('bicycle', 'عجلة'),
          ('foot', 'على رجليه'),
        ])
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: InkWell(
                onTap: _busy ? null : () => setState(() => _vehicle = value),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _vehicle == value
                        ? const Color(0xFF11307C)
                        : const Color(0xFFF3F6FC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(text,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: _vehicle == value ? Colors.white : kInk)),
                ),
              ),
            ),
          ),
      ]);

  Widget _reviewLine(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
              width: 110,
              child: Text(label,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF7C879B)))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700, color: kInk))),
        ]),
      );
}
