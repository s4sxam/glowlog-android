import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog/main.dart';
import 'package:glowlog/reminder_api.g.dart';
import 'package:glowlog_components/design_system.dart';

Log _journal() {
  final model = Log(at: DateTime(2026, 11, 1, 7))
    ..adult = true
    ..onboarded = true
    ..permission = 'approximate'
    ..plans = [
      Plan(
        id: 'morning',
        revision: 3,
        name: 'Private routine',
        minute: 490,
        steps: [
          CareStep(
            id: 'step1',
            title: 'Private step',
            product: 'Private product',
            notes: 'Private note',
            seconds: 60,
          ),
        ],
      ),
    ];
  model.replan();
  return model;
}

void main() {
  test('AC-A2/A3/A4 | approximate jobs use civil dates and no journal text', () {
    final g = _journal();
    final plan = reminderPlan(g);
    final slots = plan.jobs.where((e) => e.kind == ReminderKind.routine);
    expect(plan.budget, 3);
    expect(slots.length, 7);
    expect(slots.map((e) => e.day), List.generate(7, (i) => plan.today + i));
    expect(slots.every((e) => e.minute == 490 && e.generation == 3), isTrue);
    expect(plan.jobs.where((e) => e.kind == ReminderKind.combined).length, 1);
    expect(plan.toString(), isNot(contains('Private')));
    final codec = ReminderHost.pigeonChannelCodec;
    expect(codec.decodeMessage(codec.encodeMessage(plan)), plan);
    g.permission = 'off';
    expect(reminderPlan(g).jobs, isEmpty);
    g.permission = 'exact';
    g.onboarded = false;
    expect(reminderPlan(g).jobs, isEmpty);
  });

  test('AC-A5 | edits, pause and started sessions retire stale jobs', () {
    final g = _journal();
    final original = g.occurrences.single;
    original.started = true;
    final edit = g.plans.single.copy()
      ..minute = 920
      ..revision = 4;
    g.plans = [edit];
    g.replan();
    final jobs = reminderPlan(g).jobs.where((e) => e.kind == ReminderKind.routine);
    expect(jobs.length, 6);
    expect(jobs.every((j) => j.minute == 920 && j.generation == 4), isTrue);
    expect(g.occurrences.single, same(original));
    edit.steps.single.tag = 'Active';
    g.pause(7);
    expect(reminderPlan(g).jobs.where((e) => e.kind == ReminderKind.routine), isEmpty);
    g.endPause();
    expect(reminderPlan(g).jobs.where((e) => e.kind == ReminderKind.routine).length, 6);
  });

  test('AC-A4 | patch removal cancels projection without product details', () async {
    final g = _journal();
    final event = ProductEvent(
      id: 'opaque-event',
      kind: ProductKind.started,
      name: 'Private product',
      date: g.today,
    );
    expect(await g.recordProduct(event), isTrue);
    expect(await g.requestPatch(event.id, dayOffset(g.today, 1), 740), PatchAdmission.allowed);
    final plan = reminderPlan(g);
    final patch = plan.jobs.singleWhere((e) => e.kind == ReminderKind.patch);
    expect(patch.key, event.id);
    expect(patch.day, plan.today + 1);
    expect(patch.minute, 740);
    expect(plan.toString(), isNot(contains(event.name)));
    expect(await g.undoProduct(event.id), isTrue);
    expect(reminderPlan(g).jobs.where((e) => e.kind == ReminderKind.patch), isEmpty);
  });

  test('AC-M2 | elapsed timer restores only in the same boot and never completes a step', () {
    TimerStateData.sample(100000, 10);
    final g = _journal();
    final o = g.occurrences.single..started = true;
    final step = o.steps.single;
    o.timer
      ..reset(step)
      ..start();
    final saved = o.timer.toMap();
    final job = reminderPlan(g).jobs.singleWhere((e) => e.kind == ReminderKind.timer);
    expect(job.elapsedDeadline, o.timer.deadline);
    expect(job.boot, 10);
    o.timer.pause();
    expect(reminderPlan(g).jobs.where((e) => e.kind == ReminderKind.timer), isEmpty);
    TimerStateData.sample(110000, 10);
    final restored = TimerStateData.fromMap(saved);
    expect(restored.phase, TimerPhase.running);
    expect(restored.remaining, inInclusiveRange(1, 60000));
    TimerStateData.sample(restored.deadline + 1, 10);
    restored.reconcile();
    expect(restored.phase, TimerPhase.finished);
    TimerStateData.sample(150, 11);
    expect(TimerStateData.fromMap(saved).phase, TimerPhase.interrupted);
    expect(step.outcome, Outcome.pending);
  });
}
