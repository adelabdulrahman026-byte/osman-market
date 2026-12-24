import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/data/server_catalog.dart';
import 'package:osman_market/models.dart';
import 'package:osman_market/pages/app_shell.dart';
import 'package:osman_market/pages/ask_osman_page.dart';
import 'package:osman_market/services/assistant_service.dart';
import 'package:osman_market/pages/cart_page.dart';
import 'package:osman_market/pages/order_detail_page.dart';
import 'package:osman_market/pages/checkout_page.dart';
import 'package:osman_market/services/storage_service.dart';
import 'package:osman_market/state/app_scope.dart';
import 'package:osman_market/state/app_state.dart';
import 'package:osman_market/widgets/lottie_art.dart';
import 'package:osman_market/widgets/motion.dart';
import 'package:osman_market/widgets/motion_extra.dart';
import 'package:osman_market/widgets/ui.dart';
import 'pump_helper.dart';

/// The icon font that ships with the Flutter SDK. The SDK is not always at
/// $HOME/work/flutter (a CI runner installs it elsewhere), so look in the
/// places it actually lands and fall back to no icon font rather than failing.
String _materialIconsPath() {
  const rel =
      'bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  final roots = <String?>[
    Platform.environment['FLUTTER_ROOT'],
    Platform.environment['HOME'] == null
        ? null
        : '${Platform.environment['HOME']}/work/flutter',
  ];
  for (final root in roots) {
    if (root == null || root.isEmpty) continue;
    final candidate = File('$root/$rel');
    if (candidate.existsSync()) return candidate.path;
  }
  final exe = Platform.resolvedExecutable;
  final fromExe = File('${File(exe).parent.parent.path}/$rel');
  if (fromExe.existsSync()) return fromExe.path;
  return '';
}

Future<void> fonts() async {
  Future<ByteData> f(String p) async =>
      ByteData.view(Uint8List.fromList(await File(p).readAsBytes()).buffer);
  final one = FontLoader('Tajawal');
  for (final w in ['Regular', 'Medium', 'Bold', 'ExtraBold', 'Black']) {
    one.addFont(f('assets/fonts/Tajawal-$w.ttf'));
  }
  await one.load();
  final iconPath = _materialIconsPath();
  if (iconPath.isNotEmpty) {
    final m = FontLoader('MaterialIcons')..addFont(f(iconPath));
    await m.load();
  }
}

Future<void> snap(WidgetTester tester, String name) async {
  Directory('/tmp/preview').createSync(recursive: true);
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      final w = e.widget as Image;
      try {
        await precacheImage(w.image, e);
      } catch (_) {}
    }
  });
  await tester.pump(const Duration(milliseconds: 60));
  // Pre-caching every picture on the screen starts flutter_cache_manager's
  // housekeeping timer (10s). Let it fire inside the test so the binding is
  // not left holding a pending timer when the tree is torn down.
  await tester.pump(const Duration(seconds: 11));
  await tester.runAsync(() async {
    final layer = tester.binding.renderViews.first.debugLayer! as OffsetLayer;
    final size = tester.binding.renderViews.first.size;
    final img = await layer.toImage(Offset.zero & size, pixelRatio: 2.0);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    File('/tmp/preview/$name.png')
        .writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (call) async => '/tmp',
  );
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
  });

  testWidgets('motion stills', (tester) async {
    await tester.runAsync(fonts);
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    final rows = (jsonDecode(File('test/_rows.json').readAsStringSync()) as List)
        .cast<Map<String, dynamic>>();
    final products = [for (final r in rows) productFromRow(r)];
    final state = AppState();
    state.phase = AppPhase.ready;
    state.setServerProductsForTest(products);

    Widget app(Widget home) => AppScope(
          state: state,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(),
            builder: (c, child) =>
                Directionality(textDirection: TextDirection.rtl, child: child!),
            home: home,
          ),
        );

    // 1. add to cart: the tab badge pops when the count changes
    await tester.pumpWidget(app(const AppShell()));
    await tester.settleFor(1500);
    state.increment(products.first);
    await tester.pump(const Duration(milliseconds: 90));
    await snap(tester, 'm_add_badge');

    // 2. empty cart animation
    state.clearCart();
    state.selectTab(2);
    await tester.settleFor(900);
    await snap(tester, 'm_cart_empty');

    // 3. order placed: the real success sheet, with the order number and the
    // way to follow it, not just the animation on white.
    await tester.pumpWidget(app(Scaffold(
      backgroundColor: kBg,
      body: Center(
        child: OrderSuccessSheet(
          order: Order(
            id: 'o1',
            code: 'OSM-1042',
            lines: [CartLine(product: products.first, quantity: 2)],
            subtotal: 20,
            deliveryFee: 12,
            discount: 0,
            total: 32,
            paymentMethod: PaymentMethod.cash,
            paymentState: PaymentState.none,
            status: OrderStatus.awaitingMerchant,
            createdAt: DateTime.now(),
            address: state.address,
            zoneName: 'المعادي',
            etaMinutes: 25,
          ),
        ),
      ),
    )));
    await tester.settleFor(900);
    await snap(tester, 'm_order_success');

    // 4. tracking: the active step carries a pulsing ring
    final order = Order(
      id: 'o1',
      code: 'OSM-1042',
      lines: [CartLine(product: products.first, quantity: 2)],
      subtotal: 20,
      deliveryFee: 12,
      discount: 0,
      total: 32,
      paymentMethod: PaymentMethod.cash,
      paymentState: PaymentState.none,
      status: OrderStatus.preparing,
      createdAt: DateTime.now(),
      address: state.address,
      zoneName: 'المعادي',
      etaMinutes: 25,
    );
    state.orders.add(order);
    await tester.pumpWidget(app(const OrderDetailPage(orderId: 'o1')));
    await tester.settleFor(800);
    await snap(tester, 'm_tracking');

    // 4b. the product grid: every card carries art, none renders empty, and
    // two cards side by side never share one drawing
    final gridProducts = products.take(6).toList();
    final gridArts = assignGridArts(gridProducts);
    await tester.pumpWidget(app(Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: GridView.count(
          crossAxisCount: 2,
          padding: const EdgeInsets.all(14),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: .78,
          children: [
            for (var i = 0; i < gridProducts.length; i++)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    Expanded(
                        child: GeneratedProductTile(
                            product: gridProducts[i], art: gridArts[i])),
                    Padding(
                      padding: const EdgeInsets.all(6),
                      child: Text(
                        gridProducts[i].name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    )));
    await tester.settleFor(600);
    await snap(tester, 'm_grid_art');

    // 5. loading skeleton
    await tester.pumpWidget(app(const Scaffold(
      backgroundColor: kBg,
      body: SafeArea(child: ProductGridSkeleton(count: 4)),
    )));
    await tester.settleFor(400);
    await snap(tester, 'm_skeleton');

    // 6. «اسأل عثمان» waiting for the shop
    await tester.pumpWidget(app(AskOsmanPage(
      debugMessages: [
        AskMessage(
          id: 'm1',
          role: 'customer',
          kind: 'text',
          body: 'الطلب وصل ناقص',
          createdAt: DateTime(2026, 12, 24, 17, 10),
        ),
      ],
      debugWaitingSince: DateTime.now().subtract(const Duration(minutes: 3)),
    )));
    await tester.settleFor(600);
    await snap(tester, 'm_ask_waiting');

    // 7. thank-you motion after a review or a complaint
    await tester.pumpWidget(app(const Scaffold(
      backgroundColor: kBg,
      body: ThanksToast(message: 'شكراً على تقييمك. ظهر مع تقييمات المنتج.'),
    )));
    await tester.pump(const Duration(milliseconds: 420));
    await snap(tester, 'm_thanks');

    // 8. the same thank-you motion after a complaint submit
    await tester.pumpWidget(app(const Scaffold(
      backgroundColor: kBg,
      body: ThanksToast(message: 'شكراً لتواصلك. فريقنا هيراجع الشكوى ويرد عليك.'),
    )));
    await tester.pump(const Duration(milliseconds: 420));
    await snap(tester, 'm_thanks_complaint');

    state.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.settleFor();
  });
}

/// A plain button so the test can trigger the toast.
class PrimaryButtonForTest extends StatelessWidget {
  const PrimaryButtonForTest({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onTap,
        child: const Text('اعرض الشكر'),
      );
}
