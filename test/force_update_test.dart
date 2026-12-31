import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:osman_market/core/l10n.dart';
import 'package:osman_market/services/release_policy.dart';
import 'package:osman_market/widgets/force_update_gate.dart';

/// The force-update gate: the comparison, and the fact that a blocked app has
/// no way out of the sheet except the update button.
void main() {
  const policy = ReleasePolicy(app: 'customer', minVersion: '1.5.200');

  group('the comparison', () {
    test('an older version is blocked', () {
      expect(policy.blocks('1.5.199'), isTrue);
      expect(policy.blocks('1.4.999'), isTrue);
      expect(policy.blocks('0.9.0'), isTrue);
    });

    test('the same version or a newer one runs', () {
      expect(policy.blocks('1.5.200'), isFalse);
      expect(policy.blocks('1.5.201'), isFalse);
      expect(policy.blocks('2.0.0'), isFalse);
    });

    test('pieces are numbers, not text', () {
      const floor = ReleasePolicy(app: 'customer', minVersion: '1.5.10');
      expect(floor.blocks('1.5.9'), isTrue);
      expect(floor.blocks('1.5.10'), isFalse);
    });

    test('a build suffix is ignored', () {
      expect(policy.blocks('1.5.201+215'), isFalse);
      expect(policy.blocks('1.5.199+300'), isTrue);
    });

    test('a row with no floor blocks nothing', () {
      expect(const ReleasePolicy(app: 'customer', minVersion: '').blocks('0.0.1'),
          isFalse);
    });
  });

  group('the link', () {
    test('the store wins, then the apk link, then the release page', () {
      expect(
        const ReleasePolicy(
          app: 'customer',
          minVersion: '1.0.0',
          storeUrl: 'https://play.google.com/x',
          apkUrl: 'https://example.test/a.apk',
        ).updateUrl,
        'https://play.google.com/x',
      );
      expect(
        const ReleasePolicy(
          app: 'customer',
          minVersion: '1.0.0',
          apkUrl: 'https://example.test/a.apk',
        ).updateUrl,
        'https://example.test/a.apk',
      );
      expect(
        const ReleasePolicy(app: 'customer', minVersion: '1.0.0').updateUrl,
        kFallbackApkUrl,
      );
    });
  });

  group('the gate', () {
    Widget wrap({required ReleasePolicy? loaded, required String version}) {
      return MaterialApp(
        home: ForceUpdateGate(
          app: 'customer',
          loader: (_) async => loaded,
          currentVersion: Future.value(version),
          child: const Scaffold(body: Center(child: Text('التطبيق'))),
        ),
      );
    }

    testWidgets('an old version is covered by the sheet and cannot be closed',
        (tester) async {
      await tester.pumpWidget(wrap(loaded: policy, version: '1.5.199'));
      await tester.pumpAndSettle();

      expect(find.text(tr('update.title')), findsOneWidget);
      expect(find.text(tr('update.button')), findsOneWidget);
      // Both versions are on screen, so the customer sees what is needed.
      expect(find.text('1.5.199'), findsOneWidget);
      expect(find.text('1.5.200'), findsOneWidget);
      // No close, no cancel.
      expect(find.byIcon(Icons.close), findsNothing);
      expect(find.text('إلغاء'), findsNothing);

      // Tapping the dark area outside the sheet does nothing.
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.text(tr('update.title')), findsOneWidget);
    });

    testWidgets('a current version passes straight through', (tester) async {
      await tester.pumpWidget(wrap(loaded: policy, version: '1.5.201'));
      await tester.pumpAndSettle();
      expect(find.text(tr('update.title')), findsNothing);
      expect(find.text('التطبيق'), findsOneWidget);
    });

    testWidgets('no policy from the server never blocks the app',
        (tester) async {
      await tester.pumpWidget(wrap(loaded: null, version: '1.0.0'));
      await tester.pumpAndSettle();
      expect(find.text(tr('update.title')), findsNothing);
      expect(find.text('التطبيق'), findsOneWidget);
    });
  });
}
