import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'foundation.dart';

int dayColumns(double width, List<double> requiredWidths) {
  assert(requiredWidths.length == DateTime.daysPerWeek);
  for (final n in const [7, 4, 3, 2]) {
    final cell = (width - (n - 1) * GlowSize.gap) / n;
    if (cell >= GlowSize.target && requiredWidths.every((w) => w <= cell)) {
      return n;
    }
  }
  return 1;
}

/// Local civil time, deliberately independent of the schedule and elapsed
/// seconds since midnight (a local date can span 23 or 25 hours).
double dayFraction(num localMinute) => localMinute.clamp(0, 1439) / 1440;

bool showsSun(int minute) => minute >= 360 && minute < 1080;

/// Capture wall date and offset at each reading. Looking up the old offset
/// again after a device timezone change would return the new zone's offset.
typedef ClockReading = ({int minute, int day, Duration offset, int epoch});

ClockReading clockReading(DateTime time, int epoch) => (
  minute: time.hour * 60 + time.minute,
  day: time.year * 10000 + time.month * 100 + time.day,
  offset: time.timeZoneOffset,
  epoch: epoch,
);

bool consecutiveClockMinute(ClockReading before, ClockReading after) =>
    after.minute == before.minute + 1 &&
    before.epoch == after.epoch &&
    before.offset == after.offset &&
    before.day == after.day;

/// A zero-height plot denotes the straight fallback. Both plots take the
/// physical left edge here, so callers must not mirror a second time.
Offset dayPoint({
  required num minute,
  required Rect plot,
  required TextDirection direction,
}) {
  final t = dayFraction(minute);
  final fraction = direction == TextDirection.rtl ? 1 - t : t;
  if (plot.height == 0)
    return Offset(plot.left + plot.width * fraction, plot.top);
  final angle = math.pi * fraction;
  return Offset(
    plot.center.dx - plot.width / 2 * math.cos(angle),
    plot.bottom - plot.height * math.sin(angle),
  );
}

void paintRing(Canvas canvas, Size size, double value, GlowColors c) {
  if (!value.isFinite || size.shortestSide <= GlowSize.ringStroke) return;
  final fraction = value.clamp(0.0, 1.0);
  final center = size.center(Offset.zero);
  final radius = (size.shortestSide - GlowSize.ringStroke) / 2;
  final brush = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = GlowSize.ringStroke
    ..color = c.accentContainer;
  canvas.drawCircle(center, radius, brush);
  if (fraction == 0) return;
  brush.color = c.accent;
  if (fraction == 1) {
    canvas.drawCircle(center, radius, brush);
  } else {
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * fraction,
      false,
      brush,
    );
  }
}

double earlierAt(double x, double width, TextDirection direction) {
  if (!x.isFinite || !width.isFinite || width <= 0) {
    throw ArgumentError('Invalid comparison geometry');
  }
  final f = (x / width).clamp(0.0, 1.0).toDouble();
  return direction == TextDirection.rtl ? 1 - f : f;
}

class TimerRingPainter extends CustomPainter {
  const TimerRingPainter({required this.progress, required this.colors});
  final double progress;
  final GlowColors colors;
  @override
  void paint(Canvas canvas, Size size) =>
      paintRing(canvas, size, progress, colors);
  @override
  bool shouldRepaint(TimerRingPainter oldDelegate) =>
      progress != oldDelegate.progress || colors != oldDelegate.colors;
}

class ConsistencyRingPainter extends CustomPainter {
  const ConsistencyRingPainter({required this.progress, required this.colors});
  final double progress;
  final GlowColors colors;
  @override
  void paint(Canvas canvas, Size size) =>
      paintRing(canvas, size, progress, colors);
  @override
  bool shouldRepaint(ConsistencyRingPainter oldDelegate) =>
      progress != oldDelegate.progress || colors != oldDelegate.colors;
}

// Index by consecutive local date in the displayed window, including missing days.
typedef RatingSample = ({int day, int rating});
List<List<RatingSample>> ratingRuns(List<int?> days) {
  final series = <List<RatingSample>>[];
  for (var i = 0; i < days.length; i++) {
    final v = days[i];
    if (v == null) continue;
    // A stored zero is still an observation, even though the current
    // quick rating control offers values from one to five.
    if (v < 0 || v > 5) throw RangeError.range(v, 0, 5);
    if (i == 0 || days[i - 1] == null) series.add([]);
    series.last.add((day: i, rating: v));
  }
  return series;
}

({int seconds, double progress})? runningDial({
  required bool sameBoot,
  required int deadlineMs,
  required int nowMs,
  required int totalMs,
}) {
  if (!sameBoot || totalMs <= 0) return null;
  final remaining = (deadlineMs - nowMs).clamp(0, totalMs);
  return (
    seconds: (remaining / Duration.millisecondsPerSecond).ceil(),
    progress: 1 - remaining / totalMs,
  );
}

double? consistencyFraction(int done, int eligible) {
  if (done < 0 || done > eligible)
    throw ArgumentError('Invalid eligible count');
  return eligible == 0 ? null : done / eligible;
}

// Merge and remeasure after each change. Input is sorted by minute and stable order.
List<List<T>> clusterTargets<T>(
  List<T> ordered,
  Rect Function(List<T>) bounds,
) {
  final groups = [
    for (final item in ordered) [item],
  ];
  for (var i = 1; i < groups.length;) {
    final a = bounds(groups[i - 1]);
    final b = bounds(groups[i]);
    if (a.inflate(GlowSize.gap).overlaps(b)) {
      final next = groups.removeAt(i);
      groups[i - 1].addAll(next);
      i = 1;
    } else {
      i++;
    }
  }
  return groups;
}

// Track and marker have separate paint layers in the live clock.
class ArcLayout {
  ArcLayout({
    required this.plot,
    this.marker,
    this.glyph,
    this.sun = true,
    required this.direction,
  }) : track = plot.height == 0
           ? (Path()
               ..moveTo(plot.left, plot.top)
               ..lineTo(plot.right, plot.top))
           : (Path()..addArc(
               Rect.fromCenter(
                 center: plot.bottomCenter,
                 width: plot.width,
                 height: plot.height * 2,
               ),
               math.pi,
               math.pi,
             ));
  final Rect plot;
  final Path track;
  // Static artwork can supply its own vector relative to the marker center.
  final Offset? marker;
  final Path? glyph;
  final bool sun;
  final TextDirection direction;
}

class DayArcPainter extends CustomPainter {
  const DayArcPainter({
    required this.layout,
    required this.direction,
    required this.colors,
  });
  final ArcLayout layout;
  final TextDirection direction;
  final GlowColors colors;
  @override
  void paint(Canvas canvas, Size size) {
    assert(direction == layout.direction);
    if (layout.plot.width <= 0) return;
    canvas.drawPath(
      layout.track,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.75
        ..shader = LinearGradient(
          begin: AlignmentDirectional.centerStart,
          end: AlignmentDirectional.centerEnd,
          colors: [colors.dawnStrong, colors.duskStrong],
        ).createShader(Offset.zero & size, textDirection: direction),
    );
    final center = layout.marker;
    if (center == null || layout.glyph == null) return;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawCircle(
      Offset.zero,
      16,
      Paint()..color = layout.sun ? colors.dawnContainer : colors.duskContainer,
    );
    canvas.drawPath(
      layout.glyph!,
      Paint()..color = layout.sun ? colors.dawnStrong : colors.duskStrong,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(DayArcPainter oldDelegate) =>
      layout.plot != oldDelegate.layout.plot ||
      layout.marker != oldDelegate.layout.marker ||
      layout.glyph != oldDelegate.layout.glyph ||
      layout.sun != oldDelegate.layout.sun ||
      direction != oldDelegate.direction ||
      colors != oldDelegate.colors;
}
