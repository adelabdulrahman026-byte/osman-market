import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osman_market/core/l10n.dart';
import 'package:osman_market/delivery/driver_approval.dart';
import 'package:osman_market/delivery/driver_pending_page.dart';
import 'pump_helper.dart';

void main() {
  setUp(() => LanguageController.instance.setForTests(AppLang.ar));

  test('the server status is read apart from its sentence', () {
    expect(approvalStatusOf({'status': 'pending', 'can_take_work': false}),
        'pending');
    expect(approvalStatusOf({'status': 'rejected'}), 'rejected');
    expect(approvalStatusOf({'suspended': true}), 'suspended');
    expect(approvalStatusOf({'can_take_work': true, 'status': 'approved'}),
        'active');
    expect(approvalStatusOf({}), null);
  });

  testWidgets('the waiting screen says the review is with the administration',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DriverPendingPage()));
    await tester.settleFor();
    expect(find.text('حسابك قيد المراجعة'), findsOneWidget);
    expect(find.text('جاري الموافقة من قبل الإدارة'), findsOneWidget);
    expect(find.text('استنى شوية وهنبلغك'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
    // Nothing on this screen can start work.
    expect(find.textContaining('اشتغل'), findsNothing);
    expect(tester.takeException(), null);
  });
}
