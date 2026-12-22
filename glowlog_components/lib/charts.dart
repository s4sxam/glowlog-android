part of 'components.dart';

class TableData {
  TableData(List<String> headings, List<List<String>> records)
    : headers = List.unmodifiable(headings),
      rows = List.unmodifiable(
        records.map((r) => List<String>.unmodifiable(r)),
      ) {
    if (headers.isEmpty || rows.any((r) => r.length != headers.length))
      throw ArgumentError('Mismatched columns');
  }
  final List<String> headers;
  final List<List<String>> rows;
}

class PlotPoint {
  const PlotPoint(this.dateLabel, this.value);
  final String dateLabel;
  final int? value;
}

class ActivityPoint {
  const ActivityPoint(this.dateLabel, this.morning, this.night);
  final String dateLabel;
  final int? morning, night;
}

class ChartCard extends StatefulWidget {
  const ChartCard({
    super.key,
    required this.title,
    required this.summary,
    required this.plot,
    required this.table,
    this.viewDataLabel,
    this.onViewData,
    this.controls,
    this.footer,
  });
  final String title, summary;
  final Widget plot;
  final TableData table;
  final String? viewDataLabel;
  final ValueChanged<TableData>? onViewData;
  final Widget? controls, footer;
  @override
  State<ChartCard> createState() => _ChartCardState();
}

class _ChartCardState extends State<ChartCard> {
  bool table = false;
  @override
  Widget build(BuildContext c) {
    final action = _button(
      widget.viewDataLabel ?? (table ? c.words.asChart : c.words.asTable),
      widget.onViewData == null
          ? () => setState(() => table = !table)
          : () => widget.onViewData!(widget.table),
      ButtonVariant.text,
    );
    final heading = _heading(c, widget.title);
    final compact = MediaQuery.textScalerOf(c).scale(16) > 20;
    return GlowCard(
      kind: CardKind.standard,
      child: _stack([
        if (compact) ...[
          heading,
          Align(alignment: AlignmentDirectional.centerStart, child: action),
        ] else
          Row(
            children: [
              Expanded(child: heading),
              Flexible(flex: 0, child: action),
            ],
          ),
        ?widget.controls,
        if (table)
          ChartTable(data: widget.table, caption: widget.title)
        else
          widget.plot,
        if (widget.summary.isNotEmpty)
          Text(
            widget.summary,
            style: c.type[TypeRole.bodySmall].copyWith(color: c.ink.text2),
          ),
        ?widget.footer,
      ]),
    );
  }
}

class ChartTable extends StatelessWidget {
  const ChartTable({super.key, required this.data, required this.caption});
  final TableData data;
  final String caption;

  @override
  Widget build(BuildContext c) => LayoutBuilder(
    builder: (c, b) {
      final t = c.type.tabular(TypeRole.bodySmall);
      final cellSpace = GlowSpace.s8;
      final flexible = List.generate(
        data.headers.length,
        (i) => [
          data.headers[i],
          for (final row in data.rows) row[i],
        ].map((v) => _width(c, v, t) + 2 * cellSpace).reduce(math.max),
      );
      final wide = flexible.reduce((a, b) => a + b) <= b.maxWidth;
      Widget cell(String value, {String? header}) => Padding(
        padding: EdgeInsets.all(cellSpace),
        child: Semantics(
          header: header == null,
          child: Text(
            value,
            style: t,
            semanticsLabel: header == null ? null : [header, value].join(', '),
          ),
        ),
      );
      return _stack([
        Semantics(header: true, child: Text(caption)),
        if (data.rows.isEmpty)
          Text(c.words.noData)
        else if (wide)
          Table(
            columnWidths: {
              for (final (i, w) in flexible.indexed) i: FlexColumnWidth(w),
            },
            border: TableBorder(
              horizontalInside: BorderSide(color: c.ink.outline),
            ),
            children: [
              TableRow(children: [for (final h in data.headers) cell(h)]),
              for (final row in data.rows)
                TableRow(
                  children: [
                    for (final (i, v) in row.indexed)
                      cell(v, header: data.headers[i]),
                  ],
                ),
            ],
          )
        else
          for (final row in data.rows)
            GlowCard(
              kind: CardKind.inset,
              child: _stack([
                for (final (i, v) in row.indexed)
                  Text([data.headers[i], v].join(' · '), style: t),
              ]),
            ),
      ]);
    },
  );
}

/// One day selection is shared by all plots. Dates follow the report's local
/// week start. Future slots are reserved, but cannot be selected.
class ChartSelection {
  const ChartSelection({
    required this.week,
    required this.title,
    required this.ticks,
    required this.visible,
    required this.index,
    required this.labels,
    required this.onChanged,
    required this.onDetails,
    required this.firstView,
  });
  final DateTime week;
  final String title;
  final List<String> ticks, labels;
  final int visible, index;
  final ValueChanged<int> onChanged;
  final VoidCallback onDetails;
  final bool firstView;
}

class _SelectablePlot extends StatefulWidget {
  const _SelectablePlot(this.selection, this.child);
  final ChartSelection selection;
  final Widget child;
  @override
  State<_SelectablePlot> createState() => _SelectablePlotState();
}

class _SelectablePlotState extends State<_SelectablePlot> {
  bool focused = false;
  @override
  Widget build(BuildContext c) {
    final s = widget.selection;
    final rtl = Directionality.of(c) == TextDirection.rtl;
    void move(int n) {
      final i = s.index + n;
      if (i >= 0 && i < s.visible) s.onChanged(i);
    }

    return Semantics(
      container: true,
      label: s.title,
      value: s.labels[s.index],
      onTap: s.onDetails,
      onIncrease: s.index < s.visible - 1 ? () => move(1) : null,
      increasedValue: s.index < s.visible - 1 ? s.labels[s.index + 1] : null,
      onDecrease: s.index > 0 ? () => move(-1) : null,
      decreasedValue: s.index > 0 ? s.labels[s.index - 1] : null,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              move(rtl ? 1 : -1),
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              move(rtl ? -1 : 1),
          const SingleActivator(LogicalKeyboardKey.enter): s.onDetails,
          const SingleActivator(LogicalKeyboardKey.space): s.onDetails,
        },
        child: FocusableActionDetector(
          onShowFocusHighlight: (v) => setState(() => focused = v),
          child: LayoutBuilder(
            builder: (c, b) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: (tap) {
                final cell =
                    (tap.localPosition.dx * s.ticks.length / b.maxWidth)
                        .floor();
                final index = rtl ? s.ticks.length - 1 - cell : cell;
                if (index >= 0 && index < s.visible) s.onChanged(index);
              },
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: focused
                      ? Border.all(color: c.ink.accent, width: GlowSize.focus)
                      : null,
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ExcludeSemantics(
                      child: IgnorePointer(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < s.ticks.length; i++)
                              Expanded(
                                child: AnimatedOpacity(
                                  opacity: i == s.index ? 1 : 0,
                                  duration: c.motion.duration(140),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: c.ink.accentContainer,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    ExcludeSemantics(child: IgnorePointer(child: widget.child)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _plot(
  BuildContext c, {
  required String label,
  required List<String> dates,
  required List<String> semantics,
  required Widget Function(double) paint,
  required int maximum,
  required int minimum,
  ChartSelection? selection,
  bool firstExpansion = false,
}) {
  if (dates.isEmpty) return Text(c.words.noData);
  final rtl = Directionality.of(c) == TextDirection.rtl;
  final t = c.type.tabular(TypeRole.caption).copyWith(color: c.ink.text2);
  final large = MediaQuery.textScalerOf(c).scale(16) > 20;
  final chart = _Once(
    c.motion.duration(240),
    (v) => AnimatedSwitcher(
      duration: c.motion.duration(160),
      child: SizedBox.expand(
        key: ValueKey(selection?.week),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Transform.flip(
            flipX: rtl,
            child: paint(Curves.easeOutCubic.transform(v)),
          ),
        ),
      ),
    ),
    enabled: (selection?.firstView ?? firstExpansion) && c.motion.ceremonies,
  );
  final yWidth =
      math.max(
        _width(c, c.number(maximum), t),
        _width(c, c.number(minimum), t),
      ) +
      8;
  return _stack([
    if (label.isNotEmpty) Text(label, style: c.type[TypeRole.bodySmall]),
    SizedBox(
      height: 156,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: SizedBox(
              width: yWidth,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(c.number(maximum), style: t),
                  Text(c.number(minimum), style: t),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: selection == null
                  ? Semantics(
                      label: semantics.join('\n'),
                      child: ExcludeSemantics(child: chart),
                    )
                  : _SelectablePlot(selection, chart),
            ),
          ),
        ],
      ),
    ),
    ExcludeSemantics(
      child: Padding(
        padding: EdgeInsetsDirectional.only(start: yWidth),
        child: Row(
          children: [
            if (selection != null && !large)
              for (final (i, tick) in selection.ticks.indexed)
                Expanded(
                  child: Text(
                    tick,
                    textAlign: TextAlign.center,
                    style: t.copyWith(
                      color: i == selection.index
                          ? c.ink.accent
                          : i >= selection.visible
                          ? c.ink.text3
                          : c.ink.text2,
                      fontWeight: i == selection.index ? FontWeight.bold : null,
                    ),
                  ),
                )
            else ...[
              Expanded(child: Text(dates.first, style: t)),
              if (dates.length > 1)
                Expanded(
                  child: Text(dates.last, style: t, textAlign: TextAlign.end),
                ),
            ],
          ],
        ),
      ),
    ),
    if (selection != null)
      Material(
        color: c.ink.surfaceAlt,
        borderRadius: BorderRadius.circular(GlowRadius.m),
        child: InkWell(
          onTap: selection.onDetails,
          borderRadius: BorderRadius.circular(GlowRadius.m),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: GlowSize.target),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: GlowSpace.s12,
                vertical: GlowSpace.s8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      button: true,
                      child: Text(
                        selection.labels[selection.index],
                        style: c.type.tabular(TypeRole.bodySmall),
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: c.ink.accent),
                ],
              ),
            ),
          ),
        ),
      ),
  ]);
}

fl.FlBorderData _axes(BuildContext c) => fl.FlBorderData(
  show: true,
  border: Border(
    bottom: BorderSide(color: c.ink.outlineStrong),
    left: BorderSide(color: c.ink.outlineStrong),
  ),
);
fl.FlGridData _grid(BuildContext c) => fl.FlGridData(
  drawVerticalLine: false,
  getDrawingHorizontalLine: (_) =>
      fl.FlLine(color: c.ink.outline, strokeWidth: GlowSize.border),
);

class RatingLine extends StatelessWidget {
  const RatingLine({
    super.key,
    required this.points,
    required this.seriesLabel,
    this.selection,
  });
  final List<PlotPoint> points;
  final String seriesLabel;
  final ChartSelection? selection;

  @override
  Widget build(BuildContext c) {
    final runs = ratingRuns([for (final p in points) p.value]);
    if (runs.isEmpty) return Text(c.words.noData);
    final minimum = points.any((p) => p.value == 0) ? 0 : 1;
    return _plot(
      c,
      label: seriesLabel,
      dates: [for (final p in points) p.dateLabel],
      minimum: minimum,
      maximum: 5,
      selection: selection,
      semantics: [
        for (final p in points)
          [
            p.dateLabel,
            p.value == null ? c.words.missing : c.number(p.value!),
          ].join(', '),
      ],
      paint: (t) => CustomPaint(
        painter: _TrendPainter(runs, points.length, minimum, t, c.ink),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter(
    this.runs,
    this.slots,
    this.minimum,
    this.reveal,
    this.palette,
  );
  final List<List<RatingSample>> runs;
  final int slots, minimum;
  final double reveal;
  final GlowColors palette;

  @override
  void paint(Canvas canvas, Size size) {
    double y(int rating) => size.height * (5 - rating) / (5 - minimum);
    final grid = Paint()..color = palette.outline;
    for (int i = minimum; i <= 5; i++) {
      canvas.drawLine(Offset(0, y(i)), Offset(size.width, y(i)), grid);
    }
    final dot = Paint()..color = palette.accent;
    final line = Paint()
      ..color = palette.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final run in runs) {
      final dots = [
        for (final p in run)
          Offset((p.day + .5) * size.width / slots, y(p.rating)),
      ];
      if (dots.length > 1) {
        final path = Path()..addPolygon(dots, false);
        if (reveal >= 1) {
          canvas.drawPath(path, line);
        } else {
          for (final metric in path.computeMetrics()) {
            canvas.drawPath(
              metric.extractPath(0, metric.length * reveal),
              line,
            );
          }
        }
      }
      for (final point in dots) {
        canvas.drawCircle(point, 4 * reveal, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_TrendPainter old) =>
      old.reveal != reveal ||
      old.slots != slots ||
      old.minimum != minimum ||
      old.palette != palette ||
      old.runs.length != runs.length ||
      runs.indexed.any((r) => !listEquals(old.runs[r.$1], r.$2));
}

int _peak(Iterable<int?> values) =>
    values.whereType<int>().fold<int>(1, math.max);
String _amount(BuildContext c, int? value) =>
    value == null ? c.words.unknown : c.number(value);

class BreakoutBars extends StatelessWidget {
  const BreakoutBars({
    super.key,
    required this.counts,
    required this.coverage,
    this.selection,
  });
  final List<PlotPoint> counts;
  final String coverage;
  final ChartSelection? selection;

  @override
  Widget build(BuildContext c) {
    final values = [for (final v in counts) v.value], max = _peak(values);
    return _plot(
      c,
      label: coverage,
      dates: [for (final p in counts) p.dateLabel],
      minimum: 0,
      maximum: max,
      selection: selection,
      semantics: [
        for (final p in counts) [p.dateLabel, _amount(c, p.value)].join(', '),
      ],
      paint: (t) => _bars(
        c,
        [values],
        max,
        t,
        selection?.visible ?? counts.length,
        [c.ink.accent],
      ),
    );
  }
}

enum ActivitySeries { both, morning, evening }

/// The same circle and square identify the rounded morning and square
/// evening bars, even if the user cannot distinguish their colors.
class ActivityFilter extends StatelessWidget {
  const ActivityFilter({
    super.key,
    required this.value,
    required this.both,
    required this.morning,
    required this.evening,
    required this.onChanged,
  });
  final ActivitySeries value;
  final String both, morning, evening;
  final ValueChanged<ActivitySeries> onChanged;

  @override
  Widget build(BuildContext c) {
    Widget item(
      ActivitySeries key,
      String label,
      Color? color,
      IconData? icon,
    ) {
      final selected = value == key;
      return ControlTarget(
        key: ValueKey(key),
        label: label,
        checked: selected,
        tap: () => onChanged(key),
        fill: selected ? c.ink.accentContainer : Colors.transparent,
        ink: c.ink.text,
        edge: selected ? c.ink.accent : c.ink.outline,
        pill: true,
        chip: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 5,
            children: [
              if (icon != null) Icon(icon, color: color, size: 12),
              Text(
                label,
                style: c.type[TypeRole.label].copyWith(
                  color: selected ? c.ink.onAccentContainer : c.ink.text,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Wrap(
      spacing: 6,
      children: [
        item(ActivitySeries.both, both, null, null),
        item(ActivitySeries.morning, morning, c.ink.dawnStrong, Icons.circle),
        item(ActivitySeries.evening, evening, c.ink.duskStrong, Icons.square),
      ],
    );
  }
}

class ActivityBars extends StatelessWidget {
  const ActivityBars({
    super.key,
    required this.days,
    this.firstExpansion = false,
    this.selection,
    this.series = ActivitySeries.both,
  });
  final List<ActivityPoint> days;
  final bool firstExpansion;
  final ChartSelection? selection;
  final ActivitySeries series;

  @override
  Widget build(BuildContext c) {
    final values = [
      if (series != ActivitySeries.evening) [for (final v in days) v.morning],
      if (series != ActivitySeries.morning) [for (final v in days) v.night],
    ];
    final colors = [
      if (series != ActivitySeries.evening) c.ink.dawnStrong,
      if (series != ActivitySeries.morning) c.ink.duskStrong,
    ];
    final max = _peak(values.expand((v) => v));
    return _plot(
      c,
      label: selection == null
          ? ['●', c.words.morning, '  ▪︎', c.words.night].join(' ')
          : '',
      dates: [for (final p in days) p.dateLabel],
      minimum: 0,
      maximum: max,
      selection: selection,
      firstExpansion: firstExpansion,
      semantics: [
        for (final p in days)
          [
            p.dateLabel,
            c.words.morning,
            _amount(c, p.morning),
            c.words.night,
            _amount(c, p.night),
          ].join(', '),
      ],
      paint: (t) =>
          _bars(c, values, max, t, selection?.visible ?? days.length, colors),
    );
  }
}

Widget _bars(
  BuildContext c,
  List<List<int?>> series,
  int max,
  double t,
  int visible,
  List<Color> colors,
) => LayoutBuilder(
  builder: (c, b) {
    final n = series.first.length;
    final barWidth = math.min(
      GlowSpace.s24,
      b.maxWidth / n / (series.length + 1),
    );
    final gap = barWidth / 3;
    return CustomPaint(
      foregroundPainter: _MissingBars(
        series,
        visible,
        barWidth,
        gap,
        c.ink,
        colors,
      ),
      child: fl.BarChart(
        fl.BarChartData(
          minY: 0,
          maxY: max.toDouble(),
          alignment: fl.BarChartAlignment.spaceAround,
          gridData: _grid(c),
          borderData: _axes(c),
          titlesData: const fl.FlTitlesData(show: false),
          barTouchData: fl.BarTouchData(enabled: false),
          barGroups: [
            for (int i = 0; i < n; i++)
              fl.BarChartGroupData(
                x: i,
                barsSpace: gap,
                barRods: [
                  for (final (j, row) in series.indexed)
                    fl.BarChartRodData(
                      toY: row[i] == null ? 0 : row[i]! * t,
                      width: barWidth,
                      borderRadius: colors[j] == c.ink.duskStrong
                          ? BorderRadius.zero
                          : const BorderRadius.vertical(
                              top: Radius.circular(6),
                            ),
                      color: (row[i] ?? 0) == 0
                          ? Colors.transparent
                          : colors[j],
                    ),
                ],
              ),
          ],
        ),
        duration: Duration.zero,
      ),
    );
  },
);

class _MissingBars extends CustomPainter {
  const _MissingBars(
    this.data,
    this.visible,
    this.width,
    this.gap,
    this.palette,
    this.colors,
  );
  final List<Color> colors;
  final List<List<int?>> data;
  final int visible;
  final double width, gap;
  final GlowColors palette;
  @override
  void paint(Canvas canvas, Size size) {
    final n = data.first.length;
    final hatch = Paint()
      ..color = palette.outlineStrong
      ..strokeWidth = 1.5;
    for (final (j, row) in data.indexed) {
      final zero = Paint()
        ..color = colors[j]
        ..strokeWidth = 4;
      for (final (i, v) in row.take(visible).indexed) {
        final x =
            (i + .5) * size.width / n +
            (j - (data.length - 1) / 2) * (width + gap);
        if (v == 0) {
          canvas.drawLine(
            Offset(x - width / 2, size.height - 2),
            Offset(x + width / 2, size.height - 2),
            zero,
          );
        } else if (v == null) {
          _hatch(
            canvas,
            Rect.fromLTWH(x - width / 2, size.height - 14, width, 14),
            hatch,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_MissingBars old) =>
      old.visible != visible ||
      old.width != width ||
      old.gap != gap ||
      old.palette != palette ||
      !listEquals(old.colors, colors) ||
      old.data.length != data.length ||
      data.indexed.any((r) => !listEquals(old.data[r.$1], r.$2));
}
