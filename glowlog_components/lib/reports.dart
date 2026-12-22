part of 'components.dart';

class PeriodView {
  const PeriodView(this.label, {this.current = false, this.previousLabel, this.nextLabel});
  final String label;
  final String? previousLabel, nextLabel;
  final bool current;
}

class PeriodHeader extends StatelessWidget {
  const PeriodHeader({
    super.key,
    required this.period,
    this.onPrevious,
    this.onNext,
    this.onHistory,
  });
  final PeriodView period;
  final VoidCallback? onPrevious, onNext, onHistory;

  @override
  Widget build(BuildContext c) => _stack([
    Row(
      children: [
        _WeekArrow(
          period.previousLabel ?? c.words.previous,
          Icons.chevron_left_rounded,
          onPrevious,
        ),
        Expanded(
          child: Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              period.label,
              style: c.type.tabular(TypeRole.titleSmall),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        _WeekArrow(
          period.nextLabel ?? c.words.next,
          Icons.chevron_right_rounded,
          period.current ? null : onNext,
        ),
      ],
    ),
    if (onHistory != null) _button(c.words.history, onHistory, ButtonVariant.text),
  ]);
}

class _WeekArrow extends StatefulWidget {
  const _WeekArrow(this.label, this.icon, this.action);
  final String label;
  final IconData icon;
  final VoidCallback? action;
  @override
  State<_WeekArrow> createState() => _WeekArrowState();
}

class _WeekArrowState extends State<_WeekArrow> {
  final states = WidgetStatesController();

  @override
  void dispose() {
    states.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => IconButton(
    tooltip: widget.label,
    onPressed: widget.action,
    statesController: states,
    constraints: const BoxConstraints(minWidth: GlowSize.target, minHeight: GlowSize.target),
    icon: ValueListenableBuilder(
      valueListenable: states,
      builder: (c, value, child) => AnimatedScale(
        scale: !c.motion.reduce && value.contains(WidgetState.pressed) ? .94 : 1,
        duration: c.motion.micro,
        curve: Curves.easeOut,
        child: child,
      ),
      child: Icon(widget.icon),
    ),
  );
}

class ConsistencyRing extends StatelessWidget {
  const ConsistencyRing({
    super.key,
    required this.done,
    required this.eligible,
    required this.excused,
    this.unavailableReason,
    this.firstView = false,
    this.title,
    this.detail,
    this.semantics,
    this.summary,
    this.period,
  });
  final int done, eligible, excused;
  final String? unavailableReason, title, detail, semantics;
  final Widget? summary;
  final bool firstView;
  final DateTime? period;

  @override
  Widget build(BuildContext c) {
    final l = c.words, f = consistencyFraction(done, eligible);
    final percent = f == null ? '–' : l.percentValue((f * 100).round());
    final reason = unavailableReason ?? (excused > 0 ? l.noEligible : l.noPlan);
    final fraction = f == null ? reason : detail ?? l.fractionSteps(done, eligible);
    final style = c.type.tabular(TypeRole.headline).copyWith(color: c.ink.accent);
    return LayoutBuilder(
      builder: (c, b) {
        final side = math.min(112.0, b.maxWidth);
        final fits =
            _width(c, l.percentValue(100), style) + 2 * GlowSize.ringStroke + 8 <= side;
        final label = Text(percent, style: style, textAlign: TextAlign.center);
        final ring = SizedBox.square(
          dimension: side,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: _Once(
                  c.motion.duration(320),
                  (t) => AnimatedSwitcher(
                    duration: c.motion.duration(160),
                    child: SizedBox.expand(
                      key: ValueKey(period),
                      child: CustomPaint(
                        painter: ConsistencyRingPainter(
                          progress: (f ?? 0) * Curves.easeOutCubic.transform(t),
                          colors: c.ink,
                        ),
                      ),
                    ),
                  ),
                  enabled: firstView && c.motion.ceremonies,
                ),
              ),
              if (fits) label,
            ],
          ),
        );
        final labels = _stack([
          if (!fits && f != null) label,
          Text(title ?? l.consistency, style: c.type[TypeRole.titleSmall]),
          Text(
            fraction,
            style: c.type.tabular(TypeRole.bodySmall).copyWith(color: c.ink.text2),
          ),
          if (excused > 0 && f != null)
            Text(l.excused(excused), style: c.type[TypeRole.bodySmall]),
        ], gap: GlowSpace.s4);
        return _stack([
          Semantics(
            label:
                semantics ??
                [
                  title ?? l.consistency,
                  if (f != null) percent,
                  fraction,
                  if (excused > 0) l.excused(excused),
                ].join(', '),
            child: ExcludeSemantics(
              child: b.maxWidth < side + 152 || MediaQuery.textScalerOf(c).scale(16) > 21
                  ? _stack([Center(child: ring), labels])
                  : Row(
                      children: [
                        ring,
                        const SizedBox(width: GlowSpace.s16),
                        Expanded(child: labels),
                      ],
                    ),
            ),
          ),
          ?summary,
        ]);
      },
    );
  }
}

class DailyActivity extends StatelessWidget {
  const DailyActivity({super.key, required this.days, required this.onEdit, this.selected});
  final List<DayItem> days;
  final ValueChanged<LocalDate> onEdit;
  final LocalDate? selected;

  @override
  Widget build(BuildContext c) => LayoutBuilder(
    builder: (c, b) {
      final minimum = days.fold<double>(
        GlowSize.target,
        (w, d) => math.max(
          w,
          math.max(
                _width(c, d.label, c.type[TypeRole.caption]),
                _width(c, c.number(28), c.type[TypeRole.titleSmall]),
              ) +
              12,
        ),
      );
      final columns = b.maxWidth >= 7 * minimum
          ? 7
          : (b.maxWidth / minimum).floor().clamp(1, 4);
      return Wrap(
        children: [
          for (final d in days)
            SizedBox(
              key: ValueKey(d.date),
              width: b.maxWidth / columns,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: ((b.maxWidth / columns - GlowSize.target) / 2).clamp(0.0, 2.0),
                ),
                child: DayChip(
                  day: d,
                  showDate: true,
                  selected: d.date == selected,
                  onPressed: () => onEdit(d.date),
                ),
              ),
            ),
        ],
      );
    },
  );
}

enum TrendKind { higher, lower, stable, mixed, insufficient, firstPeriod }

/// The host supplies localized labels with windows, unrounded-result direction,
/// counts, and separate breakout information. Missing values stay absent.
class TrendView {
  const TrendView(
    this.kind,
    this.earlierSummary,
    this.currentSummary, {
    this.detail,
    this.version,
  });
  final TrendKind kind;
  final String earlierSummary, currentSummary;
  final String? detail, version;
}

class TrendSummary extends StatelessWidget {
  const TrendSummary({super.key, required this.trend, this.onSafety});
  final TrendView trend;
  final VoidCallback? onSafety;

  @override
  Widget build(BuildContext c) {
    final l = c.words;
    final label = [
      l.higher,
      l.lower,
      l.same,
      l.mixed,
      l.insufficient,
      l.firstPeriod,
    ][trend.kind.index];
    return _stack([
      _heading(
        c,
        [
          ['↑', '↓', '→', '↕', '', ''][trend.kind.index],
          label,
        ].join(' ').trim(),
      ),
      for (final line in [
        trend.earlierSummary,
        trend.currentSummary,
        ?trend.detail,
        ?trend.version,
      ])
        if (line.isNotEmpty) Text(line, style: c.type.tabular(TypeRole.body)),
      if (trend.kind == TrendKind.lower && onSafety != null) SafetyAction(onPressed: onSafety!),
    ]);
  }
}

/// Only an unlocked instance can carry an authorized payload. The caller
/// scopes both the lease and builder to the selected week.
class ReportPhotoState {
  const ReportPhotoState.locked({this.configured = true})
    : lease = null,
      media = null,
      eligible = false;
  const ReportPhotoState.authorized(
    SecureLease access,
    WidgetBuilder builder, {
    this.eligible = false,
  }) : lease = access,
       media = builder,
       configured = true;
  final bool configured, eligible;
  final SecureLease? lease;
  final WidgetBuilder? media;
}

class WeeklyPhotosPanel extends StatelessWidget {
  const WeeklyPhotosPanel({
    super.key,
    required this.state,
    required this.onUnlock,
    required this.onLock,
    this.onCompare,
  });
  final ReportPhotoState state;
  final VoidCallback onUnlock;
  final VoidCallback onLock;
  final VoidCallback? onCompare;

  @override
  Widget build(BuildContext c) {
    final l = c.words;
    final locked = GlowRow(
      leading: GlowGlyph.lock,
      title: l.weeklyPhotos,
      trailing: _button(state.configured ? l.unlock : l.setUp, onUnlock),
    );
    final lease = state.lease;
    if (lease == null || lease.purpose != SurfacePurpose.media) return locked;
    return SecureSurface(
      lease: lease,
      fallback: locked,
      builder: (inner) => SizedBox(
        height: GlowSize.illustration * 2 + MediaQuery.textScalerOf(inner).scale(64),
        child: PhotoStageScaffold(
          inset: true,
          topBand: Text(l.onDevice),
          child: Builder(builder: state.media!),
          bottomBand: _wrap([
            _button(l.lock, onLock),
            if (state.eligible && onCompare != null)
              _button(l.compare, () {
                if (inner.mediaReady) onCompare!();
              }),
          ]),
        ),
      ),
    );
  }
}
