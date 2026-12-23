part of 'main.dart';

// Android elapsedRealtime includes suspend. Stopwatch interpolates only while
// this screen is visible; a native sample refreshes the anchor after every resume.
class TimerStateData {
  TimerStateData();
  TimerStateData.fromMap(Map<String, dynamic> data) {
    total = data['total'] as int;
    remaining = data['remaining'] as int;
    stepId = data['stepId'] as String;
    deadline = data['deadline'] as int;
    phase = TimerPhase.values.byName(data['phase'] as String);
    boot = data['boot'] as int? ?? -1;
    _loading = phase == TimerPhase.running;
    if (_hasSample) reconcile();
  }

  Map<String, dynamic> toMap() => {
    'phase': phase.name,
    'total': total,
    'remaining': remaining,
    'stepId': stepId,
    'deadline': deadline,
    'boot': boot,
  };

  TimerPhase phase = TimerPhase.idle;
  int total = 0, remaining = 0, deadline = 0;
  int boot = -1;
  bool _loading = false;
  String stepId = '';
  static final _watch = Stopwatch()..start();
  static int _anchor = 0, _boot = -1;
  static bool _hasSample = false;
  static void sample(int elapsed, int boot) {
    _hasSample = true;
    _anchor = elapsed - _watch.elapsedMilliseconds;
    _boot = boot;
  }

  int get now => _anchor + _watch.elapsedMilliseconds;
  bool get canAdd =>
      total > 0 && total <= 3570000 && phase != TimerPhase.interrupted;
  bool get counting =>
      phase == TimerPhase.running &&
      (_loading || (boot == _boot && deadline > now));

  void interruptUnverified() {
    if (!_loading || phase != TimerPhase.running) return;
    _loading = false;
    phase = TimerPhase.interrupted;
    deadline = 0;
  }

  void reconcile() {
    if (phase != TimerPhase.running) return;
    if (boot != _boot || (_loading && boot < 0)) {
      phase = TimerPhase.interrupted;
      deadline = 0;
    } else {
      remaining = math.max(0, deadline - now);
      if (remaining == 0) {
        phase = TimerPhase.finished;
        deadline = 0;
      }
    }
    _loading = false;
  }

  void reset(CareStep step) {
    _loading = false;
    stepId = step.id;
    total = remaining = step.seconds * 1000;
    phase = TimerPhase.idle;
    deadline = 0;
    boot = -1;
  }

  void start() {
    if ((phase != TimerPhase.idle && phase != TimerPhase.paused) ||
        remaining <= 0)
      return;
    boot = _boot;
    deadline = now + remaining;
    phase = TimerPhase.running;
  }

  void pause() {
    reconcile();
    if (phase != TimerPhase.running) return;
    phase = TimerPhase.paused;
    deadline = 0;
  }

  void add() {
    // Expiry wins a race with an extension. Starting the new 30 seconds
    // after expiry is an explicit action and must not re-arm a cue here.
    reconcile();
    if (!canAdd) return;
    total += 30000;
    remaining += 30000;
    if (phase == TimerPhase.running) {
      deadline += 30000;
    } else if (phase == TimerPhase.finished) {
      phase = TimerPhase.paused;
    }
  }
}

extension SessionTimers on Log {
  TimerStateData? otherTimer(Occurrence owner) => occurrences
      .where((o) => o != owner && !o.closed && o.timer.counting)
      .firstOrNull
      ?.timer;

  /// The dialog grants permission to pause a specific running timer only.
  /// Revalidate both steps and change both cues in a single journal write.
  bool startTimer(Occurrence owner, CareStep step, {TimerStateData? pause}) {
    final t = owner.timer;
    if (find(owner.id) != owner ||
        owner.closed ||
        owner.steps[owner.currentIndex!] != step ||
        t.stepId != step.id ||
        step.seconds <= 0 ||
        t.phase == TimerPhase.running ||
        t.phase == TimerPhase.finished)
      return false;
    final other = otherTimer(owner);
    if (other != null && other != pause) return false;
    return save(() {
      for (final o in occurrences) {
        if (o != owner && !o.timer.counting) o.timer.reconcile();
      }
      other?.pause();
      if (t.phase == TimerPhase.interrupted) t.reset(step);
      t.start();
    });
  }
}

const _hbReasons = ['Out of product', 'No time', 'Irritation', 'Other'];
Future<String?> _hbSkipReason(BuildContext c, {bool routine = false}) {
  int? selected;
  return sheet<String>(
    c,
    (b) => StatefulBuilder(
      builder: (b, update) {
        final l = b.l,
            names = [
              l.ses_skip_ran_out,
              l.ses_skip_no_time,
              l.ses_skip_irritated,
              l.ses_skip_other,
            ];
        return GlowSheet(
          title: routine ? l.ses_skip_routine : l.ses_skip_title,
          child: _hbStack([
            _hbRadio<int>(
              [for (final (i, t) in names.indexed) Choice(i, t)],
              selected,
              (i) => update(() => selected = i),
            ),
            if (selected == 2) ...[
              _hbText(b, l.ses_skip_irritated_note),
              SafetyAction(onPressed: () => showSafety(b)),
            ],
          ]),
          actions: [
            _hbButton(
              routine ? l.today_skip_today : l.ses_skip_confirm,
              selected == null
                  ? null
                  : () => Navigator.pop(b, _hbReasons[selected!]),
            ),
            _hbButton(
              l.common_cancel,
              () => Navigator.pop(b),
              ButtonVariant.text,
            ),
          ],
        );
      },
    ),
  );
}

Future<void> skipRoutine(BuildContext c, Occurrence o) async {
  final g = c.readLog;
  final rows = o.steps.where((s) => s.open).toList();
  if (rows.isEmpty) return;
  final reason = await _hbSkipReason(c, routine: true);
  if (reason == null || !c.mounted) return;
  final irritation = reason == _hbReasons[2];
  final valid = g.find(o.id) == o && rows.every((s) => s.open);
  final done = irritation ? Outcome.excused : Outcome.skipped;
  final alreadyStarted = o.started;
  final ok =
      valid &&
      g.save(() {
        o.started = true;
        o.timer = TimerStateData();
        for (final s in rows) {
          s.outcome = done;
          s.reason = reason;
        }
      });
  if (irritation) await showSafety(c);
  if (!c.mounted) return;
  if (!ok) {
    toast(c, valid ? c.l.common_save_error : c.l.today_stale);
    return;
  }
  toast(
    c,
    c.l.ses_routine_skipped,
    undo: () {
      if (g.find(o.id) != o ||
          rows.any((s) => s.outcome != done || s.reason != reason))
        return;
      g.change(() {
        for (final s in rows) {
          s.outcome = Outcome.pending;
          s.reason = '';
        }
        o.started = alreadyStarted;
        g._applyPause();
      });
    },
  );
}

class _StepUndo {
  _StepUndo(this.step, this.outcome, TimerStateData timer)
    : boot = TimerStateData._boot,
      expires = timer.now + 10000;
  final CareStep step;
  final Outcome outcome;
  final int boot, expires;
  bool valid(Occurrence o) =>
      boot == TimerStateData._boot &&
      o.timer.now < expires &&
      step.outcome == outcome &&
      o.steps.contains(step);
}

final _hbUndo = Expando<_StepUndo>();

class _Guided extends StatefulWidget {
  const _Guided({required this.id});
  final String id;
  @override
  State<_Guided> createState() => _GuidedState();
}

class _GuidedState extends State<_Guided> with WidgetsBindingObserver {
  late final Log g;
  Occurrence? item;
  final sample = ValueNotifier(0);
  final scroll = ScrollController();
  Timer? ticker;
  bool showPrompt = false,
      first = false,
      newDay = false,
      busy = false,
      away = false,
      leaving = false;
  bool awake = false, celebrate = false;
  List<StepStatus>? _savingFrom;
  String? lastId;
  CareStep? failedStep;
  String? failedReason;
  @override
  void initState() {
    super.initState();
    g = context.readLog;
    item = g.find(widget.id);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final o = item;
      if (o != null) {
        if (!o.started && !o.closed) g.change(() => o.started = true);
        _bind(o);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ticker?.cancel();
    _keep(false);
    sample.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    away = state != AppLifecycleState.resumed;
    if (away) {
      ticker?.cancel();
      _keep(false);
    } else if (mounted && item != null) {
      _bind(item!);
    }
  }

  void _keep(bool value) {
    if (awake == value) return;
    awake = value;
    external(value ? HostAction.awake : HostAction.sleep);
  }

  void _bind(Occurrence o) {
    if (!mounted) return;
    ticker?.cancel();
    final index = o.currentIndex;
    if (index == null || g.find(o.id) != o) {
      _keep(false);
      return;
    }
    final step = o.steps[index], t = o.timer;
    lastId = step.id;
    bool changed = false;
    for (final row in o.steps.where((row) => row.open)) {
      final next = row == step ? Outcome.active : Outcome.pending;
      if (row.outcome != next) {
        row.outcome = next;
        changed = true;
      }
    }
    if (t.stepId != step.id) {
      t.reset(step);
      changed = !(step.seconds > 0 && g.autoStart && g.startTimer(o, step));
    }
    if (changed) g.refresh();
    void tick() {
      if (!mounted ||
          g.find(o.id) != o ||
          o.closed ||
          t != o.timer ||
          step != o.steps[o.currentIndex!]) {
        ticker?.cancel();
        _keep(false);
        return;
      }
      final n = t.now;
      if (t.phase != TimerPhase.running) {
        ticker?.cancel();
        _keep(false);
      } else if (n >= t.deadline) {
        ticker?.cancel();
        _keep(false);
        t.remaining = 0;
        t.deadline = 0;
        t.phase = TimerPhase.finished;
        g.change(() {});
        if (g.haptics) HapticFeedback.mediumImpact();
        setState(() {});
      }
      sample.value = n;
    }

    tick();
    final running = t.phase == TimerPhase.running && !away;
    _keep(running);
    if (running)
      ticker = Timer.periodic(
        Duration(microseconds: context.motion.reduce ? 200000 : 33000),
        (_) => tick(),
      );
    setState(() {});
  }

  Future<void> _leave() async {
    if (leaving) return;
    leaving = true;
    if (item?.closed == false && g.find(widget.id) != null) {
      final l = context.l;
      final ok = await showDialog<bool>(
        context: context,
        builder: (b) => GlowDialog(
          title: l.ses_leave_title,
          impact: l.ses_leave_body,
          confirm: ActionSpec(l.ses_stay, () => Navigator.pop(b, false)),
          cancel: ActionSpec(l.ses_leave, () => Navigator.pop(b, true)),
        ),
      );
      if (ok != true || !mounted) {
        leaving = false;
        return;
      }
    }
    if (mounted) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/today');
      }
    }
  }

  void _undo(Occurrence o, _StepUndo receipt) {
    if (g.find(o.id) != o || _hbUndo[o] != receipt || !receipt.valid(o)) {
      if (mounted) toast(context, context.l.ses_undo_expired);
      return;
    }
    if (!g.save(() {
      receipt.step.outcome = Outcome.pending;
      receipt.step.finishedUtc = null;
      receipt.step.reason = '';
      _hbUndo[o] = null;
      g._applyPause();
    })) {
      if (mounted) toast(context, context.l.common_save_error);
      return;
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    showPrompt = false;
    celebrate = false;
    failedStep = null;
    _bind(o);
  }

  Future<void> _safety() async {
    await showSafety(context);
    if (mounted && item != null) _bind(item!);
  }

  Future<void> _commit(
    Occurrence o,
    CareStep s, {
    bool skip = false,
    String? retryReason,
  }) async {
    if (busy || o.closed || s != o.steps[o.currentIndex!] || g.find(o.id) != o)
      return;
    busy = true;
    try {
      final reason = skip ? retryReason ?? await _hbSkipReason(context) : null;
      if (!mounted || skip && reason == null) return;
      final irritation = reason == _hbReasons[2];
      if (o.closed || s != o.steps[o.currentIndex!] || g.find(o.id) != o) {
        if (irritation) await _safety();
        return;
      }
      final result = irritation
          ? Outcome.excused
          : skip
          ? Outcome.skipped
          : Outcome.done;
      final receipt = _StepUndo(s, result, o.timer);
      final before = g.streak;
      final previous = _statuses(o);
      bool claimed = false;
      final ok = g.save(() {
        s.outcome = result;
        s.finishedUtc = result == Outcome.done ? g.now.toUtc() : null;
        s.reason = reason ?? '';
        o.started = true;
        o.timer = TimerStateData();
        _hbUndo[o] = receipt;
        if (o.complete && g.checks[o.date]?.rating == null) {
          claimed = g.prompted.add(o.date);
        }
      });
      if (ok) {
        ticker?.cancel();
        _keep(false);
        // The model publishes its new snapshot before the journal write
        // completes. Keep the old track until that write is acknowledged.
        if (g._store != null) _savingFrom = previous;
      }
      if (irritation && retryReason == null) await _safety();
      if (_savingFrom != null) {
        final committed = await g.committed();
        if (!mounted) return;
        setState(() => _savingFrom = null);
        if (!committed || _hbUndo[o] != receipt) return;
      }
      if (!mounted || g.find(o.id) != o) return;
      if (!ok) {
        setState(() {
          failedStep = s;
          failedReason = reason;
        });
        return;
      }
      if (g.haptics) {
        if (skip) {
          HapticFeedback.lightImpact();
        } else {
          HapticFeedback.mediumImpact();
        }
      }
      failedStep = null;
      celebrate = o.complete;
      if (o.complete) {
        first = !g.history.values
            .expand((r) => r)
            .any((x) => x != o && x.complete);
        newDay = g.streak > before;
        showPrompt = claimed;
      }
      if (scroll.hasClients) scroll.jumpTo(0);
      _bind(o);
      setState(() {});
      toast(
        context,
        skip ? context.l.ses_step_skipped : context.l.ses_step_done,
        undo: () => _undo(o, receipt),
      );
      // Two taps on the old control may arrive after the committed frame.
      await Future<void>.delayed(const Duration(microseconds: 275000));
    } finally {
      busy = false;
    }
  }

  Future<void> _options(Occurrence o) async {
    final undo = _hbUndo[o];
    final result = await sheet<bool>(
      context,
      (b) => GlowSheet(
        title: b.l.today_review,
        child: _hbStack([
          for (final row in o.steps)
            GlowRow(
              title: row.title,
              leading: row.icon,
              detail: switch (row.outcome) {
                Outcome.excused =>
                  row.reason == 'pause' ? b.l.today_paused : b.l.ses_paused,
                Outcome.done => b.l.common_done,
                Outcome.skipped => b.l.today_skipped,
                Outcome.missed => b.l.today_missed,
                _ => b.l.today_not_done,
              },
            ),
        ], gap: 8),
        actions: [
          if (undo != null && undo.valid(o))
            _hbButton(
              b.l.ses_undo,
              () => Navigator.pop(b, true),
              ButtonVariant.tonal,
            ),
          _hbButton(
            b.l.common_done,
            () => Navigator.pop(b, false),
            ButtonVariant.text,
          ),
        ],
      ),
    );
    if (result == true && mounted && undo != null) _undo(o, undo);
  }

  Future<void> _startTimer(Occurrence o, CareStep s) async {
    final t = o.timer;
    final other = g.otherTimer(o);
    final l = context.l;
    if (other != null &&
        !await confirm(
          context,
          l.ses_timer_busy,
          l.ses_timer_switch,
          l.ses_timer_confirm,
        ))
      return;
    if (!mounted ||
        t != o.timer ||
        g.find(o.id) != o ||
        t.phase == TimerPhase.running)
      return;
    if (!g.startTimer(o, s, pause: other)) {
      toast(context, l.common_save_error);
      return;
    }
    _bind(o);
  }

  Widget _timer(BuildContext c, Occurrence o, CareStep s) {
    final t = o.timer;
    if (t.stepId != s.id) return const SizedBox.shrink();
    final alarm = Reminders.status(g);
    final note = t.phase != TimerPhase.running
        ? null
        : alarm?.timers != true || t.boot < 0
        ? c.l.ses_timer_alerts_off
        : alarm!.exact
        ? null
        : c.l.today_reminders_late;
    final notes = [
      if (note != null) note,
      if (!t.canAdd) c.l.ses_timer_limit,
      if (g.otherTimer(o) != null) c.l.ses_timer_busy,
    ];
    void update(VoidCallback fn) {
      if (t != o.timer ||
          g.find(o.id) != o ||
          o.closed ||
          o.steps[o.currentIndex!] != s)
        return;
      if (!g.save(fn)) {
        toast(c, c.l.common_save_error);
        return;
      }
      _bind(o);
    }

    return TimerRing(
      addLabel: c.l.ses_add_time,
      state: TimerView(
        t.phase,
        t.total,
        remainingMs: t.remaining,
        alertNote: notes.isEmpty ? null : notes.join('\n'),
      ),
      deadline: ElapsedDeadline(
        t.deadline,
        sample,
        sameBoot: t.phase != TimerPhase.interrupted,
      ),
      onStart: () => _startTimer(o, s),
      onPause: () => update(t.pause),
      onAdd30: t.canAdd ? () => update(t.add) : null,
      onReset: () => update(() => t.reset(s)),
      onSkipTimer: () => update(() => t.reset(s)),
    );
  }

  Widget _finish(BuildContext c, Occurrence o) {
    final l = c.l, p = o.plan;
    final next = g.occurrences.where((e) => e != o && !e.closed).firstOrNull;
    final irritation = o.steps.any((s) => s.reason == _hbReasons[2]);
    final summary = o.complete
        ? first
              ? l.ses_fin_first
              : p.id == 'night' && next == null
              ? l.ses_fin_night
              : l.ses_fin_title(p.name)
        : o.eligible == 0
        ? l.today_none_steps
        : l.today_review_detail(o.done, o.eligible);
    return _hbStack([
      CompletionBloom(
        key: ObjectKey(_hbUndo[o]),
        receipt: CompletionView(
          summary: summary,
          eligible: o.eligible,
          done: o.done,
          earned: g.streak,
          tone: p.id == 'night' ? Tone.dusk : Tone.dawn,
        ),
        newlyEarned: newDay,
        skip: !celebrate,
      ),
      if (o.steps.any(
        (s) => s.type == 'Sunscreen' && s.outcome == Outcome.done,
      ))
        _hbBadge(c, l.ses_sunscreen),
      if (g.freezes.contains(g.yesterday)) _hbText(c, l.ses_freeze),
      if (irritation) ...[
        Text(l.ses_fin_irritated),
        _hbButton(l.ses_options, _safety, ButtonVariant.text),
      ],
      if (showPrompt)
        QuickCheck(onDefer: () => setState(() => showPrompt = false)),
      if (next != null)
        _hbText(
          c,
          l.today_next_at(next.plan.name, clockText(c, next.plan.minute)),
          role: TypeRole.body,
        ),
      if (!o.complete)
        _hbButton(l.today_review, () => _options(o), ButtonVariant.tonal),
    ], gap: 16);
  }

  List<StepStatus> _statuses(Occurrence o) {
    final current = o.currentIndex;
    final s = current == null ? null : o.steps[current];
    return [
      for (final row in o.steps.where((row) => row.outcome != Outcome.excused))
        row == s
            ? StepStatus.current
            : row.outcome == Outcome.done
            ? StepStatus.done
            : row.open
            ? StepStatus.upcoming
            : StepStatus.skipped,
    ];
  }

  Widget _body(
    BuildContext c,
    Occurrence o,
    CareStep s,
    bool landscape,
    String position,
  ) {
    final short = MediaQuery.sizeOf(c).height < 500;
    final description = _hbStack([
      if (!short)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox.square(
            dimension: 64,
            child: FittedBox(
              child: GlowIcon(glyph: s.icon, tone: s.tone),
            ),
          ),
        ),
      Semantics(
        header: true,
        liveRegion: true,
        label: '$position, ${s.title}',
        child: ExcludeSemantics(
          child: Text(s.title, style: c.type[TypeRole.stepTitle]),
        ),
      ),
      if (s.product.isNotEmpty) _hbText(c, s.product, role: TypeRole.body),
      if (g.pregnant && s.tag == 'Retinoid')
        _hbBadge(c, ComponentStrings.of(c).safetyDoctor, warning: true),
      if (s.notes.isNotEmpty)
        GlowCard(kind: CardKind.inset, child: Text(s.notes)),
      HowToMotion(step: s),
      if (failedStep == s)
        GlowBanner(
          kind: BannerKind.error,
          text: c.l.ses_error,
          action: ActionSpec(
            c.l.common_retry,
            () => _commit(
              o,
              s,
              skip: failedReason != null,
              retryReason: failedReason,
            ),
          ),
        ),
    ]);
    final timed = s.seconds > 0;
    final timer = timed ? _timer(c, o, s) : const SizedBox.shrink();
    return _hbStack([
      if (landscape && timed)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 24,
          children: [
            Expanded(child: description),
            Expanded(child: timer),
          ],
        )
      else ...[
        description,
        if (timed) timer,
      ],
    ], gap: short ? 12 : 24);
  }

  @override
  Widget build(BuildContext c) {
    c.log;
    final o = item, l = c.l;
    if (o == null || g.find(o.id) != o)
      return _hbPage(
        c,
        title: l.today_stale,
        root: true,
        children: [_hbButton(l.ses_return, () => c.go('/today'))],
      );
    final index = o.currentIndex, s = index == null ? null : o.steps[index];
    final states = _savingFrom ?? _statuses(o);
    final current = states.indexOf(StepStatus.current);
    final position = current < 0
        ? l.today_review_detail(o.done, o.eligible)
        : ComponentStrings.of(c).stepPosition(current + 1, states.length);
    if (s != null && s.id != lastId)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && s.id != lastId) _bind(o);
      });
    final size = MediaQuery.sizeOf(c);
    final landscape = size.width >= 600 && size.width > size.height;
    final width = landscape ? GlowWindow.dashboard : GlowWindow.prose;
    final scale = MediaQuery.textScalerOf(c).scale(16) / 16;
    final compact = size.width < 500 || scale > 1.25;
    final short = size.height < 460 && scale > 1.3;
    final action = _hbButton(
      l.common_done,
      s == null ? _leave : () => _commit(o, s),
    );
    final skip = s == null
        ? null
        : _hbButton(
            l.common_skip,
            () => _commit(o, s, skip: true),
            ButtonVariant.text,
          );
    final title = l.today_routine(o.plan.name);
    final header = Row(
      spacing: 8,
      children: [
        IconButton(
          tooltip: l.common_close,
          onPressed: _leave,
          icon: const Icon(Icons.close_rounded),
        ),
        if (!compact) Expanded(child: _hbHeading(c, title)),
        if (compact)
          Expanded(child: SafetyAction(compact: true, onPressed: _safety))
        else if (s != null)
          Flexible(child: SafetyAction(compact: true, onPressed: _safety)),

        GlowIconButton(
          glyph: GlowGlyph.menu,
          label: l.today_review,
          onPressed: () => _options(o),
        ),
      ],
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (ok, _) {
        if (!ok) _leave();
      },
      child: Scaffold(
        bottomNavigationBar: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width),
              child: short
                  ? Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        spacing: 8,
                        children: [
                          Expanded(child: action),
                          if (skip != null) Expanded(child: skip),
                        ],
                      ),
                    )
                  : StickyActionBar(primary: action, secondary: skip),
            ),
          ),
        ),
        body: SafeArea(
          bottom: false,
          child: _hbCenter(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(padding: const EdgeInsets.all(8), child: header),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scroll,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                    child: _hbStack([
                      if (compact) _hbHeading(c, title, TypeRole.title),
                      // Keep the track outside the step switcher, including
                      // the last fill on the new completion receipt.
                      if (s != null || o.complete || _savingFrom != null)
                        ProgressSegments(
                          key: ValueKey(o.id),
                          states: states,
                          current: current < 0 ? states.length : current,
                          label: position,
                        ),
                      if (s == null && _savingFrom != null)
                        Semantics(
                          liveRegion: true,
                          child: Text(l.common_saving),
                        )
                      else if (s == null)
                        KeyedSubtree(
                          key: const ValueKey('receipt'),
                          child: _finish(c, o),
                        )
                      else
                        Semantics(
                          customSemanticsActions: {
                            CustomSemanticsAction(label: l.ses_mark): () =>
                                _commit(o, s),
                            CustomSemanticsAction(
                              label: l.ses_skip_confirm,
                            ): () =>
                                _commit(o, s, skip: true),
                            if (s.seconds > 0 &&
                                o.timer.phase == TimerPhase.idle)
                              CustomSemanticsAction(
                                label: l.ses_start_timer,
                              ): () =>
                                  _startTimer(o, s),
                          },
                          child: AnimatedSwitcher(
                            duration: c.motion.standard,
                            reverseDuration: c.motion.release,
                            transitionBuilder: (child, a) => AnimatedBuilder(
                              animation: a,
                              builder: (c, _) => Opacity(
                                opacity: a.value,
                                child: Transform.translate(
                                  offset: Offset(
                                    0,
                                    (a.status == AnimationStatus.reverse
                                            ? -16
                                            : 16) *
                                        (1 - a.value),
                                  ),
                                  child: child,
                                ),
                              ),
                            ),
                            child: KeyedSubtree(
                              key: ValueKey(s.id),
                              child: _body(c, o, s, landscape, position),
                            ),
                          ),
                        ),
                    ]),
                  ),
                ),
              ],
            ),
            width: width,
          ),
        ),
      ),
    );
  }
}
