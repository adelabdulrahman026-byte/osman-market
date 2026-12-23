import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import '../core/theme.dart';
import '../widgets/ui.dart';

/// Why this screen exists: a location share only keeps running after the driver
/// leaves the app if the phone lets it, and every manufacturer hides that switch
/// somewhere else. The steps below are the ones for the phone in his hand, and
/// the buttons open that phone's own screen where Android allows it.
///
/// What it will not do is promise something the app cannot deliver: if the phone
/// kills the app, the customer stops seeing him move, and nothing inside a dead
/// process can prevent that. The screen says so in the same breath as the steps.
class PowerSettingsPage extends StatefulWidget {
  const PowerSettingsPage({super.key});

  @override
  State<PowerSettingsPage> createState() => _PowerSettingsPageState();
}

class _PowerSettingsPageState extends State<PowerSettingsPage> {
  static const _channel = MethodChannel('osman/power');

  String _brand = '';
  String _model = '';
  bool _batteryExempt = false;
  bool _notifications = false;
  bool _gps = false;
  bool _canAutoStart = false;
  bool _checked = false;
  bool _returned = false;
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () {
      if (_checked) {
        setState(() => _returned = true);
        _refresh();
      }
    });
    _loadBrand().then((_) => _refresh());
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  Future<void> _loadBrand() async {
    try {
      final info = await _channel.invokeMapMethod<String, dynamic>('info');
      if (!mounted) return;
      setState(() {
        _brand = (info?['manufacturer'] ?? '').toString().toLowerCase();
        _model = (info?['model'] ?? '').toString();
        _canAutoStart = _stepsFor(_brand) != null;
      });
    } catch (_) {
      // Not Android, or the channel is missing: the generic steps still show.
    }
  }

  Future<void> _refresh() async {
    var gps = false;
    var notifications = false;
    var exempt = false;
    try {
      gps = await Geolocator.isLocationServiceEnabled();
    } catch (_) {}
    try {
      final s = await FirebaseMessaging.instance.getNotificationSettings();
      notifications = s.authorizationStatus == AuthorizationStatus.authorized ||
          s.authorizationStatus == AuthorizationStatus.provisional;
    } catch (_) {}
    try {
      exempt = await _channel.invokeMethod<bool>('batteryExempt') ?? false;
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _gps = gps;
      _notifications = notifications;
      _batteryExempt = exempt;
      _checked = true;
    });
  }

  Future<void> _open(String method) async {
    try {
      await _channel.invokeMethod<bool>(method);
    } catch (_) {}
  }

  /// The steps for this phone, or null when we do not know them for certain.
  /// Null means the screen says so rather than inventing a menu that is not there.
  String? _stepsFor(String brand) {
    if (brand.contains('xiaomi') ||
        brand.contains('redmi') ||
        brand.contains('poco')) {
      return '١. الإعدادات ← التطبيقات ← إدارة التطبيقات ← عثمان ماركت.\n'
          '٢. فعّل «التشغيل التلقائي».\n'
          '٣. من «توفير البطارية» اختار «بدون قيود».';
    }
    if (brand.contains('oppo') ||
        brand.contains('realme') ||
        brand.contains('oneplus')) {
      return '١. الإعدادات ← التطبيقات ← عثمان ماركت.\n'
          '٢. فعّل «التشغيل التلقائي» (Auto launch).\n'
          '٣. فعّل «النشاط في الخلفية» (Background activity).';
    }
    if (brand.contains('samsung')) {
      return '١. الإعدادات ← العناية بالبطارية ← البطارية ← حدود استخدام الخلفية.\n'
          '٢. شيل «عثمان ماركت» من «التطبيقات النايمة».\n'
          '٣. ارجع وشيل «تحسين البطارية» للتطبيق من نفس الشاشة.';
    }
    if (brand.contains('vivo') || brand.contains('iqoo')) {
      return '١. iManager ← إدارة التطبيقات ← التشغيل التلقائي.\n'
          '٢. فعّل «عثمان ماركت».\n'
          '٣. من «النشاط في الخلفية» اختار «مسموح».';
    }
    if (brand.contains('huawei') || brand.contains('honor')) {
      return '١. الإعدادات ← البطارية ← تشغيل التطبيقات.\n'
          '٢. اختار «إدارة يدوية» لعثمان ماركت.\n'
          '٣. فعّل التلاتة: التشغيل التلقائي، التشغيل الثانوي، التشغيل في الخلفية.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final steps = _stepsFor(_brand);
    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kBlueDeep,
        foregroundColor: Colors.white,
        title: const Text('استمرار المشاركة في الخلفية',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: Colors.white)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_returned && _checked)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                color: (_batteryExempt && _notifications && _gps)
                    ? kMint.withValues(alpha: .1)
                    : kAmber.withValues(alpha: .12),
                child: Text(
                  (_batteryExempt && _notifications && _gps)
                      ? 'تمام، الإعدادات اتظبطت. مشاركة الموقع هتستمر لو خرجت من التطبيق.'
                      : 'لسه فيه إعداد محتاج تفعيله — شوف الحالة تحت.',
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w800, color: kInk),
                ),
              ),
            ),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('حالة المشاركة دلوقتي',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: kInk)),
                const SizedBox(height: 10),
                _statusRow('الموقع مفتوح على الموبايل', _gps),
                _statusRow('إشعار «توصيل نشط» مسموح', _notifications),
                _statusRow('البطارية مش بتوقف التطبيق', _batteryExempt),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _model.isEmpty ? 'خطوات الموبايل بتاعك' : 'خطوات $_model',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w900, color: kInk),
                ),
                const SizedBox(height: 8),
                Text(
                  steps ??
                      'إحنا مش متأكدين من المسار بالظبط على الموبايل ده، ومش هنألف '
                          'خطوات مش موجودة. جرّب: الإعدادات ← التطبيقات ← عثمان ماركت، '
                          'وفعّل أي حاجة اسمها «تشغيل تلقائي» أو «بدون قيود على البطارية».',
                  style:
                      const TextStyle(fontSize: 12.5, height: 1.7, color: kInk),
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: 'افتح إعدادات البطارية',
                  height: 42,
                  onTap: () => _open('openBattery'),
                ),
                if (steps != null) ...[
                  const SizedBox(height: 8),
                  PrimaryButton(
                    label: 'افتح إعدادات التشغيل التلقائي',
                    height: 42,
                    gradient: kBlueGradient,
                    onTap: () => _open('openAutoStart'),
                  ),
                ],
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _refresh,
                  child: const Text('راجع الحالة تاني'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            color: kAmber.withValues(alpha: .1),
            child: const Text(
              'خد بالك: لو الموبايل قفل التطبيق أو قفلته إنت، العميل مش هيشوفك بتتحرك. '
              'التطبيق مش قادر يمنع ده من جوه تطبيق مقفول، وعشان كده الإعدادات دي مهمة.',
              style: TextStyle(fontSize: 12.5, height: 1.7, color: kInk),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusRow(String label, bool ok) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Icon(ok ? Icons.check_circle : Icons.error_outline,
                size: 18, color: ok ? kMint : kAmber),
            const SizedBox(width: 8),
            Expanded(
              child: Text(label,
                  style: const TextStyle(fontSize: 12.5, color: kInk)),
            ),
          ],
        ),
      );
}
