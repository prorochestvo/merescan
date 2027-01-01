import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:merescan/ui/ios/ios_scan_screen.dart';
import 'package:merescan/ui/site_links.dart';
import 'package:merescan/ui/theme.dart';

import '../../wsd/fake_scanner.dart';
import '../support.dart';

void main() {
  late FakeScanner fake;
  late Directory root;
  late SessionHarness harness;

  setUp(() async {
    HttpOverrides.global = null;
    fake = await FakeScanner.start();
    root = await Directory.systemTemp.createTemp('settings-links-test-');
    harness = SessionHarness(root);
  });

  tearDown(() async {
    await fake.close();
    root.deleteSync(recursive: true);
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    required UriLauncher launcher,
    Size size = const Size(390, 844),
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme(),
        home: IosScanScreen(
          session: harness.session,
          controller: harness.controller,
          launcher: launcher,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('settings-button')));
    await tester.pumpAndSettle();
  }

  Future<void> connect(WidgetTester tester) async {
    unawaited(harness.connect('127.0.0.1:${fake.endpoint.port}'));
    for (var i = 0; i < 1000 && harness.session.capabilities == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    expect(harness.session.capabilities, isNotNull);
  }

  testWidgets('the three rows launch their site links', (tester) async {
    final launched = <Uri>[];
    await pumpScreen(
      tester,
      launcher: (uri) async {
        launched.add(uri);
        return true;
      },
    );

    final rows = [
      ('privacy', privacyPolicyUri),
      ('help', helpUri),
      ('feedback', feedbackUri),
    ];
    for (final (name, uri) in rows) {
      await tester.tap(find.byKey(Key('site-link-$name')));
      await tester.pumpAndSettle();
      expect(launched.last, uri);
      expect(find.text('Scan settings'), findsOneWidget);
    }
  });

  testWidgets('each row has one labeled link semantics node', (tester) async {
    final semantics = tester.ensureSemantics();
    try {
      await pumpScreen(tester, launcher: (_) async => true);

      for (final (name, label) in [
        ('privacy', privacyPolicyLabel),
        ('help', helpLabel),
        ('feedback', feedbackLabel),
      ]) {
        final matches = find.bySemanticsLabel(label);
        expect(matches, findsOneWidget);
        final data = tester.getSemantics(matches).getSemanticsData();
        expect(data.label, label);
        expect(data.flagsCollection.isLink, isTrue);
        expect(data.hasAction(ui.SemanticsAction.tap), isTrue);
        expect(find.byKey(Key('site-link-$name')), findsOneWidget);
      }

      // No tap node without a label (an InkWell that did not merge).
      final unlabeled = find.semantics
          .byAction(ui.SemanticsAction.tap)
          .evaluate()
          .where((n) {
            final d = n.getSemanticsData();
            return d.label.isEmpty && d.tooltip.isEmpty;
          })
          .toList();
      expect(unlabeled, isEmpty);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('small sheet scrolls to links after expanded adjustments', (
    tester,
  ) async {
    await connect(tester);
    await pumpScreen(
      tester,
      launcher: (_) async => true,
      size: const Size(320, 568),
    );
    final scrollable = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.byKey(const Key('adjustments-toggle')),
      80,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('adjustments-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('brightness')), findsOneWidget);

    for (final name in ['privacy', 'help', 'feedback']) {
      final row = find.byKey(Key('site-link-$name'));
      await tester.scrollUntilVisible(row, 80, scrollable: scrollable);
      expect(row, findsOneWidget);
    }
  });

  testWidgets('false and thrown launches leave the sheet open', (tester) async {
    var shouldThrow = false;
    await pumpScreen(
      tester,
      launcher: (_) async {
        if (shouldThrow) throw StateError('launch failed');
        return false;
      },
    );

    await tester.tap(find.byKey(const Key('site-link-privacy')));
    await tester.pumpAndSettle();
    expect(find.text('Scan settings'), findsOneWidget);

    shouldThrow = true;
    await tester.tap(find.byKey(const Key('site-link-help')));
    await tester.pumpAndSettle();
    expect(find.text('Scan settings'), findsOneWidget);
  });
}
