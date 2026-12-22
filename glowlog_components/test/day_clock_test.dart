import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:glowlog_components/design_system.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  const arc = Rect.fromLTWH(24, 24, 240, 56);
  const line = Rect.fromLTWH(24, 24, 240, 0);
  for (final minute in [0, 359, 360, 719, 720, 1079, 1080, 1439]) {
    test('Local minute $minute is fixed in arc, line, LTR and RTL', () {
      expect(dayFraction(minute), minute / 1440);
      expect(showsSun(minute), [360, 719, 720, 1079].contains(minute));
      for (final direction in TextDirection.values) {
        final t = (direction == TextDirection.rtl ? 1440 - minute : minute) / 1440;
        final point = dayPoint(minute: minute, plot: arc, direction: direction);
        expect(point.dx, closeTo(144 - 120 * math.cos(t * math.pi), 1e-6));
        expect(point.dy, closeTo(80 - 56 * math.sin(t * math.pi), 1e-6));
        expect(
          dayPoint(minute: minute, plot: line, direction: direction).dx,
          closeTo(24 + 240 * t, 1e-6),
        );
        if (minute == 720) expect((point - arc.topCenter).distance, lessThan(1e-6));
      }
    });
  }
  test('Clamp, fractional interpolation and discontinuities', () {
    expect(dayFraction(-5), 0);
    expect(dayFraction(1440), 1439 / 1440);
    expect(dayFraction(420.75), 420.75 / 1440);
    const initial = (minute: 300, day: 20260329, offset: Duration(hours: 1), epoch: 1);
    ClockReading reading({int m = 301, int day = 20260329, int zone = 1, int epoch = 1}) =>
        (minute: m, day: day, offset: Duration(hours: zone), epoch: epoch);
    expect(consecutiveClockMinute(initial, reading()), isTrue);
    for (final next in [
      reading(m: 299),
      reading(m: 361),
      reading(epoch: 2),
      reading(day: 20260330),
      reading(zone: 2),
    ]) {
      expect(consecutiveClockMinute(initial, next), isFalse);
    }
  });

  final glyph = find.byKey(const ValueKey('clock-glyph'));
  final paint = find.byWidgetPredicate((w) => w is CustomPaint && w.painter is DayArcPainter);
  for (final compact in [false, true]) {
    for (final rtl in [false, true]) {
      testWidgets('Clock lane (compact $compact, RTL $rtl) is independent of routines', (
        t,
      ) async {
        Widget screen(List<RoutineNode> list, int minute) => harness(
          DayArc(
            nodes: list,
            localMinute: minute,
            onOpen: ignore,
            onCluster: ignore,
            compact: compact,
          ),
          rtl: rtl,
        );
        for (final m in [0, 359, 360, 719, 720, 1079, 1080, 1439]) {
          await t.pumpWidget(screen([], m));
          await t.pumpAndSettle();
          final track = t.getRect(paint);
          final layout = (t.widget<CustomPaint>(paint).painter! as DayArcPainter).layout;
          expect(layout.plot.height == 0, compact);
          final center = t.getCenter(glyph);
          final expected =
              track.topLeft +
              dayPoint(
                minute: m,
                plot: layout.plot,
                direction: rtl ? TextDirection.rtl : TextDirection.ltr,
              );
          expect((center - expected).distance, lessThan(.01));
          expect(track.deflate(17).contains(center), isTrue);
          await t.pumpWidget(screen(nodes, m));
          expect(t.getCenter(glyph), center);
        }
      });
    }
  }

  testWidgets('Minute glide, both glyph fades, resume, clock changes and midnight', (t) async {
    var epoch = 0;
    final clock = ValueNotifier(DateTime(2026, 3, 28, 5, 59));
    addTearDown(clock.dispose);
    await t.pumpWidget(
      harness(
        DayArc(
          nodes: const [],
          localMinute: 359,
          onOpen: ignore,
          onCluster: ignore,
          liveClock: clock,
          readEpoch: () => epoch,
        ),
        motion: true,
      ),
    );
    final start = t.getCenter(glyph);
    clock.value = DateTime(2026, 3, 28, 6);
    await t.pump();
    expect(find.bySemanticsLabel(RegExp(r'Now .*daylight')), findsOneWidget);
    expect(glyph, findsNWidgets(2));
    await t.pump(const Duration(milliseconds: 100));
    final mid = t.getCenter(glyph.last);
    expect(mid.dx, greaterThan(start.dx));
    await t.pump(const Duration(milliseconds: 50));
    await t.pump();
    expect(glyph, findsOneWidget);
    await t.pump(const Duration(milliseconds: 60));
    expect(t.getCenter(glyph).dx, greaterThan(mid.dx));

    clock.value = DateTime(2026, 3, 28, 17, 59);
    await t.pump();
    expect(t.getCenter(glyph).dx, greaterThan(t.getCenter(paint).dx));
    clock.value = DateTime(2026, 3, 28, 18);
    await t.pump();
    expect(glyph, findsNWidgets(2));
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Now .*nighttime')), findsOneWidget);
    final beforeResume = t.getCenter(glyph);
    epoch++;
    clock.value = DateTime(2026, 3, 28, 18, 1);
    await t.pump();
    final afterResume = t.getCenter(glyph);
    expect(afterResume.dx, greaterThan(beforeResume.dx));
    await t.pumpAndSettle();
    expect(t.getCenter(glyph), afterResume);

    clock.value = DateTime(2026, 3, 28, 23, 59);
    await t.pump();
    expect(t.getCenter(glyph).dx, closeTo(t.getRect(paint).right - 24, .01));
    clock.value = DateTime(2026, 3, 29);
    await t.pump();
    expect(t.getCenter(glyph).dx, closeTo(t.getRect(paint).left + 24, .01));
    expect(glyph, findsOneWidget);
  });
}
