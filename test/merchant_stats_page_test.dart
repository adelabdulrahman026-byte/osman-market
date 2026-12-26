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
    'voted': [
      {'name': 'سبورتينج', 'votes': 1, 'active': true, 'orders': 0, 'total': 0},
    ],
    'by_orders': [
      {'name': 'سموحة', 'orders': 5, 'total': 320},
      {'name': 'العجمي', 'orders': 2, 'total': 90},
      {'name': 'المندرة', 'orders': 1, 'total': 15},
    ],
    'least_orders': [
      {'name': 'المندرة', 'orders': 1, 'total': 15},
    ],
  },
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
    // The product that sold, by name.
    expect(find.text('شاي العروسة 250 جم'), findsOneWidget);
    expect(find.textContaining('٣٣١٤'), findsOneWidget);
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
      'zones': {'voted': [], 'by_orders': [], 'least_orders': []},
    };
    await tester.pumpWidget(app(const MerchantStatsPage(debugData: empty)));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('كاش عند الاستلام'), findsOneWidget);
    expect(find.textContaining('مفيش منطقة متصوّت عليها لسه'), findsOneWidget);
    expect(find.textContaining('مفيش منتجات في المجموعة دي'), findsWidgets);
    expect(find.textContaining('٣٣١٤'), findsOneWidget);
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
    expect(find.text('سبورتينج'), findsOneWidget);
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
      'voted': [
        for (var i = 1; i <= 11; i++)
          {'name': 'منطقة $i', 'votes': i, 'active': true, 'orders': i, 'total': i * 10},
      ],
      'by_orders': [
        {'name': 'سموحة', 'orders': 5, 'total': 320},
      ],
      'least_orders': [
        {'name': 'المندرة', 'orders': 1, 'total': 15},
      ],
    };
    await tester.pumpWidget(app(MerchantStatsPage(debugData: many)));
    await tester.pump(const Duration(milliseconds: 200));

    // Five on the card, and the link says five of eleven rather than "more".
    expect(find.text('بيعرض ٥ من ١١'), findsOneWidget);
    expect(find.text('منطقة 11'), findsNothing);

    // Two links now: one under المناطق and one under المنتجات.
    await tester.ensureVisible(find.text('اعرض الكل').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('اعرض الكل').first);
    await tester.pumpAndSettle();

    // The whole list, on a screen of its own.
    expect(find.text('المناطق'), findsOneWidget);
    expect(find.text('منطقة 11'), findsOneWidget);
    expect(find.text('منطقة 6'), findsOneWidget);
  });

  // The bug he hit on his phone: merchant_stats answers one jsonb object, and
  // the screen read it through a row-reader that calls a single object "no
  // rows" — so a correct answer showed as «مش عارفين نجيب أرقام المتجر».
  test('a jsonb answer is an answer, not a failure', () {
    final read = readStatsResponse(liveStats);
    expect(read.failed, isFalse);
    expect(read.data, isNotNull);
    expect(read.data!.revenue, 15);
    expect(read.data!.votedZones.single['name'], 'سبورتينج');

    final none = readStatsResponse(null);
    expect(none.failed, isTrue);
    expect(none.data, isNull);
  });
}
