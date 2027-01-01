// Renders the pictures of site/help.html from the real widgets of the app.
//
// Run from the repository root. It is not part of `make verify`, because it
// lives outside test/ and writes into site/:
//
//   FLUTTER_ROOT=$(dirname $(dirname $(readlink -f $(which flutter)))) \
//     flutter test tool/render_help_images.dart
//
// The test loads Roboto from the Flutter SDK, pumps each widget with fake data
// and writes 2x PNG files of the widget alone, without window chrome, to
// site/assets/help/. Every name and address here is fake (192.0.2.0/24 is
// reserved for documentation).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:merescan/ui/mac/save_as_dialog.dart';
import 'package:merescan/ui/mac/scanner_list.dart';
import 'package:merescan/ui/mac/trust_sheet.dart';
import 'package:merescan/ui/scanner_controller.dart';
import 'package:merescan/ui/scanner_store.dart';
import 'package:merescan/ui/theme.dart';
import 'package:merescan/ui/widgets/scanner_chip.dart';

const _outDir = 'site/assets/help';
const _digest =
    '3f1a9c0e5b7d24a86c13e0f94b72d5a8c6e1f03b9d47a25c8e60b1d3f7a94c2e';
const _otherDigest =
    '9b2e4d6f8a0c1e3b5d7f9a1c3e5b7d9f0a2c4e6b8d0f1a3c5e7b9d1f3a5c7e9b';

const _scanners = [
  SavedScanner(id: 'a', address: '192.0.2.10', userName: 'Office Scanner'),
  SavedScanner(id: 'b', address: '192.0.2.24', userName: 'Print Room'),
];

Future<void> _loadFonts() async {
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? '';
  final fonts = '$sdk/bin/cache/artifacts/material_fonts';
  Future<ByteData> bytes(String name) async =>
      ByteData.sublistView(await File('$fonts/$name').readAsBytes());
  final roboto = FontLoader('Roboto')
    ..addFont(bytes('Roboto-Regular.ttf'))
    ..addFont(bytes('Roboto-Medium.ttf'))
    ..addFont(bytes('Roboto-Bold.ttf'));
  await roboto.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(bytes('MaterialIcons-Regular.otf'));
  await icons.load();
  // The fingerprint uses the family 'monospace'. Use the macOS mono font.
  final mono = FontLoader('monospace')
    ..addFont(
      File(
        '/System/Library/Fonts/SFNSMono.ttf',
      ).readAsBytes().then(ByteData.sublistView),
    );
  await mono.load();
}

Future<void> _render(
  WidgetTester tester,
  String name,
  Widget child, {
  required double width,
  double? height,
  required bool dark,
  EdgeInsets padding = const EdgeInsets.all(16),
}) async {
  final base = dark ? darkTheme() : lightTheme();
  final theme = base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: 'Roboto'),
    primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Roboto'),
  );
  final colors = dark ? ScanColors.dark : ScanColors.light;
  final key = GlobalKey();
  debugDisableShadows = false;
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = Size(width + 100, (height ?? 600) + 100) * 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
          key: key,
          child: SizedBox(
            width: width,
            height: height,
            child: ColoredBox(
              color: colors.sidebar,
              child: Padding(
                padding: padding,
                child: Material(type: MaterialType.transparency, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('$_outDir/$name${dark ? '-dark' : ''}.png');
    await file.create(recursive: true);
    await file.writeAsBytes(data!.buffer.asUint8List());
    stdout.writeln('${file.path} ${image.width}x${image.height}');
  });
  // The test binding checks that this flag is back at its default.
  debugDisableShadows = true;
}

SidebarScanners _list(List<SavedScanner> scanners) => SidebarScanners(
  scanners: scanners,
  selectedId: scanners.isEmpty ? null : scanners.first.id,
  stateOf: (_) => ScannerRowState.ready,
  loaded: true,
  lockReason: null,
  onSelect: (_) {},
  onManage: () {},
  onFind: () {},
  onAddByAddress: () {},
);

void main() {
  setUpAll(_loadFonts);

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    testWidgets('scanner list, empty ($mode)', (tester) async {
      await _render(
        tester,
        'scanners-empty',
        _list(const []),
        width: 260,
        height: 240,
        dark: dark,
      );
    });

    testWidgets('scanner list, selected ($mode)', (tester) async {
      await _render(
        tester,
        'scanners-list',
        _list(_scanners),
        width: 260,
        height: 235,
        dark: dark,
      );
    });

    testWidgets('toolbar ($mode)', (tester) async {
      await _render(
        tester,
        'toolbar',
        Row(
          children: [
            const ScannerChip(
              state: ScannerState.ready,
              name: 'Office Scanner',
            ),
            const Spacer(),
            OutlinedButton(onPressed: () {}, child: const Text('Preview')),
            const SizedBox(width: 10),
            FilledButton(onPressed: () {}, child: const Text('Scan Page')),
            const SizedBox(width: 10),
            OutlinedButton(onPressed: () {}, child: const Text('Save As…')),
          ],
        ),
        width: 640,
        height: 100,
        padding: const EdgeInsets.fromLTRB(16, 44, 16, 16),
        dark: dark,
      );
    });

    testWidgets('trust sheet, first use ($mode)', (tester) async {
      await _render(
        tester,
        'trust-first',
        TrustSheet(
          prompt: const TrustPrompt(
            kind: TrustKind.firstUse,
            scannerName: 'Office Scanner',
            address: '192.0.2.10',
            observedDigest: _digest,
            storedDigest: null,
          ),
          onDecision: (_) {},
        ),
        width: 560,
        height: 320,
        padding: EdgeInsets.zero,
        dark: dark,
      );
    });

    testWidgets('trust sheet, changed ($mode)', (tester) async {
      await _render(
        tester,
        'trust-changed',
        TrustSheet(
          prompt: const TrustPrompt(
            kind: TrustKind.changed,
            scannerName: 'Office Scanner',
            address: '192.0.2.10',
            observedDigest: _otherDigest,
            storedDigest: _digest,
          ),
          onDecision: (_) {},
        ),
        width: 560,
        height: 340,
        padding: EdgeInsets.zero,
        dark: dark,
      );
    });

    testWidgets('save as ($mode)', (tester) async {
      await _render(
        tester,
        'save-as',
        const SaveAsDialog(name: 'Scan', pageCount: 3, hasSelection: true),
        width: 580,
        height: 330,
        dark: dark,
      );
    });
  }
}
