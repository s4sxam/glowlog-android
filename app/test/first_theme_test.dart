import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog/data/journal.dart';
import 'package:glowlog/main.dart';
import 'package:glowlog_components/design_system.dart';
import 'package:material_ui/material_ui.dart';

class _ThemeStore implements JournalStore {
  JournalFrame? last;
  @override
  Future<JournalFrame?> load() async => last;
  @override
  Future<int> commit(JournalFrame frame) async {
    last = frame;
    return 1;
  }

  @override
  Future<void> acknowledge(int revision) async {}
  @override
  Future<void> close() async {}
}

Future<Log> _launch(WidgetTester t, _ThemeStore store, {bool large = false}) async {
  final g = Log(at: DateTime(2026, 12, 16), secureWindow: true);
  await g.attach(store);
  addTearDown(g.dispose);
  final size = large ? const Size(320, 568) : const Size(390, 844);
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPhysicalSize);
  await t.pumpWidget(
    ProviderScope(
      key: ObjectKey(g),
      child: GlowApp(
        fixture: g,
        media: MediaQueryData(
          size: size,
          disableAnimations: large,
          textScaler: TextScaler.linear(large ? 2 : 1),
        ),
        direction: large ? TextDirection.rtl : TextDirection.ltr,
      ),
    ),
  );
  await t.pumpAndSettle();
  return g;
}

final _dialog = find.byKey(const ValueKey('first-theme'));

Future<void> _tap(WidgetTester t, String label) async {
  final target = find.descendant(of: _dialog, matching: find.text(label));
  await t.ensureVisible(target);
  await t.pumpAndSettle();
  await t.tap(target);
  await t.pumpAndSettle();
}

void main() {
  for (final mode in ThemeMode.values) {
    testWidgets('First launch saves ${mode.name} and returns to Welcome on restart', (t) async {
      final store = _ThemeStore();
      final g = await _launch(t, store);
      expect(find.text('Choose a theme'), findsOneWidget);
      expect(find.text('System default'), findsOneWidget);
      expect(g.needsFirstTheme, isFalse);
      g.tick(snap: true);
      await t.pumpAndSettle();
      expect(_dialog, findsOneWidget);
      if (mode != ThemeMode.system) await _tap(t, mode == ThemeMode.dark ? 'Dark' : 'Light');
      await _tap(t, 'Continue');
      expect(_dialog, findsNothing);
      expect(find.text('What’s your birth year?'), findsOneWidget);
      expect(g.adult, isFalse);
      expect(g.appearanceTheme, mode);
      expect(t.widget<MaterialApp>(find.byType(MaterialApp)).themeMode, mode);
      expect(await g.committed(), isTrue);
      expect(jsonDecode(store.last!.header)['themeChosen'], isTrue);
      final reopened = await _launch(t, store);
      expect(_dialog, findsNothing);
      expect(reopened.appearanceTheme, mode);
      expect(reopened.ageConfirmedAt, isNull);
      expect(find.text('What’s your birth year?'), findsOneWidget);
    });
  }

  testWidgets('Large RTL theme picker keeps selection on a refused save', (t) async {
    final store = _ThemeStore();
    final g = await _launch(t, store, large: true);
    g.failNext = true;
    await _tap(t, 'Dark');
    await _tap(t, 'Continue');
    expect(find.text('Couldn’t save the setting. Try again.'), findsOneWidget);
    expect(g.appearanceTheme, ThemeMode.system);
    await _tap(t, 'Try again');
    expect(t.element(find.byType(TextField)).ink.bg, GlowColors.dark.bg);
    expect(_dialog, findsNothing);
    expect(t.takeException(), isNull);
  });

  test('Older journals keep explicit choices and reset restores the prompt', () async {
    for (final mode in ThemeMode.values) {
      final source = Log()..appearanceTheme = mode;
      final f = source.capture();
      source.dispose();
      final h = jsonDecode(f.header) as Map<String, dynamic>..remove('themeChosen');
      final store = _ThemeStore()
        ..last = JournalFrame(jsonEncode(h), f.plans, f.days, f.checks, f.products);
      final g = Log();
      await g.attach(store);
      expect(g.needsFirstTheme, mode == ThemeMode.system);
      expect(g.appearanceTheme, mode);
      g.reset();
      expect(g.needsFirstTheme, isTrue);
      await g.committed();
      g.dispose();
    }
  });
}
