// Arranging the categories and the brands: a number puts a name in its place,
// the two quick buttons send it to an end, and every move is saved at once.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/reorder.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/merchant/merchant_reorder_page.dart';
import 'pump_helper.dart';

List<({String id, String name})> _items(int count) => [
      for (var i = 1; i <= count; i++) (id: 'c$i', name: 'قسم $i'),
    ];

void main() {
  group('moving a name to a place', () {
    test('typing 4 takes the fourth place and slides the rest down', () {
      final moved = moveToPlace(['a', 'b', 'c', 'd', 'e'], 0, 4);
      expect(moved, ['b', 'c', 'd', 'a', 'e']);
    });

    test('typing 1 sends the last name to the top', () {
      expect(moveToPlace(['a', 'b', 'c', 'd'], 3, 1), ['d', 'a', 'b', 'c']);
    });

    test('a place past the end lands on the last place', () {
      expect(moveToPlace(['a', 'b', 'c'], 0, 99), ['b', 'c', 'a']);
    });

    test('a name already in its place stays put', () {
      expect(moveToPlace(['a', 'b', 'c'], 1, 2), ['a', 'b', 'c']);
    });
  });

  group('the reorder screen', () {
    testWidgets('a typed number is saved in the new order', (tester) async {
      List<String> saved = [];
      await tester.pumpWidget(MaterialApp(
        theme: buildAppTheme(),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: MerchantReorderPage(
          title: 'ترتيب الأقسام',
          subtitle: 'اللي تحطه الأول يظهر الأول',
          table: 'categories',
          items: _items(5),
          save: (ids) async {
            saved = ids;
            return null;
          },
        ),
      ));
      await tester.settleFor();

      // The first name, typed to place 4.
      await tester.enterText(find.byType(TextFormField).first, '4');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.settleFor();

      expect(saved, ['c2', 'c3', 'c4', 'c1', 'c5']);
    });

    testWidgets('«خليه الآخر» sends a name to the end and saves it',
        (tester) async {
      List<String> saved = [];
      await tester.pumpWidget(MaterialApp(
        theme: buildAppTheme(),
        builder: (c, child) =>
            Directionality(textDirection: TextDirection.rtl, child: child!),
        home: MerchantReorderPage(
          title: 'ترتيب الماركات',
          subtitle: 'اللي تحطه الأول يظهر الأول',
          table: 'brands',
          items: _items(4),
          save: (ids) async {
            saved = ids;
            return null;
          },
        ),
      ));
      await tester.settleFor();

      await tester.tap(find.text('خليه الآخر').first);
      await tester.settleFor();
      expect(saved, ['c2', 'c3', 'c4', 'c1']);
    });
  });
}
