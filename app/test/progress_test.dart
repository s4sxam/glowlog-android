import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog/main.dart';
import 'package:glowlog_components/design_system.dart';
import 'package:material_ui/material_ui.dart';

final _monday = DateTime(2026, 12, 7);

Log _week(List<int?> earlier, List<int?> later, {List<int?>? priorCounts, List<int?>? counts}) {
  final g = Log(at: dayOffset(_monday, 6), secureWindow: true)
    ..adult = true
    ..onboarded = true;
  for (final (i, rating) in earlier.indexed) {
    g.checks[dayOffset(_monday, i - 7)] = Checkin(rating: rating, count: priorCounts?[i]);
  }
  for (final (i, rating) in later.indexed) {
    g.checks[dayOffset(_monday, i)] = Checkin(rating: rating, count: counts?[i]);
  }
  return g;
}

Future<void> _mount(WidgetTester t, Log g, String route, {double scale = 1}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(412, 915);
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPhysicalSize);
  await t.pumpWidget(
    ProviderScope(
      child: GlowApp(
        initial: route,
        fixture: g,
        media: MediaQueryData(size: const Size(412, 915), textScaler: TextScaler.linear(scale)),
      ),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> _tap(WidgetTester t, String label) async {
  final target = find.text(label).first;
  await t.ensureVisible(target);
  await t.pumpAndSettle();
  await t.tap(target);
  await t.pumpAndSettle();
}

void main() {
  test('AC-C3: require at least 5 distinct ratings in each adjacent week', () {
    final g = _week([3, 3, 3, 3], [4, 4, 4, 4, 4, 4, 4]);
    expect(WeeklyCalculation(g, _monday).trend, TrendKind.insufficient);
    g.record(dayOffset(_monday, -4), Checkin(rating: 3));
    expect(WeeklyCalculation(g, _monday).trend, TrendKind.insufficient);
    g.record(dayOffset(_monday, -3), Checkin(rating: 3));
    expect(WeeklyCalculation(g, _monday).trend, TrendKind.higher);
    g.record(dayOffset(_monday, -3), null);
    expect(WeeklyCalculation(g, _monday).trend, TrendKind.insufficient);
    expect(WeeklyCalculation(g, dayOffset(_monday, -7)).trend, TrendKind.firstPeriod);
  });

  test('AC-C2: compare unrounded values at both thresholds, and keep mixed evidence', () {
    final a = [3, 3, 3, 3, 3, 3];
    final b = [3, 4, 3, 4, 3, 4];
    expect(WeeklyCalculation(_week(a, b), _monday).trend, TrendKind.higher);
    expect(WeeklyCalculation(_week(b, a), _monday).trend, TrendKind.lower);
    final g = _week(a, b, priorCounts: [0, 0, 0, 0, 0, null], counts: [1, 1, 1, 1, 1, null]);
    expect(WeeklyCalculation(g, _monday).trend, TrendKind.mixed);
    g.checks[_monday]!.count = null;
    expect(WeeklyCalculation(g, _monday).compareCounts, isFalse);
    expect(WeeklyCalculation(g, _monday).trend, TrendKind.higher);
    g.checks[_monday]!.count = 0;
    expect(WeeklyCalculation(g, _monday).compareCounts, isTrue);
  });

  test('Q7: 11/13 eligible, 24/7 to 21/6 ratings, four counted breakout days', () {
    final g = _week(
      [3, 4, 3, 4, 3, 4, 3],
      [4, 3, 4, null, 3, 4, 3],
      priorCounts: [0, 0, 1, 1, 1, 1, 2],
      counts: [2, 1, null, 3, 0, null, null],
    );
    for (var i = 0; i < 7; i++) {
      final d = dayOffset(_monday, i);
      g.history[d] = [
        g.snapshot(
          Plan(
            id: 'night',
            name: 'Night',
            minute: 1320,
            steps: [
              CareStep(
                id: 't',
                title: 'Treatment',
                outcome: i == 3 ? Outcome.excused : Outcome.done,
              ),
              CareStep(
                id: 'm',
                title: 'Moisturizer',
                outcome: i == 2 || i == 5 ? Outcome.skipped : Outcome.done,
              ),
            ],
          ),
          d,
        ),
      ];
    }
    final result = WeeklyCalculation(g, _monday);
    expect(result.trend, TrendKind.stable);
    expect(result.current.eligible, 13);
    expect(result.current.done, 11);
    expect(result.current.excused, 1);
    expect(result.current.consistency, 11 / 13);
    expect(result.current.counts, [2, 1, 3, 0]);
    expect(result.compareCounts, isFalse);
    g.history[_monday]!.first.steps.first.outcome = Outcome.missed;
    expect(result.current.done, 11);
    expect(WeeklyCalculation(g, _monday).current.done, 10);
  });

  test('AC-R4: future days, manual runs and excused steps never create a denominator', () {
    final g = Log(at: _monday);
    final p = Plan(
      id: 'p',
      name: 'Plan',
      minute: 900,
      steps: [CareStep(id: 's', title: 'Wash', outcome: Outcome.done)],
    );
    final tomorrow = dayOffset(_monday, 1);
    g.history[tomorrow] = [g.snapshot(p, tomorrow)];
    g.checks[tomorrow] = Checkin(rating: 5, count: 0);
    g.history[_monday] = [g.snapshot(p, _monday, manual: true)];
    final r = ReportWindow(g, _monday);
    expect(r.consistency, isNull);
    expect(r.visible.length, 1);
    expect(r.ratings, isEmpty);
    expect(r.counts, isEmpty);
    p.steps.single.outcome = Outcome.excused;
    g.history[_monday]!.add(g.snapshot(p, _monday));
    expect(ReportWindow(g, _monday).consistency, isNull);
    expect(ReportWindow(g, _monday).excused, 1);
  });

  test('AC-S1: only adjacent flags suggest a pause. No automatic pause', () {
    final g = sampleLog();
    g.record(g.today, Checkin(irritated: true));
    g.record(dayOffset(g.today, -2), Checkin(irritated: true));
    expect(g.suggest, isFalse);
    g.record(g.yesterday, Checkin(irritated: true));
    expect(g.suggest, isTrue);
    expect(g.paused, isFalse);
    g.record(g.yesterday, null);
    expect(g.suggest, isFalse);
    g.pause(7);
    expect(g.pauseEnd, dayOffset(g.today, 7));
    expect(g.occurrences.last.steps.last.outcome, Outcome.excused);
    expect(g.occurrences.first.done, 2);
    g.endPause();
    expect(g.occurrences.last.steps.last.outcome, Outcome.pending);
  });

  testWidgets(
    'Q4: emergency takes priority, opens only the empty dialer adapter, and deselects',
    (t) async {
      const host = MethodChannel('dev.quietlight.glowlog/host');
      final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final handoffs = <MethodCall>[];
      messenger.setMockMethodCallHandler(host, (call) async {
        handoffs.add(call);
        return false;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(host, null));
      final g = sampleLog()..failNext = true;
      await _mount(t, g, '/today', scale: 2);
      await _tap(t, 'Irritated?');
      await _tap(t, 'Fever');
      expect(find.text('Get urgent medical care today.'), findsOneWidget);
      await _tap(t, 'Trouble breathing');
      expect(find.text('Get emergency help now.'), findsOneWidget);
      expect(find.text('Get urgent medical care today.'), findsNothing);
      expect(handoffs, isEmpty);
      final none = t.widget<GlowButton>(find.widgetWithText(GlowButton, 'None of these'));
      expect(none.onPressed, isNull);
      await _tap(t, 'Open dialer');
      expect(handoffs.single.method, 'dial');
      expect(handoffs.single.arguments, isNull);
      expect(find.text('Use another phone or ask someone nearby to call.'), findsOneWidget);
      await _tap(t, 'Trouble breathing');
      expect(find.text('Get urgent medical care today.'), findsOneWidget);
      expect(g.failNext, isTrue);
    },
  );

  testWidgets('Charts stay visible when method expands and weekly photos stay locked', (
    t,
  ) async {
    final g = sampleLog();
    await _mount(t, g, '/reports');
    expect(find.byType(ConsistencyRing), findsOneWidget);
    expect(find.byType(DayChip), findsNWidgets(7));
    expect(find.byType(ActivityBars), findsOneWidget);
    expect(find.byType(RatingLine), findsOneWidget);
    expect(find.byType(BreakoutBars), findsOneWidget);
    expect(find.text('View data'), findsNWidgets(3));
    expect(t.widget<WeeklyPhotosPanel>(find.byType(WeeklyPhotosPanel)).state.media, isNull);
    expect(find.text('Also this week'), findsNothing);
    await _tap(t, 'Report details and method');
    expect(find.text('Also this week'), findsOneWidget);
    expect(find.byType(ChartCard), findsNWidgets(3));
    await _tap(t, 'Report details and method');
    expect(find.text('Also this week'), findsNothing);
    expect(t.widget<WeeklyPhotosPanel>(find.byType(WeeklyPhotosPanel)).state.media, isNull);
  });

  testWidgets(
    'Sparse report separates measured zero, no plan, missing and future in every table',
    (t) async {
      final g = Log(at: dayOffset(_monday, 2))
        ..adult = true
        ..onboarded = true;
      Plan plan(String id, Outcome outcome) => Plan(
        id: id,
        name: id,
        minute: id == 'morning' ? 450 : 1200,
        steps: [CareStep(id: 'wash', title: 'Wash', outcome: outcome)],
      );
      g.history[_monday] = [
        g.snapshot(plan('morning', Outcome.skipped), _monday),
        g.snapshot(plan('night', Outcome.done), _monday),
      ];
      g.checks[_monday] = Checkin(rating: 0, count: 0);
      g.checks[g.today] = Checkin(rating: 4, count: 2);
      g.checks[dayOffset(g.today, 1)] = Checkin(rating: 5, count: 7);
      await _mount(t, g, '/reports');
      final ring = t.widget<ConsistencyRing>(find.byType(ConsistencyRing));
      expect((ring.done, ring.eligible), (1, 2));
      final daily = t.widget<DailyActivity>(find.byType(DailyActivity));
      expect(daily.days.map((d) => d.enabled), [true, true, true, false, false, false, false]);
      expect(daily.days[3].description, contains('Future date'));
      final activity = t.widget<ActivityBars>(find.byType(ActivityBars)).days;
      expect(activity.map((d) => d.morning), [0, null, null, null, null, null, null]);
      expect(activity.map((d) => d.night), [1, null, null, null, null, null, null]);
      final ratings = t.widget<RatingLine>(find.byType(RatingLine)).points;
      final counts = t.widget<BreakoutBars>(find.byType(BreakoutBars)).counts;
      expect(ratings.map((d) => d.value), [0, null, 4, null, null, null, null]);
      expect(counts.map((d) => d.value), [0, null, 2, null, null, null, null]);

      final expected = [
        ('Routine activity', ['0', '1'], ['No plan', 'No plan']),
        ('Skin check-ins', ['0'], ['No rating']),
        ('Breakouts', ['0'], ['Unknown']),
      ];
      for (final (i, entry) in expected.indexed) {
        final showData = find.text('View data').at(i);
        await t.ensureVisible(showData);
        await t.pumpAndSettle();
        await t.tap(showData);
        await t.pumpAndSettle();
        final table = t.widget<ChartTable>(find.byType(ChartTable));
        expect(table.caption, entry.$1);
        expect(table.data.rows, hasLength(7));
        expect(table.data.rows[0].skip(1), entry.$2);
        expect(table.data.rows[1].skip(1), entry.$3);
        expect(table.data.rows[3].skip(1), everyElement('Future date'));
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect(find.byType(ChartTable), findsNothing);
      }
    },
  );

  testWidgets('Chart tap and filter share day focus. Editing a past day updates its rating', (
    t,
  ) async {
    final g = sampleLog();
    final start = weekOf(g.today, g.weekStart);
    g.checks[start] = Checkin(rating: 0, count: 0);
    await _mount(t, g, '/reports');
    final plot = find.descendant(
      of: find.byType(RatingLine),
      matching: find.byType(CallbackShortcuts),
    );
    await t.ensureVisible(plot);
    await t.pumpAndSettle();
    final bounds = t.getRect(plot);
    await t.tapAt(Offset(bounds.left + bounds.width / 14, bounds.center.dy));
    await t.pumpAndSettle();
    expect(t.widget<DailyActivity>(find.byType(DailyActivity)).selected, start);
    expect(t.widget<BreakoutBars>(find.byType(BreakoutBars)).selection!.index, 0);
    expect(find.textContaining('Skin rating 0'), findsOneWidget);
    await _tap(t, 'Evening');
    final bars = t.widget<ActivityBars>(find.byType(ActivityBars));
    expect(bars.series, ActivitySeries.evening);
    expect(bars.selection!.index, 0);
    final first = find.byType(DayChip).first;
    await t.ensureVisible(first);
    await t.pumpAndSettle();
    await t.tap(first);
    await t.pumpAndSettle();
    expect(find.text('0/5'), findsOneWidget);
    await _tap(t, 'Edit check-in');
    expect(find.text('How did your skin feel?'), findsOneWidget);
    final rating = find.descendant(of: find.byType(RatingControl), matching: find.text('4'));
    await t.ensureVisible(rating);
    await t.pumpAndSettle();
    await t.tap(rating);
    await t.pumpAndSettle();
    await _tap(t, 'Save');
    await t.pump(const Duration(milliseconds: 350));
    expect(g.checks[start]!.rating, 4);
    expect(g.checks[start]!.count, 0);
    expect(g.revisions[start], 1);
    expect(g.checks[g.today], isNull);
    final line = t.widget<RatingLine>(find.byType(RatingLine));
    expect(line.selection!.index, 0);
    expect(line.points.first.value, 4);
  });

  testWidgets('Week controls switch between a neutral ring and a complete week, never future', (
    t,
  ) async {
    final g = Log(at: _monday)
      ..adult = true
      ..onboarded = true;
    final previous = dayOffset(_monday, -7);
    final p = Plan(
      id: 'morning',
      name: 'Morning',
      minute: 480,
      steps: [CareStep(id: 'wash', title: 'Wash', outcome: Outcome.done)],
    );
    for (var i = 0; i < 7; i++) {
      final date = dayOffset(previous, i);
      g.history[date] = [g.snapshot(p, date)];
    }
    await _mount(t, g, '/reports');
    PeriodHeader header() => t.widget<PeriodHeader>(find.byType(PeriodHeader));
    ConsistencyRing ring() => t.widget<ConsistencyRing>(find.byType(ConsistencyRing));
    expect(header().onNext, isNull);
    expect(ring().eligible, 0);
    expect(find.text('N/A · Nothing was planned'), findsOneWidget);
    expect(find.text('0%'), findsNothing);
    expect(find.byType(RatingLine), findsNothing);
    final label = header().period.label;
    await t.tap(find.byTooltip(header().period.previousLabel!));
    await t.pumpAndSettle();
    expect(header().period.label, isNot(label));
    expect(header().onPrevious, isNull);
    expect((ring().done, ring().eligible), (7, 7));
    expect(find.text('100%'), findsOneWidget);
    expect(t.widget<VaultWeek>(find.byType(VaultWeek)).start, previous);
    await t.tap(find.byTooltip(header().period.nextLabel!));
    await t.pumpAndSettle();
    expect(header().period.label, label);
    expect(header().onNext, isNull);
    expect(ring().eligible, 0);
    expect(t.widget<DailyActivity>(find.byType(DailyActivity)).selected, _monday);
  });

  testWidgets('Product start survives a save failure, opens patch guidance and supports Undo', (
    t,
  ) async {
    final g = sampleLog()..failNext = true;
    await _mount(t, g, '/routine/products');
    await _tap(t, 'Log a product change');
    await t.enterText(find.byType(TextField).first, 'Sample wash');
    await t.pumpAndSettle();
    await _tap(t, 'Save');
    expect(g.products, isEmpty);
    expect(find.text('Sample wash'), findsOneWidget);
    await _tap(t, 'Try again');
    expect(g.products.single.name, 'Sample wash');
    expect(g.products.single.date, g.today);
    expect(find.text('Patch test first?'), findsOneWidget);
    await _tap(t, 'Skip patch test');
    expect(find.text('Started · Sample wash'), findsOneWidget);
    await _tap(t, 'Undo');
    expect(g.products, isEmpty);
  });
}
