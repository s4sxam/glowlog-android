import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog/main.dart';
import 'package:glowlog_components/design_system.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> mount(
    WidgetTester t,
    Log g, {
    bool reduced = false,
    String route = '/more/appearance',
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      ProviderScope(
        child: GlowApp(
          fixture: g,
          initial: route,
          media: MediaQueryData(size: const Size(390, 844), disableAnimations: reduced),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('Release setting changes live, follows brightness, handles save refusal', (
    t,
  ) async {
    final g = sampleLog();
    final platform = t.platformDispatcher;
    addTearDown(platform.clearPlatformBrightnessTestValue);
    platform.platformBrightnessTestValue = Brightness.light;
    await mount(t, g);
    GlowColors palette() => t.element(find.byType(GlowSegments<ThemeMode>)).ink;
    Future<void> choose(String text) async {
      await t.tap(find.text(text));
      await t.pumpAndSettle();
    }

    expect(palette().bg, GlowColors.light.bg);
    await choose('Dark');
    expect(g.appearanceTheme, ThemeMode.dark);
    expect(palette().bg, GlowColors.dark.bg);
    g.failNext = true;
    await choose('Light');
    expect(g.appearanceTheme, ThemeMode.dark);
    expect(find.byType(SnackBar), findsOneWidget);
    await choose('Light');
    expect(palette().bg, GlowColors.light.bg);
    platform.platformBrightnessTestValue = Brightness.dark;
    await t.pumpAndSettle();
    expect(palette().bg, GlowColors.light.bg);
    await choose('System');
    expect(palette().bg, GlowColors.dark.bg);
    platform.platformBrightnessTestValue = Brightness.light;
    await t.pumpAndSettle();
    expect(palette().bg, GlowColors.light.bg);
  });

  for (final osReduced in [false, true]) {
    testWidgets('Theme, sheet and brand respect reduced motion (OS $osReduced)', (t) async {
      final g = sampleLog()..reduce = !osReduced;
      await mount(t, g, reduced: osReduced, route: '/launch');
      final c = t.element(find.byType(TodayScreen));
      expect(c.motion.sheetEnter, Duration.zero);
      expect(c.motion.reduce, isTrue);
      expect(find.byKey(const ValueKey('cold-brand')), findsNothing);
      expect(
        t.widget<MaterialApp>(find.byType(MaterialApp)).themeAnimationDuration,
        Duration.zero,
      );
    });
  }

  testWidgets('Startup brand is stable on resume and same-day clock updates stay local', (
    t,
  ) async {
    final g = sampleLog();
    await mount(t, g, route: '/launch');
    final brand = find.byKey(const ValueKey('cold-brand'));
    final state = t.state(brand);
    var events = 0;
    g.addListener(() => events++);
    g.tick(minuteOnly: true);
    await t.pump();
    expect(events, 0);
    final epoch = g.clockEpoch;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    expect(g.clockEpoch, greaterThan(epoch));
    expect(t.state(brand), same(state));
    expect(
      t
          .widget<Opacity>(find.descendant(of: brand, matching: find.byType(Opacity)).first)
          .opacity,
      1,
    );
  });
}
