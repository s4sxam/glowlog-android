import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:glowlog_components/design_system.dart';

import 'harness.dart';

void main() {
  test('Q2 responsive weekday boundaries, mirrored clock and repeated cluster', () {
    final cells = List.filled(7, 48.0);
    expect(dayColumns(383, cells), 4);
    expect(dayColumns(384, cells), 7);
    expect(dayColumns(288, List.filled(7, 80.0)), 3);
    const r = Rect.fromLTWH(24, 0, 200, 70);
    Offset point(int m, TextDirection d) =>
        dayPoint(minute: m, plot: r, direction: d);
    expect(point(0, TextDirection.ltr).dx, 24);
    expect(point(0, TextDirection.rtl).dx, 224);
    expect(point(720, TextDirection.ltr).dx, closeTo(124, 1e-8));
    expect(
      clusterTargets([
        0,
        40,
        80,
      ], (g) => Rect.fromLTWH(g.first.toDouble(), 0, g.length * 48, 48)),
      [
        [0, 40, 80],
      ],
    );
  });
  test('Q6 exact fraction, endpoints and invalid span', () {
    for (final x in [5, 493, 995]) {
      expect(earlierAt(x.toDouble(), 1000, TextDirection.ltr), x / 1000);
      expect(earlierAt(x.toDouble(), 1000, TextDirection.rtl), 1 - x / 1000);
    }
    expect(() => earlierAt(1, 0, TextDirection.ltr), throwsArgumentError);
  });
  test('Q7 consistency, gaps and zero denominator', () {
    expect((consistencyFraction(11, 13)! * 100).round(), 85);
    expect(consistencyFraction(0, 0), isNull);
    expect(ratingRuns([3, null, 4, 5, null]).map((run) => run.length), [1, 2]);
    expect(ratingRuns([0, null, 2]).first.single, (day: 0, rating: 0));
    expect(() => ratingRuns([-1]), throwsRangeError);
  });
  test('AC-M2 deadline rounds up, rejects reboot', () {
    expect(
      runningDial(sameBoot: true, deadlineMs: 1501, nowMs: 500, totalMs: 2000)?.seconds,
      2,
    );
    expect(runningDial(sameBoot: false, deadlineMs: 1501, nowMs: 500, totalMs: 2000), isNull);
  });
  testWidgets('AC-C1 choose once, committed rating offers edit', (t) async {
    int result = 0;
    Widget rating(int? n) => QuickRating(
      value: n,
      placement: RatingPlacement.today,
      onRate: (n) => result = n,
      onEdit: noop,
    );
    await t.pumpWidget(harness(rating(null), width: 272, scale: 2));
    await t.ensureVisible(find.text('4'));
    await t.pumpAndSettle();
    await t.tap(find.text('4'));
    expect(result, 4);
    await t.pumpWidget(harness(rating(result)));
    expect(find.text('Saved · 4 Good'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
  });
  testWidgets('Q2 duplicate times form one ordered action', (t) async {
    var n = 0;
    await t.pumpWidget(
      harness(
        DayArc(
          nodes: [
            nodes.first,
            const RoutineNode(
              id: 'second',
              minute: 450,
              order: 2,
              name: 'Alternate',
              status: RoutineStatus.done,
              statusLabel: 'Done',
              actionLabel: 'Review',
            ),
          ],
          localMinute: 450,
          onOpen: ignore,
          onCluster: (v) => n = v.length,
        ),
      ),
    );
    await t.tap(find.text('View routines'));
    expect(n, 2);
  });
  testWidgets('Q4 emergency outranks urgent and disables None on the first frame', (t) async {
    var calls = 0;
    await t.pumpWidget(
      harness(
        RedFlagChecklist(
          selected: const {FlagId.breathing, FlagId.eye},
          onToggle: ignore,
          onNone: () => fail('must stay disabled'),
          onDialer: () => calls++,
          dialerUnavailable: true,
        ),
      ),
    );
    expect(find.textContaining('Get emergency'), findsOneWidget);
    expect(find.textContaining('Get urgent'), findsNothing);
    expect(find.textContaining('another phone'), findsOneWidget);
    expect(calls, 0);
    await t.tap(find.text('Open dialer'));
    expect(calls, 1);
  });
  testWidgets('Q5 no media on a credential lease or after revoke', (t) async {
    final lease = Grant(SurfacePurpose.credentials);
    const data = PhotoStageScaffold(
      topBand: Text('protected'),
      bottomBand: SizedBox(),
      child: Text('frame'),
    );
    await t.pumpWidget(harness(data, lease: lease, scroll: false));
    expect(find.text('frame'), findsNothing);
    final access = Grant()..windowReady = false;
    await t.pumpWidget(harness(data, lease: access, scroll: false));
    expect(find.text('frame'), findsNothing);
    access.windowReady = true;
    access.refresh();
    await t.pump();
    expect(find.text('frame'), findsOneWidget);
    access.revoke();
    await t.pump();
    expect(find.text('protected'), findsNothing);
    expect(find.text('frame'), findsNothing);
  });
  testWidgets('Q5 masked recovery never reads any group', (t) async {
    var reads = 0;
    final groups = CodeGroups((n) {
      reads++;
      return 'ABCD';
    });
    final lease = Grant(SurfacePurpose.credentials);
    Widget view(bool reveal) => harness(
      RecoveryCodeGrid(groups: groups, revealed: reveal, onToggleReveal: noop),
      lease: lease,
      scale: 2,
    );
    await t.pumpWidget(view(false));
    expect(reads, 0);
    await t.pumpWidget(view(true));
    expect(reads, 8);
    expect(find.text('ABCD'), findsNWidgets(8));
    lease.revoke();
    await t.pump();
    expect(find.text('ABCD'), findsNothing);
  });
  testWidgets('Manual shutter never overrides a hard gate', (t) async {
    final lease = Grant();
    int n = 0;
    for (final gate in CaptureGate.values) {
      final state = CaptureState(gate, 'Hint', allowOverride: true);
      await t.pumpWidget(
        harness(
          Shutter(state: state, onCapture: () => n++, onOverride: () => n++),
          lease: lease,
        ),
      );
      final allowed = [
        CaptureGate.noFace,
        CaptureGate.quality,
        CaptureGate.modelUnavailable,
      ].contains(gate);
      expect(find.text('Capture anyway'), allowed ? findsOneWidget : findsNothing);
    }
    expect(n, 0);
  });
  testWidgets('Single-use export requires a media lease and blocks duplicate taps', (t) async {
    int n = 0;
    final control = ExportWarning(kind: ExportKind.single, onCancel: noop, onSaveTo: () => n++);
    await t.pumpWidget(harness(control));
    expect(find.text('Save to…'), findsNothing);
    await t.pumpWidget(harness(control, lease: Grant()));
    await t.tap(find.text('Save to…'));
    await t.tap(find.text('Save to…'));
    expect(n, 1);
  });
  testWidgets('Q7 Progress revokes before collapse', (t) async {
    final log = <String>[];
    await t.pumpWidget(
      harness(
        ReportDisclosure(
          section: ReportSection.progress,
          period: DateTime(2026),
          expanded: true,
          onLock: () => log.add('lock'),
          onChanged: (_) => log.add('close'),
          builder: (_) => const Text('data'),
        ),
      ),
    );
    await t.tap(find.text('progress'));
    expect(log, ['lock', 'close']);
  });
  testWidgets('Q7 locked weekly panel cannot leak a date or availability', (t) async {
    final lease = Grant();
    var builds = 0;
    await t.pumpWidget(
      harness(
        WeeklyPhotosPanel(
          state: ReportPhotoState.authorized(lease, (_) {
            builds++;
            return const Text('pair dates');
          }, eligible: true),
          onUnlock: noop,
          onLock: noop,
          onCompare: noop,
        ),
      ),
    );
    expect(builds, 1);
    expect(find.text('Compare'), findsOneWidget);
    lease.revoke();
    await t.pump();
    expect(find.text('pair dates'), findsNothing);
    expect(find.text('Compare'), findsNothing);
    expect(find.text('Unlock to view'), findsOneWidget);
  });
}
