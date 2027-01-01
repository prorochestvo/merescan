// Renders the App Store screenshots from the real screens of the app.
//
// Run from the repository root. It is not part of `make verify`, because it
// lives outside test/ and writes into store/screenshots/:
//
//   FLUTTER_ROOT=$(dirname $(dirname $(readlink -f $(which flutter)))) \
//     flutter test tool/render_store_screenshots.dart
//
// Each test pumps a real screen on a session that talks to the loopback fake
// scanner of tool/src, then writes an opaque PNG (no alpha channel) of the
// exact size that App Store Connect asks for. Every name, address and
// fingerprint here is fake (192.0.2.0/24 is reserved for documentation).
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:merescan/ui/discovery/discovery.dart';
import 'package:merescan/ui/ios/ios_scan_screen.dart';
import 'package:merescan/ui/mac/mac_scan_screen.dart';
import 'package:merescan/ui/mac/scanners_view.dart';
import 'package:merescan/ui/mac/settings_relay.dart';
import 'package:merescan/ui/scan_session.dart';
import 'package:merescan/ui/scanner_controller.dart';
import 'package:merescan/ui/scanner_store.dart';
import 'package:merescan/ui/theme.dart';
import 'package:merescan/wsd/wsd.dart';

import '../test/ui/support.dart';
import 'src/fake_wsd_scanner.dart';

const _outDir = 'store/screenshots';
const _digest =
    '3f1a9c0e5b7d24a86c13e0f94b72d5a8c6e1f03b9d47a25c8e60b1d3f7a94c2e';

const _challenge = CertificateUntrusted(
  host: '192.0.2.24',
  port: 443,
  observedDigest: _digest,
);

/// The scanners of every shot: the first is the selected one.
const _officeAddress = '192.0.2.10';
const _roomAddress = 'https://192.0.2.24';

// ---- fonts ----

Future<void> _loadFonts() async {
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? '';
  final fonts = '$sdk/bin/cache/artifacts/material_fonts';
  Future<ByteData> bytes(String path) async =>
      ByteData.sublistView(await File(path).readAsBytes());
  Future<ByteData> material(String name) => bytes('$fonts/$name');

  // Cupertino widgets ask for the system fonts, which the test engine lacks.
  for (final family in [
    'Roboto',
    '.SF Pro Text',
    '.SF Pro Display',
    '.SF UI Text',
    '.SF UI Display',
    'CupertinoSystemText',
    'CupertinoSystemDisplay',
  ]) {
    final loader = FontLoader(family)
      ..addFont(material('Roboto-Regular.ttf'))
      ..addFont(material('Roboto-Medium.ttf'))
      ..addFont(material('Roboto-Bold.ttf'));
    await loader.load();
  }
  await (FontLoader(
    'MaterialIcons',
  )..addFont(material('MaterialIcons-Regular.otf'))).load();

  final config = File('.dart_tool/package_config.json').readAsStringSync();
  final root = RegExp(
    r'"name": "cupertino_icons",\s*"rootUri": "([^"]+)"',
  ).firstMatch(config)!.group(1)!;
  final icons = Uri.parse(
    root.endsWith('/') ? root : '$root/',
  ).resolve('assets/CupertinoIcons.ttf');
  final iconPath = icons.hasScheme
      ? icons.toFilePath()
      : File('.dart_tool/$root/assets/CupertinoIcons.ttf').absolute.path;
  await (FontLoader(
    'packages/cupertino_icons/CupertinoIcons',
  )..addFont(bytes(iconPath))).load();

  await (FontLoader('monospace')..addFont(
        File(
          '/System/Library/Fonts/SFNSMono.ttf',
        ).readAsBytes().then(ByteData.sublistView),
      ))
      .load();
}

// ---- the scanned page ----

/// A plain synthetic letter-size page (850 x 1100 px at 100 dpi): a heading,
/// text lines drawn as gray bars, a small table and a footer. No real content.
Uint8List _documentJpeg(int page) {
  const w = 850, h = 1100;
  final image = img.Image(width: w, height: h);
  img.fill(image, color: img.ColorRgb8(252, 252, 250));
  final ink = img.ColorRgb8(40, 44, 52);
  final text = img.ColorRgb8(150, 154, 160);
  final accent = img.ColorRgb8(60, 95, 160);

  img.drawString(
    image,
    'Meeting Notes',
    font: img.arial48,
    x: 70,
    y: 70,
    color: ink,
  );
  img.drawString(
    image,
    'Project Update  -  page $page',
    font: img.arial24,
    x: 72,
    y: 140,
    color: accent,
  );
  img.fillRect(image, x1: 70, y1: 180, x2: w - 70, y2: 183, color: accent);

  var y = 215;
  void paragraph(List<int> widths) {
    for (final lineWidth in widths) {
      img.fillRect(
        image,
        x1: 70,
        y1: y,
        x2: 70 + lineWidth,
        y2: y + 9,
        color: text,
      );
      y += 26;
    }
    y += 22;
  }

  img.drawString(image, 'Summary', font: img.arial24, x: 70, y: y, color: ink);
  y += 44;
  paragraph([710, 700, 712, 690, 420]);
  img.drawString(
    image,
    'Decisions',
    font: img.arial24,
    x: 70,
    y: y,
    color: ink,
  );
  y += 44;
  paragraph([705, 690, 710, 330]);

  // A small table.
  const cols = [70, 330, 520, 780];
  for (var row = 0; row < 5; row++) {
    final top = y + row * 44;
    img.drawLine(
      image,
      x1: 70,
      y1: top,
      x2: 780,
      y2: top,
      color: row == 0 ? ink : img.ColorRgb8(205, 208, 212),
      thickness: row == 0 ? 2 : 1,
    );
    for (var c = 0; c < 3; c++) {
      final cellWidth = row == 0 ? 90 : 70 + ((row * 37 + c * 53) % 90);
      img.fillRect(
        image,
        x1: cols[c] + 6,
        y1: top + 16,
        x2: cols[c] + 6 + cellWidth,
        y2: top + 25,
        color: row == 0 ? ink : text,
      );
    }
  }
  img.drawLine(
    image,
    x1: 70,
    y1: y + 220,
    x2: 780,
    y2: y + 220,
    color: img.ColorRgb8(205, 208, 212),
  );
  y += 260;
  paragraph([700, 708, 640]);
  img.fillRect(image, x1: 70, y1: 1030, x2: 260, y2: 1037, color: text);
  img.fillRect(image, x1: w - 140, y1: 1030, x2: w - 70, y2: 1037, color: text);
  return Uint8List.fromList(img.encodeJpg(image, quality: 92));
}

// ---- discovery ----

/// Reports one scanner that the fake network "found".
class _FakeDiscovery implements ScannerDiscovery {
  @override
  DiscoverySearch search() => _FakeSearch();
}

class _FakeSearch implements DiscoverySearch {
  @override
  Stream<DiscoveryEvent> get events => Stream.fromIterable([
    DiscoveryFound(
      endpoint: Uri.parse('http://192.0.2.31:80/'),
      name: 'Reception Scanner',
    ),
    const DiscoveryFinished(1),
  ]);

  @override
  Future<void> cancel() async {}
}

// ---- the loopback relay between the main and the Settings engine ----

class _LoopLink implements RelayLink {
  _LoopLink(this.name);
  final String name;
  _LoopLink? peer;
  RelayHandler? handler;

  @override
  Future<Object?> invoke(String method, [Map<String, Object?>? args]) async =>
      peer?.handler?.call(method, args ?? const {});

  @override
  set onCall(RelayHandler? value) => handler = value;
}

// ---- output ----

Future<void> _write(
  WidgetTester tester,
  GlobalKey key,
  String path, {
  required double pixelRatio,
  required int width,
  required int height,
}) async {
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    expect(
      (image.width, image.height),
      (width, height),
      reason: '$path has the wrong size',
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    // dart:ui writes RGBA. Store 3 channels: App Store Connect rejects alpha.
    final rgb = img
        .decodePng(data!.buffer.asUint8List())!
        .convert(numChannels: 3);
    final file = File('$_outDir/$path');
    await file.create(recursive: true);
    await file.writeAsBytes(img.encodePng(rgb));
    stdout.writeln('${file.path} ${rgb.width}x${rgb.height}');
  });
}

/// Where the screens of one run live.
class _Env {
  _Env(this.fake, this.root, this.h);
  final FakeScanner fake;
  final Directory root;
  final SessionHarness h;
  late final SavedScanner room;

  ScannerController get controller => h.controller;

  static Future<_Env> open() async {
    HttpOverrides.global = null;
    final fake = await FakeScanner.start()
      ..scannerName = 'Office Scanner'
      ..pageImage = _documentJpeg
      ..resolutions = [150, 200, 300, 600];
    final root = await Directory.systemTemp.createTemp('store-shots-');
    WsdClient toFake(Uri endpoint, WsdTrace? trace, {String? pin}) =>
        WsdClient(fake.endpoint, trace: trace, busyRetryDelays: const []);
    final h = SessionHarness(
      root,
      clientFactory: toFake,
      rowClientFactory: toFake,
      discovery: _FakeDiscovery(),
    );
    final env = _Env(fake, root, h);
    await h.controller.start();
    final office = await h.controller.addAndSelect(_officeAddress);
    await h.controller.rename(office.id, 'Office Scanner');
    env.room = await h.controller.add(_roomAddress);
    await h.controller.rename(env.room.id, 'Print Room');
    return env;
  }

  Future<void> close() async {
    h.session.dispose();
    h.controller.dispose();
    await fake.close();
    root.deleteSync(recursive: true);
  }
}

void main() {
  setUpAll(_loadFonts);

  late _Env env;
  late WidgetTester t;

  Future<void> until(bool Function() done) async {
    HttpOverrides.global = null;
    for (var i = 0; i < 1500 && !done(); i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await t.pump();
    }
    expect(done(), isTrue, reason: 'timed out: ${env.h.session.status}');
  }

  Future<void> connect() async {
    unawaited(env.h.session.connect());
    await until(() => env.h.session.capabilities != null);
    env.h.session
      ..setColorMode('RGB24')
      ..setResolution(300);
  }

  Future<void> scanPage(int expected) async {
    unawaited(env.h.session.scanNextPage());
    await until(
      () =>
          env.h.session.pageCount == expected &&
          env.h.session.phase == SessionPhase.ready,
    );
    await t.pump();
  }

  /// Lets animations and image decoding finish without `pumpAndSettle`,
  /// which never ends while a spinner runs.
  Future<void> settle() async {
    for (var i = 0; i < 12; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  ThemeData themed({required bool dark}) {
    final base = dark ? darkTheme() : lightTheme();
    return base.copyWith(
      textTheme: base.textTheme.apply(fontFamily: 'Roboto'),
      primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'Roboto'),
    );
  }

  /// Pumps [home] on a view of [logical] size at [ratio].
  Future<GlobalKey> pumpApp(
    Widget home, {
    required Size logical,
    required double ratio,
    EdgeInsets safe = EdgeInsets.zero,
  }) async {
    final key = GlobalKey();
    debugDisableShadows = false;
    t.view.devicePixelRatio = ratio;
    t.view.physicalSize = logical * ratio;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: themed(dark: false),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(padding: safe, viewPadding: safe),
            child: child!,
          ),
          home: home,
        ),
      ),
    );
    await t.pump();
    return key;
  }

  Future<void> teardownScreen() async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 20));
    // The test binding checks that this flag is back at its default.
    debugDisableShadows = true;
  }

  setUp(() async {
    env = await _Env.open();
  });

  tearDown(() async {
    await env.close();
  });

  // ---- iOS: iPhone 6.9" and iPad 13" ----

  const devices = [
    (
      dir: 'ios-6.9',
      logical: Size(440, 956),
      ratio: 3.0,
      safe: EdgeInsets.fromLTRB(0, 62, 0, 34),
      width: 1320,
      height: 2868,
    ),
    (
      dir: 'ipad-13',
      logical: Size(1032, 1376),
      ratio: 2.0,
      safe: EdgeInsets.fromLTRB(0, 24, 0, 20),
      width: 2064,
      height: 2752,
    ),
  ];

  for (final d in devices) {
    Future<GlobalKey> pumpIos() => pumpApp(
      IosScanScreen(session: env.h.session, controller: env.controller),
      logical: d.logical,
      ratio: d.ratio,
      safe: d.safe,
    );

    Future<void> shoot(GlobalKey key, String name) => _write(
      t,
      key,
      '${d.dir}/$name.png',
      pixelRatio: d.ratio,
      width: d.width,
      height: d.height,
    );

    testWidgets('${d.dir}: scanners', (tester) async {
      t = tester;
      final key = await pumpIos();
      await connect();
      env.controller.requestScanners();
      await settle();
      await shoot(key, '01-scanners');
      await teardownScreen();
    });

    testWidgets('${d.dir}: scanned page', (tester) async {
      t = tester;
      final key = await pumpIos();
      await connect();
      await scanPage(1);
      await settle();
      await shoot(key, '02-scanned-page');
      await teardownScreen();
    });

    testWidgets('${d.dir}: export', (tester) async {
      t = tester;
      final key = await pumpIos();
      await connect();
      await scanPage(1);
      await t.tap(find.byKey(const Key('export-button')));
      await settle();
      await shoot(key, '03-export');
      await teardownScreen();
    });

    testWidgets('${d.dir}: scan settings', (tester) async {
      t = tester;
      final key = await pumpIos();
      await connect();
      await scanPage(1);
      await t.tap(find.byKey(const Key('settings-button')));
      await settle();
      await shoot(key, '04-scan-settings');
      await teardownScreen();
    });
  }

  // ---- macOS: 2880 x 1800 px ----

  const macSize = Size(1440, 900);

  /// Puts [child] in a neutral frame: a soft gray desktop and a window that
  /// fills most of it, with rounded corners and a shadow. No title bar.
  Widget frame(Widget child, {Size? window}) => ColoredBox(
    color: const Color(0xFFD9DBE0),
    child: Center(
      child: Container(
        width: window?.width ?? 1320,
        height: window?.height ?? 820,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 40,
              offset: Offset(0, 16),
            ),
          ],
        ),
        child: ClipRRect(borderRadius: BorderRadius.circular(12), child: child),
      ),
    ),
  );

  Future<void> shootMac(GlobalKey key, String name) => _write(
    t,
    key,
    'macos/$name.png',
    pixelRatio: 2,
    width: 2880,
    height: 1800,
  );

  Future<GlobalKey> pumpMac() => pumpApp(
    frame(MacScanScreen(session: env.h.session, controller: env.controller)),
    logical: macSize,
    ratio: 2,
  );

  testWidgets('macos: main window', (tester) async {
    t = tester;
    final key = await pumpMac();
    await connect();
    await scanPage(1);
    await settle();
    await shootMac(key, '01-scan');
    await teardownScreen();
  });

  testWidgets('macos: trust certificate', (tester) async {
    t = tester;
    final key = await pumpMac();
    await connect();
    await scanPage(1);
    env.controller.requestTrust(env.room, _challenge);
    await settle();
    await shootMac(key, '03-trust-certificate');
    await teardownScreen();
  });

  testWidgets('macos: Scanners window', (tester) async {
    t = tester;
    final hostLink = _LoopLink('main');
    final clientLink = _LoopLink('settings')..peer = hostLink;
    hostLink.peer = clientLink;
    final host = SettingsRelayHost(
      controller: env.controller,
      session: env.h.session,
      link: hostLink,
    );
    addTearDown(host.dispose);
    final client = SettingsRelayClient(clientLink);
    addTearDown(client.dispose);
    final key = await pumpApp(
      frame(
        ListenableBuilder(
          listenable: client,
          builder: (context, _) =>
              ScannersView(client: client, launcher: (_) async => true),
        ),
        window: const Size(780, 480),
      ),
      logical: macSize,
      ratio: 2,
    );
    await connect();
    await clientLink.invoke('opened');
    unawaited(client.start());
    env.controller.findScanners();
    await settle();
    await settle();
    await shootMac(key, '02-scanners');
    await teardownScreen();
  });
}
