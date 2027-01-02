import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// The speed and brake nudge's own sound, one line to swap.
///
/// The name must match a file in android/app/src/main/res/raw/ with no
/// extension. A missing file falls back to the system default sound, so the
/// placeholder is safe until he picks one.
///
/// Android keeps a channel's first sound forever, so a new file also needs a
/// new [kNudgeChannelId]: change both together.
const String kNudgeSound = 'delivery_nudge_12_triple_tick';

/// The new-order sound for the delivery app, same rule: one line to swap, and
/// a new channel id with it, because Android keeps a channel's first sound.
const String kOrderSound = 'delivery_alert_8_soft_triple_beep';

/// The shop's nudge about a pending substitution offer: the same ringing loop
/// the customer app already ships, on its own channel.
const String kRingingChannelId = 'osman_ringing_v1';

/// The ringing channel that plays the phone's own ringtone.
///
/// A channel's sound is fixed the moment it is created, so borrowing the
/// device ringtone needs a channel of its own rather than a change to v1: v1
/// carries the siren and stays where it is. `content://settings/system/ringtone`
/// is the system's default ringtone, which is what people mean when they say
/// "make it sound like a phone ringing" - it is their phone ringing.
const String kRingingChannelIdV2 = 'osman_ringing_v2';
const String kDeviceRingtoneUri = 'content://settings/system/ringtone';
const String kRingingSound = 'alert_loop';
const String kOrderChannelId = 'osman_delivery_orders_v2';
const String kNudgeChannelId = 'osman_nudge_v2';

/// The merchant's customer-message sound: the double ding he picked on
/// 24 December, kept as its own raw file and its own channel.
///
/// Its own channel is not a detail. Android freezes the sound of a channel id
/// at the moment it is created, so a message sound put on the orders channel
/// would either never play or permanently replace the order marimba. A new
/// sound means a new channel id, the same rule the nudge follows.
const String kMerchantMessageSound = 'merchant_message_5_double_ding';

/// «اتضافتلك نقاط»: the customer's points sound, and the channel that carries
/// it. Android keeps the sound a channel id was first created with, so the id
/// names the sound and a new sound needs a new id.
const String kPointsSoundChannelId = 'osman_customer_points_v1';
const String kPointsSound = 'points_award';
const String kMerchantMessageChannelId = 'osman_merchant_messages_v1';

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

  /// Test seam: records every alert this service is asked to post, even when
  /// the platform plugin is not initialised (as in widget tests).
  @visibleForTesting
  static void Function(int id, String title, String body)? debugRecorder;

  /// Called when the customer taps a notification, with the data block the
  /// payload carried. The app decides where that goes.
  static void Function(Map<String, dynamic> data)? onOpen;

  /// The data block inside a notification payload: a JSON object of the push's
  /// own data, or a bare order id from an older notification.
  static Map<String, dynamic>? dataFromPayload(String? payload) {
    final raw = payload?.trim() ?? '';
    if (raw.isEmpty) return null;
    if (raw.startsWith('{')) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {
        // Not JSON after all: fall through and treat it as an id.
      }
    }
    return {'type': 'order', 'order_id': raw};
  }

  /// Which app this is: customer, merchant or delivery. Each variant gets its
  /// own channel ids so two apps on one phone never share a channel, and the
  /// sound that plays is the one that variant needs.
  String _variant = 'customer';

  Future<void> init({String appVariant = 'customer'}) async {
    _variant = appVariant;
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
        onDidReceiveNotificationResponse: (response) {
          final data = dataFromPayload(response.payload);
          if (data != null) onOpen?.call(data);
        },
      );
      _initialized = true;
      await _createChannels();
      await _requestPermissions();
      // A tap that launched the app arrives here, not through the callback.
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        final data = dataFromPayload(launch?.notificationResponse?.payload);
        if (data != null) onOpen?.call(data);
      }
    } catch (error) {
      debugPrint('Local notifications unavailable: $error');
      _initialized = false;
    }
  }

  /// Channels have to exist before a push arrives: a remote notification that
  /// names a channel the app never created lands on Android's fallback channel
  /// with the default sound, which is why a backgrounded alert used to arrive
  /// silently. Create this variant's channels at start.
  ///
  /// Ids are settled with the merchant side:
  ///   customer: osman_updates, osman_customer_chime_v2
  ///   merchant: osman_alerts_v4, osman_safety_v1
  ///   delivery: osman_delivery_orders_v2, osman_nudge_v2
  /// Android keeps the first sound a channel id is created with, so a new sound
  /// needs a new id, never an edit.
  Future<void> _createChannels() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android == null) return;
      for (final channel in _channelsFor(_variant)) {
        await android.createNotificationChannel(channel);
      }
    } catch (error) {
      debugPrint('Creating notification channels failed: $error');
    }
  }

  List<AndroidNotificationChannel> _channelsFor(String variant) {
    switch (variant) {
      case 'merchant':
        return const [
          AndroidNotificationChannel(
            'osman_alerts_v4',
            'طلبات المتجر',
            description: 'طلب جديد وصوت الطلبات',
            importance: Importance.max,
            sound: RawResourceAndroidNotificationSound('marimba'),
          ),
          AndroidNotificationChannel(
            'osman_safety_v1',
            'تنبيه سلامة الكابتن',
            description: 'صافرة تنبيه لما كابتن يبعت إنه في خطر',
            importance: Importance.max,
            sound: RawResourceAndroidNotificationSound('safety_alert'),
          ),
          // Customer messages: its own sound, never the order marimba and
          // never the safety siren.
          AndroidNotificationChannel(
            kMerchantMessageChannelId,
            'رسائل العملاء',
            description: 'رسالة جديدة من عميل',
            importance: Importance.high,
            sound: RawResourceAndroidNotificationSound(kMerchantMessageSound),
          ),
        ];
      case 'delivery':
        return const [
          AndroidNotificationChannel(
            kOrderChannelId,
            'طلبات التوصيل',
            description: 'طلب جديد جاهز للاستلام',
            importance: Importance.max,
            sound: RawResourceAndroidNotificationSound(kOrderSound),
          ),
          // The nudge has its own channel so its sound can be swapped without
          // touching the order sound. Default importance plays the sound
          // without a heads-up, because the in-app card is the visual.
          AndroidNotificationChannel(
            kNudgeChannelId,
            'تنبيهات السلامة',
            description: 'تنبيه سرعة أو فرملة أثناء التوصيل',
            importance: Importance.defaultImportance,
            sound: RawResourceAndroidNotificationSound(kNudgeSound),
          ),
        ];
      default:
        return [
          const AndroidNotificationChannel(
            'osman_updates',
            'تحديثات عثمان ماركت',
            description: 'تحديثات الطلبات والعروض والزون',
            importance: Importance.max,
          ),
          AndroidNotificationChannel(
            'osman_customer_chime_v2',
            'تنبيهات طلباتك',
            description: 'تأكيد الطلب وتحديثات الدفع والتبديل',
            importance: Importance.high,
            sound: RawResourceAndroidNotificationSound('order_confirmed'),
          ),
          // Points at the counter: its own channel so the shop's sound for it
          // can change without touching the order chime or the updates.
          AndroidNotificationChannel(
            kPointsSoundChannelId,
            'نقاط عثمان ماركت',
            description: 'لما المحل يضيفلك نقاط على كارتك',
            importance: Importance.high,
            sound: RawResourceAndroidNotificationSound(kPointsSound),
          ),
          // The shop nudging the customer about a pending substitution offer.
          // Its own channel so its ringing sound can change without touching
          // any other notification, and max importance so it can take the
          // screen when the customer has allowed full-screen notifications.
          // The nudge rings with the phone's own ringtone. Vibration is set
          // on the channel as well as on the notification, so a phone whose
          // ringtone is silent still shakes instead of arriving unnoticed.
          AndroidNotificationChannel(
            kRingingChannelIdV2,
            'البديل مستني ردك',
            description: 'المتجر بينبهك إن فيه بديل مستني ردك',
            importance: Importance.max,
            sound: UriAndroidNotificationSound(kDeviceRingtoneUri),
            enableVibration: true,
            vibrationPattern: Int64List.fromList(const <int>[0, 900, 400, 900, 400, 900]),
          ),
        ];
    }
  }

  /// The channel this variant uses for ordinary updates.
  String get _updatesChannel => switch (_variant) {
        'merchant' => 'osman_alerts_v4',
        'delivery' => kOrderChannelId,
        _ => 'osman_updates',
      };

  /// The channel this variant uses for its louder alert.
  ///
  /// The merchant rings new orders and low stock on the order channel, whose
  /// sound is the marimba; osman_safety_v1 stays the captain-safety siren that
  /// the server names when it pushes a driver's emergency, so a routine order
  /// never plays the siren.
  String get _alertChannel => switch (_variant) {
        'merchant' => 'osman_alerts_v4',
        'delivery' => kOrderChannelId,
        _ => 'osman_updates',
      };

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

  /// A notification with no sound and no vibration: it lands in the
  /// notification list and waits to be read. Only a new order rings.
  Future<void> showSilent({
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
          android: const AndroidNotificationDetails(
            // Its own channel: Android keeps the first sound a channel is
            // created with, so a silent channel has to be a separate one.
            'osman_silent_v1',
            'تنبيهات من غير صوت',
            channelDescription: 'تنبيهات المخزون والتحديثات — بدون صوت',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            icon: '@mipmap/ic_launcher',
            color: Color(0xFF1F5EFF),
            playSound: false,
            enableVibration: false,
            onlyAlertOnce: true,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: false,
          ),
        ),
        payload: payload,
      );
    } catch (error) {
      debugPrint('Show silent notification failed: $error');
    }
  }

  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,

    /// A push may name its own channel; otherwise this variant's channel wins.
    String? channelId,
    String? channelName,
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.show(
        id,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            channelId ?? _updatesChannel,
            channelName ?? 'تحديثات عثمان ماركت',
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

  /// The channel a push named in its payload, when this variant created it.
  AndroidNotificationChannel? _channelById(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final channel in _channelsFor(_variant)) {
      if (channel.id == id) return channel;
    }
    return null;
  }

  /// Mirror of an incoming push while the app is open.
  ///
  /// Backgrounded or killed, Android's own tray shows a push on the channel the
  /// payload names (`android.notification.channel_id`), so a driver's safety
  /// alert rings the siren. In the foreground the app builds the notification
  /// itself, and it used to land on the ordinary updates channel: a safety
  /// alert then rang the order sound. This takes the payload's channel, when
  /// this variant created it, and only falls back to the updates channel for an
  /// id the app does not know.
  Future<void> showPush({
    required int id,
    required String title,
    required String body,
    String? channelId,
    String? payload,
  }) async {
    if (!_initialized) return;
    final named = _channelById(channelId);
    try {
      await _plugin.show(
        id,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            named?.id ?? _updatesChannel,
            named?.name ?? 'تحديثات عثمان ماركت',
            channelDescription:
                named?.description ?? 'تحديثات الطلبات والعروض والزون',
            importance: named?.importance ?? Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            color: const Color(0xFF1F5EFF),
            sound: named?.sound,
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
      debugPrint('Show push notification failed: $error');
    }
  }

  /// The shop nudging the customer again about a pending substitution offer.
  ///
  /// It is a full-screen intent: on a phone that has allowed it, this takes the
  /// screen and looks like an incoming call, which is the point, because a
  /// customer who ignored the offer push is not reading a banner. It carries no
  /// answer and no decline action: the offer is answered in the chat, where the
  /// alternative and its price are in front of them.
  ///
  /// Where the phone does not allow a full-screen intent (Android 14 restricts
  /// it to calling and alarm apps, so most installs will need the customer to
  /// switch on "full-screen notifications"), the same notification is still a
  /// loud heads-up with the ringing sound. On iOS a ringing screen cannot be
  /// faked at all, so this is a time-sensitive alert and nothing more.
  Future<void> showRinging({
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
            kRingingChannelIdV2,
            'البديل مستني ردك',
            channelDescription: 'المتجر بينبهك إن فيه بديل مستني ردك',
            importance: Importance.max,
            priority: Priority.max,
            icon: '@mipmap/ic_launcher',
            color: const Color(0xFF1F5EFF),
            // The phone's own ringtone, not a bundled tone: the channel above
            // sets it, and this keeps a fresh install on the same sound.
            sound: const UriAndroidNotificationSound(kDeviceRingtoneUri),
            fullScreenIntent: true,
            category: AndroidNotificationCategory.call,
            // It stays until it is dealt with, and it never disappears by
            // itself into the shade as if nothing happened.
            ongoing: true,
            autoCancel: false,
            enableVibration: true,
            vibrationPattern:
                Int64List.fromList(const <int>[0, 900, 400, 900, 400, 900]),
            // A ringing screen that never ends is a trap: after a minute it
            // steps down to an ordinary notification in the shade.
            timeoutAfter: 60000,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentSound: true,
            presentBadge: true,
            interruptionLevel: InterruptionLevel.timeSensitive,
          ),
        ),
        payload: payload,
      );
    } catch (error) {
      debugPrint('Show ringing nudge failed: $error');
    }
  }

  /// Loud alert: a new order for the market, a payment/substitution event
  /// for the customer. Uses a dedicated channel whose sound is the bundled
  /// chime loop (android/res/raw/alert_loop.wav); FLAG_INSISTENT keeps it
  /// ringing until the user interacts with the notification.
  /// Loud alert: a new order for the market, a low-stock warning, a delivery
  /// job. Uses a dedicated channel whose sound is the bundled marimba run
  /// (android/res/raw/order_alert.wav, 1.3 s, peak -0.35 dBFS, RMS -10.8
  /// dBFS), plays it on the alarm stream so it is loud even when the phone is
  /// on vibrate, and FLAG_INSISTENT keeps it ringing until the user interacts
  /// with it. The channel id carries a version because Android freezes a
  /// channel's sound at creation: a new id is the only way to change it on
  /// phones that already installed the app. v4 is the marimba; v3 was created
  /// on phones that installed a build whose res/raw had no order_alert.wav, so
  /// those phones keep a silent channel until the id changes.
  Future<void> showAlert({
    required int id,
    required String title,
    required String body,
    String? payload,
    bool soft = false,
  }) async {
    debugRecorder?.call(id, title, body);
    if (!_initialized) return;
    try {
      await _plugin.show(
        id,
        title,
        body,
        NotificationDetails(
          android: soft
              ? AndroidNotificationDetails(
                  // One short soft chime, no looping.
                  _variant == 'customer'
                      ? 'osman_customer_chime_v2'
                      : _updatesChannel,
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
                  _alertChannel,
                  'تنبيهات عثمان ماركت المهمة',
                  channelDescription:
                      'طلبات جديدة وأحداث دفع وتبديل — بصوت متكرر',
                  importance: Importance.max,
                  priority: Priority.high,
                  icon: '@mipmap/ic_launcher',
                  color: const Color(0xFF1F5EFF),
                  sound:
                      const RawResourceAndroidNotificationSound('order_alert'),
                  // Alarm stream: loud on the phone speaker and still audible when
                  // the ringer is on vibrate, which a shop taking orders needs.
                  audioAttributesUsage: AudioAttributesUsage.alarm,
                  enableVibration: true,
                  vibrationPattern: Int64List.fromList([0, 500, 180, 500]),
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

  /// A customer message for the merchant, on its own channel and its own
  /// sound. High importance so it heads up, but nothing like the order alert:
  /// no alarm stream, no looping, one short double ding.
  Future<void> showMerchantMessage({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    debugRecorder?.call(id, title, body);
    if (!_initialized) return;
    try {
      await _plugin.show(
        id,
        title,
        body,
        NotificationDetails(
          android: const AndroidNotificationDetails(
            kMerchantMessageChannelId,
            'رسائل العملاء',
            channelDescription: 'رسالة جديدة من عميل',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            color: Color(0xFF1F5EFF),
            sound:
                RawResourceAndroidNotificationSound(kMerchantMessageSound),
            enableVibration: true,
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
      debugPrint('Show merchant message notification failed: $error');
    }
  }

  /// Driver safety alert: its own channel and its own sound.
  ///
  /// Deliberately not the orders channel. Android freezes a channel's sound at
  /// creation, so the siren and the new-order marimba would fight over one
  /// sound forever if they shared an id. High importance and the alarm stream
  /// so it heads up and sounds even while the merchant is in the app.
  Future<void> showSafetyAlert({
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
            'osman_safety_v1',
            'تنبيهات سلامة الكباتن',
            channelDescription: 'ارتطام أو وقفة طويلة من غير رد — صوت تحذير',
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            color: const Color(0xFFFF5470),
            sound: const RawResourceAndroidNotificationSound('safety_alert'),
            audioAttributesUsage: AudioAttributesUsage.alarm,
            enableVibration: true,
            vibrationPattern: Int64List.fromList([0, 400, 150, 400]),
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
      debugPrint('Show safety alert failed: $error');
    }
  }

  /// Integration point for FCM / OneSignal.
  ///
  /// ```dart
  /// final token = await FirebaseMessaging.instance.getToken();
  /// await Supabase.instance.client.from('profiles')
  ///     .update({'push_token': token}).eq('id', userId);
  /// ```
  int _nudgeId = 7001;

  /// The sound half of the speed and brake nudge.
  ///
  /// The card on screen is the visual; this exists so the nudge can be heard,
  /// on its own channel, without a second heads-up banner competing with it.
  /// It clears itself after [seconds] so nothing is left in the shade.
  Future<void> showNudge({
    required String title,
    required String body,
    int seconds = 6,
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.show(
        _nudgeId,
        title,
        body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            kNudgeChannelId,
            'تنبيهات السلامة',
            channelDescription: 'تنبيه سرعة أو فرملة أثناء التوصيل',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
            playSound: true,
            sound: const RawResourceAndroidNotificationSound(kNudgeSound),
            timeoutAfter: seconds * 1000,
            autoCancel: true,
            ongoing: false,
          ),
        ),
      );
      _nudgeId = _nudgeId >= 7009 ? 7001 : _nudgeId + 1;
    } catch (error) {
      debugPrint('Nudge sound failed: $error');
    }
  }

  Future<void> cancelAlert(int id) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id);
    } catch (error) {
      debugPrint('Cancel alert failed: $error');
    }
  }

  /// Clear everything this app posted. Used when the merchant app starts, so
  /// a looping alert left over from a previous run cannot keep sounding.
  Future<void> cancelAll() async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (error) {
      debugPrint('Cancel all notifications failed: $error');
    }
  }

  Future<String?> registerPushToken() async => null;
}
