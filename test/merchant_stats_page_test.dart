// «نظرة على متجرك» draws the server's numbers, and only them: the same figures
// the shop sees in the database, the zone names it could not find before, a
// payment method with no orders still showing its label, and an honest message
// instead of a screen of zeros when the server cannot be reached.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/l10n.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/merchant/merchant_stats_page.dart';


/// The live shop's real numbers, as merchant_stats returns them today: 8 orders,
/// 1 delivered, 15.00 cash, one voted zone, one product sold.
const Map<String, dynamic> liveStats = {
  'days': 30,
  'orders': {'total': 8, 'delivered': 1, 'cancelled': 0, 'awaiting': 4, 'active': 7},
  'money': {'revenue': 15.0, 'average': 15.0, 'delivery_fees': 12.0, 'discounts': 0},
  'products': {
    'sold_products': 1,
    'never_sold': 3314,
    'mid_count': 0,
    'top': [
      {
        'id': 'osm-1',
        'name': 'شاي العروسة 250 جم',
        'qty': 1,
        'image_url': 'product/osm-1.webp',
      },
    ],
    'mid': [],
    'low': [],
  },
  'daily': [
    {'day': '2026-12-25', 'delivered': 1, 'revenue': 15},
    {'day': '2026-12-26', 'delivered': 0, 'revenue': 0},
  ],
  'payments': [
    {'method': 'cash', 'orders': 1, 'total': 15.0},
    {'method': 'card', 'orders': 0, 'total': 0},
    {'method': 'fawry', 'orders': 0, 'total': 0},
    {'method': 'wallet', 'orders': 0, 'total': 0},
  ],
  'payments_total': {'orders': 1, 'total': 15.0},
  'zones': {
    'by_orders': [
      {'name': 'سموحة', 'orders': 5, 'total': 320, 'share': 62.5},
      {'name': 'العجمي', 'orders': 2, 'total': 90, 'share': 25.0},
      {'name': 'المندرة', 'orders': 1, 'total': 15, 'share': 12.5},
    ],
    'orders_total': 8,
    'uncovered': [
      {'name': 'سبورتينج', 'votes': 1, 'requests': 0},
      {'name': 'سيدي بشر', 'votes': 0, 'requests': 2},
    ],
  },
  'watchlist': [
    {
      'id': 'osm-2',
      'name': 'هيرمان مايونيز 236 مل',
      'image_url': 'product/osm-2.webp',
      'watchers': 2,
      'stock': 0,
    },
  ],
  'last_order_day': '2026-12-25',
};

void main() {
  setUp(() => LanguageController.instance.setForTests(AppLang.ar));

  Widget app(Widget child) => MaterialApp(
        theme: buildAppTheme(isMerchant: true),
        home: Directionality(textDirection: TextDirection.rtl, child: child),
      );

  testWidgets('the live shop numbers are the ones on the screen', (tester) async {
    await tester.pumpWidget(app(MerchantStatsPage(debugData: liveStats)));
    await tester.pump(const Duration(milliseconds: 200));

    // The delivered value and the order it came from.
    expect(find.textContaining('15'), findsWidgets);
    expect(find.textContaining('من ١ طلب مسلّم'), findsOneWidget);
    // Every payment method has a row even with no orders, and the total is the
    // sum of what is there.
    expect(find.text('فيزا / كارت'), findsOneWidget);
    expect(find.text('كاش عند الاستلام'), findsOneWidget);
    expect(find.text('محفظة عثمان'), findsOneWidget);
    expect(find.text('فوري'), findsOneWidget);
    expect(find.text('٠ طلب'), findsNWidgets(3));
    // The voted zone by name, which the old screen hid because it was open.
    expect(find.text('سبورتينج'), findsOneWidget);
    expect(find.textContaining('١ صوت'), findsOneWidget);
    // The product that sold, by name — and no «بدون مبيعات» figure anywhere.
    expect(find.text('شاي العروسة 250 جم'), findsOneWidget);
    expect(find.textContaining('بدون مبيعات'), findsNothing);
    // «بلّغني»: the product two customers are waiting for.
    expect(find.text('هيرمان مايونيز 236 مل'), findsOneWidget);
    expect(find.textContaining('٢ مستني'), findsOneWidget);
  });

  testWidgets('a shop with nothing yet still sees every label with zeros',
      (tester) async {
    const empty = {
      'days': 1,
      'orders': {'total': 0, 'delivered': 0, 'cancelled': 0, 'awaiting': 0, 'active': 0},
      'money': {'revenue': 0, 'average': 0, 'delivery_fees': 0, 'discounts': 0},
      'products': {
        'sold_products': 0,
        'never_sold': 3314,
        'mid_count': 0,
        'top': [],
        'mid': [],
        'low': [],
      },
      'payments': [],
      'payments_total': {'orders': 0, 'total': 0},
      'zones': {'by_orders': [], 'orders_total': 0, 'uncovered': []},
      'watchlist': [],
      'last_order_day': '2026-12-25',
    };
    await tester.pumpWidget(app(const MerchantStatsPage(debugData: empty)));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('كاش عند الاستلام'), findsOneWidget);
    expect(find.textContaining('مفيش منطقة اشتغلت في الفترة دي'), findsOneWidget);
    expect(find.textContaining('مفيش منتج اتباع في الفترة دي'), findsOneWidget);
    // A section with nothing in it stays on the screen with a zero, it does
    // not disappear: the owner has to be able to tell "nobody asked" from
    // "the screen lost it".
    expect(find.text('مناطق خارج التغطية والناس طلبتها'), findsOneWidget);
    expect(find.textContaining('مفيش مناطق مطلوبة لسه'), findsOneWidget);
    expect(find.text('الناس مستنية'), findsOneWidget);
    expect(find.textContaining('مفيش حد داس «بلّغني» لسه'), findsOneWidget);
    expect(find.textContaining('مفيش منتجات في المجموعة دي'), findsNothing);
    // A day with no orders says so, names the day the shop last traded, and
    // offers the one tap to the period that has numbers.
    expect(find.textContaining('مفيش طلبات في المدة دي'), findsOneWidget);
    expect(find.text('شوف الفترة اللي فيها طلبات'), findsOneWidget);
    expect(find.textContaining('بدون مبيعات'), findsNothing);
  });

  testWidgets('no server is said out loud, never shown as zeroes',
      (tester) async {
    await tester.pumpWidget(app(const MerchantStatsPage()));
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.textContaining('مش عارفين نجيب أرقام المتجر'), findsOneWidget);
    expect(find.text('كاش عند الاستلام'), findsNothing);
  });

  testWidgets('the control-room shape carries the same numbers', (tester) async {
    await tester.pumpWidget(app(MerchantStatsPage(
      debugData: liveStats,
      debugLayout: StatsLayout.control,
    )));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('مسلّمة'), findsOneWidget);
    expect(find.textContaining('سبورتينج'), findsOneWidget);
    expect(find.text('شاي العروسة 250 جم'), findsOneWidget);
  });

  testWidgets('the photo-led shape carries the same numbers', (tester) async {
    await tester.pumpWidget(app(MerchantStatsPage(
      debugData: liveStats,
      debugLayout: StatsLayout.photo,
    )));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('الدفع'), findsOneWidget);
    expect(find.text('سبورتينج'), findsOneWidget);
    // Once as the big photo row at the top, once in the products list.
    expect(find.text('شاي العروسة 250 جم'), findsWidgets);
  });

  testWidgets('a truncated section says how much is behind it and opens it all',
      (tester) async {
    final many = Map<String, dynamic>.from(liveStats);
    many['zones'] = {
      'by_orders': [
        for (var i = 1; i <= 11; i++)
          {'name': 'منطقة $i', 'orders': i, 'total': i * 10, 'share': i * 5},
      ],
      'orders_total': 66,
      'uncovered': const [],
    };
    await tester.pumpWidget(app(MerchantStatsPage(debugData: many)));
    await tester.pump(const Duration(milliseconds: 200));

    // Six on the card, and the link says six of eleven rather than "more".
    expect(find.text('بيعرض ٦ من ١١'), findsOneWidget);
    expect(find.text('منطقة 11'), findsNothing);

    // Two links now: one under المناطق and one under المنتجات.
    await tester.ensureVisible(find.text('اعرض الكل').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('اعرض الكل').first);
    await tester.pumpAndSettle();

    // The whole list, on a screen of its own.
    expect(find.text('المناطق اللي حصل فيها شغل'), findsOneWidget);
    expect(find.text('منطقة 11'), findsOneWidget);
    expect(find.text('منطقة 6'), findsOneWidget);
  });

  // The header said «٠ منتج اتباع في الفترة» over a card listing three
  // products with their quantities. The header, the rows and the «بيعرض» line
  // now count the same thing, so they cannot disagree.
  testWidgets('the products header counts the rows under it', (tester) async {
    final disagreeing = Map<String, dynamic>.from(liveStats);
    disagreeing['products'] = {
      'sold_products': 0,
      'never_sold': 3314,
      'mid_count': 0,
      'top': [
        {'id': 'a', 'name': 'مياه ايدنو ١٦٠ قطعة', 'qty': 20, 'image_url': ''},
        {'id': 'b', 'name': 'زيت ممتاز ٢٠ قطعة', 'qty': 10, 'image_url': ''},
        {'id': 'c', 'name': 'استيون ايفا ١٠ قطعة', 'qty': 5, 'image_url': ''},
      ],
      'mid': [],
      'low': [],
    };
    await tester.pumpWidget(app(MerchantStatsPage(debugData: disagreeing)));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('٣ منتج اتباع في الفترة'), findsOneWidget);
    expect(find.text('مياه ايدنو ١٦٠ قطعة'), findsOneWidget);
    expect(find.text('بيعرض ٣ من ٣'), findsOneWidget);
    expect(find.textContaining('٠ منتج اتباع'), findsNothing);
  });

  // The bug he hit on his phone: merchant_stats answers one jsonb object, and
  // the screen read it through a row-reader that calls a single object "no
  // rows" — so a correct answer showed as «مش عارفين نجيب أرقام المتجر».
  test('a jsonb answer is an answer, not a failure', () {
    final read = readStatsResponse(liveStats);
    expect(read.failed, isFalse);
    expect(read.data, isNotNull);
    expect(read.data!.revenue, 15);
    expect(read.data!.uncoveredZones.first['name'], 'سبورتينج');
    expect(read.data!.zonesByOrders.length, 3);
    expect(read.data!.watchlist.length, 1);
    expect(read.data!.lastOrderDay, '2026-12-25');

    final none = readStatsResponse(null);
    expect(none.failed, isTrue);
    expect(none.data, isNull);
  });
}
