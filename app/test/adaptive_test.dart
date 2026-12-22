import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog/main.dart';
import 'package:glowlog_components/design_system.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _mount(
  WidgetTester t,
  Log model, {
  String route = '/today',
  Size size = const Size(360, 800),
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  t.view.padding = const FakeViewPadding(top: 24, bottom: 24);
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetPadding);
  await t.pumpWidget(
    ProviderScope(
      child: GlowApp(initial: route, fixture: model),
    ),
  );
  await t.pumpAndSettle();
}

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + .05;
  final y = b.computeLuminance() + .05;
  return x > y ? x / y : y / x;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final root = Platform.environment['FLUTTER_ROOT'];
    if (root == null) return;
    final loader = FontLoader('Roboto');
    for (final weight in ['regular', 'medium', 'bold']) {
      final file = File(
        '$root/bin/cache/artifacts/material_fonts/roboto-$weight.ttf',
      );
      if (file.existsSync()) {
        loader.addFont(
          Future.value(ByteData.sublistView(file.readAsBytesSync())),
        );
      }
    }
    await loader.load();
  });
  setUp(vaultReset);
  tearDown(vaultReset);

  for (final size in const [Size(320, 568), Size(360, 800), Size(412, 915)]) {
    for (final large in [false, true]) {
      testWidgets(
        'Q1 fixed safety, notices and undo at $size, large RTL $large',
        (t) async {
          final g = sampleLog()..reduce = true;
          applyScenario(g, 'Q1 · Pause, late reminders and rating');
          configurePreview(
            g,
            dark: large,
            bold: true,
            rtl: large,
            scale: large ? 2 : 1,
          );

          await _mount(t, g, size: size);
          final safety = find.byType(SafetyAction);
          final context = t.element(safety);
          expect(context.motion.reduce, isTrue);
          expect(
            Directionality.of(context),
            large ? TextDirection.rtl : TextDirection.ltr,
          );
          expect(find.byType(GlowNavBar), findsOneWidget);
          expect(
            find.bySemanticsLabel('My skin feels irritated'),
            findsOneWidget,
          );
          final before = t.getRect(safety);
          expect(before.height, greaterThanOrEqualTo(48));
          await t.drag(
            find.byKey(const PageStorageKey('today')),
            const Offset(0, -1600),
          );
          await t.pumpAndSettle();
          expect(t.getRect(safety), before);
          toast(t.element(find.byType(QuickCheck)), 'Saved', undo: () {});
          await t.pumpAndSettle();
          expect(
            find
                .text(large ? 'Irritated?' : 'My skin feels irritated')
                .hitTestable(),
            findsOneWidget,
          );
          // Safety is now pinned beneath the heading instead of the footer.
          expect(t.getRect(find.text('Saved')).top, greaterThan(before.bottom));
        },
      );
    }
  }

  testWidgets('AC-X1 expanded strings fit the rail layout and schedule opens', (
    t,
  ) async {
    final g = sampleLog();
    configurePreview(g, expanded: true, scale: 1.3);
    await _mount(t, g, size: const Size(840, 900));
    expect(find.byType(GlowRail), findsOneWidget);
    expect(find.byType(GlowNavBar), findsNothing);
    final label = t.element(find.byType(TodayScreen)).l.today_schedule;
    expect(label, contains('·'));
    await t.tap(find.text(label));
    await t.pumpAndSettle();
    expect(
      t.widget<ScheduleSheet>(find.byType(ScheduleSheet)).nodes,
      hasLength(2),
    );
  });

  testWidgets('Rating choices have distinct speech, targets and gaps', (
    t,
  ) async {
    await _mount(t, sampleLog());
    final choices = find.descendant(
      of: find.byType(RatingControl),
      matching: find.byType(InkWell),
    );
    expect(choices, findsNWidgets(5));
    for (var i = 0; i < 5; i++) {
      final box = t.getRect(choices.at(i));
      expect(box.shortestSide, greaterThanOrEqualTo(48));
      if (i > 0)
        expect(
          box.left - t.getRect(choices.at(i - 1)).right,
          greaterThanOrEqualTo(7.99),
        );
      expect(
        find.bySemanticsLabel(RegExp('${i + 1} of 5, .+')),
        findsOneWidget,
      );
    }
  });

  testWidgets('Keyboard leaves the check-in save action reachable', (t) async {
    final g = sampleLog();
    g.checks[g.today] = Checkin(rating: 4);
    await _mount(t, g);
    await t.ensureVisible(find.text('Edit').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Edit').first);
    await t.pumpAndSettle();
    t.view.viewInsets = const FakeViewPadding(bottom: 280);
    addTearDown(t.view.resetViewInsets);
    await t.pumpAndSettle();
    final input = find.byType(TextField).last;
    await t.ensureVisible(input);
    await t.enterText(input, 'Sample note');
    await t.pumpAndSettle();
    final save = find.text('Save');
    await t.ensureVisible(save);
    await t.pumpAndSettle();
    expect(t.getRect(save).bottom, lessThanOrEqualTo(520));
    await t.tap(save);
    await t.pumpAndSettle();
    await t.pump(const Duration(milliseconds: 350));
    expect(g.checks[g.today]!.note, 'Sample note');
  });

  testWidgets(
    'Q2 colliding times keep every routine and open the matching cluster',
    (t) async {
      final g = sampleLog();
      applyScenario(g, 'Q2 · Clustered times');
      await _mount(t, g);
      final all = g.occurrences.toList();
      final buttons = find.byType(RoutineNodeButton);
      for (final count in [0, 1, 2, 3, 5, 7]) {
        final current = all.take(count).toList();
        g.change(() => g.history[g.today] = current);
        await t.pumpAndSettle();
        final nodeIds = t
            .widgetList<RoutineNodeButton>(buttons)
            .expand((b) => b.members)
            .map((n) => n.id);
        expect(nodeIds, current.map((o) => o.id), reason: '$count scheduled');
      }
      final groups = t.widgetList<RoutineNodeButton>(buttons).toList();
      final nodes = groups.expand((b) => b.members);
      expect(nodes.map((n) => n.minute), [0, 450, 450, 455, 555, 1300, 1420]);
      expect(nodes.map((n) => n.id).toSet(), hasLength(7));
      final idx = groups.indexWhere((b) => b.members.length > 1);
      expect(idx, isNonNegative);
      await t.ensureVisible(buttons.at(idx));
      await t.pumpAndSettle();
      await t.tap(buttons.at(idx));
      await t.pumpAndSettle();
      final opened = t.widget<ScheduleSheet>(find.byType(ScheduleSheet));
      expect(
        opened.nodes.map((n) => n.id),
        groups[idx].members.map((n) => n.id),
      );
    },
  );

  testWidgets('Q2 an oversized label stacks without moving the clock', (
    t,
  ) async {
    final g = sampleLog();
    g.occurrences.removeLast();
    final name =
        'Morning routine with a particularly long custom title that needs multiple lines to remain readable';
    g.occurrences.single.plan.name = name;
    await _mount(t, g);
    expect(
      t.widget<RoutineNodeButton>(find.byType(RoutineNodeButton)).horizontal,
      isTrue,
    );
    expect(find.byType(DayLine), findsNothing);
    expect(find.text(name), findsOneWidget);
  });

  testWidgets('Q2 progress cannot shift the track or current time marker', (
    t,
  ) async {
    final g = sampleLog();
    await _mount(t, g);
    ArcLayout layout() {
      final paint = t.widget<CustomPaint>(
        find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter is DayArcPainter,
        ),
      );
      return (paint.painter! as DayArcPainter).layout;
    }

    final before = layout();
    g.change(() => g.occurrences.first.steps.last.outcome = Outcome.done);
    await t.pumpAndSettle();
    final after = layout();
    expect(after.plot, before.plot);
    expect(after.track.getBounds(), before.track.getBounds());
    expect(after.marker, before.marker);
  });

  testWidgets(
    'Denied notifications and a locked Vault allow a current routine link',
    (t) async {
      final g = sampleLog()..permission = 'denied';
      vaultDemo(g);
      final o = g.occurrences.first;
      await _mount(
        t,
        g,
        route: '/session/${o.id}?generation=${o.plan.revision}',
      );
      expect(find.byType(ProgressSegments), findsOneWidget);
      expect(find.text('Apply sunscreen'), findsWidgets);
      expect(vaultUnlocked, isFalse);
      expect(g.permission, 'denied');
    },
  );

  testWidgets('A locked photo route cannot reveal thumbnails', (t) async {
    final g = sampleLog();
    vaultDemo(g);
    await _mount(t, g, route: '/vault/photo/forged');
    expect(find.byType(PinPad), findsOneWidget);
    expect(find.byType(PhotoTile), findsNothing);
    expect(vaultUnlocked, isFalse);
  });

  test(
    'Q3 freezing a missed day preserves prior credit without counting the miss',
    () {
      final g = sampleLog();
      applyScenario(g, 'Q3 · Freeze available');
      expect(g.streak, 0);
      expect(g.canFreeze, isTrue);
      g.freezes.add(g.yesterday);
      expect(g.canFreeze, isFalse);
      expect(g.dayResult(g.yesterday), 0);
      expect(g.streak, 11);
    },
  );

  test('Q3 replanning and ending a pause recalculate only eligible steps', () {
    final g = sampleLog();
    g.occurrences.first.steps.last.outcome = Outcome.done;
    expect(g.streak, 12);
    for (final step in g.occurrences.last.steps) {
      step.outcome = Outcome.done;
    }
    expect(g.streak, 13);
    g.replan();
    expect(g.streak, 13);
    g.occurrences.last.steps.last.outcome = Outcome.pending;
    expect(g.streak, 12);
    g.pause(7);
    expect(g.pauseEnd, dayOffset(g.today, 7));
    expect(g.occurrences.last.eligible, 2);
    expect(g.streak, 13);
    expect(g.history[g.yesterday]!.last.steps.last.outcome, Outcome.done);
    g.endPause();
    expect(g.streak, 12);
    for (final o in g.occurrences) {
      for (final step in o.steps) {
        step.outcome = Outcome.excused;
      }
    }
    expect(g.dayResult(g.today), isNull);
    expect(g.streak, 12);
  });

  test('Only successful backdated edits and deletions increment revisions', () {
    final g = sampleLog();
    final d = g.yesterday;
    g.record(d, Checkin());
    expect(g.checks[d]!.count, isNull);
    g.record(d, Checkin(count: 0));
    expect(g.checks[d]!.count, 0);
    g.failNext = true;
    expect(g.save(() => g.record(d, null)), isFalse);
    expect(g.revisions[d], 2);
    expect(g.checks[d]!.count, 0);
    g.record(d, null);
    g.record(g.today, Checkin(rating: 4));
    expect(g.revisions, {d: 3});
    expect(g.checks.containsKey(d), isFalse);
  });

  testWidgets('Today keeps the started occurrence first and switches the summary only', (t) async {
    final g = sampleLog();
    final am = g.occurrences.first, pm = g.occurrences.last;
    am.started = false;
    pm.started = true;
    await _mount(t, g);
    RoutineHero hero() => t.widget<RoutineHero>(find.byType(RoutineHero));
    expect(hero().progressKey, pm.id);
    expect(hero().primary!.label, 'Continue routine');
    final morning = find.descendant(
      of: find.byType(GlowSegments<String>),
      matching: find.text('Morning'),
    );
    await t.tap(morning);
    await t.pumpAndSettle();
    expect(hero().progressKey, am.id);
    expect(pm.started, isTrue);
    expect(am.started, isFalse);
    g.change(() {
      for (final run in g.occurrences) {
        for (final step in run.steps) {
          step.outcome = Outcome.done;
        }
      }
    });
    await t.pumpAndSettle();
    expect(find.text('All routines complete'), findsOneWidget);
    expect(hero().primary!.label, 'Review steps');
    expect(hero().progress, 1);
    g.change(() => g.history[g.today] = []);
    await t.pumpAndSettle();
    expect(find.text('No routines scheduled'), findsOneWidget);
    expect(hero().primary!.label, 'Manage routines');
    expect(find.byType(DayArc), findsOneWidget);
    expect(find.byType(RoutineNodeButton), findsNothing);
  });

  test('AC-X1 text and non-text contrast in both palettes', () {
    for (final c in [GlowColors.light, GlowColors.dark]) {
      for (final (fg, bg) in [
        (c.text, c.bg),
        (c.text2, c.surface),
        (c.text3, c.bg),
        (c.onAccent, c.accent),
        (c.onDawn, c.dawnContainer),
        (c.onDusk, c.duskContainer),
        (c.text, c.dawnContainer),
        (c.text, c.duskContainer),
        (c.accent, c.surface),
        (c.onErrorContainer, c.errorContainer),
        (c.warning, c.warningContainer),
        (c.onEmergency, c.emergency),
        (c.onAccentContainer, c.accentContainer),
        (c.error, c.bg),
      ]) {
        expect(
          _contrast(fg, bg),
          greaterThanOrEqualTo(4.5),
          reason: '$fg on $bg',
        );
      }
      for (final (fg, bg) in [
        (c.outlineStrong, c.bg),
        (c.dawnStrong, c.dawnContainer),
        (c.duskStrong, c.duskContainer),
        (c.accent, c.accentContainer),
        (GlowStage.guideOk, GlowStage.stage),
      ]) {
        expect(
          _contrast(fg, bg),
          greaterThanOrEqualTo(3),
          reason: '$fg on $bg',
        );
      }
    }
  });
}
