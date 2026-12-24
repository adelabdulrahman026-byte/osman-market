import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/data/server_catalog.dart';
import 'package:osman_market/services/assistant_service.dart';
import 'package:osman_market/state/app_state.dart';

/// The four questions he asked at 3 AM, plus two more, against the words the
/// till actually writes. A price question must be answered with the product and
/// its price; the zone question is only for delivery.

Map<String, dynamic> _row(
  String id,
  String name,
  double price, {
  String unit = 'قطعة',
}) =>
    {
      'id': id,
      'category_id': 'pos-cat-d9215d4675',
      'shop_id': 's1',
      'name': name,
      'subtitle': '',
      'barcode': id,
      'image_url': '',
      'emoji': '',
      'unit': unit,
      'vat_percent': 0.0,
      'vat_included': true,
      'price': price,
      'old_price': null,
      'rating': 4.7,
      'description': '',
      'is_popular': false,
      'low_stock_threshold': 0,
      'stock': 10,
      'brand_id': 'osm-b-45',
      'is_active': true,
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppState state;

  setUp(() {
    state = AppState();
    state.phase = AppPhase.ready;
    state.setServerProductsForTest([
      productFromRow(_row('pos-16605', 'بقري سمنة عثمان 900 جم', 195)),
      productFromRow(_row('pos-16606', 'بقري سمنة عثمان 450 جم', 99)),
      productFromRow(_row('pos-16610', 'جاموسى عثمان سمنة 450 جم', 85)),
      productFromRow(_row('pos-16611', 'جاموسى عثمان سمنة 900 جم', 165)),
      productFromRow(_row('pos-3280', 'بالعدد بيض بلدي', 6, unit: 'قطعة')),
      productFromRow(_row('pos-3279', 'بالعدد بيض أحمر', 7)),
    ]);
  });

  tearDown(() => state.dispose());

  Future<String> ask(String question) async =>
      (await AssistantService.instance.answer(question, state)).text;

  const zoneSentence = 'لسه محددتش منطقتك';
  const noIdea = 'مش متأكد إني فهمت';

  test('a product question answers with the product and its price', () async {
    for (final question in [
      'فيه سمنه عثمان',
      'جاموسي ٩٠٠ جرام',
      'سمنه عثمان جاموسي ٩٠٠ جرام',
      'البيض بكام',
      'عايز سمنة جاموسي كيلو',
      'عندكم بيض بلدي',
    ]) {
      final reply = await ask(question);
      expect(reply, isNot(contains(zoneSentence)), reason: question);
      expect(reply, isNot(contains(noIdea)), reason: question);
      expect(reply, contains('ج.م'), reason: 'no price in the reply to $question');
    }
  });

  test('a weight narrows the match to that pack', () async {
    final reply = await ask('جاموسي ٩٠٠ جرام');
    expect(reply, contains('900'));
    expect(reply, isNot(contains('450')));
  });

  test('delivery is still answered as delivery', () async {
    final reply = await ask('التوصيل بكام؟');
    expect(reply, contains(zoneSentence));
  });

  test('a delivery question with a product in it answers the product', () async {
    final reply = await ask('عندكم بيض بلدي والتوصيل بكام');
    expect(reply, contains('بيض'));
    expect(reply, isNot(contains(zoneSentence)));
  });
}
