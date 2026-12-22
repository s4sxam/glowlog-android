import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final dir = Platform.environment['FLUTTER_ROOT'];
    if (dir == null) return;
    Future<void> font(String family, List<String> files) async {
      final loader = FontLoader(family);
      for (final f in files) {
        final file = File('$dir/bin/cache/artifacts/material_fonts/$f');
        if (file.existsSync())
          loader.addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
      }
      await loader.load();
    }

    await font('Roboto', ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf']);
    final mono = File('C:/Windows/Fonts/consola.ttf');
    if (mono.existsSync()) {
      final loader = FontLoader('monospace')
        ..addFont(Future.value(ByteData.sublistView(mono.readAsBytesSync())));
      await loader.load();
    }
    await font('MaterialIcons', ['materialicons-regular.otf']);
  });

  final cases = <String, String>{
    'today': '/today',
    'routine': '/routine',
    'editor': '/routine/morning',
    'session': '/session',
    'checkin': '/today',
    'reports': '/reports',
    'more': '/more',
    'locked': '/vault',
    'welcome': '/launch',
    'safety': '/today',
    'reminders': '/more/reminders',
    'status': '/more/reminder-status',
    'intro': '/vault',
    'history': '/reports/history',
    'profile': '/more/skin',
    'privacy': '/more/privacy',
    'diagnostics': '/more/diagnostics',
    'appearance': '/more/appearance',
    'data': '/more/data',
    'about': '/more/about',
    'products': '/routine/products',
    'step': '/routine/morning/step/wash',
    'templates': '/routine/templates',
    'pause': 'S6 · Pause active',
    'empty': 'S4 · Unscheduled',
    'alldone': 'S3 · All done',
    'long': 'Q2 · Long names',
    'cluster': 'Q2 · Clustered times',
    'week': 'Q7 · Worked week',
    'gallery': '/debug/gallery',
    'dark': '/today',
    'large': 'Q1 · Pause, late reminders and rating',
    'tablet': '/reports',
    'reports-large': '/reports',
    'reports-dark': '/reports',
  };
  for (final entry in cases.entries) {
    final name = entry.key;
    testWidgets('Render $name', (t) async {
      vaultReset();
      final size = switch (name) {
        'large' || 'reports-large' => const Size(320, 568),
        'dark' => const Size(412, 915),
        'tablet' => const Size(960, 800),
        _ => const Size(360, 800),
      };
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      t.view.padding = const FakeViewPadding(top: 24, bottom: 24);
      final boundary = GlobalKey();
      final g = name == 'welcome'
          ? Log(at: DateTime(2026, 12, 16, 9, 15), secureWindow: true)
          : sampleLog();
      final route = entry.value.startsWith('/') ? entry.value : applyScenario(g, entry.value);
      if (name == 'locked') vaultDemo(g);
      if (name == 'checkin') g.checks[g.today] = Checkin(rating: 4, count: 2);
      if (name == 'session') {
        final o = g.occurrences.first;
        for (final s in o.steps) {
          s.outcome = Outcome.pending;
        }
        o.steps.first.product = 'Gentle cleanser';
      }
      final large = name == 'large' || name == 'reports-large';
      if (large || name == 'dark' || name == 'reports-dark')
        configurePreview(
          g,
          dark: true,
          rtl: large,
          bold: large,
          scale: large ? 2 : 1,
        );
      await t.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: ProviderScope(
            child: GlowApp(
              initial: route == '/session' ? '/session/${g.occurrences.first.id}' : route,
              fixture: g,
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      if (name == 'checkin' || name == 'safety') {
        final action = find.text(name == 'checkin' ? 'Edit' : 'My skin feels irritated').first;
        await t.ensureVisible(action);
        await t.pumpAndSettle();
        await t.tap(action);
        await t.pumpAndSettle();
      }
      final dest = Platform.environment['GLOW_RENDERS'];
      if (dest != null) {
        final render = boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await t.runAsync(() async {
          final image = await render.toImage(pixelRatio: name == 'tablet' ? 1 : 2);
          final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
          File('$dest/$name.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(bytes.buffer.asUint8List());
          image.dispose();
        });
      }
      if (name == 'today') {
        expect(find.text('Continue routine').hitTestable(), findsOneWidget);
        expect(find.text('My skin feels irritated').hitTestable(), findsOneWidget);
        await t.ensureVisible(find.text('5').first);
        await t.pumpAndSettle();
        expect(find.text('5').hitTestable(), findsOneWidget);
      }
      if (name == 'large') expect(find.text('Irritated?').hitTestable(), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
      vaultReset();
    });
  }
}
