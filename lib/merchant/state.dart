import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show FileOptions, PostgresChangeEvent, RealtimeChannel;

import '../core/config.dart';
import '../core/image_upload.dart';
import '../core/format.dart';
import '../core/save_error.dart';
import '../core/weight.dart';
import '../core/theme.dart';
import '../data/demo_data.dart';
import '../data/server_catalog.dart';
import '../models.dart';
import '../core/unpaid_orders.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/push_service.dart';
import '../services/payment_service.dart';
import '../services/supabase_service.dart';
import 'driver_pay.dart';
import 'split_plan.dart';
import 'store_shift.dart';
import 'store_point.dart';

/// The shop's own word for a single unit («ظرف», «بيضة», «علبة»). It lives in
/// `unit_label_override` because the POS sync rewrites `unit` from the till on
/// every cycle; the override wins when it is set, and `unit` is the fallback.
String unitLabelFromServer(Map<dynamic, dynamic> m) {
  final manual = (m['unit_label_override'] as String?)?.trim();
  if (manual != null && manual.isNotEmpty) return manual;
  return m['unit'] as String? ?? '';
}

Product productFromServer(Map<dynamic, dynamic> m) => Product(
      id: (m['id'] as String?)?.isNotEmpty == true
          ? m['id'] as String
          : 'p_${(m['name'] as String? ?? '').hashCode.abs() % 100000}',
      name: m['name'] as String? ?? '',
      nameEn: (m['name_en'] as String?)?.trim() ?? '',
      nameFr: (m['name_fr'] as String?)?.trim() ?? '',
      subtitle: m['subtitle'] as String? ?? '',
      imageUrl: m['image_url'] as String? ?? '',
      barcode: m['barcode'] as String? ?? '',
      stock: (m['stock'] as num?)?.toDouble() ?? 0,
      vatPercent: (m['vat_percent'] as num?)?.toDouble() ?? 0,
      vatIncluded: m['vat_included'] as bool? ?? true,
      lowStockThreshold: (m['low_stock_threshold'] as num?)?.toInt() ?? 5,
      price: (m['price'] as num?)?.toDouble() ?? 0,
      oldPrice: (m['old_price'] as num?)?.toDouble(),
      onlinePrice: (m['online_price'] as num?)?.toDouble(),
      // A project without the flag yet reads as every discount switched on,
      // which is how the shop ran before the flag existed.
      discountActive: m['discount_active'] as bool? ?? true,
      unit: unitLabelFromServer(m),
      categoryId: m['category_id'] as String? ?? '',
      categoryOverride: m['category_override'] as String? ?? '',
      emoji: m['emoji'] as String? ?? '🛒',
      tint: kBlue,
      shopName: m['shop_id'] as String? ?? '',
      isPopular: m['is_popular'] as bool? ?? false,
    );

/// Phone + WhatsApp OTP login for the merchant — same flow as the customer.
///
/// Supabase mode: the merchant then calls `merchant/set-me` to set
/// `profile.role = 'merchant'` + `profile.merchant_code`.
/// Demo mode: nothing extra needed; the dashboard opens straight away.
class MerchantAuth {
  MerchantAuth._();

  static final instance = MerchantAuth._();

  /// Mark the signed-in user as merchant. Returns an error message or null.
  Future<String?> setMe({String? name, String? inviteCode}) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return null;
    final result = await supabase.invoke('merchant/set-me', {
      if (name != null && name.isNotEmpty) 'name': name,
      if (inviteCode != null && inviteCode.isNotEmpty)
        'invite_code': inviteCode,
    });
    if (result?['ok'] == true) return null;
    return result?['error']?.toString() ??
        'مقدرناش نفعّل حساب التاجر: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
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

/// One ledger row as the counter sees it: what it moved, when, and whether it
/// can still be taken back.
typedef CounterEntry = ({
  String id,
  String kind,
  int points,
  DateTime? at,
  bool reversible,
});

/// The customer behind a scanned code, and the last few things the ledger did
/// to his points.
typedef CounterCustomer = ({
  bool found,
  String name,
  int points,
  List<CounterEntry> entries,
});

class MerchantState extends ChangeNotifier {
  MerchantState._();

  static final instance = MerchantState._();

  List<Order> orders = [];
  List<Product> products = [];

  /// Market control center content: popup offers, home banners, zones.
  List<Map<String, dynamic>> offers = [];
  List<Map<String, dynamic>> banners = [];
  List<Map<String, dynamic>> managedZones = [];
  List<Map<String, dynamic>> brands = [];

  /// The manual switch alone: `store_settings.is_open`. Flipping it is the
  /// merchant's own decision and it still closes the shop whatever the hours
  /// say.
  bool storeOpen = true;
  bool storeOpenLoaded = false;

  /// What a customer sees right now: the switch, the working hours and the
  /// Cairo clock, answered by the server's `store_open_now()`. The pill in the
  /// header reads this one, so a shop that is shut for the night says «مقفول»
  /// even though the switch is still on.
  bool storeOpenNow = true;

  /// Ask the server whether the shop takes orders at this minute. Cheap, and
  /// silent when the database has no such function yet: the switch's answer
  /// stands.
  Future<void> refreshOpenNow() async {
    final client = SupabaseService.instance.client;
    if (client == null) return;
    try {
      final open = await client.rpc('store_open_now');
      final value = open is bool ? open : true;
      if (value != storeOpenNow) {
        storeOpenNow = value;
        notifyListeners();
      }
    } catch (error) {
      debugPrint('store_open_now failed: $error');
    }
  }

  /// How long the shop needs to prepare one order, in minutes. Drives the
  /// prep clock on every order card: the countdown starts at the moment the
  /// customer ordered and keeps counting up as late once it passes zero.
  /// Backed by `store_settings.prep_minutes`, default 20.
  int prepMinutes = 20;

  /// How many points make one pound. Backed by
  /// `store_settings.points_per_pound`, default 10, and read on the server
  /// inside every conversion, so this number is the whole rate.
  int pointsPerPound = 10;

  /// Order ids the app already rang about (looping alert on new orders).
  final Set<String> _knownOrderIds = {};
  String merchantName = 'عثمان ماركت (اختبار)';
  String merchantCode = '';
  bool isLoading = false;
  bool ready = false;
  bool authReady = false;

  /// Last server-load problem, shown as a banner in the merchant app.
  String? loadError;

  // ── Live orders ─────────────────────────────────────────────────────────
  // The orders list refreshes itself: a realtime subscription on `orders`
  // (instant) plus a short poll as the fallback when realtime is unavailable,
  // so a new order lands without leaving and re-entering the screen.
  /// Staff permissions for the signed-in account. Null means the owner, who
  /// has everything. A staff member gets the booleans stored in merchant_staff.
  Map<String, bool>? staffPermissions;
  bool isOwner = true;
  String staffRole = '';

  /// True when the account may open the area behind this permission key.
  ///
  /// Keys can be nested with a dot: `stats.zones` is the zones part of the
  /// statistics tab. Granting the parent (`stats`) covers everything under it,
  /// so an owner can hand over a whole tab or one piece of it, and the answer
  /// stays the same either way.
  bool can(String permission) {
    final perms = staffPermissions;
    if (perms == null) return true;
    if (perms[permission] == true) return true;
    final dot = permission.indexOf('.');
    if (dot > 0) return perms[permission.substring(0, dot)] == true;
    return false;
  }

  /// Reads the account's own staff row. No row means the owner.
  Future<void> refreshStaffPermissions() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    final client = supabase.client;
    final uid = client?.auth.currentUser?.id;
    if (client == null || uid == null) return;
    try {
      final row = await client
          .from('merchant_staff')
          .select('staff_role, permissions, active')
          .eq('user_id', uid)
          .maybeSingle();
      if (row == null) {
        isOwner = true;
        staffRole = '';
        staffPermissions = null;
      } else {
        isOwner = false;
        staffRole = (row['staff_role'] ?? '').toString();
        final raw = row['permissions'];
        staffPermissions = raw is Map
            ? {
                for (final entry in raw.entries)
                  entry.key.toString(): entry.value == true,
              }
            : <String, bool>{};
        if (row['active'] == false) staffPermissions = <String, bool>{};
      }
      notifyListeners();
    } catch (error) {
      debugPrint('staff permissions load failed: $error');
    }
  }

  // ── سجل الحركة ─────────────────────────────────────────────────────────
  /// آخر حركات التطبيق، الأحدث الأول. كل صف فيه مين عمل إيه وامتى.
  List<Map<String, dynamic>> activity = [];

  Future<void> loadActivity({int limit = 200}) async {
    final supabase = SupabaseService.instance;
    final client = supabase.client;
    if (!supabase.isReady || client == null) return;
    try {
      final rows = await client
          .from('merchant_activity')
          .select('id,actor_id,actor_name,actor_role,action,entity,entity_id,'
              'entity_label,details,amount_before,amount_after,created_at')
          .order('created_at', ascending: false)
          .limit(limit);
      activity = [for (final row in rows) Map<String, dynamic>.from(row)];
      notifyListeners();
    } catch (error) {
      debugPrint('activity load failed: $error');
    }
  }

  /// بيسجّل حركة باسم الحساب اللي داخل دلوقتي. لو الجدول لسه مش موجود على
  /// السيرفر الحركة بتفشل بهدوء ومش بتوقف العملية الأصلية — السجل ملاحظة
  /// على الحركة، مش شرط لحصولها.
  Future<void> logActivity({
    required String action,
    required String entity,
    String? entityId,
    String entityLabel = '',
    String details = '',
    num? amountBefore,
    num? amountAfter,
  }) async {
    final supabase = SupabaseService.instance;
    final client = supabase.client;
    if (!supabase.isReady || client == null) return;
    final user = client.auth.currentUser;
    if (user == null) return;
    final meta = user.userMetadata ?? const <String, dynamic>{};
    final name = (meta['name'] ?? meta['full_name'] ?? user.email ?? '')
        .toString()
        .trim();
    try {
      await client.from('merchant_activity').insert({
        'actor_id': user.id,
        'actor_name': name,
        'actor_role': isOwner ? 'owner' : (staffRole.isEmpty ? 'staff' : staffRole),
        'action': action,
        'entity': entity,
        'entity_id': entityId,
        'entity_label': entityLabel,
        'details': details,
        'amount_before': amountBefore,
        'amount_after': amountAfter,
      });
    } catch (error) {
      debugPrint('activity write failed: $error');
    }
  }

  Timer? _ordersTimer;
  RealtimeChannel? _ordersChannel;

  /// Cursor for the incremental order sync: the server time of the last
  /// successful load. Null forces the next call to fetch everything.
  String? _ordersCursor;
  bool _ordersSyncInFlight = false;
  bool _liveOrdersStarted = false;
  DateTime? lastOrdersSyncAt;

  /// True while the live refresh is armed.
  bool get liveOrdersOn => _liveOrdersStarted;

  /// Start the live refresh. Safe to call more than once.
  void startLiveOrders() {
    if (_liveOrdersStarted) return;
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    _liveOrdersStarted = true;
    final client = supabase.client;
    if (client != null) {
      try {
        _ordersChannel = client
            .channel('merchant:orders')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'orders',
              callback: (_) => unawaited(refreshOrders()),
            )
            .subscribe();
      } catch (error) {
        debugPrint('Orders realtime subscribe failed: $error');
        _ordersChannel = null;
      }
    }
    // Realtime is the instant path; this is only the safety net for when the
    // socket is down, so a slow cadence keeps egress and invocations low.
    _ordersTimer = Timer.periodic(
      const Duration(seconds: 60),
      (_) {
        unawaited(refreshOrders());
        // The hours can close the shop while the app sits open.
        unawaited(refreshOpenNow());
      },
    );
    notifyListeners();
  }

  /// Stop the live refresh (logout, or the app leaving the foreground).
  void stopLiveOrders() {
    _ordersTimer?.cancel();
    _ordersTimer = null;
    final channel = _ordersChannel;
    _ordersChannel = null;
    final client = SupabaseService.instance.client;
    if (channel != null && client != null) {
      unawaited(client.removeChannel(channel));
    }
    if (_liveOrdersStarted) {
      _liveOrdersStarted = false;
      notifyListeners();
    }
  }

  /// Test hook: rebuild listeners after a test seeds state directly.
  @visibleForTesting
  void notifyForTest() => notifyListeners();

  /// Re-read only the orders — products and categories are left alone — and
  /// merge them in. Returns quietly when a sync is already running.
  Future<void> refreshOrders(
      {bool reportError = false, bool full = false}) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || _ordersSyncInFlight) return;
    _ordersSyncInFlight = true;
    try {
      // Incremental by default: only orders that changed since the last cursor
      // come back, so a poll no longer pulls the whole history.
      final since = full ? null : _ordersCursor;
      final data = await supabase.invoke(
        'merchant/my-orders',
        since == null ? const {} : {'since': since},
      );
      if (data == null || data['error'] != null) {
        if (reportError) {
          loadError =
              'مشكلة في تحديث الطلبات: ${data?['error'] ?? supabase.lastError ?? 'السيرفر مش بيرد'}';
          notifyListeners();
        }
        return;
      }
      final incoming = [
        for (final o in (data['orders'] as List? ?? const []))
          Order.fromJson(Map<String, dynamic>.from(o), products),
      ];
      incoming.removeWhere(
        (o) => merchantVisibleOrders([o]).isEmpty,
      );
      if (since == null) {
        orders = incoming;
      } else if (incoming.isNotEmpty) {
        final byId = {for (final o in orders) o.id: o};
        for (final o in incoming) {
          byId[o.id] = o;
        }
        orders = byId.values.toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }
      final serverTime = (data['server_time'] as String?)?.trim();
      _ordersCursor = (serverTime == null || serverTime.isEmpty)
          ? DateTime.now().toUtc().toIso8601String()
          : serverTime;
      lastOrdersSyncAt = DateTime.now();
      _ringNewOrders();
      notifyListeners();
    } catch (error) {
      debugPrint('orders refresh failed: $error');
      if (reportError) {
        loadError = 'مشكلة في تحديث الطلبات: $error';
        notifyListeners();
      }
    } finally {
      _ordersSyncInFlight = false;
    }
  }

  /// Order ids whose looping new-order sound is still going on this phone.
  /// FLAG_INSISTENT keeps the sound alive until something cancels it, so the
  /// market needs both a way to see that it is ringing and a way to stop it.
  final Set<String> _ringingOrders = <String>{};

  bool get alertRinging => _ringingOrders.isNotEmpty;
  int get ringingCount => _ringingOrders.length;
  String? get ringingOrderId =>
      _ringingOrders.isEmpty ? null : _ringingOrders.first;

  /// One notification id for every new-order alert.
  ///
  /// Android plays one alarm-stream sound at a time, so one notification per
  /// order meant two orders arriving together rang once and left a silent
  /// notification behind. One id, re-posted with the running count, rings once
  /// for the batch and updates in place.
  static const int newOrderAlertId = 77001;

  /// Ring the looping alert for the orders that are new to this phone.
  void _ringNewOrders() {
    final fresh = orders.where(
      (o) =>
          o.status == OrderStatus.awaitingMerchant &&
          !_knownOrderIds.contains(o.id),
    );
    if (fresh.isEmpty) return;
    for (final order in fresh) {
      _knownOrderIds.add(order.id);
      _ringingOrders.add(order.id);
    }
    final ringing = [
      for (final order in orders)
        if (_ringingOrders.contains(order.id)) order,
    ];
    final codes = [for (final order in ringing) order.code];
    final title = ringing.length == 1
        ? 'طلب جديد 🔔'
        : '${ringing.length} طلبات جديدة 🔔';
    final body = ringing.length == 1
        ? 'طلب ${codes.first} — ${ringing.first.lines.length} صنف بانتظار التأكيد'
        : '${codes.join('، ')} — بانتظار التأكيد';
    unawaited(NotificationService.instance.showAlert(
      id: newOrderAlertId,
      title: title,
      body: body,
      payload: ringing.isEmpty ? null : ringing.first.id,
    ));
    notifyListeners();
  }

  /// Test seam: run the ring pass without a server.
  @visibleForTesting
  void ringNewOrdersForTest() => _ringNewOrders();

  /// Test seam: forget which orders rang and which are still ringing.
  @visibleForTesting
  void resetAlertsForTest() {
    _knownOrderIds.clear();
    _ringingOrders.clear();
    notifyListeners();
  }

  /// Stop the looping sound. Called when the app comes back to the front, when
  /// the merchant opens the order it is about, and from «إيقاف الصوت».
  Future<void> stopAlertSound({String? orderId}) async {
    if (_ringingOrders.isEmpty) return;
    final targets = orderId == null
        ? _ringingOrders.toList()
        : (_ringingOrders.contains(orderId) ? <String>[orderId] : <String>[]);
    if (targets.isEmpty) return;
    for (final id in targets) {
      _ringingOrders.remove(id);
    }
    // One notification carries them all, so it goes once, when the last one
    // stops ringing.
    if (_ringingOrders.isEmpty) {
      await NotificationService.instance.cancelAlert(newOrderAlertId);
    }
    notifyListeners();
  }

  /// Test seam: pretend these orders are ringing.
  @visibleForTesting
  void markRingingForTest(List<String> orderIds) {
    _ringingOrders
      ..clear()
      ..addAll(orderIds);
    notifyListeners();
  }

  Future<void> completeLogin() async {
    authReady = true;
    notifyListeners();
    // Bind this device's push token to the account that just signed in.
    unawaited(PushService.syncFromSession());
    await refreshStaffPermissions();
    _ordersCursor = null;
    await refresh();
    await refreshCategories();
    startLiveOrders();
  }

  /// Preview-only shortcut. Used by the login screen's demo button,
  /// never shown when Supabase is configured.
  void quickDemoLogin() {
    if (!AppConfig.isDemo) return;
    authReady = true;
    notifyListeners();
    unawaited(refresh());
    unawaited(refreshCategories());
  }

  /// Catalog categories the merchant manages (add / rename / delete).
  List<Category> categories = [];

  /// Raw category rows by id (sort order and the merchant lock).
  Map<String, Map<String, dynamic>> categoryRaw = {};

  Future<void> refreshCategories() async {
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      // Page the whole table: the old single read stopped at 100 rows.
      final rows = <Map<String, dynamic>>[];
      for (var page = 0; page < 20; page++) {
        final batch = await supabase.selectOrNull(
          'categories',
          orderBy: 'sort',
          ascending: true,
          limit: 300,
          offset: page * 300,
          timeoutSeconds: 30,
        );
        if (batch == null) {
          if (page == 0) {
            loadError = 'مقدرناش نحمّل التصنيفات';
          }
          break;
        }
        rows.addAll(batch);
        if (batch.length < 300) break;
      }
      if (rows.isNotEmpty) {
        categoryRaw = {
          for (final row in rows) row['id']?.toString() ?? '': row
        };
        // The merchant keeps every department, hidden ones included: this is
        // the list he manages, and a hidden department has to stay reachable
        // so a product sitting in it can still be moved out.
        categories = [for (final row in rows) categoryFromRow(row)];
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('m.categories');
      if (raw == null) {
        categories = List<Category>.from(demoCategories);
        await _persistCategories();
      } else {
        categories = [
          for (final m in (jsonDecode(raw) as List<dynamic>)
              .cast<Map<String, dynamic>>())
            Category(
              id: m['id']?.toString() ?? '',
              name: m['name']?.toString() ?? '',
              imageUrl: m['image_url']?.toString() ?? '',
              emoji: (m['emoji']?.toString() ?? '').isNotEmpty
                  ? m['emoji'].toString()
                  : '🛒',
              colors: const [kSky, kBlue],
            ),
        ];
      }
    }
    notifyListeners();
  }

  Future<void> _persistCategories() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'm.categories',
      jsonEncode([
        for (final c in categories)
          {
            'id': c.id,
            'name': c.name,
            'emoji': c.emoji,
            'image_url': c.imageUrl
          },
      ]),
    );
  }

  /// Create or rename a category. Returns an error message or null.
  Future<String?> upsertCategory(Category category) async {
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      final result = await supabase.invoke('merchant/upsert-category', {
        'id': category.id,
        'name': category.name,
        'emoji': category.emoji,
        'image_url': category.imageUrl,
      });
      if (result?['ok'] != true) {
        return result?['error']?.toString() ??
            'مقدرناش نحفظ التصنيف: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
      }
    } else {
      final i = categories.indexWhere((c) => c.id == category.id);
      if (i >= 0) {
        categories[i] = category;
      } else {
        categories.add(category);
      }
      await _persistCategories();
    }
    await refreshCategories();
    return null;
  }

  /// The brands the catalogue knows, in the order the merchant arranged:
  /// `featured_sort` ascending, unnumbered ones after, then by name.
  List<({String id, String name})> brandOrder = const [];

  Future<void> loadBrandOrder() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) {
      brandOrder = const [];
      notifyListeners();
      return;
    }
    final rows = await supabase.selectOrNull(
      'brands',
      columns: 'id,name,featured_sort',
      orderBy: 'featured_sort',
      ascending: true,
      limit: 2000,
    );
    if (rows == null) return;
    final list = [
      for (final row in rows)
        if ((row['id']?.toString() ?? '').isNotEmpty)
          (id: row['id'].toString(), name: row['name']?.toString() ?? ''),
    ];
    brandOrder = list;
    notifyListeners();
  }

  /// Saves the order the merchant arranged: the ids in the order they should
  /// read, top to bottom. Returns an error message or null.
  Future<String?> reorder(String table, List<String> ids) async {
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      final result = await supabase.invoke('merchant/reorder', {
        'table': table,
        'ids': ids,
      });
      if (result?['ok'] != true) {
        return result?['error']?.toString() ??
            'مقدرناش نحفظ الترتيب: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
      }
    } else {
      // Demo: the order lives in memory and in the saved category list.
      final byId = {for (final c in categories) c.id: c};
      final ordered = [
        for (final id in ids)
          if (byId[id] != null) byId[id]!
      ];
      if (table == 'categories' && ordered.isNotEmpty) {
        categories = [
          ...ordered,
          ...categories.where((c) => !ids.contains(c.id)),
        ];
        await _persistCategories();
      }
    }
    if (table == 'categories') {
      await refreshCategories();
    } else {
      await loadBrandOrder();
    }
    return null;
  }

  /// Delete a category. Products keep selling with no category.
  /// Returns an error message or null.
  Future<String?> deleteCategory(String id) async {
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      final result =
          await supabase.invoke('merchant/delete-category', {'id': id});
      if (result?['ok'] != true) {
        return result?['error']?.toString() ??
            'مقدرناش نمسح التصنيف: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
      }
    } else {
      categories.removeWhere((c) => c.id == id);
      await _persistCategories();
    }
    await refreshCategories();
    return null;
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

  /// مسح حساب: التاجر بيمسح حسابه هو، أو المالك بيمسح حساب موظف.
  ///
  /// المسح بيحصل على السيرفر (دالة `merchant-delete-account`): الحساب بيتقفل
  /// وميقدرش يدخل تاني، وبياناته الشخصية بتتشال. الطلبات والفلوس بتفضل،
  /// وسجل الحركة بيفضل فيه اسمه على اللي عمله.
  /// بيرجع رسالة خطأ أو null لو نجح.
  Future<String?> deleteMerchantAccount({String? staffUserId}) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return 'محتاج نت عشان نمسح الحساب';
    final result = await supabase.invoke('merchant/delete-account', {
      if (staffUserId != null && staffUserId.isNotEmpty)
        'staff_user_id': staffUserId,
    });
    if (result?['ok'] != true) {
      return result?['error']?.toString() ??
          supabase.lastError ??
          'مقدرناش نمسح الحساب — جرّب تاني';
    }
    final self = result?['self'] == true;
    if (self) await logout();
    return null;
  }

  Future<void> logout() async {
    stopLiveOrders();
    await SupabaseService.instance.client?.auth.signOut();
    authReady = false;
    notifyListeners();
  }

  Future<void> boot() async {
    await SupabaseService.instance.init();
    await NotificationService.instance.init(appVariant: 'merchant');
    // A leftover looping alert from a previous run must not keep ringing now
    // that the market is looking at the app.
    unawaited(NotificationService.instance.cancelAll());
    unawaited(PushService.init(appVariant: 'merchant'));
    if (!AppConfig.isDemo && await _hasRole('merchant')) {
      ready = true;
      authReady = true;
      notifyListeners();
      unawaited(refresh());
      unawaited(refreshCategories());
      startLiveOrders();
      return;
    }
    if (AppConfig.isDemo) {
      await refresh();
      await refreshCategories();
    }
    ready = true;
    // Live mode: only a real signed-in session opens the dashboard.
    // Demo mode starts at the login screen; the quick-demo button there
    // calls quickDemoLogin().
    authReady = false;
    notifyListeners();
  }

  /// A quiet heads-up, once per stock value, that a product is running out.
  ///
  /// It never opens a popup: it posts one silent notification, the same way
  /// every other non-order notice arrives, and it does not post again for the
  /// same number until the stock actually changes.
  Future<void> _notifyLowStock() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final p in products) {
        if (p.stock > p.lowStockThreshold) continue;
        final token = (p.stock * 1000).round().toString();
        final key = 'stock.notified.${p.id}';
        if (prefs.getString(key) == token) continue;
        await prefs.setString(key, token);
        unawaited(NotificationService.instance.showSilent(
          id: ('low-stock:${p.id}').hashCode & 0x7fffffff,
          title: 'المنتج قرب يخلص',
          body: '${p.name}: باقي ${stockText(p.stock)} ${p.unit}',
          payload: 'stock:${p.id}',
        ));
      }
    } catch (_) {
      // A notification that cannot be posted must never break the refresh.
    }
  }

  Future<void> refresh() async {
    isLoading = true;
    notifyListeners();
    try {
      final supabase = SupabaseService.instance;
      if (supabase.isReady) {
        // The products query is heavy; the server answers in 5-9s and the old
        // 20s client cut-off was firing on real, successful responses.
        final prods =
            await supabase.invoke('merchant/my-products', {}, timeoutSeconds: 60);
        if (prods == null || prods['error'] != null) {
          loadError =
              'مشكلة في تحميل المنتجات: ${prods?['error'] ?? supabase.lastError ?? 'السيرفر مش بيرد'}';
        } else {
          products = [
            for (final m in (prods['products'] as List? ?? const []))
              productFromServer(m),
          ];
          unawaited(_notifyLowStock());
        }
        // Orders scheduled for opening come due even when the cron is not
        // installed: the merchant opening the app is enough. Safe to repeat.
        await supabase.rpc('release_scheduled_orders', {'p_all': false});
        final data =
            await supabase.invoke('merchant/my-orders', {}, timeoutSeconds: 60);
        if (data == null || data['error'] != null) {
          loadError =
              'مشكلة في تحميل الطلبات: ${data?['error'] ?? supabase.lastError ?? 'السيرفر مش بيرد'}';
        } else {
          loadError = null;
          orders = [
            for (final o in (data['orders'] as List? ?? const []))
              Order.fromJson(Map<String, dynamic>.from(o), products),
          ]..removeWhere((o) => merchantVisibleOrders([o]).isEmpty);
          lastOrdersSyncAt = DateTime.now();
          _ringNewOrders();
        }
        await _loadContent(supabase);
      } else {
        if (orders.isEmpty) {
          for (var i = 0; i < 3; i++) {
            orders.add(demoOrder(i + 1, OrderStatus.awaitingMerchant));
          }
        }
        final prefs = await SharedPreferences.getInstance();
        final zonesRaw = prefs.getString('m.zones');
        if (zonesRaw != null)
          managedZones = [
            for (final z in jsonDecode(zonesRaw) as List)
              Map<String, dynamic>.from(z)
          ];
        final raw = prefs.getString('m.products');
        if (raw == null) {
          if (products.isEmpty) products = List<Product>.from(demoProducts);
        } else {
          products = [
            for (final row in (jsonDecode(raw) as List))
              productFromServer(Map<String, dynamic>.from(row))
          ];
        }
      }
    } catch (error) {
      loadError = 'مشكلة في التحميل: $error';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadContent(SupabaseService supabase) async {
    offers = [
      for (final row in await supabase.select(
        'offers',
        orderBy: 'created_at',
        ascending: false,
        limit: 50,
      ))
        Map<String, dynamic>.from(row),
    ];
    banners = [
      for (final row in await supabase.select(
        'banners',
        orderBy: 'sort',
        ascending: true,
        limit: 50,
      ))
        Map<String, dynamic>.from(row),
    ];
    managedZones = [
      for (final row in await supabase.select(
        'zones',
        orderBy: 'name',
        ascending: true,
        limit: 200,
      ))
        Map<String, dynamic>.from(row),
    ];
    brands = [
      for (final row in await supabase.select(
        'brands',
        orderBy: 'sort',
        ascending: true,
        limit: 200,
      ))
        Map<String, dynamic>.from(row),
    ];
    final settings = await supabase.select(
      'store_settings',
      eqColumn: 'id',
      eqValue: 1,
      limit: 1,
    );
    if (settings.isNotEmpty) {
      storeOpen = settings.first['is_open'] as bool? ?? true;
      storeOpenLoaded = true;
      storeOpenNow = storeOpen;
      unawaited(refreshOpenNow());
      prepMinutes = (settings.first['prep_minutes'] as num?)?.toInt() ?? 20;
      final rate = (settings.first['points_per_pound'] as num?)?.toInt();
      if (rate != null && rate > 0) pointsPerPound = rate;
    }
  }

  /// Open or close the shop. Returns an error message or null.
  ///
  /// The switch is the merchant half: the customer app reads the same flag
  /// before it lets anyone check out.
  Future<String?> setStoreOpen(bool open) async {
    final supabase = SupabaseService.instance;
    final previous = storeOpen;
    storeOpen = open;
    storeOpenLoaded = true;
    notifyListeners();
    if (!supabase.isReady) return null;
    final ok = await supabase.update(
      'store_settings',
      {
        'is_open': open,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      eqColumn: 'id',
      eqValue: 1,
    );
    if (!ok) {
      storeOpen = previous;
      notifyListeners();
      return 'مقدرناش نغيّر حالة المتجر: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
    }
    await refreshOpenNow();
    return null;
  }

  /// Change how many points make one pound. Returns an error message or null.
  ///
  /// The server reads the same column inside the conversion transaction, so a
  /// saved number is the rate every customer phone uses from the next
  /// conversion on; nothing is recalculated for money already moved.
  Future<String?> setPointsPerPound(int points) async {
    final supabase = SupabaseService.instance;
    final previous = pointsPerPound;
    final next = points.clamp(1, 10000);
    if (next == previous) return null;
    pointsPerPound = next;
    notifyListeners();
    if (!supabase.isReady) return null;
    final ok = await supabase.update(
      'store_settings',
      {
        'points_per_pound': next,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      eqColumn: 'id',
      eqValue: 1,
    );
    if (!ok) {
      pointsPerPound = previous;
      notifyListeners();
      return 'مقدرناش نحفظ سعر النقاط: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
    }
    await logActivity(
      action: 'settings.points',
      entity: 'settings',
      entityLabel: 'سعر النقاط',
      details: 'من ${previous} نقطة لكل جنيه لـ ${next}',
      amountBefore: previous,
      amountAfter: next,
    );
    return null;
  }

  /// Give a customer points at the counter.
  ///
  /// The screen scans the membership QR, which carries a phone number; the
  /// server finds the customer from it and does the move, so this app never
  /// reads another person's profile. One id per tap, so a double tap credits
  /// once. Returns the new total and the name the shop sees, or null when the
  /// server refused.
  Future<({int points, String name})?> creditPointsByPhone(
    String phone,
    int points,
  ) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || points <= 0) return null;
    final requestId = 'qr-${DateTime.now().microsecondsSinceEpoch}';
    final rows = await supabase.rpcRows('credit_points_by_phone', {
      'p_phone': phone,
      'p_points': points,
      'p_request_id': requestId,
    });
    final row = (rows == null || rows.isEmpty) ? null : rows.first;
    if (row == null) return null;
    final total = (row['points_total'] as num?)?.toInt() ?? 0;
    return (points: total, name: row['customer_name']?.toString() ?? '');
  }

  /// What the counter sees about the customer behind a scanned phone: the name
  /// to read out loud, his points, and his last few ledger rows so a mistyped
  /// award is visible before he walks away. Null only when the server could not
  /// be reached; `found: false` means nobody has that phone.
  Future<CounterCustomer?> customerPointsByPhone(String phone) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return null;
    final rows = await supabase.rpcRows('merchant_customer_points', {
      'p_phone': phone,
    });
    if (rows == null) return null;
    if (rows.isEmpty) {
      return (found: false, name: '', points: 0, entries: const <CounterEntry>[]);
    }
    final first = rows.first;
    return (
      found: true,
      name: first['customer_name']?.toString() ?? '',
      points: (first['points_total'] as num?)?.toInt() ?? 0,
      // The server answers with one row that has no entry when the customer
      // exists but has never earned or spent: it carries the name and the
      // balance, and nothing to list.
      entries: [
        for (final row in rows)
          if ((row['entry_id']?.toString() ?? '').isNotEmpty)
            (
              id: row['entry_id'].toString(),
              kind: row['kind']?.toString() ?? '',
              points: (row['entry_points'] as num?)?.toInt() ?? 0,
              at: DateTime.tryParse(row['entry_at']?.toString() ?? '')?.toLocal(),
              reversible: row['reversible'] == true,
            ),
      ],
    );
  }

  /// Undo one counter award. The server writes a reversal row beside the
  /// original and refuses when the customer already spent the points; the
  /// sentence it refused with is left in [SupabaseService.lastServerMessage].
  Future<({int points, String name})?> reversePoints(String entryId) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || entryId.isEmpty) return null;
    final rows = await supabase.rpcRows('merchant_reverse_points', {
      'p_entry': entryId,
    });
    final row = (rows == null || rows.isEmpty) ? null : rows.first;
    if (row == null) return null;
    return (
      points: (row['points_total'] as num?)?.toInt() ?? 0,
      name: row['customer_name']?.toString() ?? '',
    );
  }

  /// The name of one product, read from the server when the loaded catalogue
  /// does not hold it. The banner editor needs a name to show the merchant,
  /// never an id.
  Future<String?> productNameById(String id) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady || id.isEmpty) return null;
    final rows = await supabase.selectOrNull(
      'products',
      columns: 'id,name',
      eqColumn: 'id',
      eqValue: id,
      limit: 1,
    );
    if (rows == null || rows.isEmpty) return null;
    final name = rows.first['name']?.toString() ?? '';
    return name.isEmpty ? null : name;
  }

  /// Change the prep time every order card counts down from. Returns an
  /// error message or null. Kept on the server so every staff phone agrees.
  Future<String?> setPrepMinutes(int minutes) async {
    final supabase = SupabaseService.instance;
    final previous = prepMinutes;
    final next = minutes.clamp(5, 120);
    if (next == previous) return null;
    prepMinutes = next;
    notifyListeners();
    if (!supabase.isReady) return null;
    final ok = await supabase.update(
      'store_settings',
      {
        'prep_minutes': next,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      eqColumn: 'id',
      eqValue: 1,
    );
    if (!ok) {
      prepMinutes = previous;
      notifyListeners();
      return 'مقدرناش نحفظ وقت التجهيز: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
    }
    return null;
  }

  /// Insert or update one content row (offers/banners/zones). The RLS
  /// policies restrict writes to merchant accounts. Returns an error or null.
  Future<String?> saveContentRow(String table, Map<String, dynamic> row) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) {
      if (table != 'zones') return 'السيرفر مش متصل';
      final saved = Map<String, dynamic>.from(row);
      saved['id'] ??= newUuid();
      final i = managedZones.indexWhere((z) => z['id'] == saved['id']);
      if (i < 0) {
        managedZones.add(saved);
      } else {
        managedZones[i] = saved;
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('m.zones', jsonEncode(managedZones));
      notifyListeners();
      return null;
    }
    final payload = Map<String, dynamic>.from(row);
    final id = payload.remove('id')?.toString();
    final ok = (id == null || id.isEmpty)
        ? await supabase.insert(table, payload)
        : await supabase.upsert(table, {...payload, 'id': id});
    if (!ok) {
      return saveFailedText(
        serverMessage: supabase.lastServerMessage,
        serverCode: supabase.lastServerCode,
        action: 'نحفظ',
      );
    }
    await refresh();
    return null;
  }

  Future<String?> deleteContentRow(String table, String id) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) {
      if (table != 'zones') return 'السيرفر مش متصل';
      managedZones.removeWhere((z) => z['id'] == id);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('m.zones', jsonEncode(managedZones));
      notifyListeners();
      return null;
    }
    final ok = await supabase.deleteRows(table, eqColumn: 'id', eqValue: id);
    if (!ok) {
      return saveFailedText(
        serverMessage: supabase.lastServerMessage,
        serverCode: supabase.lastServerCode,
        action: 'نمسح',
      );
    }
    await refresh();
    return null;
  }

  /// Change a few columns on one existing content row (the on/off switch and
  /// anything edited in place). An update, never an upsert: an upsert would
  /// have to write every column of the row.
  Future<String?> updateContentRow(
    String table,
    String id,
    Map<String, dynamic> values,
  ) async {
    final supabase = SupabaseService.instance;
    final client = supabase.client;
    if (!supabase.isReady || client == null) {
      if (table != 'zones') return 'السيرفر مش متصل';
      final i = managedZones.indexWhere((z) => z['id']?.toString() == id);
      if (i >= 0) {
        managedZones[i] = {...managedZones[i], ...values};
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('m.zones', jsonEncode(managedZones));
        notifyListeners();
        return null;
      }
      return 'السيرفر مش متصل';
    }
    try {
      await client.from(table).update(values).eq('id', id);
    } catch (error) {
      return saveFailedText(error: error, action: 'نحفظ');
    }
    await _loadContent(supabase);
    notifyListeners();
    return null;
  }

  /// Load only the brands. The product editor needs the list to offer a
  /// brand, and it may open before the content tab has ever been visited.
  Future<void> refreshBrands() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    try {
      brands = [
        for (final row in await supabase.select(
          'brands',
          orderBy: 'sort',
          ascending: true,
          limit: 200,
        ))
          Map<String, dynamic>.from(row),
      ];
      notifyListeners();
    } catch (error) {
      debugPrint('brands load failed: $error');
    }
  }

  // ── Customer reviews ────────────────────────────────────────────────────
  /// Every review customers left, newest first, as raw rows.
  List<Map<String, dynamic>> reviews = [];
  bool reviewsLoading = false;
  String? reviewsError;

  Future<void> refreshReviews() async {
    final supabase = SupabaseService.instance;
    reviewsLoading = true;
    reviewsError = null;
    notifyListeners();
    if (!supabase.isReady) {
      reviews = [];
      reviewsLoading = false;
      notifyListeners();
      return;
    }
    try {
      final rows = await supabase.select(
        'product_reviews',
        columns: 'id,product_id,name,stars,body,created_at',
        orderBy: 'created_at',
        limit: 300,
      );
      reviews = [for (final row in rows) Map<String, dynamic>.from(row)];
    } catch (error) {
      reviewsError = 'مقدرناش نحمّل التقييمات: $error';
    } finally {
      reviewsLoading = false;
      notifyListeners();
    }
  }

  /// Delete one review. Reports back when the server refused the delete
  /// instead of pretending it went through.
  Future<String?> deleteReview(String id) async {
    final supabase = SupabaseService.instance;
    final client = supabase.client;
    if (!supabase.isReady || client == null) return 'السيرفر مش متصل';
    try {
      final removed = await client
          .from('product_reviews')
          .delete()
          .eq('id', id)
          .select('id');
      if ((removed as List).isEmpty) {
        return 'السيرفر رفض مسح التقييم — صلاحية المسح للتاجر لسه مش مفعّلة';
      }
    } catch (error) {
      return saveFailedText(error: error, action: 'نمسح التقييم');
    }
    reviews.removeWhere((row) => row['id']?.toString() == id);
    notifyListeners();
    return null;
  }

  Order demoOrder(int id, OrderStatus status) {
    final lines = <CartLine>[
      CartLine(
          product: demoProducts[id % demoProducts.length],
          quantity: 1 + (id % 2)),
      CartLine(
          product: demoProducts[(id + 1) % demoProducts.length], quantity: 2),
    ];
    final total = lines.fold<double>(0, (s, l) => s + l.total);
    return Order(
      id: 'osm-demo-$id',
      code: 'OSM-D$id',
      lines: lines,
      subtotal: total,
      deliveryFee: 12,
      discount: 0,
      total: total + 12,
      paymentMethod: id.isEven ? PaymentMethod.card : PaymentMethod.cash,
      paymentState:
          id.isEven ? PaymentState.authorized : PaymentState.cashOnDelivery,
      status: status,
      createdAt: DateTime.now(),
      address: Address(
          label: 'البيت',
          details: 'مدينة القاهرة الجديدة',
          zoneName: 'محافظة القاهرة'),
      zoneName: 'محافظة القاهرة',
      etaMinutes: 30,
    );
  }

  Order orderById(String id) => orders.firstWhere((o) => o.id == id);

  /// The order with this id, or null when it is gone. The live refresh can drop
  /// an order while its page is open, and that page must not crash.
  Order? orderOrNull(String id) {
    for (final order in orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  void setName(String name) {
    merchantName = name.isEmpty ? 'متجرك' : name;
    notifyListeners();
  }

  List<Order> get activeOrders =>
      orders.where((o) => o.status == OrderStatus.awaitingMerchant).toList();

  List<Order> get preparingOrders =>
      orders.where((o) => o.status == OrderStatus.confirmed).toList();

  /// Never show a raw exception to the merchant: no status codes, no stack
  /// text, no English. Anything that looks like a thrown error becomes the
  /// fallback sentence.
  static String _cleanError(Object? raw, String fallback) {
    final text = raw?.toString().trim() ?? '';
    if (text.isEmpty) return fallback;
    final looksRaw = text.contains('FunctionsHttpException') ||
        text.contains('status:') ||
        text.contains('Exception') ||
        text.contains('details:') ||
        text.contains('reasonPhrase') ||
        RegExp(r'^[A-Za-z]').hasMatch(text);
    return looksRaw ? fallback : text;
  }

  Future<String?> confirmOrder(String id) async {
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      // Confirmation only — the held money is captured when the order is
      // marked ready (update-status → onTheWay).
      var result = await supabase.invoke('merchant/confirm-order', {
        'order_id': id,
      });
      if (result?['ok'] != true) {
        // The server refuses while a substitute offer waits for the customer.
        // Never hold the merchant's own confirmation behind the customer's
        // silence: take the offer back, then confirm.
        final pending = _pendingOfferLines(id);
        if (pending.isNotEmpty) {
          for (final lineId in pending) {
            await withdrawSubstitute(lineId, reload: false);
          }
          await refresh();
          result = await supabase.invoke('merchant/confirm-order', {
            'order_id': id,
          });
        }
      }
      if (result?['ok'] != true) {
        final serverError = result?['error']?.toString() ?? '';
        if (serverError.isNotEmpty) return serverError;
        return _cleanError(supabase.lastError,
            'مقدرناش نأكد الطلب دلوقتي — جرّب تاني بعد لحظة');
      }
    } else {
      final index = orders.indexWhere((o) => o.id == id);
      if (index < 0) return 'الطلب غير موجود';
      final order = orders[index].copyWith(status: OrderStatus.confirmed);
      orders[index] = order;
      if (order.paymentState == PaymentState.authorized) {
        if (order.isTestPayment) {
          // No gateway behind a test order: the hold becomes the payment here,
          // and the database syncs its own payments row from the order.
          await SupabaseService.instance.update(
            'orders',
            {
              'payment_state': 'captured',
              'captured_at': DateTime.now().toUtc().toIso8601String(),
            },
            eqColumn: 'id',
            eqValue: id,
          );
        } else {
          await PaymentService.instance.capture(
            orderId: id,
            reference: order.paymentReference,
            amount: order.total,
          );
        }
      }
    }
    // الشيفت: الطلب بيتسجل على الشيفت المفتوح. لو مفيش شيفت مفتوح، التطبيق
    // بيفتح واحد بنقدية صفرية وبيقول للكاشير إنه عمل كده.
    final shift = await _stampShiftOnOrder(id);
    await NotificationService.instance.cancelAlert(id.hashCode & 0x7fffffff);
    await refresh();
    await logActivity(
      action: 'order.confirm',
      entity: 'order',
      entityId: id,
      entityLabel: orderOrNull(id)?.code ?? id,
      // حركات الموظفين بتوري الشيفت كمان، مش الكاشير بس.
      details: shift == null
          ? 'أكد الطلب واستلمه'
          : 'أكد الطلب واستلمه — شيفت ${_shiftLabel(shift)}',
    );
    return null;
  }

  String _shiftLabel(StoreShift shift) {
    final at = shift.openedAt.toLocal();
    final day = '${at.day}/${at.month}';
    final hh = at.hour.toString().padLeft(2, '0');
    final mm = at.minute.toString().padLeft(2, '0');
    return '$day $hh:$mm';
  }

  /// يسجّل الطلب على الشيفت والكاشير اللي أكده. بيفتح شيفت لو مفيش واحد
  /// مفتوح — بنقدية افتتاحية صفرية — عشان مفيش طلب يفضل من غير شيفت.
  Future<StoreShift?> _stampShiftOnOrder(String orderId) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return null;
    final shifts = ShiftStore.instance;
    var shift = shifts.openShift;
    if (shift == null) {
      final error = await shifts.open(0);
      if (error == null) {
        shift = shifts.openShift;
        shiftAutoOpened = true;
        notifyListeners();
      }
    }
    if (shift == null) return null;
    final client = supabase.client;
    final user = client?.auth.currentUser;
    final meta = user?.userMetadata ?? const <String, dynamic>{};
    final name = (meta['name'] ?? meta['full_name'] ?? user?.email ?? '')
        .toString()
        .trim();
    await supabase.update(
      'orders',
      {
        'shift_id': shift.id,
        if (user != null) 'confirmed_by': user.id,
        if (name.isNotEmpty) 'confirmed_by_name': name,
      },
      eqColumn: 'id',
      eqValue: orderId,
    );
    return shift;
  }

  List<String> _pendingOfferLines(String orderId) {
    final order = orderOrNull(orderId);
    if (order == null) return const [];
    return [
      for (final line in order.lines)
        if (line.lineStatus == 'substitute_offered' && line.lineId.isNotEmpty)
          line.lineId,
    ];
  }

  /// Take a substitute offer back and leave the line as a plain item, so the
  /// order can be confirmed or a different offer made.
  /// The shop alerts the customer again about a substitution offer that is
  /// still waiting. The server owns the rules — one nudge per offer, and one
  /// per order every ten minutes — so a second tap comes back with the reason
  /// instead of ringing the customer twice. Returns an error message or null.
  Future<String?> nudgeSubstitution(String orderId, String lineId) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return 'مش قادر أبعت التنبيه دلوقتي، جرّب تاني';
    final result = await supabase.invoke('merchant/nudge-substitution', {
      'order_id': orderId,
      'line_id': lineId,
    });
    if (result?['ok'] == true) return null;
    // The merchant sees one plain sentence. The technical answer (a 404 because
    // the function is not deployed, a 500, a dropped connection) goes to the
    // log where we can read it, never onto his screen.
    final raw = result?['error']?.toString() ?? '';
    debugPrint('nudge-substitution failed: $raw | ${supabase.lastError}');
    return _plainNudge(raw);
  }

  /// The nudge's own answers, in the merchant's words. Anything that is not one
  /// of ours falls back to the one sentence that is always true.
  static String _plainNudge(String raw) {
    if (raw.contains('اتنبّه') || raw.contains('استنى')) {
      return 'العميل اتنبّه على العرض ده خلاص — مش هينفع نبعت تاني';
    }
    if (raw.contains('بديل')) return 'العميل رد خلاص على البديل';
    if (raw.contains('مش موجود')) return 'الطلب أو الصنف مش موجود دلوقتي';
    return 'مش قادر أبعت التنبيه دلوقتي، جرّب تاني';
  }

  Future<String?> withdrawSubstitute(String lineId,
      {bool reload = true}) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return 'سحب العرض بيشتغل مع السيرفر بس';
    final ok = await supabase.update(
      'order_lines',
      {
        'status': 'ok',
        'substitute_product_id': null,
        'substitute_name': '',
        'substitute_price': null,
        'substitute_image_url': null,
      },
      eqColumn: 'id',
      eqValue: lineId,
    );
    if (!ok) {
      return _cleanError(
          supabase.lastError, 'مقدرناش نسحب عرض التبديل — جرّب تاني');
    }
    if (reload) await refresh();
    return null;
  }

  /// Offer the customer a substitute for one order line (pre-confirmation
  /// only). The customer's answer arrives as a server notification and the
  /// order list refreshes.
  Future<String?> proposeSubstitute({
    required String orderId,
    required String lineId,
    String? substituteProductId,
    String? substituteName,
    double? substitutePrice,
    String? substituteImageUrl,
    List<Map<String, dynamic>>? options,
  }) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return 'التبديل بيشتغل مع السيرفر بس';
    final result = await supabase.invoke('merchant/propose-substitute', {
      'order_id': orderId,
      'line_id': lineId,
      if (substituteProductId != null)
        'substitute_product_id': substituteProductId,
      if (substituteName != null) 'substitute_name': substituteName,
      if (substitutePrice != null) 'substitute_price': substitutePrice,
      if (substituteImageUrl != null)
        'substitute_image_url': substituteImageUrl,
      if (options != null && options.length > 1) 'options': options,
    });
    if (result?['ok'] != true) {
      final raw = result?['error']?.toString() ?? '';
      // Our own refusals (an out-of-stock option, an already-confirmed order)
      // are Arabic and actionable; anything else is a technical failure and
      // stays in the log.
      final cleaned = _cleanError(raw.isEmpty ? supabase.lastError : raw,
          'مقدرناش نبعت عرض التبديل — جرّب تاني');
      if (cleaned != raw) {
        debugPrint('propose-substitute failed: $raw | ${supabase.lastError}');
      }
      return cleaned;
    }
    await refresh();
    return null;
  }

  Future<String?> rejectOrder(String id) async {
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      final result = await supabase.invoke('merchant/reject-order', {
        'order_id': id,
      });
      if (result?['ok'] != true) {
        return result?['error']?.toString() ??
            _cleanError(supabase.lastError, 'مقدرناش نلغي الطلب — جرّب تاني');
      }
    } else {
      final index = orders.indexWhere((o) => o.id == id);
      if (index < 0) return 'الطلب غير موجود';
      final order = orders[index].copyWith(status: OrderStatus.cancelled);
      orders[index] = order;
      // A test order holds nothing, so there is nothing to release.
      if (order.paymentState == PaymentState.authorized &&
          !order.isTestPayment) {
        await PaymentService.instance
            .voidHold(reference: order.paymentReference);
      }
    }
    await NotificationService.instance.cancelAlert(id.hashCode & 0x7fffffff);
    await refresh();
    await logActivity(
      action: 'order.cancel',
      entity: 'order',
      entityId: id,
      entityLabel: orderOrNull(id)?.code ?? id,
      details: 'ألغى الطلب',
    );
    return null;
  }

  Future<String?> startPreparing(String id) async {
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      final result = await supabase.invoke('merchant/update-status', {
        'order_id': id,
        'status': 'preparing',
      }, timeoutSeconds: 60);
      if (result?['ok'] != true) {
        return result?['error']?.toString() ??
            'مقدرناش نحدّث الحالة: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
      }
    } else {
      final index = orders.indexWhere((o) => o.id == id);
      if (index >= 0)
        orders[index] = orders[index].copyWith(status: OrderStatus.preparing);
    }
    await refresh();
    await logActivity(
      action: 'order.status',
      entity: 'order',
      entityId: id,
      entityLabel: orderOrNull(id)?.code ?? id,
      details: 'بدأ تجهيز الطلب',
    );
    return null;
  }

  /// «تم التجهيز»: the order leaves the shop and a captain can carry it.
  /// The server captures any authorized hold before it lets the status move.
  Future<String?> markReady(String id) async {
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      final result = await supabase.invoke(
        'merchant/update-status',
        {'order_id': id, 'status': 'onTheWay'},
        timeoutSeconds: 60,
      );
      if (result?['ok'] != true) {
        return result?['error']?.toString() ??
            'مقدرناش نحدّد الطلب جاهز: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
      }
    } else {
      final index = orders.indexWhere((o) => o.id == id);
      if (index >= 0) {
        orders[index] = orders[index].copyWith(status: OrderStatus.onTheWay);
      }
    }
    await refresh();
    await logActivity(
      action: 'order.status',
      entity: 'order',
      entityId: id,
      entityLabel: orderOrNull(id)?.code ?? id,
      details: 'الطلب بقى جاهز للكابتن',
    );
    return null;
  }

  /// The market weighed a line: send the scale weight and take back the
  /// recomputed money.
  ///
  /// The arithmetic runs on the server, in merchant_set_line_weight, so the
  /// total the customer is charged is the total stored with the order - not a
  /// number the phone worked out and hoped the server agreed with.
  Future<String?> setLineWeight(
    String orderId,
    String productId,
    double kilos,
  ) async {
    final weight = roundWeight(kilos);
    if (weight <= 0) return 'الوزن لازم يكون أكبر من صفر';
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      final result = await supabase.rpc('merchant_set_line_weight', {
        'p_order_id': orderId,
        'p_product_id': productId,
        'p_actual_weight': weight,
      });
      if (result == null || result['ok'] != true) {
        return result?['error']?.toString() ??
            'مقدرناش نسجل الوزن: ${supabase.lastServerMessage ?? supabase.lastError ?? 'السيرفر مش بيرد'}';
      }
    } else {
      // Demo mode: the same arithmetic the function does, so the screen and
      // the server cannot disagree about how the total is built.
      final index = orders.indexWhere((o) => o.id == orderId);
      if (index < 0) return 'الطلب غير موجود';
      final order = orders[index];
      final lines = [for (final line in order.lines) line];
      final target = lines.indexWhere((line) => line.product.id == productId);
      if (target < 0) return 'السطر مش موجود في الطلب';
      lines[target].actualQuantity = weight;
      lines[target].quantity = weight;
      final subtotal =
          roundMoney(lines.fold<double>(0, (sum, line) => sum + line.total));
      orders[index] = order.copyWith(
        lines: lines,
        subtotal: subtotal,
        total: roundMoney(
            subtotal + order.vatAdded + order.deliveryFee - order.discount),
      );
    }
    await refresh();
    return null;
  }

  Future<String?> upsertProducts(List<Product> newProducts) async {
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      final body = newProducts
          .map((p) => {
                'id': p.id,
                'name': p.name,
                'emoji': p.emoji,
                'subtitle': p.subtitle,
                'barcode': p.barcode,
                'stock': p.stock,
                'vat_percent': p.vatPercent,
                'vat_included': p.vatIncluded,
                'low_stock_threshold': p.lowStockThreshold,
                'image_url': p.imageUrl,
                'price': p.price,
                'unit': p.unit,
                'category_id': p.categoryId,
                'shop_id': p.shopName,
                'is_popular': p.isPopular,
              })
          .toList();
      final result =
          await supabase.invoke('merchant/upsert-products', {'products': body});
      if (result?['ok'] != true)
        return result?['error']?.toString() ??
            supabase.lastError ??
            'تعذر حفظ المنتجات';
    } else {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('m.products');
      final list = raw == null
          ? [for (final p in products) _productJson(p)]
          : (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
      final byId = {for (final p in list) p['id']: p};
      for (final p in newProducts) {
        byId[p.id] = _productJson(p);
      }
      await prefs.setString('m.products', jsonEncode(byId.values.toList()));
    }
    // السجل: كل منتج اتغيّر سعره أو اسمه بيتكتب بحركة باسم اللي عدّله، قبل
    // ما القايمة تتحدّث في الذاكرة (بعدها مفيش حاجة تتقارن).
    final logged = <String>{};
    for (final p in newProducts) {
      final i = products.indexWhere((x) => x.id == p.id);
      if (i < 0) {
        if (logged.add(p.id)) {
          await logActivity(
            action: 'product.edit',
            entity: 'product',
            entityId: p.id,
            entityLabel: p.name,
            details: 'أضاف منتج جديد بسعر ${p.price} ج.م',
          );
        }
        continue;
      }
      final before = products[i];
      if ((before.price - p.price).abs() > 0.009) {
        await logActivity(
          action: 'product.price',
          entity: 'product',
          entityId: p.id,
          entityLabel: p.name,
          details: 'من ${before.price} لـ ${p.price} ج.م',
          amountBefore: before.price,
          amountAfter: p.price,
        );
      } else if (before.name != p.name ||
          before.stock != p.stock ||
          before.categoryId != p.categoryId ||
          before.unit != p.unit) {
        final parts = <String>[
          if (before.name != p.name) 'الاسم من «${before.name}» لـ «${p.name}»',
          if (before.stock != p.stock) 'المخزون من ${before.stock} لـ ${p.stock}',
          if (before.unit != p.unit) 'الوحدة من ${before.unit} لـ ${p.unit}',
          if (before.categoryId != p.categoryId) 'غيّر القسم',
        ];
        await logActivity(
          action: 'product.edit',
          entity: 'product',
          entityId: p.id,
          entityLabel: p.name,
          details: parts.join(' · '),
        );
      }
    }
    for (final p in newProducts) {
      final i = products.indexWhere((x) => x.id == p.id);
      if (i >= 0) {
        products[i] = p;
      } else {
        products.add(p);
      }
    }
    notifyListeners();
    return null;
  }

  Map<String, dynamic> _productJson(Product p) => {
        'id': p.id,
        'name': p.name,
        'emoji': p.emoji,
        'subtitle': p.subtitle,
        'barcode': p.barcode,
        'image_url': p.imageUrl,
        'stock': p.stock,
        'vat_percent': p.vatPercent,
        'vat_included': p.vatIncluded,
        'low_stock_threshold': p.lowStockThreshold,
        'category_id': p.categoryId,
        'price': p.price,
        'unit': p.unit,
        'shop_id': p.shopName,
        'is_popular': p.isPopular
      };

  /// Delete one product. Returns an error message or null on success.
  Future<String?> deleteProduct(String id) async {
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      final result =
          await supabase.invoke('merchant/delete-product', {'id': id});
      if (result?['ok'] != true) {
        return result?['error']?.toString() ??
            'مقدرناش نمسح المنتج: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('m.products');
      final list = raw == null
          ? [for (final p in products) _productJson(p)]
          : (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
      list.removeWhere((p) => p['id'] == id);
      await prefs.setString('m.products', jsonEncode(list));
    }
    products.removeWhere((p) => p.id == id);
    notifyListeners();
    return null;
  }

  /// Uploads a product photo to Supabase Storage and returns its public URL.
  /// In demo mode the local file path is returned so the photo still shows.
  /// Returns null when the upload failed (loud — caller shows a message).
  Future<String?> uploadProductImage(
    List<int> bytes,
    String extension, {
    String? localPath,
  }) async {
    final supabase = SupabaseService.instance;
    final client = supabase.client;
    if (!supabase.isReady || client == null) return localPath;
    try {
      // WebP at 1200px before it leaves the phone, and the original if that
      // conversion fails: a merchant must never lose an upload to it.
      final prepared = await prepareImageForUpload(
        bytes,
        originalExtension: extension,
        maxWidth: kProductImageWidth,
      );
      final path =
          'products/${DateTime.now().millisecondsSinceEpoch}.${prepared.extension}';
      await client.storage.from('product-images').uploadBinary(
            path,
            prepared.bytes,
            fileOptions: FileOptions(
                upsert: true, contentType: prepared.contentType),
          );
      return client.storage.from('product-images').getPublicUrl(path);
    } catch (error) {
      debugPrint('Product image upload failed: $error');
      SupabaseService.instance.lastError = 'رفع الصورة فشل: $error';
      return null;
    }
  }

  /// Upload an image the merchant picked for a home card (a banner or an
  /// offer card) and return its public URL. Same public bucket as the product
  /// photos, in its own folder so the two never mix.
  Future<String?> uploadContentImage(List<int> bytes, String extension) async {
    final supabase = SupabaseService.instance;
    final client = supabase.client;
    if (!supabase.isReady || client == null) return null;
    try {
      // A banner or an offer card is wider than a product photo, and it goes
      // through the same WebP conversion.
      final prepared = await prepareImageForUpload(
        bytes,
        originalExtension: extension,
        maxWidth: kContentImageWidth,
      );
      final path =
          'content/${DateTime.now().millisecondsSinceEpoch}.${prepared.extension}';
      await client.storage.from('product-images').uploadBinary(
            path,
            prepared.bytes,
            fileOptions: FileOptions(
                upsert: true, contentType: prepared.contentType),
          );
      return client.storage.from('product-images').getPublicUrl(path);
    } catch (error) {
      debugPrint('Content image upload failed: $error');
      SupabaseService.instance.lastError = 'رفع الصورة فشل: $error';
      return null;
    }
  }

  // ── Order split ─────────────────────────────────────────────────────────
  // The owner's rule: a big order is shared between drivers by weight. The
  // arithmetic and the plan live on the server (plan_order_split); the app
  // reads the plan, lets the merchant move items between drivers, and writes
  // order_lines.driver_id / split_slot. Nothing here changes the tables or
  // the functions the delivery side owns.

  /// نظام التوزيع: ١ = المحل يبعت الطلب للكابتن، ٢ = الطلب يظهر لكل الكباتن
  /// وأول واحد يقبله بياخده. مخزّن في delivery_settings تحت المفتاح
  /// `dispatch_mode` كرقم، فالتغيير بيوصل لكل التليفونات من غير تحديث.
  int dispatchMode = 1;

  /// بيتحدد لما التطبيق يفتح شيفت لوحده وقت تأكيد طلب (مفيش شيفت مفتوح)،
  /// عشان الشاشة تقول للكاشير إنه حصل.
  bool shiftAutoOpened = false;

  /// Merchant-editable split settings, mirrored from delivery_settings 'split'.
  SplitSettings splitSettings = SplitSettings.defaults;

  /// Category id to grams, from category_weight_grams.
  Map<String, int> categoryWeights = {};

  /// Categories the delivery side marked as catch-alls (غير مصنف and the
  /// like). They are not real categories to tune, so the screen greys them
  /// instead of presenting them as something to get right.
  Set<String> categoryFallbackIds = {};

  /// The drivers the merchant can hand a load to.
  List<Map<String, dynamic>> splitDrivers = [];

  /// What a driver earns per order, by order value. Separate from the delivery
  /// fee the customer pays: this is the merchant's pay rule, stored in
  /// delivery_settings key `driver_pay` and read by whoever writes
  /// driver_earnings.
  DriverPayRule driverPay = DriverPayRule.defaults;

  /// Refunds for a split reduction are wired but off until the owner says the
  /// card path is proved. `--dart-define=SPLIT_REFUNDS=true` turns them on
  /// without a code change, and the split screen says so while they are off.
  static const bool splitRefundsEnabled =
      bool.fromEnvironment('SPLIT_REFUNDS', defaultValue: false);

  /// Loads the split settings, the category weights and the driver list.
  Future<void> refreshSplitSettings() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    final rows = await supabase.select(
      'delivery_settings',
      columns: 'key,value',
      eqColumn: 'key',
      eqValue: 'split',
      limit: 1,
    );
    if (rows.isNotEmpty) {
      final value = rows.first['value'];
      splitSettings = SplitSettings.fromJson(
          value is Map ? Map<String, dynamic>.from(value) : null);
    }
    final modeRows = await supabase.select(
      'delivery_settings',
      columns: 'key,value',
      eqColumn: 'key',
      eqValue: 'dispatch_mode',
      limit: 1,
    );
    if (modeRows.isNotEmpty) {
      final raw = modeRows.first['value'];
      final int? mode = raw is num
          ? raw.toInt()
          : int.tryParse(raw?.toString().replaceAll('"', '') ?? '');
      if (mode == 1 || mode == 2) dispatchMode = mode!;
    }
    final payRows = await supabase.select(
      'delivery_settings',
      columns: 'key,value',
      eqColumn: 'key',
      eqValue: 'driver_pay',
      limit: 1,
    );
    if (payRows.isNotEmpty) {
      driverPay = DriverPayRule.fromJson(payRows.first['value']);
    }
    final cats = await supabase.select(
      'category_weight_grams',
      columns: 'category_id,grams,is_fallback',
      limit: 300,
    );
    categoryWeights = {
      for (final row in cats)
        if (row['category_id'] != null)
          row['category_id'].toString(): (row['grams'] as num?)?.round() ?? 0,
    };
    categoryFallbackIds = {
      for (final row in cats)
        if (row['category_id'] != null && row['is_fallback'] == true)
          row['category_id'].toString(),
    };
    await refreshSplitDrivers();
    notifyListeners();
  }

  /// Driver id to name. The merchant scoreboard is the one read path that
  /// gives a merchant driver names; a plain profiles select only exposes the
  /// signed-in account, so a merchant sees no names that way.
  Future<Map<String, String>> driverNamesById() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return const {};
    // The tree's rpc returns Map<String, dynamic>?, and a failed call is null.
    // A null reply must read as "no names" rather than throw, because the
    // scoreboard is only a display path.
    final reply = await supabase.rpc('merchant_driver_scoreboard');
    final drivers = reply?['drivers'];
    final rows = drivers is List ? drivers : const [];
    return {
      for (final raw in rows)
        if (raw is Map && raw['driver_id'] != null)
          raw['driver_id'].toString(): (raw['name'] ?? '').toString(),
    };
  }

  /// The drivers the merchant can hand a load to: names from the scoreboard,
  /// vehicle type from driver_vehicles.
  Future<void> refreshSplitDrivers() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    final vehicles = await supabase.select(
      'driver_vehicles',
      columns: 'driver_id,vehicle_type,driver_active',
      limit: 200,
    );
    final byId = <String, Map<String, dynamic>>{
      for (final row in vehicles)
        if (row['driver_id'] != null) row['driver_id'].toString(): row,
    };
    // Null reply means the scoreboard call failed; the picker then shows the
    // drivers without names rather than nothing at all.
    final reply = await supabase.rpc('merchant_driver_scoreboard');
    final drivers = reply?['drivers'];
    final rows = drivers is List ? drivers : const [];
    splitDrivers = [
      for (final raw in rows)
        if (raw is Map && raw['driver_id'] != null)
          {
            'id': raw['driver_id'].toString(),
            'name': (raw['name'] ?? '').toString(),
            'phone': (raw['phone'] ?? '').toString(),
            'vehicle_type':
                (byId[raw['driver_id'].toString()]?['vehicle_type'] ?? '')
                    .toString(),
            'active': raw['active'] == true,
            'blocked': raw['blocked'] == true,
          },
    ];
    notifyListeners();
  }

  /// يحفظ نظام التوزيع في نفس صف الإعدادات اللي السيرفر بيقرأ منه.
  Future<String?> saveDispatchMode(int mode) async {
    final supabase = SupabaseService.instance;
    final previous = dispatchMode;
    dispatchMode = mode;
    notifyListeners();
    if (!supabase.isReady) return null;
    final ok = await supabase.upsert(
      'delivery_settings',
      {
        'key': 'dispatch_mode',
        'value': mode,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'key',
    );
    if (!ok) {
      dispatchMode = previous;
      notifyListeners();
      return 'مقدرناش نحفظ نظام التوزيع — جرّب تاني';
    }
    return null;
  }

  /// Writes the whole settings object back to the one jsonb row the server
  /// reads. Returns an error message or null.
  Future<String?> saveSplitSettings(SplitSettings next) async {
    final supabase = SupabaseService.instance;
    final previous = splitSettings;
    splitSettings = next;
    notifyListeners();
    if (!supabase.isReady) return null;
    final ok = await supabase.upsert(
      'delivery_settings',
      {
        'key': 'split',
        'value': next.toJson(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'key',
    );
    if (!ok) {
      splitSettings = previous;
      notifyListeners();
      return 'مقدرناش نحفظ إعدادات التقسيم: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
    }
    return null;
  }

  /// Sets the weight one item of a category falls back to. Null removes the
  /// row so the item uses the general fallback again.
  Future<String?> saveCategoryWeight(String categoryId, int? grams) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return 'السيرفر مش متصل';
    if (grams == null || grams <= 0) {
      final ok = await supabase.deleteRows(
        'category_weight_grams',
        eqColumn: 'category_id',
        eqValue: categoryId,
      );
      if (!ok) {
        return 'مقدرناش نمسح وزن القسم: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
      }
      categoryWeights.remove(categoryId);
      notifyListeners();
      return null;
    }
    final ok = await supabase.upsert(
      'category_weight_grams',
      {
        'category_id': categoryId,
        'grams': grams,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'category_id',
    );
    if (!ok) {
      return 'مقدرناش نحفظ وزن القسم: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
    }
    categoryWeights[categoryId] = grams;
    notifyListeners();
    return null;
  }

  /// The product's own weight, or null when it falls back to its category.
  Future<int?> loadProductWeight(String productId) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return null;
    final rows = await supabase.select(
      'products',
      columns: 'id,weight_grams',
      eqColumn: 'id',
      eqValue: productId,
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return (rows.first['weight_grams'] as num?)?.round();
  }

  /// Sets one product's own weight. Null puts it back on the category weight.
  Future<String?> saveProductWeight(String productId, int? grams) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return 'السيرفر مش متصل';
    final reply = await supabase.rpc('merchant_set_product_weight', {
      'p_product': productId,
      'p_grams': grams,
    });
    final saved = reply != null &&
        reply['ok'] == true &&
        (reply['weight_grams'] as num?)?.toInt() == grams;
    if (!saved) {
      return reply?['error']?.toString() ??
          'مقدرناش نحفظ وزن المنتج: ${supabase.lastServerMessage ?? supabase.lastError ?? 'السيرفر مش بيرد'}';
    }
    return null;
  }

  /// The rows the discounts screen reads on its own. The product list the
  /// merchant app loads stops at a thousand rows, so a discounted product far
  /// down the catalogue would never be in it; this query asks the database for
  /// the marked-down rows directly.
  List<Product> discountRows = [];
  bool discountsLoading = false;
  String? discountsError;

  /// Every product the shop has a discount value on, whether the promotion is
  /// switched on or off. The merchant screen lists these, so an off one is
  /// still there to switch back on. Falls back to the loaded product list when
  /// the dedicated query has not run (a test, or a build with no server).
  List<Product> get discountedProducts => discountRows.isNotEmpty
      ? discountRows
      : [for (final p in products) if (p.hasDiscountValue) p];

  /// Read the marked-down products, whatever their position in the catalogue.
  Future<void> loadDiscounts() async {
    final supabase = SupabaseService.instance;
    discountsLoading = true;
    discountsError = null;
    notifyListeners();
    final client = supabase.isReady ? supabase.client : null;
    if (client == null) {
      discountsLoading = false;
      notifyListeners();
      return;
    }
    try {
      final rows = await client
          .from('products')
          .select()
          .or('online_price.not.is.null,old_price.not.is.null')
          .eq('is_active', true)
          .order('name', ascending: true)
          .timeout(const Duration(seconds: 20));
      // Only the rows where the marked-down price is really lower: a product
      // whose online price is above its shelf price has no promotion to run.
      discountRows = [
        for (final row in (rows as List))
          if (productFromServer(Map<String, dynamic>.from(row as Map))
              case final product
              when product.hasDiscountValue)
            product
      ];
    } catch (error) {
      discountsError = 'مش قادرين نحمّل الخصومات: $error';
    }
    discountsLoading = false;
    notifyListeners();
  }

  /// Switch one product's promotion on or off. The online price stays on the
  /// row, so switching it back on restores the same number. Returns an error
  /// message or null.
  Future<String?> setDiscountActive(String productId, bool active) async {
    final supabase = SupabaseService.instance;
    final at = products.indexWhere((p) => p.id == productId);
    final inDiscounts = discountRows.indexWhere((p) => p.id == productId);
    if (at < 0 && inDiscounts < 0) return 'المنتج مش موجود في القايمة';
    final previous = at >= 0
        ? products[at]
        : discountRows[inDiscounts];
    if (previous.discountActive == active) return null;
    if (at >= 0) products[at] = previous.withDiscountActive(active);
    if (inDiscounts >= 0) {
      discountRows[inDiscounts] = previous.withDiscountActive(active);
    }
    notifyListeners();
    if (!supabase.isReady) return null;
    // The write goes through the merchant function: products is closed to
    // direct updates for a merchant session, and an update that matches no row
    // comes back as a success. The function hands back what it actually stored.
    final reply = await supabase.rpc('merchant_set_discount_active', {
      'p_product': productId,
      'p_active': active,
    });
    final saved = reply != null &&
        reply['ok'] == true &&
        reply['discount_active'] == active;
    if (!saved) {
      if (at >= 0) products[at] = previous;
      if (inDiscounts >= 0) discountRows[inDiscounts] = previous;
      notifyListeners();
      return reply?['error']?.toString() ??
          'مقدرناش نحفظ حالة الخصم: ${supabase.lastServerMessage ?? supabase.lastError ?? 'السيرفر مش بيرد'}';
    }
    await logActivity(
      action: 'discount.save',
      entity: 'discount',
      entityId: productId,
      entityLabel: previous.name,
      details: active ? 'شغّل الخصم' : 'وقّف الخصم',
    );
    return null;
  }

  /// Switch the promotion on or off for a whole list of products. The rows go
  /// one by one so a single refusal leaves the rest switched, and the message
  /// says how many did not land. Returns an error message or null.
  Future<String?> setDiscountActiveForAll(
      List<String> productIds, bool active) async {
    final supabase = SupabaseService.instance;
    if (productIds.isEmpty) return null;
    final before = <String, Product>{};
    for (final id in productIds) {
      final at = products.indexWhere((p) => p.id == id);
      final inDiscounts = discountRows.indexWhere((p) => p.id == id);
      if (at < 0 && inDiscounts < 0) continue;
      before[id] = at >= 0 ? products[at] : discountRows[inDiscounts];
      if (at >= 0) products[at] = products[at].withDiscountActive(active);
      if (inDiscounts >= 0) {
        discountRows[inDiscounts] =
            discountRows[inDiscounts].withDiscountActive(active);
      }
    }
    notifyListeners();
    if (!supabase.isReady) return null;
    final reply = await supabase.rpc('merchant_set_discount_active_all', {
      'p_products': before.keys.toList(),
      'p_active': active,
    });
    final saved = reply != null && reply['ok'] == true
        ? (reply['updated'] as num?)?.toInt() ?? 0
        : 0;
    final failed = before.length - saved;
    if (failed > 0) {
      for (final id in before.keys) {
        final at = products.indexWhere((p) => p.id == id);
        if (at >= 0) products[at] = before[id]!;
        final inDiscounts = discountRows.indexWhere((p) => p.id == id);
        if (inDiscounts >= 0) discountRows[inDiscounts] = before[id]!;
      }
    }
    notifyListeners();
    if (failed == 0) return null;
    return reply?['error']?.toString() ?? 'مقدرناش نحفظ $failed صنف — جرّب تاني';
  }

  /// The shop's row in `stores`, carrying the point every delivery starts
  /// from. Null until it is loaded; `hasPin` is the only safe check for
  /// whether a real point exists.
  StorePoint? store;

  Future<void> refreshStore() async {
    final supabase = SupabaseService.instance;
    final rows = await supabase.select(
      'stores',
      columns: 'id,name,lat,lng,address',
      eqColumn: 'active',
      eqValue: true,
      limit: 1,
    );
    if (rows.isEmpty) return;
    store = StorePoint.fromRow(rows.first);
    notifyListeners();
  }

  /// Loads the zones on their own, for screens that need the neighbourhood
  /// before the full content refresh has run.
  Future<void> refreshZones() async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return;
    final rows = await supabase.select(
      'zones',
      orderBy: 'name',
      ascending: true,
      limit: 200,
    );
    if (rows.isEmpty) return;
    managedZones = [for (final row in rows) Map<String, dynamic>.from(row)];
    notifyListeners();
  }

  /// Saves the shop's point and the street line he typed beside it. Returns an
  /// error message or null.
  Future<String?> saveStorePoint({
    required double lat,
    required double lng,
    String address = '',
  }) async {
    final current = store;
    if (current == null) return 'مفيش محل مسجل على الحساب ده';
    final supabase = SupabaseService.instance;
    final previous = store;
    store = current.copyWith(lat: lat, lng: lng, address: address);
    notifyListeners();
    if (!supabase.isReady) return null;
    final ok = await supabase.update(
      'stores',
      {'lat': lat, 'lng': lng, 'address': address},
      eqColumn: 'id',
      eqValue: current.id,
    );
    if (!ok) {
      store = previous;
      notifyListeners();
      return 'مقدرناش نحفظ مكان المحل: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
    }
    return null;
  }

  /// Writes the driver pay ladder to the one settings row the pay rule lives
  /// in. Returns an error message or null.
  Future<String?> saveDriverPay(DriverPayRule next) async {
    final supabase = SupabaseService.instance;
    final previous = driverPay;
    driverPay = next;
    notifyListeners();
    if (!supabase.isReady) return null;
    final ok = await supabase.upsert(
      'delivery_settings',
      {
        'key': 'driver_pay',
        'value': next.toJson(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      onConflict: 'key',
    );
    if (!ok) {
      driverPay = previous;
      notifyListeners();
      return 'مقدرناش نحفظ أجر الكابتن: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
    }
    await logActivity(
      action: 'settings.pay',
      entity: 'settings',
      entityLabel: 'أجور الكباتن',
      details: 'عدّل جدول الأجور (${next.tiers.length} شرائح)',
    );
    return null;
  }

  /// The server's plan for one order: slots, grams, loads needed. The caller
  /// turns it into loads with [splitFromPlan].
  Future<Object?> planOrderSplit(String orderId, {String? vehicle}) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return null;
    return await supabase.rpc('plan_order_split', {
      'p_order_id': orderId,
      if (vehicle != null && vehicle.isNotEmpty) 'p_vehicle': vehicle,
    });
  }

  /// The order's lines with their weight and current driver, ready for the
  /// split screen. Weights use the same rule as the server: the product's own
  /// weight, then its category's, then the fallback.
  Future<List<SplitLine>> loadSplitLines(String orderId) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return const [];
    final rows = await supabase.select(
      'order_lines',
      columns:
          'id,product_id,product_name,quantity,status,driver_id,split_slot',
      eqColumn: 'order_id',
      eqValue: orderId,
      orderBy: 'created_at',
      ascending: true,
      limit: 200,
    );
    final productIds = <String>{
      for (final row in rows)
        if (row['product_id'] != null) row['product_id'].toString(),
    }.toList();
    final products = productIds.isEmpty
        ? const <Map<String, dynamic>>[]
        : await supabase.selectIn(
            'products',
            columns: 'id,category_id,weight_grams',
            column: 'id',
            values: productIds,
            limit: 200,
          );
    final byProduct = <String, Map<String, dynamic>>{
      for (final row in products) row['id'].toString(): row,
    };
    final lines = <SplitLine>[];
    for (final row in rows) {
      final productId = row['product_id']?.toString() ?? '';
      final product = byProduct[productId];
      final quantity = (row['quantity'] as num?)?.round() ?? 1;
      final categoryId = (product?['category_id'] ?? '').toString();
      final weight = splitLineWeight(
        productWeightGrams: (product?['weight_grams'] as num?)?.round(),
        categoryWeightGrams: categoryWeights[categoryId],
        fallbackItemGrams: splitSettings.fallbackItemGrams,
        quantity: quantity,
      );
      lines.add(SplitLine(
        id: row['id'].toString(),
        name: (row['product_name'] ?? '').toString(),
        quantity: quantity,
        grams: weight.grams,
        price: (row['price'] as num?)?.toDouble() ?? 0,
        driverId: row['driver_id']?.toString(),
        slot: (row['split_slot'] as num?)?.round(),
        status: (row['status'] ?? '').toString(),
        productId: productId,
        categoryId: categoryId,
        unitGrams: weight.unitGrams,
        weightSource: weight.source,
      ));
    }
    return lines;
  }

  /// Writes the merchant's split onto the order lines. Every line gets a
  /// driver and a slot number. Returns an error message or null; a partial
  /// save says how many lines landed.
  Future<String?> saveOrderSplit(String orderId, List<SplitLoad> loads) async {
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return 'السيرفر مش متصل';
    final assignments = splitAssignments(loads);
    if (assignments.isEmpty) return 'مفيش أصناف في التقسيم';
    var failed = 0;
    for (final entry in assignments.entries) {
      final ok = await supabase.update(
        'order_lines',
        {
          'driver_id': entry.value.driverId,
          'split_slot': entry.value.slot,
        },
        eqColumn: 'id',
        eqValue: entry.key,
      );
      if (!ok) failed++;
    }
    if (failed > 0) {
      return 'اتحفظ ${assignments.length - failed} صنف من ${assignments.length}، '
          'والباقي فشل: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
    }
    await refreshOrders();
    return null;
  }

  /// Gives the customer back the fee of the loads an edit removed. Wired but
  /// disabled: [splitRefundsEnabled] stays false until the owner proves the
  /// card refund path. Returns an error message or null.
  Future<String?> refundSplitReduction({
    required String orderId,
    required double amount,
    required int loadsBefore,
    required int loadsAfter,
  }) async {
    if (!splitRefundsEnabled) {
      return 'رد الفرق مش مفعّل لسه — التقسيم اتحفظ من غير رد مبلغ';
    }
    if (amount <= 0) return null;
    final supabase = SupabaseService.instance;
    if (!supabase.isReady) return 'السيرفر مش متصل';
    final reply = await supabase.invoke('refund-order-difference', {
      'order_id': orderId,
      'amount': double.parse(amount.toStringAsFixed(2)),
      'loads_before': loadsBefore,
      'loads_after': loadsAfter,
      'reason': 'split_driver_reduction',
    });
    if (reply == null || reply['ok'] != true) {
      return 'التقسيم اتحفظ بس رد الفرق فشل: '
          '${reply?['error'] ?? supabase.lastError ?? 'مفيش رد من السيرفر'}';
    }
    return null;
  }

  /// Parse a products file — real .xlsx (Excel) or legacy CSV — into
  /// [Product]s. The file extension decides the parser.
  List<Product> productsFromFile(List<int> bytes, String extension) {
    if (extension.toLowerCase() == 'xlsx') {
      return productsFromXlsx(bytes);
    }
    return productsFromCsv(bytes);
  }

  /// Parse a real .xlsx workbook. Expected header row (Arabic or English):
  /// name, code, price, unit, emoji, shop, image_url, category_id.
  List<Product> productsFromXlsx(List<int> bytes) {
    final Excel book;
    try {
      book = Excel.decodeBytes(bytes);
    } catch (error) {
      debugPrint('xlsx decode failed: $error');
      return [];
    }
    if (book.tables.isEmpty) return [];
    final sheet = book.tables.values.first;
    if (sheet.rows.length < 2) return [];

    final header =
        sheet.rows.first.map((cell) => _cellText(cell).toLowerCase()).toList();
    int idx(String name) => header.indexOf(name);
    final iName = idx('name');
    if (iName < 0) return [];
    final iCode = idx('code');
    final iPrice = idx('price');
    final iUnit = idx('unit');
    final iEmoji = idx('emoji');
    final iShop = idx('shop');
    final iImage = idx('image_url');
    final iCategory = idx('category_id');

    String col(List<Data?> row, int i) =>
        (i >= 0 && i < row.length) ? _cellText(row[i]) : '';

    final result = <Product>[];
    for (var r = 1; r < sheet.rows.length; r++) {
      final row = sheet.rows[r];
      final name = col(row, iName);
      if (name.isEmpty) continue;
      final code = col(row, iCode).isNotEmpty ? col(row, iCode) : 'm$r';
      result.add(Product(
        id: 'p_$code',
        name: name,
        subtitle: '',
        barcode: code,
        price: double.tryParse(col(row, iPrice)) ?? 0,
        unit: col(row, iUnit),
        categoryId: col(row, iCategory),
        emoji: col(row, iEmoji).isEmpty ? '🛒' : col(row, iEmoji),
        tint: kBlue,
        shopName: col(row, iShop).isNotEmpty ? col(row, iShop) : merchantName,
        imageUrl: col(row, iImage),
      ));
    }
    return result;
  }

  /// The downloadable .xlsx template: header row + one example product.
  List<int> buildProductsTemplate() {
    final book = Excel.createExcel();
    final sheet = book['products'];
    book.setDefaultSheet('products');
    sheet.appendRow([
      TextCellValue('name'),
      TextCellValue('code'),
      TextCellValue('price'),
      TextCellValue('unit'),
      TextCellValue('emoji'),
      TextCellValue('shop'),
      TextCellValue('image_url'),
      TextCellValue('category_id'),
    ]);
    sheet.appendRow([
      TextCellValue('موز طازج'),
      TextCellValue('6221001234567'),
      DoubleCellValue(45),
      TextCellValue('كيلو'),
      TextCellValue('🍌'),
      TextCellValue(merchantName),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue('جبنة رومي'),
      TextCellValue('6221007654321'),
      DoubleCellValue(120.5),
      TextCellValue('كيلو'),
      TextCellValue('🧀'),
      TextCellValue(merchantName),
      TextCellValue('https://...'),
      TextCellValue(''),
    ]);
    book.delete('Sheet1');
    return book.encode() ?? [];
  }

  /// Parse a CSV of products (Excel "save as CSV") into [Product]s.
  List<Product> productsFromCsv(List<int> bytes) {
    final text = utf8.decode(bytes);
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.length < 2) return [];
    final header = _csvRow(lines[0]);
    int idx(String name) {
      for (var i = 0; i < header.length; i++) {
        if (header[i].toLowerCase() == name) return i;
      }
      return -1;
    }

    final iName = idx('name');
    final iCode = idx('code');
    final iPrice = idx('price');
    final iUnit = idx('unit');
    final iEmoji = idx('emoji');
    final iShop = idx('shop');
    if (iName < 0) return [];
    final result = <Product>[];
    for (var i = 1; i < lines.length; i++) {
      final cols = _csvRow(lines[i]);
      if (cols.length <= iName || cols[iName].isEmpty) continue;
      final name = cols[iName];
      final code = (iCode >= 0 && iCode < cols.length && cols[iCode].isNotEmpty)
          ? cols[iCode]
          : 'm$i';
      final price = (iPrice >= 0 && iPrice < cols.length)
          ? double.tryParse(cols[iPrice]) ?? 0
          : 0.0;
      final emoji = (iEmoji >= 0 && iEmoji < cols.length) ? cols[iEmoji] : '';
      final unit = (iUnit >= 0 && iUnit < cols.length) ? cols[iUnit] : '';
      final shop = (iShop >= 0 && iShop < cols.length && cols[iShop].isNotEmpty)
          ? cols[iShop]
          : merchantName;
      result.add(Product(
        id: 'p_$code',
        name: name,
        subtitle: '',
        barcode: code,
        price: price,
        unit: unit,
        categoryId: '',
        emoji: emoji.isEmpty ? '🛒' : emoji,
        tint: kBlue,
        shopName: shop,
      ));
    }
    return result;
  }
}

List<String> _csvRow(String line) {
  final out = <String>[];
  var current = StringBuffer();
  var inQuotes = false;
  for (var i = 0; i < line.length; i++) {
    final ch = line[i];
    if (ch == '"') {
      inQuotes = !inQuotes;
      continue;
    }
    if (ch == ',' && !inQuotes) {
      out.add(current.toString());
      current = StringBuffer();
      continue;
    }
    current.write(ch);
  }
  out.add(current.toString());
  return [for (final s in out) s.trim()];
}

/// Reads an Excel cell as plain text across the excel package's value types.
String _cellText(Data? cell) {
  final value = cell?.value;
  if (value == null) return '';
  return switch (value) {
    TextCellValue v => v.value.toString().trim(),
    IntCellValue v => v.value.toString(),
    DoubleCellValue v =>
      v.value == v.value.roundToDouble() && v.value.abs() < 1e15
          ? v.value.toInt().toString()
          : v.value.toString(),
    BoolCellValue v => v.value.toString(),
    _ => value.toString().trim(),
  };
}
