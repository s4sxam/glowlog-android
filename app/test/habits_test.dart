import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog/main.dart';
import 'package:glowlog_components/design_system.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _mount(WidgetTester t, Log model, String page) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(412, 915);
  addTearDown(t.view.resetDevicePixelRatio);
  addTearDown(t.view.resetPhysicalSize);
  await t.pumpWidget(
    ProviderScope(
      child: GlowApp(initial: page, fixture: model),
    ),
  );
  await t.pumpAndSettle();
}

Future<void> _settle(WidgetTester t) async {
  await t.pumpAndSettle();
  await t.pump(const Duration(milliseconds: 350));
  await t.pumpAndSettle();
}

Future<void> _press(WidgetTester t, Finder findIt) async {
  expect(findIt, findsWidgets);
  final control = findIt.last;
  await t.ensureVisible(control);
  await t.pumpAndSettle();
  await t.tap(control);
  await _settle(t);
}

// Flutter's byTooltip finder recognizes Material's own Tooltip class. The
// component library uses material_ui.Tooltip with excludeFromSemantics,
// because the accessible name is already carried by its child button.
Finder _namedAction(String name) => find.byWidgetPredicate(
  (w) => w is Tooltip && w.message == name,
  description: 'Button labeled $name',
);

Future<void> _tap(WidgetTester t, String label) => _press(t, find.text(label));

void main() {
  test('O1 | year range and exact boundary', () {
    expect(checkBirthYear(1899, 2026), YearGate.invalid);
    expect(checkBirthYear(2027, 2026), YearGate.invalid);
    expect(checkBirthYear(2007, 2026), YearGate.adult);
    expect(checkBirthYear(2008, 2026), YearGate.confirm);
    expect(checkBirthYear(2009, 2026), YearGate.underage);
  });

  testWidgets('O1b/c | ambiguous year and No leave no setup or profile', (t) async {
    final g = Log(at: DateTime(2026, 12, 16));
    await _mount(t, g, '/launch');
    await t.enterText(find.byType(TextField), '2008');
    await _settle(t);
    await _tap(t, 'Continue');
    expect(find.text('Are you 18 or older?'), findsOneWidget);
    await _tap(t, 'No');
    expect(find.text('GlowLog is for adults right now'), findsOneWidget);
    expect(g.stage, '/onboarding/welcome');
    expect(g.ageConfirmedAt, isNull);
    expect(g.plans, isEmpty);
    expect(g.checks, isEmpty);
  });

  testWidgets('AC-A4 | stale reminder generation cannot open an active occurrence', (t) async {
    final g = sampleLog();
    final active = g.occurrences.first;
    await _mount(t, g, '/session/${active.id}?generation=0');
    expect(find.byType(TodayScreen), findsOneWidget);
    expect(find.byType(ProgressSegments), findsNothing);
    expect(find.text('That reminder is no longer current'), findsOneWidget);
    expect(active.done, 2);
  });

  testWidgets('Offline launch recovery allows a limited diagnostics view and retry', (t) async {
    final g = sampleLog();
    final path = applyScenario(g, 'Launch · storage full');
    await _mount(t, g, path);
    await _tap(t, 'View diagnostics');
    expect(find.byType(SelectableText), findsOneWidget);
    expect(find.byType(GlowNavBar), findsNothing);
    await _tap(t, 'Close');
    await _tap(t, 'Try again');
    expect(find.byType(TodayScreen), findsOneWidget);
  });

  testWidgets('AC-R1, M1, C1, X2 | offline setup, denied reminders, session, rating, report', (
    t,
  ) async {
    final g = Log(at: DateTime(2026, 12, 16, 9));
    await _mount(t, g, '/launch');
    await t.enterText(find.byType(TextField), '1990');
    await _settle(t);
    await _tap(t, 'Continue');
    expect(g.ageConfirmedAt, g.now);
    expect(find.text('Tell us a little about your skin'), findsOneWidget);
    await _tap(t, 'Skip for now');
    expect(g.stage, '/times');
    await _tap(t, 'Continue');
    expect(g.stage, '/reminders');
    await _tap(t, 'Allow reminders');
    await _tap(t, 'Don’t allow');
    expect(g.permission, 'denied');
    await _tap(t, 'Continue');
    expect(g.stage, '/ready');
    g.failNext = true;
    await _tap(t, 'Go to Today');
    expect(g.onboarded, isFalse);
    expect(g.plans, isEmpty);
    await _tap(t, 'Go to Today');
    expect(g.plans.map((p) => p.minute), [450, 1320]);
    expect(g.plans.every((p) => p.steps.length >= 3), isTrue);
    expect(g.occurrences.length, 2);
    await _tap(t, 'Start routine');
    final morning = g.occurrences.first;
    expect(morning.started, isTrue);
    for (int i = 1; i <= 3; i++) {
      await _tap(t, 'Done');
      expect(morning.done, i);
    }
    expect(g.prompted, {g.today});
    expect(find.byType(QuickCheck), findsOneWidget);
    await _tap(t, '4');
    expect(g.checks[g.today]?.rating, 4);
    await _tap(t, 'Done');
    await _press(t, _namedAction('Reports'));
    expect(find.bySemanticsLabel('Consistency, 50%, 3 of 6 steps done'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    final week = ReportWindow(g, weekOf(g.today, g.weekStart));
    expect(week.consistency, 0.5);
    expect(week.ratings, [4]);
  });

  testWidgets('AC-M1 | duplicate tap, failed save, retry and undo', (t) async {
    final g = sampleLog(), o = g.occurrences.first;
    g.failNext = true;
    await _mount(t, g, '/session/${o.id}');
    await _tap(t, 'Done');
    expect(o.done, 2);
    await t.tap(find.text('Done'));
    await t.tap(find.text('Done'));
    await _settle(t);
    expect(o.done, 3);
    expect(g.prompted, {g.today});
    await _tap(t, 'Undo');
    expect(o.done, 2);
    await _tap(t, 'Done');
    expect(find.byType(QuickCheck), findsNothing);
    expect(g.streak, 12);
  });

  testWidgets(
    'AC-R2 | nested step edits are drafts, with retry and immutable session snapshots',
    (t) async {
      final g = sampleLog();
      final active = g.occurrences.first;
      final version = g.plans.first;
      await _mount(t, g, '/routine/morning');
      await _tap(t, 'Cleanse');
      await t.enterText(find.byType(TextField).first, 'Edited cleanse');
      await _settle(t);
      await _tap(t, 'Save');
      expect(g.plans.first, version);
      expect(g.plans.first.steps.first.title, 'Cleanse');
      g.failNext = true;
      await _tap(t, 'Save');
      expect(find.text('Save changes?'), findsOneWidget);
      await _tap(t, 'Save');
      expect(g.plans.first, version);
      await _tap(t, 'Save');
      await _tap(t, 'Save');
      expect(g.plans.first.revision, version.revision + 1);
      expect(g.plans.first.steps.first.title, 'Edited cleanse');
      expect(g.occurrences.first, active);
      expect(active.steps.first.title, 'Cleanse');
      expect(g.history[g.yesterday]!.first.steps.first.title, 'Cleanse');
    },
  );

  testWidgets('AC-R2 | unsaved exit preserves the previous plan after discard', (t) async {
    final g = sampleLog();
    final version = g.plans.last;
    await _mount(t, g, '/routine/night');
    await _tap(t, 'Mon');
    await _press(t, find.byTooltip('Close'));
    await _tap(t, 'Keep editing');
    expect(g.plans.last, version);
    await _press(t, find.byTooltip('Close'));
    await _tap(t, 'Discard');
    expect(g.plans.last.days.length, 7);
    expect(g.plans.last, version);
  });

  testWidgets('AC-R3 | accessible move updates future steps and preserves history', (t) async {
    final g = sampleLog();
    await _mount(t, g, '/routine/night');
    await _press(t, _namedAction('Options for Cleanse'));
    await _tap(t, 'Move down');
    await _tap(t, 'Save');
    await _tap(t, 'Save');
    expect(g.plans.last.steps.first.title, 'Moisturize');
    expect(g.occurrences.last.steps.first.title, 'Moisturize');
    expect(g.history[g.yesterday]!.last.steps.first.title, 'Cleanse');
  });

  test('AC-M2 | timer pause, extend, restart and explicit completion', () {
    final step = CareStep(id: 'cleanser', title: 'Cleanse', seconds: 60);
    final timer = TimerStateData()
      ..reset(step)
      ..start();
    final deadline = timer.deadline;
    timer.add();
    expect(timer.total, 90000);
    expect(timer.deadline, deadline + 30000);
    timer.pause();
    expect(timer.phase, TimerPhase.paused);
    final remaining = timer.remaining;
    timer.add();
    expect(timer.remaining, remaining + 30000);
    timer.reset(step);
    expect(timer.remaining, 60000);
    expect(step.outcome, Outcome.pending);
  });
}
