// The home category tile is one square: the picture in it edge to edge, no
// white card behind it and no padding around it, so it never reads as a frame
// inside a frame.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/widgets/ui.dart';

const _png =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

Future<void> _pump(WidgetTester tester, Widget tile) async {
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(MaterialApp(
    theme: buildAppTheme(),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(body: Center(child: tile)),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  testWidgets('a filled tile is one square with no inner card', (tester) async {
    await _pump(
      tester,
      const CategoryTile(
        icon: Icons.icecream,
        color: Colors.pink,
        size: 100,
        fill: true,
        art: _png,
      ),
    );

    // The picture reaches the tile: the inset the carded tile used to carry
    // around its picture is gone.
    final inset = find.descendant(
      of: find.byType(CategoryTile),
      matching: find.byWidgetPredicate((w) =>
          w is Padding && w.padding == const EdgeInsets.all(100 * .17)),
    );
    expect(inset, findsNothing);

    // One rounded square only: no second decorated box with a white border.
    final boxes = find.descendant(
      of: find.byType(CategoryTile),
      matching: find.byType(Container),
    );
    expect(boxes, findsOneWidget);
    final decoration =
        (tester.widget<Container>(boxes).decoration as BoxDecoration);
    expect(decoration.border, isNull);

    // And the picture fills it rather than sitting inside it.
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.fit, BoxFit.cover);
    expect(base64Decode(_png.split(',').last).isNotEmpty, isTrue);
  });

  testWidgets('a filled tile with no picture is still one square', (
    tester,
  ) async {
    await _pump(
      tester,
      const CategoryTile(
        icon: Icons.grid_view_rounded,
        color: Color(0xFF1F5EFF),
        size: 100,
        fill: true,
      ),
    );
    expect(find.byIcon(Icons.grid_view_rounded), findsOneWidget);
    final boxes = find.descendant(
      of: find.byType(CategoryTile),
      matching: find.byType(Container),
    );
    expect(boxes, findsOneWidget);
  });

  testWidgets('the old carded tile is unchanged where it is still used', (
    tester,
  ) async {
    await _pump(
      tester,
      const CategoryTile(
        icon: Icons.icecream,
        color: Colors.pink,
        size: 100,
        art: 'assets/dept3d/soft_ice_cream.webp',
      ),
    );
    // The carded tile keeps the inset around its picture: this guard is what
    // tells the two styles apart.
    expect(
      find.descendant(
        of: find.byType(CategoryTile),
        matching: find.byWidgetPredicate((w) =>
            w is Padding && w.padding == const EdgeInsets.all(100 * .17)),
      ),
      findsOneWidget,
    );
  });
}
