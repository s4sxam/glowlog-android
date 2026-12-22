import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog_components/design_system.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  testWidgets('Long sessions interpolate saved steps, excluding skipped steps', (t) async {
    Widget frame(int done, {bool motion = true}) => harness(
      ProgressSegments(
        states: [
          ...List.filled(done, StepStatus.done),
          StepStatus.skipped,
          StepStatus.current,
          ...List.filled(10 - done, StepStatus.upcoming),
        ],
        current: done + 1,
        label: '$done done',
      ),
      motion: motion,
    );
    double fill() =>
        t.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value!;
    await t.pumpWidget(frame(1));
    expect(fill(), closeTo(1 / 12, 0.0001));
    await t.pumpWidget(frame(2));
    expect(find.text('2 done'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 100));
    expect(fill(), inExclusiveRange(1 / 12, 2 / 12));
    await t.pumpWidget(frame(2));
    await t.pump(const Duration(milliseconds: 100));
    expect(fill(), closeTo(2 / 12, 0.0001));
    await t.pumpWidget(frame(3, motion: false));
    expect(fill(), 0.25);
  });

  testWidgets('Timer phase fades once while elapsed samples update the dial', (t) async {
    final sample = ValueNotifier(0);
    addTearDown(sample.dispose);
    Widget frame(TimerPhase phase) => harness(
      TimerRing(
        state: TimerView(phase, 60000),
        deadline: ElapsedDeadline(60000, sample, sameBoot: true),
        onStart: noop,
        onPause: noop,
        onAdd30: noop,
        onReset: noop,
      ),
      motion: true,
    );
    await t.pumpWidget(frame(TimerPhase.idle));
    await t.pumpWidget(frame(TimerPhase.running));
    await t.pump(const Duration(milliseconds: 75));
    expect(find.text('Timer ready'), findsOneWidget);
    expect(find.text('Timer running'), findsOneWidget);
    sample.value = 1000;
    await t.pump(const Duration(milliseconds: 100));
    await t.pump();
    expect(find.text('Timer ready'), findsNothing);
    expect(find.text('00:59'), findsOneWidget);
    expect(find.text('Timer running'), findsOneWidget);
  });

  testWidgets('Receipt blooms once, skipping review and reduced motion', (t) async {
    Widget frame(int event, {bool review = false, bool motion = true}) => harness(
      CompletionBloom(
        key: ValueKey(event),
        receipt: const CompletionView(summary: 'Finished', eligible: 3, done: 3, earned: 1),
        newlyEarned: true,
        skip: review,
      ),
      motion: motion,
    );
    final bloom = find.descendant(
      of: find.byType(CompletionBloom),
      matching: find.byType(AnimatedBuilder),
    );
    await t.pumpWidget(frame(1));
    final clock = t.widget<AnimatedBuilder>(bloom).animation as AnimationController;
    await t.pump(const Duration(milliseconds: 150));
    expect(clock.value, closeTo(.5, .001));
    await t.pumpWidget(frame(1));
    await t.pump(const Duration(milliseconds: 150));
    expect(clock.value, 1);
    // The controller marks completion on the first frame past its duration.
    await t.pump(const Duration(milliseconds: 16));
    expect(clock.isCompleted, isTrue);
    await t.pumpWidget(frame(1));
    expect(t.widget<AnimatedBuilder>(bloom).animation, same(clock));
    await t.pumpWidget(frame(2, review: true));
    expect(bloom, findsNothing);
    await t.pumpWidget(frame(3, motion: false));
    expect(bloom, findsNothing);
    expect(find.text('Finished'), findsOneWidget);
  });

  testWidgets('Comparison eases button adjustments only inside an active lease', (t) async {
    final grant = Grant();
    final pair = Pair(grant);
    Widget frame(double f, {bool motion = true}) => harness(
      SizedBox(
        height: 280,
        child: CompareDivider(
          pair: pair,
          earlierFraction: f,
          mode: CompareMode.split,
          direction: TextDirection.ltr,
          onChanged: ignore,
        ),
      ),
      motion: motion,
    );
    final seam = find.descendant(
      of: find.byType(CompareDivider),
      matching: find.byWidgetPredicate((w) => w is Positioned && w.width == GlowSize.border),
    );
    double x() => t.widget<Positioned>(seam).left! + GlowSize.border / 2;
    await t.pumpWidget(frame(.5));
    expect(x(), 180);
    await t.pumpWidget(frame(.75));
    await t.pump(const Duration(milliseconds: 80));
    expect(x(), inExclusiveRange(180, 270));
    await t.pump(const Duration(milliseconds: 80));
    expect(x(), 270);
    await t.pumpWidget(frame(.25, motion: false));
    expect(x(), 90);
    await t.pumpWidget(frame(.5));
    await t.pump(const Duration(milliseconds: 80));
    grant.revoke();
    await t.pump();
    expect(seam, findsNothing);
    expect(find.bySemanticsLabel('Earlier fraction'), findsNothing);
  });
}
