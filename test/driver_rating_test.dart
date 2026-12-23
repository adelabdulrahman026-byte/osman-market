import 'pump_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:osman_market/widgets/driver_rating_card.dart';
import 'package:osman_market/services/storage_service.dart';

void main() {
  testWidgets('demo driver rating persists only once locally', (tester) async {
    SharedPreferences.setMockInitialValues({});
    StorageService.resetForTests();
    await StorageService.init();
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: DriverRatingCard(orderId: 'test', driverName: 'test'))));
    await tester.settleFor();
    await tester.ensureVisible(find.text('إرسال التقييم'));
    await tester.tap(find.text('إرسال التقييم'));
    await tester.settleFor();
    expect(StorageService.read('rating.test'), isNull);
    await tester.tap(find.byTooltip('٤ من ٥'));
    await tester.pump();
    await tester.ensureVisible(find.text('إرسال التقييم'));
    await tester.tap(find.text('إرسال التقييم'));
    await tester.settleFor();
    expect(StorageService.read('rating.test'), '4');
    expect(find.text('شكرًا على تقييمك'), findsOneWidget);
    expect(find.text('إرسال التقييم'), findsNothing);
  });
}
