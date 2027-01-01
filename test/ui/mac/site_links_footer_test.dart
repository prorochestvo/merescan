import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:merescan/ui/mac/mac_scan_screen.dart';
import 'package:merescan/ui/site_links.dart';
import 'package:merescan/ui/theme.dart';

import '../../wsd/fake_scanner.dart';
import '../support.dart';

void main() {
  late FakeScanner fake;
  late Directory root;
  late SessionHarness h;

  setUp(() async {
    HttpOverrides.global = null;
    fake = await FakeScanner.start();
    root = await Directory.systemTemp.createTemp('mac-links-test-');
    h = SessionHarness(root);
  });

  tearDown(() async {
    await fake.close();
    root.deleteSync(recursive: true);
  });

  Future<void> pumpScreen(
    WidgetTester tester, {
    required UriLauncher launcher,
    Size size = const Size(1100, 760),
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: lightTheme(),
        home: MacScanScreen(
          session: h.session,
          controller: h.controller,
          launcher: launcher,
        ),
      ),
    );
    await tester.pump();
  }

  const names = ['privacy', 'help', 'feedback'];

  testWidgets('the three links show and launch their URIs', (tester) async {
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
      await tester.pump();
      expect(launched.last, uri);
    }
  });

  testWidgets('the links show in preview mode', (tester) async {
    await pumpScreen(tester, launcher: (_) async => true);
    unawaited(h.connect('127.0.0.1:${fake.endpoint.port}'));
    for (var i = 0; i < 1000 && h.session.capabilities == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    expect(h.session.capabilities, isNotNull);
    for (final n in names) {
      expect(find.byKey(Key('site-link-$n')), findsOneWidget);
    }

    unawaited(h.session.preview());
    for (var i = 0; i < 1000 && h.session.previewPage == null; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    expect(h.session.previewPage, isNotNull);
    expect(find.byKey(const Key('previewPanel')), findsOneWidget);
    for (final n in names) {
      expect(find.byKey(Key('site-link-$n')), findsOneWidget);
    }
  });

  testWidgets('false and thrown launches are ignored', (tester) async {
    var shouldThrow = false;
    await pumpScreen(
      tester,
      launcher: (_) async {
        if (shouldThrow) throw StateError('launch failed');
        return false;
      },
    );

    await tester.tap(find.byKey(const Key('site-link-privacy')));
    await tester.pump();
    shouldThrow = true;
    await tester.tap(find.byKey(const Key('site-link-help')));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('each link is one labeled link node whose tap launches', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    try {
      final launched = <Uri>[];
      await pumpScreen(
        tester,
        launcher: (uri) async {
          launched.add(uri);
          return true;
        },
      );
      for (final (label, uri) in [
        (privacyPolicyLabel, privacyPolicyUri),
        (helpLabel, helpUri),
        (feedbackLabel, feedbackUri),
      ]) {
        final matches = find.bySemanticsLabel(label);
        expect(matches, findsOneWidget);
        final data = tester.getSemantics(matches).getSemanticsData();
        expect(data.label, label);
        expect(data.flagsCollection.isLink, isTrue);
        expect(data.hasAction(ui.SemanticsAction.tap), isTrue);
        tester.semantics.tap(find.semantics.byLabel(label));
        await tester.pump();
        expect(launched.last, uri);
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

  testWidgets('the links fit inside the inspector width without overflow', (
    tester,
  ) async {
    await pumpScreen(tester, launcher: (_) async => true);
    expect(tester.takeException(), isNull);
    const width = 1100.0;
    for (final n in names) {
      final rect = tester.getRect(find.byKey(Key('site-link-$n')));
      expect(rect.left, greaterThanOrEqualTo(width - 290));
      expect(rect.right, lessThanOrEqualTo(width));
    }
  });
}
