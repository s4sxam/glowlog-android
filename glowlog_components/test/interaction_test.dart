import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:glowlog_components/design_system.dart';

import 'harness.dart';

void main() {
  testWidgets('One group can navigate past a disabled radio with arrow keys', (t) async {
    int? result;
    await t.pumpWidget(
      harness(
        RadioGroup<int>(
          groupValue: 1,
          onChanged: (v) => result = v,
          child: const Column(
            children: [
              GlowRadio<int>(item: Choice(1, 'Morning')),
              GlowRadio<int>(item: Choice(2, 'Noon', enabled: false)),
              GlowRadio<int>(item: Choice(3, 'Night')),
            ],
          ),
        ),
      ),
    );
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pump();
    expect(result, 3);
  });
  testWidgets('A revoked session immediately clears the visible note', (t) async {
    final controller = TextEditingController(text: 'Synthetic note');
    addTearDown(controller.dispose);
    final lease = Grant();
    await t.pumpWidget(
      harness(
        PhotoNoteSheet(controller: controller, dirty: true, onDiscard: noop),
        lease: lease,
      ),
    );
    expect(find.text('Synthetic note'), findsOneWidget);
    lease.revoke();
    expect(controller.text, isEmpty);
    await t.pump();
    expect(find.byType(GlowField), findsNothing);
  });
  testWidgets('The same summary stays visible while toggling a data table', (t) async {
    final table = TableData(
      ['Date', 'Count'],
      [
        ['Mon', '0'],
        ['Tue', 'Unknown'],
      ],
    );
    await t.pumpWidget(
      harness(
        ChartCard(
          title: 'Daily count',
          summary: 'One observation',
          plot: const Text('Plot'),
          table: table,
        ),
      ),
    );
    await t.tap(find.text('View as table'));
    await t.pump();
    expect(find.text('One observation'), findsOneWidget);
    expect(find.text('Plot'), findsNothing);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Unknown'), findsOneWidget);
    await t.tap(find.text('View as chart'));
    await t.pump();
    expect(find.byType(ChartTable), findsNothing);
    expect(find.text('Plot'), findsOneWidget);
  });
  testWidgets('An explicit Continue submits once and clears a synthetic PIN', (t) async {
    final captured = <SecretDraft>[];
    final lease = Grant(SurfacePurpose.credentials);
    await t.pumpWidget(
      harness(
        PinPad(
          length: 0,
          state: const PinState(PinPhase.idle),
          onSubmit: captured.add,
          showBiometric: false,
        ),
        lease: lease,
      ),
    );
    expect(find.text('Continue'), findsNothing);
    for (final digit in '728405'.split('')) {
      await t.tap(find.text(digit));
      await t.pump();
    }
    expect(captured, isEmpty);
    await t.tap(find.text('Continue'));
    await t.tap(find.text('Continue'));
    await t.pump();
    expect(captured, hasLength(1));
    expect(captured.single.toString(), '[protected]');
    expect(captured.single.take(), '728405');
    expect(captured.single.take(), isEmpty);
    expect(find.text('Continue'), findsNothing);
  });
  testWidgets('Discard stale time picker result after value changes', (t) async {
    final pick = Completer<TimeOfDay?>();
    var calls = 0;
    TimeOfDay? received;
    Widget build(int hour) => harness(
      PickerHost(
        time: (_, v) {
          calls++;
          return pick.future;
        },
        date: (_, date, first, last) async => null,
        child: PickerRow<TimeOfDay>(
          label: 'Time',
          value: TimeOfDay(hour: hour, minute: 0),
          display: 'Time $hour',
          kind: PickerKind.time,
          onPicked: (v) => received = v,
        ),
      ),
    );
    await t.pumpWidget(build(8));
    await t.tap(find.text('Time'));
    await t.tap(find.text('Time'));
    expect(calls, 1);
    await t.pumpWidget(build(9));
    pick.complete(const TimeOfDay(hour: 10, minute: 0));
    await t.pump();
    expect(received, isNull);
  });
  testWidgets('A dirty sheet checks one pending back request and can stay open', (t) async {
    final guard = Completer<bool>();
    var checks = 0;
    await t.pumpWidget(
      harness(
        Builder(
          builder: (c) => GlowButton(
            variant: ButtonVariant.primary,
            label: 'Open',
            onPressed: () => showModalBottomSheet<void>(
              context: c,
              enableDrag: false,
              builder: (_) => GlowSheet(
                title: 'Draft',
                actions: const [],
                dirtyGuard: () {
                  checks++;
                  return guard.future;
                },
                child: const Text('Unsaved'),
              ),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('Open'));
    await t.pumpAndSettle();
    await t.binding.handlePopRoute();
    await t.binding.handlePopRoute();
    expect(checks, 1);
    guard.complete(false);
    await t.pumpAndSettle();
    expect(find.text('Unsaved'), findsOneWidget);
  });
}
