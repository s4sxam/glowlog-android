part of 'main.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});
  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );
  bool entered = false;
  String? selected;
  String? lastDefault;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.motion.reduce) {
      entrance.value = 1;
    } else if (!entered) {
      entrance.forward();
    }
    entered = true;
  }

  @override
  void dispose() {
    entrance.dispose();
    super.dispose();
  }

  void _open(RoutineNode node) {
    final o = context.readLog.find(node.id);
    if (o == null) {
      toast(context, context.l.today_stale);
    } else if (o.closed) {
      _review(context, o);
    } else {
      openSession(context, o);
    }
  }

  Future<void> _schedule(List<RoutineNode> nodes) async {
    final item = await sheet<RoutineNode>(
      context,
      (b) => ScheduleSheet(nodes: nodes, onOpen: (n) => Navigator.pop(b, n)),
    );
    if (item != null && mounted) _open(item);
  }

  @override
  Widget build(BuildContext c) {
    final g = c.log, l = c.l;
    final items = g.occurrences;
    final nodes = [for (final (i, o) in items.indexed) _node(c, o, i)];
    final expanded = MediaQuery.sizeOf(c).width >= GlowWindow.expanded;
    final scale = MediaQuery.textScalerOf(c).scale(16) / 16;
    final short = MediaQuery.sizeOf(c).height < 640;
    final wide = expanded && scale <= 1.5;
    final safety = DecoratedBox(
      decoration: BoxDecoration(
        color: c.ink.accentContainer,
        borderRadius: BorderRadius.circular(GlowRadius.m),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SafetyAction(
          compact: scale > 1.45,
          onPressed: () => showSafety(c),
        ),
      ),
    );
    final hero = AnimatedBuilder(
      key: const ValueKey('today-routine'),
      animation: entrance,
      child: _routine(c, nodes),
      builder: (_, child) {
        final t = Curves.easeOutCubic.transform(entrance.value);
        return Opacity(
          opacity: .8 + .2 * t,
          child: Transform.translate(
            offset: Offset(0, 6 * (1 - t)),
            child: child,
          ),
        );
      },
    );
    final day = _card(c, [
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 4,
        children: [
          Semantics(
            header: true,
            child: Text(l.today_day, style: c.type[TypeRole.title]),
          ),
          if (nodes.isNotEmpty)
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              onPressed: () => _schedule(nodes),
              child: Text(l.today_schedule),
            ),
        ],
      ),
      if (nodes.isEmpty) const SizedBox(height: 8),
      DayArc(
        nodes: nodes,
        localMinute: g.minute,
        liveClock: g.clock,
        readEpoch: () => g.clockEpoch,
        compact: short,
        onOpen: _open,
        onCluster: _schedule,
      ),
    ], top: nodes.isEmpty ? 20 : 10);
    final check = _card(c, [QuickCheck(key: ValueKey(g.today))]);
    final reminder =
        g.testFailed ||
        (g.permission != 'exact' && items.any((o) => o.plan.remind));
    final children = <Widget>[
      if (g.suggest || g.paused) _pause(c),
      if (reminder)
        GlowRow(
          title: g.testFailed
              ? l.today_test_failed
              : g.permission == 'approximate'
              ? l.today_reminders_late
              : l.today_reminders_off,
          leading: GlowGlyph.clock,
          onTap: () => c.push('/more/reminder-status'),
        ),
      if (wide)
        Row(
          key: const ValueKey('today-panes'),
          spacing: 16,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [hero, check],
              ),
            ),
            Expanded(child: day),
          ],
        )
      else ...[
        hero,
        day,
        check,
      ],
      _secondary(c),
      if (g.canFreeze && !g.declined.contains(g.yesterday))
        GlowRow(
          title: l.today_freeze_offer(g.streakAt(dayOffset(g.today, -2))),
          onTap: () => _freeze(c),
        ),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: wide
                  ? GlowWindow.mediumPane * 2
                  : GlowWindow.mediumPane,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: wide ? 24 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _heading(c, compact: short || scale > 1.4),
                  safety,
                  Expanded(
                    child: SingleChildScrollView(
                      key: const PageStorageKey('today'),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 16,
                        children: children,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext c, List<Widget> children, {double top = 20}) =>
      Material(
        color: c.ink.surface,
        borderRadius: BorderRadius.circular(GlowRadius.l),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, top, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      );

  Widget _heading(BuildContext c, {required bool compact}) {
    final g = c.log;
    final day = DateFormat('EEE, d MMM').format(g.today);
    void calendar() => showLogCalendar(c, g.today);
    return Row(
      spacing: 8,
      children: [
        readyBrand(const BrandMark(use: MarkUse.normal, extent: 32)),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              ComponentStrings.of(c).today,
              style: c.type[TypeRole.headline],
            ),
          ),
        ),
        if (compact)
          IconButton(
            tooltip: day,
            onPressed: calendar,
            icon: const Icon(Icons.calendar_today_outlined),
          )
        else
          Flexible(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                icon: const Icon(Icons.calendar_today_outlined, size: 17),
                label: Text(
                  day,
                  style: c.type
                      .tabular(TypeRole.label)
                      .copyWith(color: c.ink.accent),
                ),
                onPressed: calendar,
              ),
            ),
          ),
      ],
    );
  }

  Widget _pause(BuildContext c) {
    final g = c.log, l = c.l;
    final title = g.suggest
        ? l.today_pause_ask
        : g.pauseEnd == dayOffset(g.today, 1)
        ? l.saf_last_day
        : g.pauseEnd == null
        ? l.today_paused
        : l.today_pause_until(
            DateFormat.MMMd().format(dayOffset(g.pauseEnd!, -1)),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        GlowBanner(
          kind: BannerKind.warning,
          text: title,
          action: ActionSpec(
            g.suggest ? l.today_pause_offer : l.today_pause_detail,
            () => g.paused ? showPause(c) : showSafety(c),
            icon: GlowGlyph.forward,
          ),
        ),
        if (g.suggest)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () => _pSetting(c, () => g.pauseDismissed = g.today),
              child: Text(l.saf_skip_day),
            ),
          ),
        if (g.paused &&
            !g.occurrences.any((o) => o.manual && o.plan.id == 'pause-gentle'))
          GlowButton(
            variant: ButtonVariant.text,
            label: l.saf_gentle_start,
            onPressed: () => startGentleSession(c),
          ),
      ],
    );
  }

  RoutineNode _node(BuildContext c, Occurrence o, int i) {
    final g = c.log, l = c.l;
    final p = o.plan;
    final status = o.complete
        ? RoutineStatus.done
        : o.eligible == 0
        ? RoutineStatus.excused
        : o.closed
        ? o.done > 0
              ? RoutineStatus.partial
              : o.steps.any((s) => s.outcome == Outcome.missed)
              ? RoutineStatus.missed
              : RoutineStatus.skipped
        : o.started
        ? RoutineStatus.inProgress
        : RoutineStatus.pending;
    final text = switch (status) {
      RoutineStatus.pending => l.today_scheduled,
      RoutineStatus.inProgress => l.today_in_progress,
      RoutineStatus.done => l.common_done,
      RoutineStatus.skipped => l.today_skipped,
      RoutineStatus.partial => l.today_partial,
      RoutineStatus.missed => l.today_missed,
      RoutineStatus.excused =>
        o.steps.every((s) => s.reason == 'pause')
            ? l.today_paused
            : l.ses_paused,
    };
    return RoutineNode(
      id: o.id,
      minute: p.minute,
      order: i,
      name: p.name,
      status: status,
      statusLabel:
          g.paused && o.eligible == 0 && o.steps.any((s) => s.reason == 'pause')
          ? l.today_paused
          : text,
      actionLabel: o.closed
          ? l.today_review
          : o.started
          ? l.today_continue
          : l.today_start,
      tone: p.minute < 720 ? Tone.dawn : Tone.dusk,
    );
  }

  Widget _routine(BuildContext c, List<RoutineNode> nodes) {
    final g = c.log, l = c.l;
    final all = g.occurrences;
    Occurrence? next(Iterable<Occurrence> group) {
      final open = group.where((o) => !o.closed);
      return open.where((o) => o.started).firstOrNull ?? open.firstOrNull;
    }

    final active = next(all);
    // Return to the actual next session as soon as the default occurrence
    // changes (including completion, replanning and the next civil day).
    if (lastDefault != active?.id) {
      selected = null;
      lastDefault = active?.id;
    }
    if (active == null) {
      final planned = all.where((run) => !run.manual);
      final eligible = planned.fold<int>(0, (n, x) => n + x.eligible);
      final done = planned.fold<int>(0, (n, x) => n + x.done);
      final empty = planned.isEmpty;
      final allPaused = planned
          .expand((o) => o.steps)
          .every((step) => step.reason == 'pause');
      final complete = eligible > 0 && eligible == done;
      final scheduled = [
        for (int i = 1; i <= 7; i++)
          for (final p in g.plans)
            if (p.days.contains(dayOffset(g.today, i).weekday))
              (dayOffset(g.today, i), p),
      ];
      final info = scheduled.isEmpty
          ? ''
          : l.today_next_plan(
              DateFormat.EEEE().format(scheduled.first.$1),
              scheduled.first.$2.name,
              clockText(c, scheduled.first.$2.minute),
            );
      return RoutineHero(
        card: TodayCardView(
          empty
              ? l.today_none_title
              : complete
              ? l.today_all_done
              : eligible == 0
              ? (allPaused ? l.today_none_steps : l.rep_excused)
              : l.today_review,
          empty
              ? info
              : eligible == 0
              ? (allPaused ? l.today_paused : l.rep_not_counted)
              : l.today_completed(done, eligible),
          timing: complete && info.isNotEmpty ? info : null,
          art: empty
              ? Art.openWindow
              : complete
              ? Art.restingDay
              : eligible == 0
              ? Art.pausedLeaf
              : null,
        ),
        progress: eligible > 0 ? done / eligible : null,
        primary: empty
            ? ActionSpec(
                g.plans.isEmpty ? l.today_missing : l.today_manage,
                () => c.go('/routine'),
              )
            : ActionSpec(
                l.today_review,
                () => nodes.length == 1 ? _open(nodes.first) : _schedule(nodes),
              ),
        secondary: empty && g.plans.isNotEmpty && !g.paused
            ? ActionSpec(l.today_none_cta, () => _manual(c))
            : null,
      );
    }
    Occurrence? period(bool morning) {
      final group = all.where((o) => (o.plan.minute < 720) == morning);
      return next(group) ?? group.firstOrNull;
    }

    final morning = period(true), evening = period(false);
    final canSwitch = morning != null && evening != null;
    final o = canSwitch && selected != null
        ? [morning, evening].where((o) => o.id == selected).firstOrNull ??
              active
        : active;
    final node = nodes.firstWhere((n) => n.id == o.id);
    final p = o.plan;

    Widget summary(int minute) {
      final early = !o.started && !o.closed && p.minute > minute;
      final missed =
          !o.started &&
          !o.closed &&
          g.permission == 'exact' &&
          p.remind &&
          minute > p.minute + 30;
      final first =
          !o.started && g.history.length == 1 && !all.any((x) => x.started);
      final status = node.status == RoutineStatus.pending
          ? (early ? l.today_upcoming : l.today_ready)
          : node.statusLabel;
      final title = g.paused && p.id == 'pause-gentle'
          ? l.today_gentle
          : p.custom
          ? p.name
          : l.today_routine(p.name);
      return RoutineHero(
        card: TodayCardView(
          title,
          o.eligible == 0
              ? node.statusLabel
              : l.today_completed(o.done, o.eligible),
          tone: node.tone,
        ),
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 6,
              children: [
                Text(
                  o == active
                      ? l.today_heading
                      : ComponentStrings.of(c).routine,
                  style: c.type[TypeRole.label].copyWith(color: c.ink.accent),
                ),
                Text(
                  l.today_time_join(clockText(c, p.minute), status),
                  style: c.type
                      .tabular(TypeRole.bodySmall)
                      .copyWith(color: c.ink.text2),
                ),
              ],
            ),
            if (canSwitch)
              GlowSegments<String>(
                items: [
                  Choice(morning.id, ComponentStrings.of(c).morning),
                  Choice(evening.id, l.today_evening),
                ],
                value: o.id,
                onChanged: (value) => setState(() => selected = value),
              ),
          ],
        ),
        progressKey: o.id,
        progress: o.eligible > 0 ? o.done / o.eligible : null,
        primary: ActionSpec(
          early && !first ? l.today_start_early : node.actionLabel,
          () => _open(node),
        ),
        secondary: missed && !first
            ? ActionSpec(l.today_skip_today, () => skipRoutine(c, o))
            : null,
      );
    }

    if (o.closed || o.started) return summary(g.minute);
    return ValueListenableBuilder<DateTime>(
      valueListenable: g.clock,
      builder: (_, now, _) => summary(now.hour * 60 + now.minute),
    );
  }

  Widget _secondary(BuildContext c) {
    final g = c.log, l = c.l;
    final photo = g.today.weekday == g.photoDay
        ? l.today_take
        : g.history.length == 1
        ? l.today_first_photo
        : l.today_photo_day(
            DateFormat.EEEE().format(DateTime(2024, 1, g.photoDay)),
          );
    Widget link(IconData icon, String text, VoidCallback tap) =>
        TextButton.icon(
          style: TextButton.styleFrom(
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          icon: Icon(icon, size: 19),
          label: Text(text),
          onPressed: tap,
        );
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: 8,
      runSpacing: 8,
      children: [
        if (g.streak > 0 || g.history.length > 1)
          link(
            Icons.local_fire_department_outlined,
            l.today_streak(g.streak),
            () => _freeze(c),
          ),
        link(
          Icons.photo_camera_outlined,
          photo,
          () => c.go('/vault?capture=1'),
        ),
      ],
    );
  }

  Future<void> _freeze(BuildContext c) async {
    final g = c.readLog, l = c.l;
    final candidate = g.yesterday;
    var busy = false;
    await sheet<void>(
      c,
      (b) => StatefulBuilder(
        builder: (b, set) {
          Future<void> choose(bool accept) async {
            if (busy) return;
            set(() => busy = true);
            final ok = await g.commitFreeze(candidate, accept: accept);
            if (!b.mounted) return;
            if (ok || !g.canFreeze || candidate != g.yesterday) {
              Navigator.pop(b);
              if (c.mounted && (!ok || accept)) {
                toast(c, ok ? l.ses_freeze : l.freeze_expired);
              }
            } else {
              set(() => busy = false);
              toast(b, l.common_save_error);
            }
          }

          return GlowSheet(
            title: l.today_streak(g.streak),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Text(l.today_freeze_description),
                Text(
                  g.freezeUsedFor(g.today)
                      ? l.today_freeze_used
                      : l.today_freeze_ready,
                  style: b.type[TypeRole.titleSmall],
                ),
                if (g.canFreeze)
                  Text(
                    l.today_freeze_offer(g.streakAt(dayOffset(g.today, -2))),
                  ),
                if (g.freezes.isNotEmpty) Text(l.today_history),
                for (final d in (g.freezes.toList()..sort()).reversed)
                  Text(DateFormat.yMMMMd().format(d)),
              ],
            ),
            actions: [
              if (busy)
                _pButton(l.common_saving, null)
              else if (g.canFreeze && candidate == g.yesterday) ...[
                GlowButton(
                  variant: ButtonVariant.primary,
                  label: l.today_freeze_use,
                  onPressed: () => choose(true),
                ),
                GlowButton(
                  variant: ButtonVariant.text,
                  label: l.today_freeze_decline,
                  onPressed: () => choose(false),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _manual(BuildContext c) async {
    final g = c.readLog;
    if (g.plans.isEmpty) {
      c.go('/routine');
      return;
    }
    final p = await sheet<Plan>(
      c,
      (b) => GlowSheet(
        title: b.l.today_choose,
        child: Column(
          children: [
            for (final p in g.plans)
              GlowRow(title: p.name, onTap: () => Navigator.pop(b, p)),
          ],
        ),
        actions: const [],
      ),
    );
    if (p == null || !c.mounted) return;
    final o = g.snapshot(p, g.today, manual: true);
    g.change(() {
      (g.history[g.today] ??= []).add(o);
      g._applyPause();
    });
    if (o.closed) {
      _review(c, o);
    } else {
      openSession(c, o);
    }
  }

  Future<void> _review(BuildContext c, Occurrence o) => sheet<void>(
    c,
    (b) => GlowSheet(
      title: o.plan.name,
      child: Column(
        children: [
          for (final step in o.steps)
            GlowRow(
              title: step.title,
              detail: switch (step.outcome) {
                Outcome.excused =>
                  step.reason == 'pause'
                      ? c.l.today_paused
                      : c.l.today_irritated,
                Outcome.done => c.l.common_done,
                Outcome.skipped => c.l.today_skipped,
                Outcome.missed => c.l.today_missed,
                _ => c.l.today_not_done,
              },
            ),
        ],
      ),
      actions: const [],
    ),
  );
}
