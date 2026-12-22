import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog/main.dart';
import 'package:glowlog/reminder_api.g.dart';
import 'package:glowlog_components/design_system.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('AC-M2 | an extension at expiry waits for Start and never completes a step', () {
    TimerStateData.sample(100000, 1);
    final step = CareStep(id: 'wash', title: 'Cleanse', seconds: 60);
    final timer = TimerStateData()
      ..reset(step)
      ..start();
    TimerStateData.sample(timer.deadline, 1);
    timer.add();
    expect(timer.phase, TimerPhase.paused);
    expect(timer.deadline, 0);
    expect(timer.remaining, 30000);
    expect(timer.total, 90000);
    expect(step.outcome, Outcome.pending);
  });

  test('AC-M2 | untimed, interrupted and one-hour timers reject extensions', () {
    TimerStateData.sample(100000, 2);
    final timer = TimerStateData()..add();
    expect(timer.total, 0);
    final step = CareStep(id: 'wash', title: 'Cleanse', seconds: 600);
    timer.reset(step);
    for (var i = 0; i < 100; i++) {
      timer.add();
    }
    expect(timer.total, 3600000);
    expect(timer.canAdd, isFalse);
    timer.start();
    final deadline = timer.deadline;
    timer.add();
    expect(timer.deadline, deadline);
    expect(timer.total, 3600000);
    timer
      ..reset(step)
      ..start();
    TimerStateData.sample(100, 3);
    timer.add();
    expect(timer.phase, TimerPhase.interrupted);
    expect(timer.deadline, 0);
    expect(timer.total, 600000);
    expect(timer.canAdd, isFalse);
  });

  test('AC-M2 | only a confirmed switch can pause another running timer', () {
    TimerStateData.sample(100000, 4);
    final g = Log(at: DateTime(2026, 12, 22))
      ..adult = true
      ..onboarded = true
      ..permission = 'exact'
      ..plans = [
        for (final id in ['morning', 'night'])
          Plan(
            id: id,
            name: id,
            minute: 480,
            steps: [CareStep(id: 'wash', title: 'Cleanse', seconds: 600)],
          ),
      ]
      ..replan();
    final morning = g.occurrences.first, night = g.occurrences.last;
    for (final o in g.occurrences) {
      o.started = true;
      o.timer.reset(o.steps.single);
    }
    Occurrence? cue() {
      final job = reminderPlan(g).jobs.singleWhere((j) => j.kind == ReminderKind.timer);
      return reminderTarget(g, g.today, job.key, job.generation, ReminderAction.start);
    }

    expect(g.startTimer(morning, morning.steps.single), isTrue);
    expect(g.startTimer(night, night.steps.single), isFalse);
    expect(cue(), same(morning));
    expect(night.timer.phase, TimerPhase.idle);
    final previous = g.otherTimer(night);
    g.failNext = true;
    expect(g.startTimer(night, night.steps.single, pause: previous), isFalse);
    expect(cue(), same(morning));
    expect(g.startTimer(night, night.steps.single, pause: previous), isTrue);
    expect(morning.timer.phase, TimerPhase.paused);
    expect(morning.timer.deadline, 0);
    expect(morning.timer.remaining, greaterThan(0));
    expect(cue(), same(night));
  });

  test('AC-M2 | a timer tap returns to its manual run and rejects a later step', () {
    TimerStateData.sample(100000, 5);
    final g = sampleLog();
    final extra = g.snapshot(g.plans.first, g.today, manual: true)..started = true;
    g.occurrences.add(extra);
    extra.timer.reset(extra.steps.first);
    expect(g.startTimer(extra, extra.steps.first), isTrue);
    final job = reminderPlan(g).jobs.singleWhere((j) => j.kind == ReminderKind.timer);
    Occurrence? target(ReminderAction action) =>
        reminderTarget(g, g.today, job.key, job.generation, action);
    TimerStateData.sample(extra.timer.deadline, 5);
    extra.timer.reconcile();
    expect(target(ReminderAction.start), same(extra));
    expect(target(ReminderAction.skip), isNull);
    extra.steps.first.outcome = Outcome.done;
    expect(target(ReminderAction.start), isNull);
  });

  testWidgets('AC-M1 | retry after a failed skip preserves the selected reason', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(412, 915);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    final g = sampleLog();
    final o = g.occurrences.first;
    await t.pumpWidget(
      ProviderScope(
        child: GlowApp(initial: '/session/${o.id}', fixture: g),
      ),
    );
    await t.pumpAndSettle();
    Future<void> press(String name) async {
      final button = find.text(name).last;
      await t.ensureVisible(button);
      await t.pumpAndSettle();
      await t.tap(button);
      await t.pumpAndSettle();
      await t.pump(const Duration(milliseconds: 350));
      await t.pumpAndSettle();
    }

    expect(o.steps.last.outcome, Outcome.active);
    await press('Skip');
    await press('Something else');
    g.failNext = true;
    await press('Skip step');
    expect(o.steps.last.outcome, Outcome.active);
    await press('Try again');
    expect(o.steps.last.outcome, Outcome.skipped);
    expect(o.steps.last.reason, 'Other');
    expect(o.steps.last.finishedUtc, isNull);
    expect(o.done, 2);
    expect(g.prompted, isEmpty);
  });
}
