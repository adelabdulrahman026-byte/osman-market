import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../core/config.dart';
import '../core/theme.dart';
import '../state/app_state.dart';

/// Makes sure the phone's location is on when the app opens.
///
/// Othman Market prices delivery by zone, so opening the app with location
/// switched off leaves the customer with the wrong zone (or none). Instead of
/// waiting for the customer to notice, we ask in the app's own words, send them
/// straight to the right settings screen and re-run the zone lookup afterwards.
/// Checked once per app run: the customer should not be asked again on every
/// screen rebuild.
bool _checkedThisRun = false;

Future<void> ensureLocationOn(BuildContext context, AppState state) async {
  // Demo builds have no GPS and no zone backend, and guests pick their area by
  // hand, so neither is worth a prompt.
  if (AppConfig.isDemo) return;
  if (_checkedThisRun) return;
  if (state.profile == null) return;
  _checkedThisRun = true;
  try {
    final serviceOn = await Geolocator.isLocationServiceEnabled();
    if (!serviceOn) {
      if (!context.mounted) return;
      final go = await _ask(
        context,
        title: 'فعّل الموقع علشان نوصلك',
        body: 'بنعرف منطقتك من الموقع وبنحسب التوصيل والزون على أساسها. '
            'الموقع مقفول على الموبايل دلوقتي.',
        action: 'افتح إعدادات الموقع',
      );
      if (go == true) {
        await Geolocator.openLocationSettings();
        if (context.mounted) await state.detectZone(silent: true);
      }
      return;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      if (!context.mounted) return;
      final go = await _ask(
        context,
        title: 'إذن الموقع متقفل',
        body: 'من غير إذن الموقع مش هنعرف نظبط الزون ولا نحسب التوصيل. '
            'تقدر تفتحه من إعدادات التطبيق في أي وقت.',
        action: 'افتح الإعدادات',
      );
      if (go == true) await Geolocator.openAppSettings();
      return;
    }
    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      await state.detectZone(silent: true);
    }
  } catch (_) {
    // Location is best effort at boot: the zone banner still lets the
    // customer pick their area by hand.
  }
}

Future<bool?> _ask(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(
        title,
        style: const TextStyle(
          color: kInk,
          fontSize: 16,
          fontWeight: FontWeight.w900,
        ),
      ),
      content: Text(
        body,
        style: const TextStyle(color: kInkSoft, fontSize: 13, height: 1.7),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('بعدين'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(action),
        ),
      ],
    ),
  );
}
