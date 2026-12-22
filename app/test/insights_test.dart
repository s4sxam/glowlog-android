import 'dart:io';
import 'dart:typed_data' show ByteData;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog/l10n/app_localizations_en.dart';
import 'package:glowlog/main.dart';
import 'package:glowlog_components/design_system.dart';
import 'package:material_ui/material_ui.dart';

final monday = DateTime(2026, 12, 7);

Log _log(DateTime date) => Log(at: date, secureWindow: true)
  ..adult = true
  ..onboarded = true
  ..permission = 'exact';

Occurrence _run(Log g, DateTime day, Outcome result, {bool manual = false}) {
  final p = Plan(
    id: 'morning',
    name: 'Morning',
    minute: 450,
    steps: [CareStep(id: 'cleanse', type: 'Cleanser', title: 'Original wash', outcome: result)],
  );
  final o = g.snapshot(p, day, manual: manual);
  (g.history[day] ??= []).add(o);
  return o;
}

ProductEvent _start(String id, DateTime date) =>
    ProductEvent(id: id, kind: ProductKind.started, date: date, name: 'Sample $id');

Future<void> _mount(
  WidgetTester t,
  Log g,
  String route,
  GlobalKey key, {
  Size size = const Size(412, 915),
  double scale = 1,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = size;
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPhysicalSize);
  await t.pumpWidget(
    RepaintBoundary(
      key: key,
      child: ProviderScope(
        child: GlowApp(
          initial: route,
          fixture: g,
          media: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> _tap(WidgetTester t, String name) async {
  final target = find.text(name).first;
  await t.ensureVisible(target);
  await t.pumpAndSettle();
  await t.tap(target);
  await t.pumpAndSettle();
}

Future<void> _capture(WidgetTester t, GlobalKey key, String imageName) async {
  final dir = Platform.environment['GLOW_RENDERS'];
  if (dir == null) return;
  final render = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await t.runAsync(() async {
    final image = await render.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$imageName.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    final sdk = Platform.environment['FLUTTER_ROOT'];
    if (sdk == null) return;
    final root = '$sdk/bin/cache/artifacts/material_fonts';
    for (final family in ['Roboto', 'MaterialIcons']) {
      final loader = FontLoader(family);
      final files = family == 'Roboto'
          ? [
              for (final weight in ['regular', 'medium', 'bold']) 'roboto-$weight.ttf',
            ]
          : ['materialicons-regular.otf'];
      for (final file in files) {
        final font = File('$root/$file');
        if (font.existsSync()) {
          loader.addFont(Future.value(ByteData.sublistView(font.readAsBytesSync())));
        }
      }
      await loader.load();
    }
  });

  test('AC-R4 three-day fold includes only eligible scheduled steps', () {
    final g = _log(dayOffset(monday, 2));
    _run(g, monday, Outcome.done);
    _run(g, monday, Outcome.missed, manual: true);
    _run(g, dayOffset(monday, 1), Outcome.excused);
    _run(g, g.today, Outcome.pending);
    _run(g, dayOffset(g.today, 1), Outcome.done);
    expect(g.streakSummary(dayOffset(g.today, 1)), (current: 1, best: 1));
    final window = ReportWindow(g, monday);
    expect(window.excused, 1);
    expect(window.consistency, .5);
    g.history[g.today]!.single.steps.single.outcome = Outcome.done;
    expect(window.consistency, .5, reason: 'Projection stays tied to prior snapshot');
    expect(g.streak, 2);
    expect(ReportWindow(g, monday).consistency, 1);
  });

  test(
    'Freeze uses yesterday’s week, survives week-start change, and never adds a completion',
    () async {
      final g = _log(monday);
      _run(g, dayOffset(monday, -2), Outcome.done);
      _run(g, g.yesterday, Outcome.skipped);
      expect(g.streak, 0);
      expect(g.canFreeze, isTrue);
      expect(await g.commitFreeze(dayOffset(monday, -2), accept: true), isFalse);
      expect(await g.commitFreeze(g.yesterday, accept: true), isTrue);
      expect(g.freezeAnchors[g.yesterday], dayOffset(monday, -7));
      expect(g.freezeUsedFor(monday), isFalse);
      expect(g.streak, 1);
      expect(g.dayResult(g.yesterday), 0);
      expect(await g.commitFreeze(g.yesterday, accept: true), isFalse);
      g.weekStart = DateTime.sunday;
      expect(g.freezeUsedFor(dayOffset(monday, -2)), isTrue);
      expect(g.freezeUsedFor(monday), isTrue);
      expect(ReportWindow(g, dayOffset(monday, -7)).consistency, .5);
    },
  );

  test('No freeze for open work, no credit, declined date or stale callback', () async {
    final g = _log(dayOffset(monday, 2));
    final missed = _run(g, g.yesterday, Outcome.missed);
    expect(g.canFreeze, isFalse);
    _run(g, monday, Outcome.done);
    missed.steps.single.outcome = Outcome.pending;
    expect(g.canFreeze, isFalse);
    missed.steps.single.outcome = Outcome.skipped;
    g.failNext = true;
    expect(await g.commitFreeze(g.yesterday, accept: true), isFalse);
    expect(g.canFreeze, isTrue);
    expect(await g.commitFreeze(g.yesterday, accept: false), isTrue);
    expect(g.canFreeze, isFalse);
    expect(await g.commitFreeze(g.yesterday, accept: true), isFalse);
    expect(g.freezes, isEmpty);
  });

  test('AC-C2/AC-C3 exact rational rating thresholds across all 0–7 sample widths', () {
    final g = _log(dayOffset(monday, 6));
    _run(g, dayOffset(monday, -7), Outcome.excused);
    for (var a = 0; a <= 7; a++) {
      for (var b = 0; b <= 7; b++) {
        for (var change = -b; change <= b; change++) {
          g.checks.clear();
          for (int i = 0; i < a; i++) {
            g.checks[dayOffset(monday, -7 + i)] = Checkin(rating: 3);
          }
          for (int i = 0; i < b; i++) {
            g.checks[dayOffset(monday, i)] = Checkin(
              rating: i < change.abs() ? 3 + change.sign : 3,
            );
          }
          final expected = a < 5 || b < 5
              ? TrendKind.insufficient
              : 2 * change.abs() < b
              ? TrendKind.stable
              : change > 0
              ? TrendKind.higher
              : TrendKind.lower;
          expect(
            WeeklyCalculation(g, monday).trend,
            expected,
            reason: 'a=$a b=$b change=$change',
          );
        }
      }
    }
  });

  test(
    'AC-C3 separate count coverage, explicit zero, disagreement, and edits of prior week',
    () {
      final g = _log(dayOffset(monday, 6));
      for (int i = 0; i < 7; i++) {
        g.checks[dayOffset(monday, i - 7)] = Checkin(rating: 5, count: i < 5 ? 1 : null);
        g.checks[dayOffset(monday, i)] = Checkin(rating: 4, count: i < 5 ? 0 : null);
      }
      final before = WeeklyCalculation(g, monday);
      expect(before.trend, TrendKind.mixed);
      expect(before.current.counts, [0, 0, 0, 0, 0]);
      final date = dayOffset(monday, -7);
      g.record(date, null);
      final after = WeeklyCalculation(g, monday);
      expect(after.compareCounts, isFalse);
      expect(after.trend, TrendKind.lower);
      expect(after.changes[date], 1);
      expect(before.changes, isEmpty);
      g.record(dayOffset(monday, -6), null);
      g.record(dayOffset(monday, -5), null);
      expect(WeeklyCalculation(g, monday).trend, TrendKind.insufficient);
    },
  );

  test('AC-S2 all 128 red-flag combinations resolve with immediate priority', () {
    expect(FlagId.values.length, 7);
    for (int mask = 0; mask < 128; mask++) {
      final flags = {
        for (final flag in FlagId.values)
          if (mask & (1 << flag.index) != 0) flag,
      };
      expect(
        severityOf(flags),
        mask == 0
            ? AlertTier.none
            : mask & 7 != 0
            ? AlertTier.emergency
            : AlertTier.urgent,
        reason: 'mask $mask',
      );
    }
  });

  test('AC-S1 gentle run reuses own untagged steps without mutating scores or plans', () {
    final g = _log(monday);
    final original = _run(g, monday, Outcome.done);
    final tagged = CareStep(id: 't', title: 'Tagged', type: 'Moisturizer', tag: 'Retinoid');
    original.steps.add(tagged);
    g.plans = [original.plan.copy()];
    g.pause(7);
    expect(tagged.outcome, Outcome.excused);
    expect(original.steps.first.outcome, Outcome.done);
    final plan = gentlePlan(g, AppLocalizationsEn());
    expect(plan.steps.map((s) => s.title), ['Original wash', 'Moisturizer', 'Sunscreen']);
    expect(plan.steps.every((s) => s.open && !s.strong), isTrue);
    expect(plan.remind, isFalse);
    g.occurrences.add(g.snapshot(plan, g.today, manual: true));
    expect(ReportWindow(g, monday).eligible, 1);
    expect(g.streak, 1);
    g.endPause();
    expect(tagged.outcome, Outcome.pending);
    expect(g.suggest, isFalse);
  });

  test(
    'Product journal validates replacement, stable order and inclusive 14-day lookback',
    () async {
      final g = _log(monday);
      expect(await g.recordProduct(_start('future', dayOffset(monday, 1))), isFalse);
      expect(
        await g.recordProduct(
          ProductEvent(
            id: 'test',
            date: monday,
            name: 'Blue Wash',
            kind: ProductKind.replaced,
            replacement: 'BLUE  WASH',
          ),
        ),
        isFalse,
      );
      expect(await g.recordProduct(_start('outside', dayOffset(monday, -15))), isTrue);
      expect(g.mostRecentStart(monday), isNull);
      expect(await g.recordProduct(_start('boundary', dayOffset(monday, -14))), isTrue);
      expect(g.mostRecentStart(monday)?.id, 'boundary');
      final one = _start('first', monday), two = _start('second', monday);
      expect(await g.recordProduct(one), isTrue);
      expect(await g.recordProduct(one), isTrue);
      expect(await g.recordProduct(two), isTrue);
      expect(g.mostRecentStart(monday)?.id, two.id);
      expect(g.productTimeline.map((e) => e.id), ['second', 'first', 'boundary', 'outside']);
      expect(await g.undoProduct(two.id), isTrue);
      expect(await g.undoProduct(two.id), isFalse);
      expect(g.mostRecentStart(monday)?.id, one.id);
    },
  );

  test(
    'Patch reminder is optional, budgeted, quiet aware and cancelled by event undo',
    () async {
      final g = _log(monday)..quietHours = true;
      final tomorrow = dayOffset(monday, 1);
      final id = newProductKey();
      expect(id, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(await g.recordProduct(_start(id, monday)), isTrue);
      expect(g.products.single.reminderDay, isNull);
      expect(await g.requestPatch(id, tomorrow, 1350), PatchAdmission.quiet);
      g.permission = 'denied';
      expect(await g.requestPatch(id, tomorrow, 600), PatchAdmission.denied);
      g.permission = 'approximate';
      g.budget = 0;
      expect(await g.requestPatch(id, tomorrow, 600), PatchAdmission.disabled);
      g.budget = 1;
      expect(await g.requestPatch(id, tomorrow, 600), PatchAdmission.allowed);
      expect(g.products.single.reminderMinute, 600);
      expect(await g.requestPatch(id, tomorrow, 630), PatchAdmission.invalid);
      expect(await g.recordProduct(_start('later', monday)), isTrue);
      expect(await g.requestPatch('later', tomorrow, 600), PatchAdmission.full);
      expect(await g.undoProduct(id), isTrue);
      expect(g.products.single.reminderDay, isNull);
      g.quietHours = false;
      expect(await g.requestPatch('later', tomorrow, 1350), PatchAdmission.allowed);
    },
  );

  testWidgets('AC-M1 and AC-R4 keep empty, excused and paused reports distinct', (t) async {
    final g = _log(monday);
    await _mount(t, g, '/reports', GlobalKey());
    final copy = ComponentStrings.of(t.element(find.byType(ConsistencyRing)));
    expect(find.text(copy.noPlan), findsOneWidget);
    final run = _run(g, monday, Outcome.excused);
    run.steps.single.reason = 'Irritation';
    g.refresh();
    await t.pumpAndSettle();
    expect(find.text(copy.noEligible), findsOneWidget);
    expect(ReportWindow(g, monday).pausedSteps, 0);
    final l = AppLocalizationsEn();
    expect(find.text(l.rep_all_excused), findsNothing);
    run.steps.single.reason = 'pause';
    g.refresh();
    await t.pumpAndSettle();
    expect(find.text(l.rep_no_work), findsOneWidget);
    expect(find.text(l.rep_all_excused), findsOneWidget);
    expect(ReportWindow(g, monday).pausedSteps, 1);
    expect(g.dayResult(monday), isNull);
    expect(g.streak, 0);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('An extra run cannot turn a paused day into a completed planned day', (t) async {
    final g = _log(monday);
    final paused = _run(g, monday, Outcome.excused);
    paused.steps.single.reason = 'pause';
    _run(g, monday, Outcome.done, manual: true);
    final l = AppLocalizationsEn();
    await _mount(t, g, '/today', GlobalKey());
    expect(find.text(l.today_all_done), findsNothing);
    expect(find.text(l.today_none_steps), findsOneWidget);
    expect(g.dayResult(monday), isNull);
    expect(g.streak, 0);
    await t.pumpWidget(const SizedBox());
  });

  for (final compact in [false, true]) {
    testWidgets('AC-R2 AC-X1 read recorded history in calendar, compact $compact', (t) async {
      final g = _log(DateTime(2026, 12, 16, 10));
      final past = _run(g, g.yesterday, Outcome.done);
      final today = _run(g, g.today, Outcome.pending);
      today.plan.steps.single.title = 'New wash';
      g.plans = [today.plan.copy()];
      g.products.add(_start('cleanser', g.yesterday));
      g.checks[g.yesterday] = Checkin(rating: 4, count: 0);
      final key = GlobalKey();
      await _mount(
        t,
        g,
        '/reports/history',
        key,
        size: compact ? const Size(320, 568) : const Size(412, 915),
        scale: compact ? 2 : 1,
      );
      await _tap(t, 'Calendar');
      expect(find.text('New wash'), findsOneWidget);
      if (compact) {
        final prior = find.byIcon(Icons.chevron_left_rounded).first;
        await t.ensureVisible(prior);
        await t.pumpAndSettle();
        await t.tap(prior);
        await t.pumpAndSettle();
      } else {
        await _tap(t, '15');
      }
      expect(find.text(past.steps.first.title), findsOneWidget);
      expect(find.text('New wash'), findsNothing);
      expect(find.text('Breakouts · 0'), findsOneWidget);
      expect(find.text('Started · Sample cleanser'), findsOneWidget);
      await _capture(t, key, compact ? 'calendar-large' : 'calendar');
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(milliseconds: 500));
    });
  }
}
