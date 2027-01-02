import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import 'driver_score_card.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FileOptions;

import 'driver_approval.dart';
import '../core/config.dart';
import '../core/format.dart';
import '../models.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/push_service.dart';
import '../services/order_tracking_service.dart';
import '../services/storage_service.dart';
import '../services/supabase_service.dart';
import 'safety/safety_service.dart';
import 'safety/speed_nudge.dart';

/// Auth helpers for the delivery app.
class DeliveryAuth {
  DeliveryAuth._();

  static final instance = DeliveryAuth._();

  /// Mark the signed-in user as a driver. Returns an error message or null.
  Future<String?> setMe({String? name, String? inviteCode}) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return null;
    final result = await supabase.invoke('delivery/set-me', {
      if (name != null && name.isNotEmpty) 'name': name,
      if (inviteCode != null && inviteCode.isNotEmpty)
        'invite_code': inviteCode,
    });
    if (result?['ok'] == true) return null;
    return result?['error']?.toString() ??
        'مقدرناش نفعّل حساب الكابتن: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
  }

  Future<String> verifyOtp({
    required String phone,
    required String code,
  }) async {
    final result = await AuthService.instance.verifyOtp(
      phone: phone,
      code: code,
      name: '',
    );
    return result.name;
  }
}

/// One delivery offer/active delivery — parsed from delivery/my-orders.
class DeliveryJob {
  DeliveryJob({
    required this.id,
    required this.code,
    required this.status,
    required this.total,
    required this.paymentMethod,
    required this.paymentState,
    required this.zone,
    required this.address,
    required this.note,
    required this.createdAt,
    required this.customerName,
    required this.customerPhone,
    required this.lines,
    this.driverId,
    this.pickupPhotoUrl = '',
    this.dispatchedAt,
    this.deliveredAt,
    this.driverAssignedAt,
    this.storeName = '',
    this.storePhone = '',
    this.storeLat,
    this.storeLng,
    this.split,
    this.isTestPayment = false,
  });

  factory DeliveryJob.fromRow(Map<String, dynamic> row) => DeliveryJob(
        id: row['id']?.toString() ?? '',
        code: row['code']?.toString() ?? '',
        status: row['status']?.toString() ?? '',
        total: (row['total'] as num?)?.toDouble() ?? 0,
        paymentMethod: row['payment_method']?.toString() ?? 'cash',
        paymentState: row['payment_state']?.toString() ?? 'none',
        isTestPayment: row['is_test_payment'] == true,
        zone: row['zone']?.toString() ?? '',
        address: row['address'] is Map
            ? Map<String, dynamic>.from(row['address'] as Map)
            : {},
        note: row['note']?.toString() ?? '',
        createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '') ??
            DateTime.now(),
        customerName: row['customer_name']?.toString() ?? '',
        customerPhone: row['customer_phone']?.toString() ?? '',
        driverId: row['driver_id']?.toString(),
        pickupPhotoUrl: row['pickup_photo_url']?.toString() ?? '',
        dispatchedAt: row['dispatched_at'] != null
            ? DateTime.tryParse(row['dispatched_at'].toString())
            : null,
        deliveredAt: row['delivered_at'] != null
            ? DateTime.tryParse(row['delivered_at'].toString())
            : null,
        driverAssignedAt: row['driver_assigned_at'] != null
            ? DateTime.tryParse(row['driver_assigned_at'].toString())
            : null,
        storeName: row['store'] is Map
            ? (row['store'] as Map)['name']?.toString() ?? ''
            : '',
        storePhone: row['store'] is Map
            ? (row['store'] as Map)['phone']?.toString() ?? ''
            : '',
        storeLat: row['store'] is Map
            ? ((row['store'] as Map)['lat'] as num?)?.toDouble()
            : null,
        storeLng: row['store'] is Map
            ? ((row['store'] as Map)['lng'] as num?)?.toDouble()
            : null,
        split: row['split'] is Map
            ? OrderSplit.fromJson(
                Map<String, dynamic>.from(row['split'] as Map))
            : null,
        lines: [
          for (final l in (row['lines'] as List? ?? const []))
            if (l is Map)
              DeliveryLine(
                id: l['id']?.toString() ?? '',
                name: l['name']?.toString() ?? '',
                emoji: l['emoji']?.toString() ?? '🛒',
                imageUrl: l['image_url']?.toString() ?? '',
                unit: l['unit']?.toString() ?? '',
                price: (l['price'] as num?)?.toDouble() ?? 0,
                quantity: (l['quantity'] as num?)?.toInt() ?? 1,
                barcode: l['barcode']?.toString() ?? '',
              ),
        ],
      );

  final String id;
  final String code;
  final String status;
  final double total;
  final String paymentMethod;
  final String paymentState;

  /// A test payment: the customer's order was marked paid without the gateway,
  /// so there is no money on it. Shown on every screen that draws the order.
  final bool isTestPayment;
  final String zone;
  final Map<String, dynamic> address;
  final String note;
  final DateTime createdAt;
  final String customerName;
  final String customerPhone;
  final String? driverId;
  final String pickupPhotoUrl;
  final DateTime? dispatchedAt;
  final DateTime? deliveredAt;

  /// When this driver actually got the order. Null on orders that predate the
  /// column: the counter then counts from createdAt and its label says so,
  /// because «معاك 0 دقيقة» on an order he has had for twenty is worse than none.
  final DateTime? driverAssignedAt;

  /// The shop's own point from the payload. Null lat/lng means the merchant has
  /// not dropped the pin yet, which every map must read as "no shop point yet"
  /// and never as 0,0.
  final String storeName;

  /// The shop owner's number, from the store row. Empty means the app has no
  /// number to dial, and then the support button is not drawn at all.
  final String storePhone;
  final double? storeLat;
  final double? storeLng;
  final List<DeliveryLine> lines;

  /// Set when this order is carried in more than one load.
  final OrderSplit? split;

  bool get claimed => driverId != null && driverId!.isNotEmpty;
  bool get dispatched => dispatchedAt != null;

  bool get hasStorePoint => storeLat != null && storeLng != null;

  /// Where the counter starts: the moment he got the order, or createdAt when
  /// that is unknown, with [timerCountsFromCreatedAt] telling the screen which.
  DateTime get timerStart => driverAssignedAt ?? createdAt;
  bool get timerCountsFromCreatedAt => driverAssignedAt == null;

  /// Cash to collect on the doorstep (online payments are already captured).
  double get cashToCollect =>
      paymentMethod == 'cash' || paymentState == 'cashOnDelivery' ? total : 0;

  String get addressText {
    final savedDetails = address['details']?.toString().trim() ?? '';
    if (savedDetails.isNotEmpty)
      return [
        savedDetails,
        if (address['building']?.toString().isNotEmpty == true)
          'عمارة ${address['building']}',
        if (address['floor']?.toString().isNotEmpty == true)
          'الدور ${address['floor']}',
        if (address['apartment']?.toString().isNotEmpty == true)
          'شقة ${address['apartment']}',
        if (address['notes']?.toString().isNotEmpty == true)
          'ملاحظة: ${address['notes']}'
      ].join('، ');
    final parts = [
      address['area'] ?? address['street'] ?? '',
      address['building'] != null ? 'عمارة ${address['building']}' : '',
      address['apartment'] != null ? 'شقة ${address['apartment']}' : '',
      address['landmark'] ?? '',
    ].where((p) => p.toString().isNotEmpty);
    return parts.isEmpty ? zone : parts.join('، ');
  }
}

/// How one order is spread over more than one driver.
///
/// A big order is split into loads by weight. The server puts each driver on
/// one load and sends the order exactly as before, plus this block, so the app
/// can say which load is his and show only what he actually carries. When the
/// server has not placed him on a load, [slot] is null and the app must not
/// claim one.
class OrderSplit {
  const OrderSplit({required this.of, required this.lineIds, this.slot});

  factory OrderSplit.fromJson(Map<String, dynamic> json) => OrderSplit(
        of: (json['of'] as num?)?.toInt() ?? 1,
        slot: (json['slot'] as num?)?.toInt(),
        lineIds: [
          for (final id in (json['line_ids'] as List? ?? const []))
            id.toString(),
        ],
      );

  /// How many loads the order travels in.
  final int of;

  /// This driver's load number, 1-based, or null when he is not on one yet.
  final int? slot;

  /// The order lines on this driver's load.
  final List<String> lineIds;

  bool get hasLoad => slot != null;

  /// The lines he carries: his load when the server placed him on one,
  /// otherwise the whole order, so nothing silently disappears.
  List<DeliveryLine> loadOf(List<DeliveryLine> lines) {
    if (!hasLoad || lineIds.isEmpty) return lines;
    final mine = lines.where((l) => lineIds.contains(l.id)).toList();
    return mine.isEmpty ? lines : mine;
  }
}

class DeliveryLine {
  DeliveryLine({
    this.imageUrl = '',
    required this.id,
    required this.name,
    required this.emoji,
    required this.unit,
    required this.price,
    required this.quantity,
    required this.barcode,
  });

  final String id;
  final String name;
  final String emoji;
  final String unit;
  final double price;
  final int quantity;

  /// The code a scanned barcode must match before dispatch.
  final String barcode;
  final String imageUrl;
}

/// An order that came to this driver, and the moment it stops being his.
class DriverOffer {
  const DriverOffer({
    required this.id,
    required this.orderId,
    required this.expiresAt,
    this.job,
  });

  final String id;
  final String orderId;
  final DateTime expiresAt;
  final DeliveryJob? job;

  /// Seconds left, never negative. Zero means the server has moved on.
  int get seconds {
    final left = expiresAt.difference(DateTime.now()).inSeconds;
    return left < 0 ? 0 : left;
  }

  Duration get remaining => Duration(seconds: seconds);
}

class DeliveryState extends ChangeNotifier {
  DeliveryState._();

  static final instance = DeliveryState._();

  Future<void> completeLogin() async {
    authReady = true;
    notifyListeners();
    // Bind this device's push token to the account that just signed in.
    unawaited(PushService.syncFromSession());
    _startPolling();
    await refresh();
  }

  /// Preview-only shortcut. Used by the login screen's demo button,
  /// never shown when Supabase is configured.
  void quickDemoLogin() {
    if (!AppConfig.isDemo) return;
    authReady = true;
    notifyListeners();
    unawaited(refresh());
  }

  List<DeliveryJob> available = [];
  List<DeliveryJob> mine = [];

  /// The order behind the open offer, when my-orders sends it along. An offered
  /// order is not in [mine] until he accepts it, so the card reads its zone and
  /// its cash from here; null means the payload did not carry it, and the card
  /// says it is still fetching instead of filling the gap with a guess.
  DeliveryJob? offeredJob;

  /// The offer waiting for an answer, if any. One at a time.
  DriverOffer? offer;

  /// Today's earnings as the server reports them: the captain's own day, and
  /// the three cash states the branch can put a collection in. Zero until the
  /// first refresh answers, and the day the numbers belong to is kept so a
  /// screen never shows yesterday's total under today's heading.
  double todayEarnings = 0;
  double earningsInHand = 0;
  double earningsWaitingBranch = 0;
  double earningsConfirmed = 0;
  String? earningsDay;

  /// The last seven Cairo days, oldest first, as the server computed them. Empty
  /// until a refresh answers, so a chart can tell "no data yet" from "a flat
  /// week" instead of drawing zeros as if they were earnings.
  /// The captain's papers. Null until the profile carries a date; the banner
  /// draws nothing for a null, so an unknown paper never reads as a valid one.
  DateTime? licenceExpiry;
  DateTime? motoLicenceExpiry;
  DateTime? insuranceExpiry;

  /// His own score and tier, straight from driver_score_me(). Null until the
  /// server answers, and the card draws nothing rather than a zero.
  DriverScore? score;

  /// Why the score could not be read, when it could not. Null when the last
  /// read worked. The account page shows it instead of drawing nothing.
  String? scoreError;

  /// The shop owner's number, taken from the store row in the payload. Empty
  /// until an order carries one, and the account page hides the button then.
  String supportPhone = '';

  List<double> earningsWeek = const [];
  double earningsWeekTotal = 0;

  bool isOnline = AppConfig.isDemo;
  bool changingDuty = false;
  bool? _serverOnShift;
  String? workApprovalMessage;

  /// 'pending', 'rejected', 'suspended', 'active', or null when the server
  /// could not be asked. The waiting screen shows only on 'pending'.
  String? approvalStatus;

  /// True while the store has not activated this captain: the dashboard is not
  /// reachable and the waiting screen stands in its place.
  bool get pendingApproval => approvalStatus == 'pending';

  Future<void> _refreshWorkStatus() async {
    final client = SupabaseService.instance.client;
    if (client == null) return;
    try {
      final replies = await Future.wait<dynamic>([
        client.rpc('driver_work_status').timeout(const Duration(seconds: 8)),
        client.rpc('driver_shift_status').timeout(const Duration(seconds: 8)),
      ]);
      final raw = replies[0];
      if (raw is! Map) throw StateError('Missing work status');
      workApprovalMessage = approvalMessageFor(raw);
      approvalStatus = approvalStatusOf(raw);
      final shift = replies[1];
      if (shift is! Map || shift['on_shift'] is! bool)
        throw StateError('Missing shift status');
      _serverOnShift = shift['on_shift'] == true;
      isOnline = workApprovalMessage == null && _serverOnShift == true;
    } catch (_) {
      _serverOnShift = null;
      isOnline = false;
      approvalStatus = null;
      workApprovalMessage = 'مش قادرين نتأكد من اعتماد حسابك دلوقتي.';
    }
  }

  Future<String?> setOnline(bool value) async {
    if (AppConfig.isDemo) {
      isOnline = value;
      notifyListeners();
      return null;
    }
    if (changingDuty) return 'استنى تحديث حالتك الأول.';
    changingDuty = true;
    notifyListeners();
    try {
      if (value) {
        final error = await driverWorkApprovalMessage();
        if (error != null) {
          workApprovalMessage = error;
          isOnline = false;
          return error;
        }
      }
      final client = SupabaseService.instance.client;
      if (client == null) return 'السيرفر مش متصل';
      await client
          .rpc(value ? 'driver_shift_start' : 'driver_shift_end')
          .timeout(const Duration(seconds: 12));
      await _refreshWorkStatus();
      if (_serverOnShift != value || (value && !isOnline)) {
        return workApprovalMessage ?? 'تغيير الحالة ما اتأكدش.';
      }
      return null;
    } catch (_) {
      await _refreshWorkStatus();
      return workApprovalMessage ?? 'مقدرناش نأكد تغيير الحالة دلوقتي.';
    } finally {
      changingDuty = false;
      notifyListeners();
    }
  }

  bool authReady = false;
  bool loading = false;
  String? lastError;

  /// His own name and his own number, from his own profile row. Both start
  /// empty, and an empty one is drawn as nothing: the old default was
  /// «كابتن عثمان», the shop's name with a captain's prefix, and that is
  /// exactly what the account page used to print as if it were his.
  String driverName = '';
  String driverPhone = '';

  /// Available-order ids the app already rang about.
  final Set<String> _knownAvailableIds = {};

  /// Periodic poll so new available orders ring without a manual refresh.
  Timer? _pollTimer;

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(const Duration(seconds: 25), (_) {
      if (authReady) unawaited(refresh());
    });
  }

  void _stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  Future<bool> _hasRole(String role) async {
    final c = SupabaseService.instance.client;
    if (c == null || c.auth.currentSession == null) return false;
    try {
      final r = await c
          .from('profiles')
          .select('role')
          .eq('id', c.auth.currentUser!.id)
          .single();
      return r['role'] == role;
    } catch (_) {
      // Offline or slow server: keep the saved session instead of logging out.
      return true;
    }
  }

  Future<void> logout() async {
    _stopPolling();
    // His identity does not outlive his session: the next captain on this phone
    // must not see the last one's name while the first refresh is in flight.
    driverName = '';
    driverPhone = '';
    DriverSafetyService.instance.syncActive(orderId: null);
    SpeedNudge.instance.stop();
    await SupabaseService.instance.client?.auth.signOut();
    authReady = false;
    notifyListeners();
  }

  Future<void> boot() async {
    await StorageService.init();
    await SupabaseService.instance.init();
    await NotificationService.instance.init(appVariant: 'delivery');
    // An offer push refreshes at once: the card is worth nothing if it turns
    // up with a third of its minute already gone.
    PushService.onData = (data) {
      if (data['type'] == 'order_offer') {
        unawaited(refresh());
      }
      // «تم تفعيل حسابك» or a rejection: ask the server what the account is
      // now, so the waiting screen leaves on its own, without a restart.
      if (data['type'] == 'driver_status' ||
          data['type'] == 'driver_approved' ||
          data['type'] == 'driver_rejected') {
        unawaited(refresh());
      }
    };
    unawaited(PushService.init(appVariant: 'delivery'));
    if (!AppConfig.isDemo && await _hasRole('driver')) {
      authReady = true;
      notifyListeners();
      _startPolling();
      unawaited(refresh());
      return;
    }
    // Live mode: only a real signed-in session opens the dashboard.
    // Demo mode starts at the login screen; the quick-demo button there
    // calls quickDemoLogin().
    authReady = false;
    notifyListeners();
    if (AppConfig.isDemo) await refresh();
  }

  DeliveryJob? jobById(String id) {
    for (final job in mine) {
      if (job.id == id) return job;
    }
    for (final job in available) {
      if (job.id == id) return job;
    }
    return null;
  }

  /// True while a refresh is in flight. The 25-second poll, a push, and every
  /// action that finishes all call refresh(); without this, a call that takes
  /// longer than the interval let a second one start on top of it, and each one
  /// notifies twice, so a slow link turned into a rebuild storm on a screen
  /// that also holds the map. One at a time: a call that arrives mid-flight is
  /// dropped, because the answer it would fetch is the one already on its way.
  bool _refreshing = false;

  /// Says he handed the cash he collected to the branch.
  ///
  /// One server function moves every delivery earning still in his hand to
  /// waiting_branch, so the branch's confirmation screen has something to
  /// confirm. Returns null on success, or the message to show him.
  Future<String?> handCashToBranch() async {
    final reply = await SupabaseService.instance.rpc('driver_hand_cash');
    if (reply == null || reply['ok'] != true) {
      return SupabaseService.instance.lastServerMessage ??
          'مقدرناش نسجل تسليم الكاش. جرّب تاني.';
    }
    await refresh();
    return null;
  }

  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    try {
      await _refreshOnce();
    } finally {
      _refreshing = false;
    }
  }

  Future<void> _refreshOnce() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) {
      // Demo mode: show realistic jobs so the app is explorable without a
      // backend, mirroring the merchant app's demo orders.
      if (available.isEmpty && mine.isEmpty) _seedDemoJobs();
      return;
    }
    loading = true;
    notifyListeners();
    await _refreshWorkStatus();
    final result = await supabase.invoke('delivery/my-orders', {});
    loading = false;
    if (result == null) {
      lastError = supabase.lastError;
      notifyListeners();
      return;
    }
    // The server no longer offers a list of orders: a driver is offered one
    // order at a time, and a claim for an order that was not offered is refused.
    // The list is kept empty so nothing on any screen can show him an order he
    // cannot take, including on a cold start or after a reconnect.
    available = const [];
    mine = [
      for (final row in (result['mine'] as List? ?? const []))
        if (row is Map) DeliveryJob.fromRow(Map<String, dynamic>.from(row)),
    ];
    // The offered order comes next to `mine`, never inside it: it is not his
    // until he accepts it, and a row in that list would draw it as his.
    final offeredRow =
        workApprovalMessage == null ? result['offer_order'] : null;
    offeredJob = offeredRow is Map
        ? DeliveryJob.fromRow(Map<String, dynamic>.from(offeredRow))
        : null;
    final earn = result['earnings'];
    if (earn is Map) {
      double amount(Object? v) => (v is num) ? v.toDouble() : 0;
      todayEarnings = amount(earn['total']);
      earningsInHand = amount(earn['in_hand']);
      earningsWaitingBranch = amount(earn['waiting_branch']);
      earningsConfirmed = amount(earn['confirmed']);
      earningsDay = earn['day']?.toString();
      earningsWeek = [
        for (final d in (earn['week'] as List? ?? const []))
          if (d is Map) (d['total'] is num) ? (d['total'] as num).toDouble() : 0
      ];
      earningsWeekTotal = amount(earn['week_total']);
    }
    final scoreClient = supabase.client;
    if (scoreClient != null) {
      try {
        final raw = await scoreClient.rpc('driver_score_me');
        // A function declared RETURNS TABLE comes back from PostgREST as a JSON
        // array with one row, not as an object, so both shapes are read. The
        // old code accepted only a Map and therefore silently kept the score
        // null for a payload it had actually received.
        final row = raw is Map
            ? raw
            : (raw is List && raw.isNotEmpty && raw.first is Map
                ? raw.first
                : null);
        if (row != null) {
          score = DriverScore.fromJson(Map<String, dynamic>.from(row));
          scoreError = null;
        } else {
          scoreError = 'unexpected payload: ${raw.runtimeType}';
        }
      } catch (e) {
        // A score that cannot be read must not take the whole refresh down, but
        // it must not vanish silently either: the card says it could not load.
        scoreError = e.toString();
      }
    }
    // His own row, not the shop's. Everything the account page says about him
    // comes from here: the store's name and the merchant's number were on that
    // page because these two were never read from anywhere.
    final ownId = supabase.userId;
    final ownClient = supabase.client;
    if (ownId != null && ownClient != null) {
      try {
        final own = await ownClient
            .from('profiles')
            .select('name, phone, licence_expiry, moto_licence_expiry, '
                'insurance_expiry')
            .eq('id', ownId)
            .maybeSingle();
        if (own != null) {
          final ownName = (own['name'] ?? '').toString().trim();
          if (ownName.isNotEmpty) driverName = ownName;
          final ownPhone = (own['phone'] ?? '').toString().trim();
          if (ownPhone.isNotEmpty) driverPhone = ownPhone;
          // The three papers, from his own row. Until this read existed these
          // three fields were declared and never set, so every paper read as
          // «مش مسجل» however current it was.
          DateTime? paper(Object? value) {
            final raw = (value ?? '').toString().trim();
            if (raw.isEmpty) return null;
            return DateTime.tryParse(raw);
          }

          licenceExpiry = paper(own['licence_expiry']);
          motoLicenceExpiry = paper(own['moto_licence_expiry']);
          insuranceExpiry = paper(own['insurance_expiry']);
        }
      } catch (_) {
        // A profile that cannot be read must not take the refresh down.
      }
    }
    for (final job in mine) {
      if (job.storePhone.isNotEmpty) {
        supportPhone = job.storePhone;
        break;
      }
    }
    offer = await _loadOffer();
    _syncSafetyMonitor();
    // The watch is what starts sharing on an assignment; the block below keeps
    // it honest when the list is already known at refresh time.
    final me = SupabaseService.instance.userId;
    if (me != null) unawaited(OrderTrackingService.instance.watchDriver(me));
    final active =
        mine.where((j) => j.dispatched && j.status == 'onTheWay').toList();
    if (active.isEmpty) {
      await OrderTrackingService.instance.stop(reason: 'no_active_order');
    } else {
      try {
        await OrderTrackingService.instance.start(active.first.id, (error) {
          lastError = error;
          notifyListeners();
        }, reason: 'list_refresh');
      } catch (e) {
        lastError = e.toString();
      }
    }
    notifyListeners();
  }

  /// The open offer for this driver, if the server has one.
  Future<DriverOffer?> _loadOffer() async {
    if (workApprovalMessage != null) return null;
    final client = SupabaseService.instance.client;
    if (client == null) return null;
    try {
      final row = await client
          .from('order_offers')
          .select('id, order_id, expires_at')
          .filter('answered_at', 'is', null)
          .gt('expires_at', DateTime.now().toUtc().toIso8601String())
          .order('offered_at', ascending: false)
          .limit(1)
          .maybeSingle()
          .timeout(const Duration(seconds: 12));
      if (row == null) return null;
      final orderId = row['order_id'] as String;
      DeliveryJob? job;
      for (final candidate in [
        if (offeredJob != null) offeredJob!,
        ...available,
        ...mine,
      ]) {
        if (candidate.id == orderId) {
          job = candidate;
          break;
        }
      }
      return DriverOffer(
        id: row['id'] as String,
        orderId: orderId,
        expiresAt: DateTime.parse(row['expires_at'] as String).toLocal(),
        job: job,
      );
    } catch (_) {
      return null;
    }
  }

  /// The card timed out. The server expires the offer on its own; this only
  /// stops the app from showing a dead one.
  void clearOffer() {
    if (offer == null) return;
    offer = null;
    offeredJob = null;
    notifyListeners();
  }

  /// Accepting goes through the same claim call as before, so the atomic guard
  /// that stops two drivers taking one order is untouched. The offer is only
  /// recorded afterwards, and a refused claim closes it instead of retrying.
  Future<String?> acceptOffer() async {
    final current = offer;
    if (current == null) return null;
    final approval = await driverWorkApprovalMessage();
    if (approval != null) return approval;
    final result = await SupabaseService.instance
        .invoke('delivery/claim-order', {'order_id': current.orderId});
    final accepted = result?['ok'] == true;
    await SupabaseService.instance.rpc('settle_offer', {
      'p_offer_id': current.id,
      'p_answer': accepted ? 'accepted' : 'superseded',
    });
    offer = null;
    notifyListeners();
    await refresh();
    if (accepted) return null;
    return claimRefusal(result?['error']?.toString());
  }

  Future<void> rejectOffer() async {
    final current = offer;
    if (current == null) return;
    offer = null;
    notifyListeners();
    await SupabaseService.instance
        .rpc('decline_offer', {'p_offer_id': current.id});
    await refresh();
  }

  /// Driver safety monitoring runs only while an order is picked up and not
  /// yet delivered; anything else cancels every sensor subscription.
  void _syncSafetyMonitor() {
    DeliveryJob? active;
    for (final job in mine) {
      if (job.dispatched && job.status == 'onTheWay') {
        active = job;
        break;
      }
    }
    GeoPoint? destination;
    if (active != null &&
        active.address['lat'] is num &&
        active.address['lng'] is num) {
      destination = GeoPoint(
        (active.address['lat'] as num).toDouble(),
        (active.address['lng'] as num).toDouble(),
      );
    }
    DriverSafetyService.instance
        .syncActive(orderId: active?.id, destination: destination);

    // The speeding and braking nudge rides the same window: it only listens
    // while an order is picked up and not yet delivered.
    if (active == null) {
      SpeedNudge.instance.stop();
    } else {
      SpeedNudge.instance.start(
        orderId: active.id,
        destinationLat: destination?.lat,
        destinationLng: destination?.lng,
      );
    }
  }

  void _seedDemoJobs() {
    DeliveryJob job(Map<String, dynamic> row) => DeliveryJob.fromRow(row);
    final now = DateTime.now();
    // Demo mode has no profile row to read, and an empty header reads as a bug.
    driverName = 'كابتن تجريبي';
    driverPhone = '01000000000';
    available = [
      job({
        'id': 'demo-job-1',
        'code': 'OM-1042',
        'status': 'ready',
        'total': 235.0,
        'payment_method': 'cash',
        'payment_state': 'none',
        'zone': 'سموحة',
        'address': {
          'label': 'المنزل',
          'receiver': 'أحمد سامي',
          'street': '14 شارع فوزي معاذ',
          'city': 'الإسكندرية',
        },
        'note': 'الاتصال عند الوصول',
        'created_at':
            now.subtract(const Duration(minutes: 6)).toIso8601String(),
        'customer_name': 'أحمد سامي',
        'customer_phone': '01001234567',
        'lines': [
          {
            'id': 'dl1',
            'name': 'طماطم بلدي',
            'emoji': '🍅',
            'unit': 'كيلو',
            'price': 18.0,
            'quantity': 2,
            'barcode': ''
          },
          {
            'id': 'dl2',
            'name': 'خس بلدي',
            'emoji': '🥬',
            'unit': 'قطعة',
            'price': 12.0,
            'quantity': 1,
            'barcode': ''
          },
        ],
      }),
      job({
        'id': 'demo-job-2',
        'code': 'OM-1043',
        'status': 'ready',
        'total': 410.5,
        'payment_method': 'wallet',
        'payment_state': 'authorized',
        'zone': 'سيدي جابر',
        'address': {
          'label': 'الشغل',
          'receiver': 'منى الحسيني',
          'street': 'شارع السيدة زينب 8',
          'city': 'الإسكندرية',
        },
        'note': '',
        'created_at':
            now.subtract(const Duration(minutes: 14)).toIso8601String(),
        'customer_name': 'منى الحسيني',
        'customer_phone': '01115556677',
        'lines': [
          {
            'id': 'dl3',
            'name': 'فراخ بلدي',
            'emoji': '🐔',
            'unit': 'كيلو',
            'price': 120.0,
            'quantity': 2,
            'barcode': ''
          },
          {
            'id': 'dl4',
            'name': 'أرز مصري',
            'emoji': '🍚',
            'unit': 'كيلو',
            'price': 32.0,
            'quantity': 3,
            'barcode': ''
          },
        ],
      }),
    ];
    mine = [
      job({
        'id': 'demo-job-3',
        'code': 'OM-1039',
        'status': 'out_for_delivery',
        'total': 178.0,
        'payment_method': 'card',
        'payment_state': 'authorized',
        'zone': 'العجمي',
        'address': {
          'label': 'المنزل',
          'receiver': 'كريم فؤاد',
          'street': 'شارع البيطاش الرئيسي 22',
          'city': 'الإسكندرية',
        },
        'note': 'الدور التالت',
        'created_at':
            now.subtract(const Duration(minutes: 40)).toIso8601String(),
        'customer_name': 'كريم فؤاد',
        'customer_phone': '01229998877',
        'driver_id': 'demo-driver',
        'dispatched_at':
            now.subtract(const Duration(minutes: 12)).toIso8601String(),
        'lines': [
          {
            'id': 'dl5',
            'name': 'لبن كامل الدسم',
            'emoji': '🥛',
            'unit': 'علبة',
            'price': 34.0,
            'quantity': 2,
            'barcode': ''
          },
          {
            'id': 'dl6',
            'name': 'عيش فينو',
            'emoji': '🥖',
            'unit': 'قطعة',
            'price': 5.0,
            'quantity': 6,
            'barcode': ''
          },
        ],
      }),
    ];
    notifyListeners();
  }

  /// The server refuses a claim for an order that was not offered to this
  /// driver. That refusal has to arrive as a sentence he understands, not as an
  /// English error string, because the only reason he can hit it is a stale
  /// screen or an old build.
  static String claimRefusal(String? raw) {
    final text = (raw ?? '').toLowerCase();
    if (text.contains('driver_account_unapproved') ||
        text.contains('مش معتمد')) {
      return driverPendingApprovalMessage;
    }
    if (text.contains('offer') || text.contains('معروض')) {
      return 'الطلب ده مش معروض عليك. الطلبات بتيجي لك كعرض في الكارت، وتقبله أو ترفضه.';
    }
    if (text.contains('driver') ||
        text.contains('already') ||
        text.contains('claimed')) {
      return 'الطلب اتاخد من كابتن تاني قبل كده. حدّث القايمة.';
    }
    return 'مقدرناش نستلم الطلب. حدّث القايمة وجرّب تاني.';
  }

  /// The body this app sends when a captain reports a problem on the road.
  /// One place, so the row the server writes (phone, kind, reason, order_code)
  /// has a single source in the app and a test can read it without a network.
  static Map<String, dynamic> problemRequest(String orderId, String problem) =>
      {'order_id': orderId, 'problem': problem};

  /// Tells the branch something went wrong on this order: the customer is not
  /// answering, the address is wrong, or he cannot find the place.
  ///
  /// Returns null when the row landed, or a sentence for the sheet when it did
  /// not. A captain standing outside a building must never read a success that
  /// did not happen, so every failure path here returns words, not null.
  ///
  /// [send] is the transport. A test passes a fake and reads the exact body;
  /// the app leaves it null and goes through delivery/report-problem.
  Future<String?> reportProblem(
    String orderId,
    String problem, {
    Future<Map<String, dynamic>?> Function(Map<String, dynamic> body)? send,
  }) async {
    if (orderId.isEmpty) return 'الطلب مش معروف — البلاغ ماوصلش للفرع.';
    try {
      final body = problemRequest(orderId, problem);
      final Map<String, dynamic>? result;
      if (send != null) {
        result = await send(body);
      } else {
        final supabase = SupabaseService.instance;
        if (!supabase.isReady) return 'السيرفر مش متصل — البلاغ ماوصلش للفرع.';
        result = await supabase.invoke('delivery/report-problem', body);
      }
      if (result?['ok'] == true) return null;
      return 'مقدرناش نبلّغ الفرع — البلاغ ماوصلش. جرّب تاني.';
    } catch (error) {
      debugPrint('report-problem failed: $error');
      return 'مقدرناش نبلّغ الفرع — البلاغ ماوصلش. جرّب تاني.';
    }
  }

  /// Returns an error message or null on success.
  Future<String?> claimOrder(String orderId) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return 'السيرفر مش متصل';
    final approval = await driverWorkApprovalMessage();
    if (approval != null) return approval;
    final result = await supabase.invoke('delivery/claim-order', {
      'order_id': orderId,
    });
    if (result?['ok'] != true) {
      return claimRefusal(result?['error']?.toString() ?? supabase.lastError);
    }
    await refresh();
    return null;
  }

  /// Upload the proof-of-pickup photo to the order-photos bucket.
  /// Returns the public URL, or null with [lastError] set.
  Future<String?> uploadOrderPhoto(
    List<int> bytes,
    String extension,
    String orderId,
  ) async {
    final supabase = SupabaseService.instance;
    final client = supabase.client;
    if (!supabase.isReady || client == null) return null;
    try {
      final ext = extension.toLowerCase().replaceAll('jpeg', 'jpg');
      if (!['jpg', 'png', 'webp'].contains(ext) ||
          bytes.length > 8 * 1024 * 1024) {
        lastError = 'الصورة لازم تكون JPG أو PNG أو WebP وأقل من ٨ ميجا';
        return null;
      }
      final path =
          'orders/$orderId/${DateTime.now().millisecondsSinceEpoch}.$ext';
      await client.storage.from('order-photos').uploadBinary(
            path,
            bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
            fileOptions: FileOptions(
                contentType: ext == 'jpg' ? 'image/jpeg' : 'image/$ext'),
          );
      return client.storage.from('order-photos').getPublicUrl(path);
    } catch (error) {
      debugPrint('Order photo upload failed: $error');
      lastError = 'رفع الصورة فشل: $error';
      return null;
    }
  }

  Future<String?> uploadPrivateProof(
      List<int> bytes, String extension, String orderId, String kind) async {
    final client = SupabaseService.instance.client;
    final driver = SupabaseService.instance.userId;
    if (client == null || driver == null) {
      lastError = 'السيرفر مش متصل';
      return null;
    }
    final ext = extension.toLowerCase().replaceAll('jpeg', 'jpg');
    if (!['jpg', 'png', 'webp'].contains(ext) ||
        bytes.length > 8 * 1024 * 1024) {
      lastError = 'الصورة لازم تكون JPG أو PNG أو WebP وأقل من ٨ ميجا';
      return null;
    }
    try {
      final path =
          '$driver/$orderId/$kind/${DateTime.now().millisecondsSinceEpoch}.$ext';
      await client.storage.from('delivery-proofs').uploadBinary(
          path, bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
          fileOptions: FileOptions(
              contentType: ext == 'jpg' ? 'image/jpeg' : 'image/$ext'));
      return path;
    } catch (_) {
      lastError = 'رفع الصورة الخاصة فشل. راجع الاتصال';
      return null;
    }
  }

  Future<String?> dispatchOrder(
      String orderId, String photoUrl, String selfiePath) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return 'السيرفر مش متصل';
    final approval = await driverWorkApprovalMessage();
    if (approval != null) return approval;
    final result = await supabase.invoke('delivery/dispatch-order', {
      'order_id': orderId,
      'photo_url': photoUrl,
      'selfie_path': selfiePath,
    });
    if (result?['ok'] != true) {
      return result?['error']?.toString() ??
          'مقدرناش نسجل الخروج: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
    }
    await refresh();
    return null;
  }

  Future<String?> completeOrder(
      String orderId, String deliveryPhotoPath) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return 'السيرفر مش متصل';
    final result = await supabase.invoke('delivery/complete-order', {
      'order_id': orderId,
      'delivery_photo_path': deliveryPhotoPath,
    });
    if (result?['ok'] != true) {
      return result?['error']?.toString() ??
          'مقدرناش نسلّم الطلب: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
    }
    await refresh();
    return null;
  }
}
