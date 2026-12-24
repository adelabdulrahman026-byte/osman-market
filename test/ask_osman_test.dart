import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/l10n.dart';
import 'package:osman_market/core/theme.dart';
import 'package:osman_market/pages/ask_osman_page.dart';

/// «اسأل عثمان» is one conversation with the shop: no assistant answers, and
/// the customer sees exactly one promise while he waits — the sentence the
/// owner asked for, with a clock that runs until the shop replies.
void main() {
  setUp(() => LanguageController.instance.setForTests(AppLang.ar));

  Widget app(Widget child) => MaterialApp(
        theme: buildAppTheme(),
        home: Directionality(textDirection: TextDirection.rtl, child: child),
      );

  AskMessage message({
    required String id,
    required String role,
    String kind = 'text',
    String body = '',
    int durationMs = 0,
    int minute = 10,
  }) =>
      AskMessage(
        id: id,
        role: role,
        kind: kind,
        body: body,
        durationMs: durationMs,
        createdAt: DateTime(2026, 12, 24, 17, minute),
      );

  testWidgets('the first message brings the waiting line and its clock',
      (tester) async {
    await tester.pumpWidget(app(AskOsmanPage(
      debugMessages: [
        message(id: 'm1', role: 'customer', body: 'الطلب وصل ناقص'),
      ],
      debugWaitingSince: DateTime.now().subtract(const Duration(minutes: 3)),
    )));
    await tester.pump();

    expect(find.textContaining('هيتم توجيهك لأحد ممثلي خدمة العملاء'), findsOneWidget);
    expect(find.textContaining('مستني من'), findsOneWidget);
    expect(find.text('الطلب وصل ناقص'), findsOneWidget);
  });

  testWidgets('once the shop answers the waiting line goes away', (tester) async {
    await tester.pumpWidget(app(AskOsmanPage(
      debugMessages: [
        message(id: 'm1', role: 'customer', body: 'الطلب وصل ناقص', minute: 10),
        message(id: 'm2', role: 'merchant', body: 'تحت أمرك، بنراجع الطلب', minute: 12),
      ],
    )));
    await tester.pump();

    expect(find.textContaining('هيتم توجيهك لأحد ممثلي خدمة العملاء'), findsNothing);
    expect(find.textContaining('مستني من'), findsNothing);
    expect(find.text('تحت أمرك، بنراجع الطلب'), findsOneWidget);
  });

  testWidgets('a voice note shows its length and a photo its frame',
      (tester) async {
    await tester.pumpWidget(app(AskOsmanPage(
      debugMessages: [
        message(id: 'm1', role: 'customer', kind: 'voice', durationMs: 74000),
        message(id: 'm2', role: 'customer', kind: 'photo', minute: 11),
      ],
    )));
    await tester.pump();

    expect(find.textContaining('فويس'), findsOneWidget);
    expect(find.textContaining('١:١٤'), findsOneWidget);
    expect(find.byIcon(Icons.image_outlined), findsOneWidget);
  });

  testWidgets('an empty conversation invites the first message', (tester) async {
    await tester.pumpWidget(app(const AskOsmanPage(debugMessages: [])));
    await tester.pump();

    expect(find.textContaining('اكتب سؤالك أو شكوتك'), findsOneWidget);
    expect(find.textContaining('هيتم توجيهك'), findsNothing);
  });
}
