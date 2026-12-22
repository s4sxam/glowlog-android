part of 'components.dart';

enum RoutineStatus {
  pending,
  inProgress,
  done,
  skipped,
  excused,
  partial,
  missed,
}

class RoutineNode {
  const RoutineNode({
    required this.id,
    required this.minute,
    required this.order,
    required this.name,
    required this.status,
    required this.statusLabel,
    required this.actionLabel,
    this.tone = Tone.neutral,
  }) : assert(minute >= 0 && minute < 1440);
  final String id, name, statusLabel, actionLabel;
  final int minute, order;
  final RoutineStatus status;
  final Tone tone;
}

List<RoutineNode> _sorted(List<RoutineNode> nodes) => [...nodes]
  ..sort(
    (a, b) => a.minute == b.minute
        ? a.order.compareTo(b.order)
        : a.minute.compareTo(b.minute),
  );
String _time(BuildContext c, int minute) =>
    c.timeOfDay(TimeOfDay(hour: minute ~/ 60, minute: minute % 60));
String _nodeName(BuildContext c, List<RoutineNode> g) =>
    g.length == 1 ? g.first.name : c.words.cluster(g.length);
String _nodeStatus(BuildContext c, List<RoutineNode> g) =>
    g.length == 1 ? g.first.statusLabel : c.words.viewRoutines;

class RoutineNodeButton extends StatelessWidget {
  const RoutineNodeButton({
    super.key,
    required this.members,
    required this.onPressed,
    this.horizontal = false,
  });
  final List<RoutineNode> members;
  final VoidCallback onPressed;
  final bool horizontal;

  @override
  Widget build(BuildContext c) {
    final node = members.first;
    final single = members.length == 1;
    final complete = single && node.status == RoutineStatus.done;
    final color = complete
        ? c.ink.accent
        : switch (node.tone) {
            Tone.dawn => c.ink.dawnStrong,
            Tone.dusk => c.ink.duskStrong,
            _ => c.ink.accent,
          };
    final icon = !single
        ? GlowGlyph.clock
        : switch (node.status) {
            RoutineStatus.done => GlowGlyph.check,
            RoutineStatus.inProgress => GlowGlyph.pause,
            RoutineStatus.excused => GlowGlyph.leaf,
            RoutineStatus.skipped => GlowGlyph.skipped,
            RoutineStatus.missed => GlowGlyph.minus,
            RoutineStatus.partial => GlowGlyph.partial,
            RoutineStatus.pending =>
              node.minute < 720 ? GlowGlyph.sun : GlowGlyph.moon,
          };
    final title = _nodeName(c, members), status = _nodeStatus(c, members);
    final time = _time(c, node.minute);
    final description = status == time || !single ? status : '$time · $status';
    final symbol = IconTheme(
      data: IconThemeData(color: color),
      child: GlowIcon(glyph: icon, selected: complete),
    );
    final name = Text(
      title,
      style: c.type[TypeRole.label].copyWith(fontWeight: FontWeight.w600),
    );
    final detail = Text(
      description,
      style: c.type.tabular(TypeRole.caption).copyWith(color: c.ink.text2),
      textAlign: horizontal ? TextAlign.start : TextAlign.center,
    );
    return ControlTarget(
      label: [title, description, if (single) node.actionLabel].join(', '),
      tap: onPressed,
      fill: c.ink.surfaceAlt,
      ink: c.ink.text,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
        child: horizontal
            ? Row(
                spacing: 12,
                children: [
                  symbol,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [name, detail],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, size: 20),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      symbol,
                      Flexible(child: name),
                    ],
                  ),
                  detail,
                ],
              ),
      ),
    );
  }
}

class DayArc extends StatelessWidget {
  const DayArc({
    super.key,
    required this.nodes,
    required this.localMinute,
    required this.onOpen,
    required this.onCluster,
    this.liveClock,
    this.readEpoch,
    this.compact = false,
  });
  final List<RoutineNode> nodes;
  final int localMinute;
  final ValueChanged<RoutineNode> onOpen;
  final ValueChanged<List<RoutineNode>> onCluster;
  final ValueListenable<DateTime>? liveClock;
  final int Function()? readEpoch;
  final bool compact;

  @override
  Widget build(BuildContext c) => LayoutBuilder(
    builder: (c, box) {
      // Only layout constraints affect the clock. Adding a long routine can
      // stack the lower rows, but can never change the shape of the clock.
      final line =
          compact ||
          box.maxWidth < 230 ||
          MediaQuery.textScalerOf(c).scale(16) > 20;
      if (line) {
        return DayLine(
          nodes: nodes,
          localMinute: localMinute,
          liveClock: liveClock,
          readEpoch: readEpoch,
          onOpen: onOpen,
          onCluster: onCluster,
        );
      }
      return _stack([
        _ClockLane(localMinute, liveClock, readEpoch, straight: false),
        if (nodes.isNotEmpty) _RoutineStrip(nodes, onOpen, onCluster),
      ]);
    },
  );
}

class DayLine extends StatelessWidget {
  const DayLine({
    super.key,
    required this.nodes,
    required this.localMinute,
    required this.onOpen,
    this.liveClock,
    this.readEpoch,
    this.onCluster,
  });
  final List<RoutineNode> nodes;
  final int localMinute;
  final ValueListenable<DateTime>? liveClock;
  final int Function()? readEpoch;
  final ValueChanged<RoutineNode> onOpen;
  final ValueChanged<List<RoutineNode>>? onCluster;

  @override
  Widget build(BuildContext c) => _stack([
    _ClockLane(localMinute, liveClock, readEpoch, straight: true),
    if (nodes.isNotEmpty)
      _RoutineStrip(nodes, onOpen, onCluster, stacked: true),
  ]);
}

class _RoutineStrip extends StatelessWidget {
  const _RoutineStrip(
    this.nodes,
    this.open,
    this.cluster, {
    this.stacked = false,
  });
  final List<RoutineNode> nodes;
  final ValueChanged<RoutineNode> open;
  final ValueChanged<List<RoutineNode>>? cluster;
  final bool stacked;

  @override
  Widget build(BuildContext c) => LayoutBuilder(
    builder: (c, box) {
      final groups = <List<RoutineNode>>[];
      for (final node in _sorted(nodes)) {
        if (cluster != null &&
            groups.isNotEmpty &&
            node.minute - groups.last.first.minute <= 15) {
          groups.last.add(node);
        } else {
          groups.add([node]);
        }
      }
      final cell = (box.maxWidth - GlowSize.gap) / 2;
      final rows =
          stacked ||
          groups.length != 2 ||
          groups.any(
            (group) =>
                _width(c, _nodeName(c, group), c.type[TypeRole.label]) + 46 >
                cell,
          );
      return Wrap(
        spacing: GlowSize.gap,
        runSpacing: GlowSize.gap,
        children: [
          for (final group in groups)
            SizedBox(
              key: ValueKey(group.first.id),
              width: rows ? box.maxWidth : cell,
              child: RoutineNodeButton(
                horizontal: rows,
                members: group,
                onPressed: () => group.length == 1
                    ? open(group.first)
                    : cluster!(List.unmodifiable(group)),
              ),
            ),
        ],
      );
    },
  );
}

class _ClockLane extends StatelessWidget {
  const _ClockLane(
    this.minute,
    this.clock,
    this.readEpoch, {
    required this.straight,
  });
  final int minute;
  final ValueListenable<DateTime>? clock;
  final int Function()? readEpoch;
  final bool straight;

  @override
  Widget build(BuildContext c) {
    final source = clock;
    final dir = Directionality.of(c);
    final colors = c.ink;
    return LayoutBuilder(
      builder: (c, box) {
        final width = math.min(GlowSize.arcMax, box.maxWidth);
        final rise = straight ? 0.0 : math.min(54.0, width * .2);
        const clearance = GlowSize.arcEnd;
        final plot = Rect.fromLTWH(
          clearance,
          clearance,
          width - 2 * clearance,
          rise,
        );
        final track = RepaintBoundary(
          child: CustomPaint(
            painter: DayArcPainter(
              layout: ArcLayout(plot: plot, direction: dir),
              direction: dir,
              colors: colors,
            ),
          ),
        );
        Widget display(ClockReading reading) {
          final sun = showsSun(reading.minute);
          final label = c.words.now(_time(c, reading.minute));
          final text = Text(
            label,
            textAlign: TextAlign.center,
            style: c.type.tabular(TypeRole.label),
          );
          final inset =
              !straight &&
              _width(c, label, c.type.tabular(TypeRole.label)) < width / 2;
          return Semantics(
            label: [
              label,
              sun ? c.words.daylight : c.words.nighttime,
            ].join(', '),
            excludeSemantics: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(GlowRadius.m),
                gradient: LinearGradient(
                  begin: AlignmentDirectional.centerStart,
                  end: AlignmentDirectional.centerEnd,
                  colors: [colors.dawnContainer, colors.duskContainer],
                ),
              ),
              child: Column(
                children: [
                  if (!inset)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: text,
                    ),
                  SizedBox(
                    width: width,
                    height: rise + 2 * clearance,
                    child: Stack(
                      children: [
                        Positioned.fill(child: track),
                        if (inset)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 10,
                            child: text,
                          ),
                        Positioned.fill(
                          child: _ClockMarker(reading, plot, dir),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (source == null)
          return display((
            minute: minute,
            day: 0,
            offset: Duration.zero,
            epoch: 0,
          ));
        return ValueListenableBuilder<DateTime>(
          valueListenable: source,
          builder: (_, time, _) =>
              display(clockReading(time, readEpoch?.call() ?? 0)),
        );
      },
    );
  }
}

class _ClockMarker extends StatefulWidget {
  const _ClockMarker(this.reading, this.plot, this.dir);
  final ClockReading reading;
  final Rect plot;
  final TextDirection dir;

  @override
  State<_ClockMarker> createState() => _ClockMarkerState();
}

class _ClockMarkerState extends State<_ClockMarker> {
  int continuity = 0;

  @override
  void didUpdateWidget(_ClockMarker old) {
    super.didUpdateWidget(old);
    if (old.reading != widget.reading &&
        !consecutiveClockMinute(old.reading, widget.reading)) {
      continuity++;
    }
  }

  @override
  Widget build(BuildContext c) {
    final minute = widget.reading.minute;
    final sun = showsSun(minute);
    final target = minute.toDouble();
    final animate = !c.motion.reduce && TickerMode.valuesOf(c).enabled;
    return TweenAnimationBuilder<double>(
      key: ValueKey((continuity, animate)),
      tween: Tween<double>(begin: target, end: target),
      duration: animate ? c.motion.standard : Duration.zero,
      curve: Curves.easeOutCubic,
      child: AnimatedSwitcher(
        duration: animate ? c.motion.duration(140) : Duration.zero,
        child: DecoratedBox(
          key: ValueKey(sun),
          decoration: BoxDecoration(
            color: c.ink.surface,
            border: Border.all(
              color: sun ? c.ink.dawnStrong : c.ink.duskStrong,
              width: 1.5,
            ),
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: 34,
            child: Center(
              child: Icon(
                key: const ValueKey('clock-glyph'),
                sun ? Icons.wb_sunny_rounded : Icons.dark_mode_rounded,
                size: 20,
                color: sun ? c.ink.dawnStrong : c.ink.duskStrong,
              ),
            ),
          ),
        ),
      ),
      builder: (_, value, glyph) {
        final p = dayPoint(
          minute: value,
          plot: widget.plot,
          direction: widget.dir,
        );
        return Transform.translate(
          offset: p - const Offset(17, 17),
          child: Align(alignment: Alignment.topLeft, child: glyph),
        );
      },
    );
  }
}

List<Widget> _scheduleRows(
  BuildContext c,
  List<RoutineNode> nodes,
  ValueChanged<RoutineNode> open,
) => [
  for (final n in nodes)
    GlowRow(
      key: ValueKey(n.id),
      title: n.name,
      detail: [
        _time(c, n.minute),
        if (n.statusLabel != _time(c, n.minute)) n.statusLabel,
        n.actionLabel,
      ].join(' · '),
      onTap: () => open(n),
    ),
];

class ScheduleSheet extends StatelessWidget {
  const ScheduleSheet({super.key, required this.nodes, required this.onOpen});
  final List<RoutineNode> nodes;
  final ValueChanged<RoutineNode> onOpen;

  @override
  Widget build(BuildContext c) => GlowSheet(
    title: c.words.schedule,
    child: _stack(_scheduleRows(c, _sorted(nodes), onOpen)),
    actions: const [],
  );
}

class TodayCardView {
  const TodayCardView(
    this.title,
    this.description, {
    this.timing,
    this.art,
    this.tone,
    this.actionless = false,
  });
  final String title, description;
  final String? timing;
  final Art? art;
  final Tone? tone;
  final bool actionless;
}

class RoutineHero extends StatelessWidget {
  const RoutineHero({
    super.key,
    required this.card,
    this.primary,
    this.secondary,
    this.header,
    this.progress,
    this.progressKey,
  });
  final TodayCardView card;
  final ActionSpec? primary;
  final ActionSpec? secondary;
  final Widget? header;
  final double? progress;
  final Object? progressKey;

  @override
  Widget build(BuildContext c) {
    final target = progress?.clamp(0.0, 1.0);
    final tone = card.tone;
    final morning = tone == Tone.dawn;
    return Material(
      color: c.ink.surface,
      borderRadius: BorderRadius.circular(GlowRadius.l),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: _stack([
          ?header,
          if (card.art != null)
            SizedBox(
              height: 72,
              child: FittedBox(child: GlowIllustration(art: card.art!)),
            ),
          Row(
            spacing: 12,
            children: [
              if (tone != null)
                GlowIcon(
                  glyph: morning ? GlowGlyph.sun : GlowGlyph.moon,
                  tone: tone,
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _heading(c, card.title),
                    if (card.description.isNotEmpty)
                      Text(
                        card.description,
                        style: c.type
                            .tabular(TypeRole.bodySmall)
                            .copyWith(color: c.ink.text2),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (target != null)
            ExcludeSemantics(
              // The caption already gives the final count. Only the painted
              // fraction interpolates, and only within the same occurrence.
              child: TweenAnimationBuilder<double>(
                key: ValueKey((progressKey, c.motion.reduce)),
                tween: Tween(begin: target, end: target),
                duration: c.motion.standard,
                curve: Curves.easeOutCubic,
                builder: (_, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: c.ink.surfaceAlt,
                  color: c.ink.accent,
                ),
              ),
            ),
          if (card.timing != null)
            Text(card.timing!, style: c.type[TypeRole.bodySmall]),
          if (!card.actionless && primary != null)
            primary!.build(ButtonVariant.primary),
          if (!card.actionless && secondary != null)
            secondary!.build(ButtonVariant.text),
        ]),
      ),
    );
  }
}

class StreakRow extends StatelessWidget {
  const StreakRow({
    super.key,
    required this.earned,
    required this.freezeAvailable,
    required this.onHistory,
    this.photoDay,
  });
  final int earned;
  final bool freezeAvailable;
  final VoidCallback onHistory;
  final ActionSpec? photoDay;

  @override
  Widget build(BuildContext c) => _wrap([
    Semantics(
      hint: freezeAvailable ? c.words.freezeReady : c.words.freezeUsed,
      child: _button(c.words.streakDays(earned), onHistory, ButtonVariant.text),
    ),
    if (photoDay != null) photoDay!.build(ButtonVariant.text),
  ]);
}
