import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// System notifications (shown outside the app UI) + the hook for remote push.
///
/// * In-app notifications are stored by `AppState` and rendered in the
///   notifications screen and as banners.
/// * System/local notifications are shown through this service.
/// * Remote push: `registerPushToken()` is the single integration point. Plug
///   FCM/OneSignal there, store the token in `profiles.push_token`, and let the
///   `notifications` table trigger send the push. Nothing else in the app
///   needs to change.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (kIsWeb || _initialized) return;
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwin = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      await _plugin.initialize(
        const InitializationSettings(
          android: android,
          iOS: darwin,
          macOS: darwin,
        ),
      );
      _initialized = true;
      await _requestPermissions();
    } catch (error) {
      debugPrint('Local notifications unavailable: $error');
      _initialized = false;
    }
  }

  Future<void> _requestPermissions() async {
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      }
    } catch (error) {
      debugPrint('Notification permission request failed: $error');
    }
  }

  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.show(
        id,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'osman_updates',
            'تحديثات عثمان ماركت',
            channelDescription: 'تحديثات الطلبات والعروض والزون',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            color: const Color(0xFF1F5EFF),
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: payload,
      );
    } catch (error) {
      debugPrint('Show notification failed: $error');
    }
  }

  /// Loud alert: a new order for the market, a payment/substitution event
  /// for the customer. Uses a dedicated channel whose sound is the bundled
  /// chime loop (android/res/raw/alert_loop.wav); FLAG_INSISTENT keeps it
  /// ringing until the user interacts with the notification.
  Future<void> showAlert({
    required int id,
    required String title,
    required String body,
    String? payload,
    bool soft = false,
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.show(
        id,
        title,
        body,
        NotificationDetails(
          android: soft
              ? AndroidNotificationDetails(
                  // Customer app: one short soft chime, no looping. New channel
                  // id because Android keeps the first sound of a channel.
                  'osman_customer_chime_v2',
                  'تنبيهات طلباتك',
                  channelDescription: 'تأكيد الطلب وتحديثات الدفع والتبديل',
                  importance: Importance.high,
                  priority: Priority.high,
                  icon: '@mipmap/ic_launcher',
                  color: const Color(0xFF1F5EFF),
                  sound: const RawResourceAndroidNotificationSound(
                      'order_confirmed'),
                )
              : AndroidNotificationDetails(
            'osman_alerts',
            'تنبيهات عثمان ماركت المهمة',
            channelDescription: 'طلبات جديدة وأحداث دفع وتبديل — بصوت متكرر',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            color: const Color(0xFF1F5EFF),
            sound: const RawResourceAndroidNotificationSound('alert_loop'),
            additionalFlags: Int32List.fromList([
              4, // FLAG_INSISTENT — loop the sound until dismissed
            ]),
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: payload,
      );
    } catch (error) {
      debugPrint('Show alert notification failed: $error');
    }
  }

  /// Integration point for FCM / OneSignal.
  ///
  /// ```dart
  /// final token = await FirebaseMessaging.instance.getToken();
  /// await Supabase.instance.client.from('profiles')
  ///     .update({'push_token': token}).eq('id', userId);
  /// ```
  Future<void> cancelAlert(int id) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id);
    } catch (error) {
      debugPrint('Cancel alert failed: $error');
    }
  }

  Future<String?> registerPushToken() async => null;
}
