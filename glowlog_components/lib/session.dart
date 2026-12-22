part of 'components.dart';

enum StepStatus { done, current, skipped, upcoming }

class ProgressSegments extends StatelessWidget {
  const ProgressSegments({
    super.key,
    required this.states,
    required this.current,
    required this.label,
  });
  final List<StepStatus> states;
  final int current;
  final String label;

  Widget _fill(BuildContext c, double target, Widget Function(double) draw) {
    if (c.motion.reduce) return draw(target);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: target, end: target),
      duration: c.motion.standard,
      curve: Curves.easeOutCubic,
      builder: (_, value, _) => draw(value),
    );
  }

  @override
  Widget build(BuildContext c) => _stack([
    Text(label, style: c.type.tabular(TypeRole.label)),
    if (states.isNotEmpty)
      ExcludeSemantics(
        child: states.length > 10
            ? _fill(
                c,
                states.where((s) => s == StepStatus.done).length / states.length,
                (value) => LinearProgressIndicator(
                  value: value,
                  color: c.ink.accent,
                  backgroundColor: c.ink.surfaceAlt,
                ),
              )
            : Row(
                spacing: GlowSpace.s4,
                children: [
                  for (final s in states)
                    Expanded(
                      child: SizedBox(
                        height: s == StepStatus.current ? 6 : 4,
                        child: _fill(
                          c,
                          s == StepStatus.done ? 1 : 0,
                          (value) => CustomPaint(
                            painter: _Segment(s, c.ink, value, Directionality.of(c)),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      ),
  ]);
}

class _Segment extends CustomPainter {
  const _Segment(this.status, this.colors, this.fill, this.direction);
  final StepStatus status;
  final GlowColors colors;
  final double fill;
  final TextDirection direction;
  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(r, Paint()..color = colors.surfaceAlt);
    if (fill > 0) {
      final width = size.width * fill;
      final left = direction == TextDirection.rtl ? size.width - width : 0.0;
      canvas.drawRect(
        Rect.fromLTWH(left, 0, width, size.height),
        Paint()..color = colors.accent,
      );
    }
    final brush = Paint()
      ..color = colors.outlineStrong
      ..style = PaintingStyle.stroke;
    if (status == StepStatus.current) canvas.drawRect(r, brush..color = colors.accent);
    if (status == StepStatus.skipped) _hatch(canvas, r, brush);
  }

  @override
  bool shouldRepaint(_Segment old) =>
      old.colors != colors ||
      old.status != status ||
      old.fill != fill ||
      old.direction != direction;
}

void _hatch(Canvas canvas, Rect r, Paint stroke) {
  canvas.save();
  canvas.clipRect(r);
  for (double x = r.left - r.height; x < r.right; x += GlowSpace.s4) {
    canvas.drawLine(Offset(x, r.bottom), Offset(x + r.height, r.top), stroke);
  }
  canvas.restore();
}

enum TimerPhase { idle, running, paused, finished, interrupted }

/// The host publishes elapsed-realtime samples, including a new sample on
/// resume. Never use UI ticks to advance a deadline or mark a step done.
class ElapsedDeadline {
  const ElapsedDeadline(this.deadlineMs, this.nowMs, {required this.sameBoot});
  final int deadlineMs;
  final ValueListenable<int> nowMs;
  final bool sameBoot;
}

class TimerView {
  const TimerView(this.phase, this.totalMs, {this.remainingMs, this.alertNote});
  final TimerPhase phase;
  final int totalMs;
  final int? remainingMs;
  final String? alertNote;
}

class TimerRing extends StatelessWidget {
  const TimerRing({
    super.key,
    this.deadline,
    required this.state,
    required this.onStart,
    required this.onPause,
    required this.onAdd30,
    required this.onReset,
    this.onSkipTimer,
    this.addLabel,
  });
  final ElapsedDeadline? deadline;
  final TimerView state;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback? onAdd30;
  final VoidCallback onReset;
  final VoidCallback? onSkipTimer;
  final String? addLabel;

  @override
  Widget build(BuildContext c) {
    final d = deadline;
    final running = state.phase == TimerPhase.running;
    final l = c.words;
    final phase = running && (d == null || !d.sameBoot || state.totalMs <= 0)
        ? TimerPhase.interrupted
        : state.phase;
    final label = switch (phase) {
      TimerPhase.idle => l.timerReady,
      TimerPhase.running => l.timerRunning,
      TimerPhase.paused => l.paused,
      TimerPhase.finished => l.timerFinished,
      TimerPhase.interrupted => l.interrupted,
    };
    Widget dial(int now) {
      final sample = running
          ? runningDial(
              sameBoot: d!.sameBoot,
              deadlineMs: d.deadlineMs,
              nowMs: now,
              totalMs: state.totalMs,
            )
          : runningDial(
              sameBoot: true,
              deadlineMs: state.phase == TimerPhase.finished
                  ? 0
                  : state.remainingMs ?? state.totalMs,
              nowMs: 0,
              totalMs: state.totalMs,
            );
      if (sample == null) return Text(l.interrupted);
      final s = sample.seconds;
      String digits(int n) => c.number(n).padLeft(2, c.number(0));
      final clock = '${digits(s ~/ 60)}:${digits(s % 60)}';
      final style = c.type.tabular(TypeRole.numeral);
      final text = Text(
        clock,
        style: style,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      final fraction = c.motion.reduce
          ? (1 - s * 1000 / state.totalMs).clamp(0.0, 1.0)
          : sample.progress;
      return LayoutBuilder(
        builder: (c, b) {
          final side = math.min(GlowSize.ringMax, b.maxWidth);
          final fits =
              _width(c, clock, style) + GlowSize.ringStroke * 2 + GlowSpace.s16 <= side;
          final action = running
              ? l.pause
              : state.phase == TimerPhase.paused
              ? l.resume
              : l.start;
          final plus = addLabel ?? l.addTime;
          final controls = [
            if (s > 0) _button(action, running ? onPause : onStart, ButtonVariant.tonal),
            Semantics(
              label: l.addTime,
              button: true,
              enabled: onAdd30 != null,
              onTap: onAdd30,
              child: ExcludeSemantics(child: _button(plus, onAdd30)),
            ),
            _button(l.reset, onReset),
          ];
          final available =
              (b.maxWidth - (controls.length - 1) * GlowSize.gap) / controls.length;
          final oneLine = [if (s > 0) action, plus, l.reset].every(
            (label) =>
                _width(c, label, c.type[TypeRole.label]) + 2 * GlowSpace.s16 <= available,
          );
          return _stack([
            if (side >= GlowSize.ringMin)
              Center(
                child: RepaintBoundary(
                  child: SizedBox.square(
                    dimension: side,
                    child: CustomPaint(
                      painter: TimerRingPainter(progress: fraction, colors: c.ink),
                      child: fits ? Center(child: text) : null,
                    ),
                  ),
                ),
              ),
            if (!fits || side < GlowSize.ringMin) text,
            if (state.alertNote != null) Text(state.alertNote!),
            if (oneLine)
              Row(
                spacing: GlowSize.gap,
                children: [for (final item in controls) Expanded(child: item)],
              )
            else
              _stack(controls),
          ]);
        },
      );
    }

    // Only phase transitions fade. Elapsed samples never update this label.
    return _stack([
      Semantics(
        liveRegion: true,
        label: label,
        child: ExcludeSemantics(
          child: AnimatedSwitcher(
            duration: c.motion.fast,
            child: Text(
              label,
              key: ValueKey(phase),
              textAlign: TextAlign.center,
              style: c.type[TypeRole.label],
            ),
          ),
        ),
      ),
      if (phase == TimerPhase.interrupted)
        _wrap([
          _button(l.restart, onStart),
          if (onSkipTimer != null) _button(l.skipTimer, onSkipTimer),
        ])
      else if (running)
        ValueListenableBuilder<int>(
          valueListenable: d!.nowMs,
          builder: (_, now, _) => dial(now),
        )
      else
        dial(0),
    ]);
  }
}

enum ArcMoment { welcome, ready }

class CompletionView {
  const CompletionView({
    required this.summary,
    required this.eligible,
    required this.done,
    required this.earned,
    this.blocked = false,
    this.tone = Tone.dawn,
  });
  final int done, eligible, earned;
  final bool blocked;
  final Tone tone;
  final String summary;
}

class CompletionBloom extends StatelessWidget {
  const CompletionBloom({
    super.key,
    required this.receipt,
    this.newlyEarned = false,
    this.skip = false,
  });
  final CompletionView receipt;
  final bool newlyEarned;
  final bool skip;

  @override
  Widget build(BuildContext c) {
    final isComplete =
        receipt.eligible > 0 && receipt.eligible == receipt.done && !receipt.blocked;
    final l = c.words;
    return Semantics(
      container: true,
      liveRegion: true,
      label: [
        receipt.summary,
        if (isComplete && newlyEarned) l.streakDays(receipt.earned),
      ].join('. '),
      child: ExcludeSemantics(
        child: _stack([
          if (isComplete)
            _Once(
              c.motion.duration(300),
              (t) => _mini(c, _ArcArt(c.ink, t, null, receipt.tone)),
              enabled: !skip && c.motion.ceremonies,
            ),
          _heading(c, receipt.summary),
          if (isComplete)
            Text(l.streakDays(receipt.earned), style: c.type.tabular(TypeRole.title)),
        ]),
      ),
    );
  }
}

class DecorativeArc extends StatelessWidget {
  const DecorativeArc({
    super.key,
    required this.moment,
    this.hasPlayed = false,
    this.skip = false,
  });
  final ArcMoment moment;
  final bool hasPlayed;
  final bool skip;

  @override
  Widget build(BuildContext c) => ExcludeSemantics(
    child: _Once(
      moment == ArcMoment.welcome ? c.motion.ceremonyL : c.motion.ceremonyM,
      (t) => _mini(c, _ArcArt(c.ink, t, moment, null)),
      enabled: !skip && !hasPlayed,
    ),
  );
}

Widget _mini(BuildContext c, _ArcArt art) => Center(
  child: SizedBox(
    width: GlowSize.illustration,
    height: MediaQuery.viewInsetsOf(c).bottom > 0
        ? GlowSize.target * 2
        : art.moment == ArcMoment.welcome && MediaQuery.sizeOf(c).height < 860
        ? GlowSize.arcRise
        : GlowSize.illustration,
    child: Transform.flip(
      flipX: Directionality.of(c) == TextDirection.rtl,
      child: CustomPaint(painter: art),
    ),
  ),
);

class _ArcArt extends CustomPainter {
  const _ArcArt(this.colors, this.t, this.moment, this.tone);
  final GlowColors colors;
  final double t;
  final ArcMoment? moment;
  final Tone? tone;
  @override
  void paint(Canvas canvas, Size size) {
    final r = math.min(size.width / 2 - GlowSpace.s16, size.height * .68);
    if (r <= 0) return;
    final center = Offset(size.width / 2, (size.height + r) / 2);
    final arc = Path()..addArc(Rect.fromCircle(center: center, radius: r), math.pi, math.pi);
    final metric = arc.computeMetrics().first;
    Offset pos(double f) => center + Offset.fromDirection(math.pi * (1 + f), r);
    final brush = Paint()
      ..strokeWidth = GlowSize.arcStroke
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..color = colors.outlineStrong;
    final welcome = moment == ArcMoment.welcome;
    canvas.drawPath(
      welcome ? metric.extractPath(0, metric.length * GlowMotion.cCeremony.transform(t)) : arc,
      brush,
    );
    brush.style = PaintingStyle.fill;
    if (welcome) {
      // Dawn and dusk anchor the opening arc. Its warm marker settles
      // over the open horizon, without implying a saved routine.
      final sky = center - Offset(0, r * .37);
      canvas.drawCircle(sky, r * .27, brush..color = colors.dawnContainer);
      canvas.drawCircle(sky, r * .14, brush..color = colors.dawnStrong);
      brush
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      for (int i = 0; i < 8; i++) {
        final angle = math.pi * i / 4;
        canvas.drawLine(
          sky + Offset.fromDirection(angle, r * .21),
          sky + Offset.fromDirection(angle, r * .27),
          brush,
        );
      }
      canvas.drawLine(
        center - Offset(r * .75, 0),
        center + Offset(r * .75, 0),
        brush..color = colors.outlineStrong,
      );
      for (final (point, ink) in [(pos(0), colors.dawnStrong), (pos(1), colors.duskStrong)]) {
        canvas.drawCircle(point, GlowSpace.s8, brush..color = colors.bg);
        canvas.drawCircle(point, GlowSpace.s4, brush..color = ink);
      }
      return;
    }
    for (final side in [Tone.dawn, Tone.dusk]) {
      final p = pos(side == Tone.dawn ? 0.15 : 0.85);
      final ink = side == Tone.dawn ? colors.dawnStrong : colors.duskStrong;
      final active = moment == ArcMoment.ready
          ? t >= (side == Tone.dawn ? 0 : .5)
          : side == tone;
      final check = moment == null && active;
      if (check && t < 1) {
        canvas.drawCircle(
          p,
          16 + 14 * Curves.easeOutCubic.transform(t),
          brush..color = ink.withValues(alpha: .28 * (1 - t)),
        );
      }
      canvas.save();
      canvas.translate(p.dx, p.dy);
      if (check) canvas.scale(.84 + .16 * Curves.easeOutBack.transform(t));
      canvas.drawCircle(
        Offset.zero,
        check ? 18 : GlowSpace.s12,
        brush..color = active ? ink : colors.outlineStrong,
      );
      if (check)
        canvas.drawPath(
          Path()
            ..moveTo(-8, 0)
            ..lineTo(-2, 6)
            ..lineTo(8, -6),
          Paint()
            ..color = colors.bg
            ..strokeWidth = 3
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke,
        );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ArcArt old) =>
      old.t != t || old.colors != colors || old.moment != moment || old.tone != tone;
}
