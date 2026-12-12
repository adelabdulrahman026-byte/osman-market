import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart' hide Category;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show FileOptions;

import '../core/config.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../data/demo_data.dart';
import '../data/server_catalog.dart';
import '../models.dart';
import '../services/auth_service.dart';
import '../services/notification_service.dart';
import '../services/push_service.dart';
import '../services/payment_service.dart';
import '../services/supabase_service.dart';

Product productFromServer(Map<dynamic, dynamic> m) => Product(
      id: (m['id'] as String?)?.isNotEmpty == true
          ? m['id'] as String
          : 'p_${(m['name'] as String? ?? '').hashCode.abs() % 100000}',
      name: m['name'] as String? ?? '',
      subtitle: m['subtitle'] as String? ?? '',
      imageUrl: m['image_url'] as String? ?? '',
      barcode: m['barcode'] as String? ?? '',
      stock: (m['stock'] as num?)?.toInt() ?? 0,
      vatPercent: (m['vat_percent'] as num?)?.toDouble() ?? 0,
      vatIncluded: m['vat_included'] as bool? ?? true,
      lowStockThreshold: (m['low_stock_threshold'] as num?)?.toInt() ?? 5,
      price: (m['price'] as num?)?.toDouble() ?? 0,
      unit: m['unit'] as String? ?? '',
      categoryId: m['category_id'] as String? ?? '',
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

class MerchantState extends ChangeNotifier {
  MerchantState._();

  static final instance = MerchantState._();

  List<Order> orders = [];
  List<Product> products = [];

  /// Market control center content: popup offers, home banners, zones.
  List<Map<String, dynamic>> offers = [];
  List<Map<String, dynamic>> banners = [];
  List<Map<String, dynamic>> managedZones = [];

  /// Order ids the app already rang about (looping alert on new orders).
  final Set<String> _knownOrderIds = {};
  String merchantName = 'عثمان ماركت (اختبار)';
  String merchantCode = '';
  bool isLoading = false;
  bool ready = false;
  bool authReady = false;

  /// Last server-load problem, shown as a banner in the merchant app.
  String? loadError;

  Future<void> completeLogin() async {
    authReady = true;
    notifyListeners();
    await refresh();
    await refreshCategories();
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
        categoryRaw = {for (final row in rows) row['id']?.toString() ?? '': row};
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

  Future<void> logout() async {
    await SupabaseService.instance.client?.auth.signOut();
    authReady = false;
    notifyListeners();
  }

  Future<void> boot() async {
    await SupabaseService.instance.init();
    await NotificationService.instance.init();
    unawaited(PushService.init(appVariant: 'merchant'));
    if (!AppConfig.isDemo && await _hasRole('merchant')) {
      ready = true;
      authReady = true;
      notifyListeners();
      unawaited(refresh());
      unawaited(refreshCategories());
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

  Future<void> refresh() async {
    isLoading = true;
    notifyListeners();
    try {
      final supabase = SupabaseService.instance;
      if (supabase.isReady) {
        final prods = await supabase.invoke('merchant/my-products', {});
        if (prods == null || prods['error'] != null) {
          loadError =
              'مشكلة في تحميل المنتجات: ${prods?['error'] ?? supabase.lastError ?? 'السيرفر مش بيرد'}';
        } else {
          products = [
            for (final m in (prods['products'] as List? ?? const []))
              productFromServer(m),
          ];
        }
        final data = await supabase.invoke('merchant/my-orders', {});
        if (data == null || data['error'] != null) {
          loadError =
              'مشكلة في تحميل الطلبات: ${data?['error'] ?? supabase.lastError ?? 'السيرفر مش بيرد'}';
        } else {
          loadError = null;
          orders = [
            for (final o in (data['orders'] as List? ?? const []))
              Order.fromJson(Map<String, dynamic>.from(o), products),
          ];
          // Ring the looping alert once per newly-arrived order.
          final fresh = orders.where(
            (o) =>
                o.status == OrderStatus.awaitingMerchant &&
                !_knownOrderIds.contains(o.id),
          );
          for (final order in fresh) {
            _knownOrderIds.add(order.id);
            unawaited(
              NotificationService.instance.showAlert(
                id: order.id.hashCode & 0x7fffffff,
                title: 'طلب جديد 🔔',
                body:
                    'طلب ${order.code} — ${order.lines.length} صنف بانتظار التأكيد',
                payload: order.id,
              ),
            );
          }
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
      return 'مقدرناش نحفظ: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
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
      return 'مقدرناش نمسح: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
    }
    await refresh();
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

  void setName(String name) {
    merchantName = name.isEmpty ? 'متجرك' : name;
    notifyListeners();
  }

  List<Order> get activeOrders =>
      orders.where((o) => o.status == OrderStatus.awaitingMerchant).toList();

  List<Order> get preparingOrders =>
      orders.where((o) => o.status == OrderStatus.confirmed).toList();

  Future<String?> confirmOrder(String id) async {
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      // Confirmation only — the held money is captured when the order is
      // marked ready (update-status → onTheWay). The server refuses while a
      // substitution offer is still waiting for the customer.
      final result = await supabase.invoke('merchant/confirm-order', {
        'order_id': id,
      });
      if (result?['ok'] != true) {
        return result?['error']?.toString() ??
            'مقدرناش نأكد الطلب: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
      }
    } else {
      final index = orders.indexWhere((o) => o.id == id);
      if (index < 0) return 'الطلب غير موجود';
      final order = orders[index].copyWith(status: OrderStatus.confirmed);
      orders[index] = order;
      if (order.paymentState == PaymentState.authorized) {
        await PaymentService.instance.capture(
          orderId: id,
          reference: order.paymentReference,
          amount: order.total,
        );
      }
    }
    await NotificationService.instance.cancelAlert(id.hashCode & 0x7fffffff);
    await refresh();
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
    });
    if (result?['ok'] != true) {
      return result?['error']?.toString() ??
          'مقدرناش نبعت عرض التبديل: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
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
            'مقدرناش نلغي الطلب: ${supabase.lastError ?? 'السيرفر مش بيرد'}';
      }
    } else {
      final index = orders.indexWhere((o) => o.id == id);
      if (index < 0) return 'الطلب غير موجود';
      final order = orders[index].copyWith(status: OrderStatus.cancelled);
      orders[index] = order;
      if (order.paymentState == PaymentState.authorized) {
        await PaymentService.instance
            .voidHold(reference: order.paymentReference);
      }
    }
    await NotificationService.instance.cancelAlert(id.hashCode & 0x7fffffff);
    await refresh();
    return null;
  }

  Future<String?> startPreparing(String id) async {
    final supabase = SupabaseService.instance;
    if (supabase.isReady) {
      final result = await supabase.invoke('merchant/update-status', {
        'order_id': id,
        'status': 'preparing',
      });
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
      final ext = extension.toLowerCase().replaceAll('jpeg', 'jpg');
      final path = 'products/${DateTime.now().millisecondsSinceEpoch}.$ext';
      await client.storage.from('product-images').uploadBinary(
            path,
            bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
            fileOptions: FileOptions(
                upsert: true,
                contentType: ext == 'png'
                    ? 'image/png'
                    : ext == 'webp'
                        ? 'image/webp'
                        : 'image/jpeg'),
          );
      return client.storage.from('product-images').getPublicUrl(path);
    } catch (error) {
      debugPrint('Product image upload failed: $error');
      SupabaseService.instance.lastError = 'رفع الصورة فشل: $error';
      return null;
    }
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
