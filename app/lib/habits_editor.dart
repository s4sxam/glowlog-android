part of 'main.dart';

// A plan is copied before opening a form. Only the outer form creates a new
// committed version. Completed and currently running occurrences keep theirs.
bool _hbAtCap(Log g) => g.plans.any((p) => p.custom);
bool _hbRunning(Log g, Plan p) =>
    g.occurrences.any((o) => o.plan.id == p.id && o.started && !o.closed);
String _hbDuration(BuildContext c, int seconds) => seconds == 0
    ? c.l.common_none
    : seconds % 60 == 0
    ? c.l.hb_minutes(seconds ~/ 60)
    : c.l.hb_seconds(seconds);

Widget _hbDayPicker(BuildContext c, Set<int> selected, ValueChanged<Set<int>> update) {
  final start = weekOf(c.log.today, c.log.weekStart);
  final dates = List.generate(7, (index) => dayOffset(start, index));
  return LayoutBuilder(
    builder: (c, box) => WeekdaySelector(
      width: box.maxWidth,
      scaler: MediaQuery.textScalerOf(c),
      days: [
        for (final date in dates)
          DayItem(date, _hbWeekday(date.weekday, short: true), _hbWeekday(date.weekday)),
      ],
      selected: {
        for (final date in dates)
          if (selected.contains(date.weekday)) date,
      },
      onToggle: (date) {
        final days = {...selected};
        if (!days.remove(date.weekday)) days.add(date.weekday);
        update(days);
      },
    ),
  );
}

Future<bool> _hbArchive(BuildContext c, Plan p) async {
  final g = c.readLog, l = c.l;
  if (!await confirm(
        c,
        l.hb_archive_title(p.name),
        l.hb_archive_body,
        l.hb_archive,
        destructive: true,
      ) ||
      !c.mounted)
    return false;
  final i = g.plans.indexOf(p);
  if (i < 0) {
    toast(c, l.hb_stale);
    return false;
  }
  if (!g.save(() {
    g.plans.removeAt(i);
    g.replan();
  })) {
    toast(c, l.common_save_error);
    return false;
  }
  final messenger = ScaffoldMessenger.of(c);
  toast(
    c,
    l.hb_archived,
    undo: () {
      if (!g.onboarded) return;
      if (g.plans.any((x) => x.id == p.id) || p.custom && _hbAtCap(g)) {
        if (messenger.mounted) toast(messenger.context, l.hb_cannot_restore);
        return;
      }
      g.change(() {
        g.plans.insert(math.min(i, g.plans.length), p.copy()..revision = p.revision + 1);
        g.replan();
      });
    },
  );
  return true;
}

void _hbDuplicate(BuildContext c, Plan source) {
  if (_hbAtCap(c.readLog)) {
    toast(c, c.l.hb_cap);
    return;
  }
  final p = source.copy()
    ..name = c.l.hb_copy(source.name).characters.take(30).toString()
    ..custom = true
    ..remind = false;
  c.push('/routine/new', extra: p);
}

Future<bool> _hbEnable(BuildContext c) async {
  final g = c.readLog;
  if (g.permission == 'exact') return true;
  if (!_hbAllowed(g)) {
    final allowed = await _hbNotification(c);
    if (!c.mounted || allowed == null) return false;
    if (!allowed) {
      g.change(() => g.permission = 'denied');
      toast(c, c.l.today_reminders_off);
      return false;
    }
    g.change(() => g.permission = Reminders.status(g)?.exact == true ? 'exact' : 'approximate');
  }
  final status = await _hbTiming(c);
  if (!c.mounted || status == null) return false;
  g.change(() => g.permission = status);
  return true;
}

class _RoutineList extends StatelessWidget {
  const _RoutineList();
  Future<void> _menu(BuildContext c, Plan p) async {
    final g = c.readLog;
    final result = await sheet<bool>(
      c,
      (b) => GlowSheet(
        title: p.name,
        child: _hbStack([
          _hbButton(
            b.l.hb_duplicate,
            _hbAtCap(g) ? null : () => Navigator.pop(b, true),
            ButtonVariant.secondary,
          ),
          if (_hbAtCap(g)) _hbText(b, b.l.hb_cap),
          _hbButton(b.l.hb_archive, () => Navigator.pop(b, false), ButtonVariant.destructive),
        ]),
        actions: const [],
      ),
    );
    if (!c.mounted || result == null || !g.plans.contains(p)) return;
    if (result) {
      _hbDuplicate(c, p);
    } else {
      await _hbArchive(c, p);
    }
  }

  Future<void> _toggle(BuildContext c, Plan p) async {
    final g = c.readLog;
    if (!p.remind && p.steps.isEmpty) {
      toast(c, c.l.hb_rem_need_step);
      return;
    }
    if (!p.remind && !await _hbEnable(c)) return;
    if (!c.mounted) return;
    final index = g.plans.indexOf(p);
    if (index < 0) {
      toast(c, c.l.hb_stale);
      return;
    }
    final changed = p.copy()
      ..remind = !p.remind
      ..revision = p.revision + 1;
    if (!g.save(() {
      g.plans[index] = changed;
      g.replan();
    })) {
      toast(c, c.l.common_save_error);
      return;
    }
    if (changed.remind) toast(c, c.l.hb_rem_pend);
  }

  Widget _entry(BuildContext c, Plan p) {
    final g = c.log, l = c.l, w = ComponentStrings.of(c);
    final desc = [
      clockText(c, p.minute),
      _hbSchedule(c, p.days),
      l.hb_step_count(p.steps.length).replaceAll(' ', '\u00a0'),
    ].join(' · ');
    final large = MediaQuery.textScalerOf(c).scale(16) > 20;
    void edit() => c.push('/routine/${p.id}');
    final identity = Semantics(
      button: true,
      label: '${l.hb_edit_label(p.name)}, $desc',
      onTap: edit,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: edit,
          borderRadius: BorderRadius.circular(GlowRadius.m),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: GlowSize.target),
            child: Row(
              spacing: 12,
              children: [
                _hbIdentity(p),
                Expanded(
                  child: _hbStack([
                    _hbWrap([
                      _hbHeading(c, p.name, TypeRole.title),
                      _hbText(c, l.common_edit, role: TypeRole.label, color: c.ink.accent),
                    ]),
                    _hbText(c, desc),
                    if (p.remind && g.permission != 'exact')
                      _hbText(c, _hbTimingNote(c, g), color: c.ink.warning),
                    if (!p.remind) _hbText(c, l.today_reminders_off),
                  ], gap: 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Semantics(
          toggled: p.remind,
          child: IconButton(
            tooltip: p.remind ? l.hb_rem_disabled(p.name) : l.hb_rem_enabled(p.name),
            onPressed: () => _toggle(c, p),
            icon: Icon(
              p.remind ? Icons.notifications_active_outlined : Icons.notifications_off_outlined,
              color: p.remind ? c.ink.accent : c.ink.text2,
            ),
          ),
        ),
        GlowIconButton(
          label: w.menu(p.name),
          glyph: GlowGlyph.menu,
          onPressed: () => _menu(c, p),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: large
          ? _hbStack([
              identity,
              Align(alignment: AlignmentDirectional.centerEnd, child: controls),
            ], gap: 8)
          : Row(
              spacing: 8,
              children: [
                Expanded(child: identity),
                controls,
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext c) {
    final g = c.log, l = c.l, w = ComponentStrings.of(c);
    return _hbPage(
      c,
      title: w.routine,
      root: true,
      children: [
        if (g.paused)
          GlowBanner(
            kind: BannerKind.warning,
            text: g.pauseEnd == null
                ? l.today_paused
                : l.today_pause_until(DateFormat.MMMd().format(dayOffset(g.pauseEnd!, -1))),
            action: ActionSpec(l.today_gentle, () => showPause(c)),
          ),
        if (g.plans.isEmpty) ...[
          const GlowIllustration(art: Art.openWindow),
          _hbHeading(c, l.hb_empty, TypeRole.title),
        ],
        for (final p in g.plans) ...[_entry(c, p), const Divider(height: 1)],
        _hbButton(
          l.hb_add,
          _hbAtCap(g) ? null : () => c.push('/routine/new'),
          ButtonVariant.tonal,
          GlowGlyph.plus,
        ),
        if (_hbAtCap(g)) _hbText(c, l.hb_cap),
        const SizedBox(height: 8),
        _hbLink(
          c,
          g.plans.isEmpty ? l.hb_use_template : l.hb_templates,
          () => c.push('/routine/templates'),
          leading: GlowGlyph.routine,
        ),
        const Divider(height: 1),
        _hbLink(
          c,
          l.hb_products,
          () => c.push('/routine/products'),
          leading: GlowGlyph.dropper,
        ),
        const Divider(height: 1),
        _hbLink(c, l.hb_status, () => c.push('/more/reminders'), leading: GlowGlyph.clock),
      ],
    );
  }
}

Widget _hbLink(
  BuildContext c,
  String title,
  VoidCallback tap, {
  String? detail,
  GlowGlyph? leading,
}) => InkWell(
  onTap: tap,
  borderRadius: BorderRadius.circular(GlowRadius.m),
  child: ConstrainedBox(
    constraints: const BoxConstraints(minHeight: GlowSize.target),
    child: Row(
      spacing: 12,
      children: [
        if (leading != null) GlowIcon(glyph: leading),
        Expanded(
          child: _hbStack([
            _hbHeading(c, title),
            if (detail != null) _hbText(c, detail),
          ], gap: 4),
        ),
        Icon(Icons.chevron_right_rounded, color: c.ink.text2),
      ],
    ),
  ),
);

enum _HbExit { save, discard, stay }

Future<_HbExit?> _hbExit(BuildContext c) => sheet<_HbExit>(
  c,
  (b) => DirtyExitSheet(
    onSave: () => Navigator.pop(b, _HbExit.save),
    onDiscard: () => Navigator.pop(b, _HbExit.discard),
    onStay: () => Navigator.pop(b, _HbExit.stay),
  ),
  dismissible: false,
);
int _hbDayMask(Set<int>? days) => days?.fold<int>(0, (n, d) => n | (1 << d)) ?? -1;
Object _hbStepKey(CareStep s) =>
    (s.title, s.product, s.seconds, s.type, s.tag, s.notes, s.icon, s.tone, _hbDayMask(s.days));

List<String> _hbDiff(BuildContext c, Plan? original, Plan p) {
  final l = c.l;
  final before = original?.steps ?? <CareStep>[];
  final result = <String>[];
  if (original?.name != p.name) result.add(l.hb_new_name(p.name));
  if (original?.minute != p.minute) result.add(l.hb_new_time(clockText(c, p.minute)));
  if (_hbDayMask(original?.days) != _hbDayMask(p.days))
    result.add(l.hb_new_days(_hbSchedule(c, p.days)));
  if (original?.remind != p.remind)
    result.add(l.hb_reminder_change(p.remind ? l.common_on : l.common_off));
  if (p.remind && original?.snooze != p.snooze)
    result.add('${l.hb_snooze} · ${l.hb_minutes(p.snooze)}');
  for (final step in before.where((s) => !p.steps.any((x) => x.id == s.id))) {
    result.add(l.hb_removed(step.title));
  }
  for (final (i, s) in p.steps.indexed) {
    final j = before.indexWhere((e) => e.id == s.id);
    if (j < 0) {
      result.add(l.hb_added(s.title));
      continue;
    }
    if (j != i) result.add(l.hb_moved(s.title));
    if (_hbStepKey(s) != _hbStepKey(before[j])) result.add(l.hb_edited(s.title));
  }
  return result;
}

Future<bool> _hbReview(BuildContext c, List<String> changes, bool active) async =>
    await sheet<bool>(
      c,
      (b) => GlowSheet(
        title: b.l.hb_save_title,
        child: _hbStack([
          Text(b.l.hb_save_body),
          if (active) GlowBanner(kind: BannerKind.info, text: b.l.hb_in_progress),
          for (final line in changes)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Icon(Icons.check_rounded, color: b.ink.accent),
                Expanded(child: Text(line)),
              ],
            ),
        ]),
        actions: [
          _hbButton(b.l.common_save, () => Navigator.pop(b, true)),
          _hbButton(b.l.common_cancel, () => Navigator.pop(b, false), ButtonVariant.text),
        ],
      ),
    ) ??
    false;

class _Templates extends StatefulWidget {
  const _Templates();
  @override
  State<_Templates> createState() => _TemplatesState();
}

class _TemplatesState extends State<_Templates> {
  int selected = 0;
  bool busy = false;
  String? error;
  Future<void> replace() async {
    if (busy) return;
    busy = true;
    try {
      final c = context, g = c.readLog, l = c.l;
      final original = g.plans.where((p) => !p.custom).toList();
      final next = _hbPlans(c, selected);
      final changes = <String>[];
      for (final p in next) {
        final old = original.where((e) => e.id == p.id).firstOrNull;
        if (old != null) {
          p.minute = old.minute;
          p.remind = old.remind;
          p.snooze = old.snooze;
          p.days = {...old.days};
          p.revision = old.revision + 1;
        } else {
          p.remind = false;
          p.revision = g.nextRevision(p.id);
        }
        changes.add(l.hb_replace_diff(p.name, _hbStepNames(p)));
        changes.addAll(_hbDiff(c, old, p));
      }
      if (!await _hbReview(c, changes, original.any((p) => _hbRunning(g, p))) || !mounted)
        return;
      if (original.any((p) => !g.plans.contains(p))) {
        setState(() => error = l.hb_stale);
        return;
      }
      if (!g.save(() {
        g.plans = [...next, ...g.plans.where((p) => p.custom)];
        g.replan();
      })) {
        setState(() => error = l.common_save_error);
        return;
      }
      if (c.mounted) {
        toast(c, l.hb_saved);
        c.pop();
      }
    } finally {
      busy = false;
    }
  }

  Future<void> add() async {
    if (busy) return;
    final c = context;
    final plans = _hbPlans(c, selected);
    final plan = await sheet<Plan>(
      c,
      (b) => GlowSheet(
        title: b.l.hb_choose_steps,
        actions: const [],
        child: _hbStack([
          for (final p in plans)
            _hbLink(b, p.name, () => Navigator.pop(b, p), detail: _hbStepNames(p)),
        ]),
      ),
    );
    if (plan != null && c.mounted && !_hbAtCap(c.readLog)) {
      c.push(
        '/routine/new',
        extra: plan
          ..remind = false
          ..name = _hbNames(c.l)[selected]
          ..custom = true,
      );
    }
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l, g = c.log;
    return _hbPage(
      c,
      title: l.hb_pick,
      children: [
        _hbTemplates(
          c,
          selected,
          (i) => setState(() {
            selected = i;
            error = null;
          }),
        ),
        const Divider(),
        _hbText(c, l.hb_replace_hint),
        if (error != null) GlowBanner(kind: BannerKind.error, text: error!),
        _hbButton(l.hb_add_as, _hbAtCap(g) ? null : add, ButtonVariant.tonal, GlowGlyph.plus),
        if (_hbAtCap(g)) _hbText(c, l.hb_cap),
        _hbButton(g.plans.any((p) => !p.custom) ? l.hb_replace : l.hb_apply, replace),
      ],
    );
  }
}

class _StepTarget {
  const _StepTarget(this.plan, this.apply);
  final Plan plan;
  final bool Function(CareStep?) apply;
}

Widget _editorReveal(BuildContext c, Widget child) => AnimatedSize(
  duration: c.motion.fast,
  curve: Curves.easeOutCubic,
  alignment: AlignmentDirectional.topStart,
  child: child,
);

Widget _editorSave(BuildContext c, VoidCallback? save, bool saving) => ConstrainedBox(
  constraints: const BoxConstraints(minWidth: 120),
  child: GlowButton(
    variant: ButtonVariant.primary,
    loading: saving,
    label: c.l.common_save,
    onPressed: saving ? null : save,
  ),
);

Widget _editorDays(BuildContext c, Set<int> days, ValueChanged<Set<int>> change) =>
    _editorReveal(
      c,
      _hbStack([
        _hbDayPicker(c, days, change),
        if (days.isEmpty)
          Semantics(
            liveRegion: true,
            child: _hbText(c, c.l.hb_invalid_day, color: c.ink.error),
          ),
      ], gap: 8),
    );

class _PlanEdit extends StatefulWidget {
  const _PlanEdit({required this.original, required this.initial});
  final Plan? original, initial;
  @override
  State<_PlanEdit> createState() => _PlanEditState();
}

class _PlanEditState extends State<_PlanEdit> with SingleTickerProviderStateMixin {
  late final Log g;
  late final Plan plan;
  late final Plan? original;
  final name = TextEditingController();
  final nameFocus = FocusNode();
  bool expanded = false, busy = false, closing = false, editing = false, saving = false;
  late final AnimationController insert;
  String? insertedId;
  String? error;
  @override
  void initState() {
    super.initState();
    insert = AnimationController(vsync: this, value: 1);
    g = context.readLog;
    original = widget.original;
    plan =
        original?.copy() ??
        widget.initial?.copy() ??
        Plan(id: 'new', name: '', minute: 720, steps: [], remind: false, custom: true);
    if (original == null) {
      plan.id = _habits(g).nextId();
      plan.custom = true;
      plan.revision = 1;
    }
    name.text = plan.name;
    name.addListener(() {
      if (name.text != plan.name) change(() => plan.name = name.text);
    });
  }

  @override
  void dispose() {
    insert.dispose();
    name.dispose();
    nameFocus.dispose();
    super.dispose();
  }

  void change(VoidCallback fn) {
    if (!mounted) return;
    setState(() {
      fn();
      error = null;
      if (plan.steps.isEmpty) plan.remind = false;
    });
  }

  // Keep ReorderableListView's keys and accessibility actions. The editor
  // owns this transition so rebuilding or recycling a row can't replay it.
  void _insert(int index, CareStep row) {
    plan.steps.insert(index, row);
    insertedId = row.id;
    insert.duration = context.motion.standard;
    if (context.motion.reduce) {
      insert.value = 1;
    } else {
      insert.forward(from: 0);
    }
  }

  void _edit(CareStep? step) async {
    if (editing || busy) return;
    editing = true;
    final id = original?.id ?? 'new';
    final parent = _StepTarget(plan, (next) {
      if (!mounted || step != null && !plan.steps.contains(step)) return false;
      change(() {
        if (next == null) {
          plan.steps.remove(step);
        } else if (step == null) {
          _insert(plan.steps.length, next);
        } else {
          plan.steps[plan.steps.indexOf(step)] = next;
        }
      });
      return true;
    });
    try {
      await context.push('/routine/$id/step/${step?.id ?? 'new'}', extra: parent);
    } finally {
      editing = false;
    }
  }

  void _move(int oldIndex, int newIndex) {
    if (oldIndex == newIndex || newIndex < 0 || newIndex >= plan.steps.length) return;
    change(() => plan.steps.insert(newIndex, plan.steps.removeAt(oldIndex)));
    if (g.haptics) HapticFeedback.selectionClick();
  }

  Future<void> _remove(CareStep s) async {
    final l = context.l;
    if (!await confirm(
          context,
          l.hb_remove_title,
          l.hb_remove_impact(s.title),
          l.hb_remove_step,
          destructive: true,
        ) ||
        !mounted)
      return;
    change(() => plan.steps.remove(s));
  }

  void _repeat(CareStep s) {
    final row = s.copy()..id = _habits(g).nextId();
    change(() => _insert(plan.steps.indexOf(s) + 1, row));
  }

  Future<void> _close() async {
    if (busy || closing) return;
    closing = true;
    final dirty = original == null
        ? plan.name.isNotEmpty ||
              plan.steps.isNotEmpty ||
              plan.minute != 720 ||
              plan.days.length != 7
        : _hbDiff(context, original, plan).isNotEmpty;
    final action = dirty ? await _hbExit(context) : _HbExit.discard;
    if (!mounted) return;
    closing = false;
    if (action == _HbExit.save) await _save();
    if (action == _HbExit.discard && mounted) context.pop();
  }

  Future<void> _save() async {
    if (busy || !mounted) return;
    final l = context.l;
    final next = plan.copy()..name = plan.name.trim();
    if (next.name.isEmpty || next.name.characters.length > 30) {
      setState(() => error = l.hb_invalid_name);
      nameFocus.requestFocus();
      return;
    }
    if (next.days.isEmpty) {
      setState(() => error = l.hb_invalid_day);
      return;
    }
    if (next.remind && next.steps.isEmpty) {
      setState(() => error = l.hb_rem_need_step);
      return;
    }
    final changes = _hbDiff(context, original, next);
    if (changes.isEmpty) {
      context.pop();
      return;
    }
    busy = true;
    try {
      if (!await _hbReview(context, changes, _hbRunning(g, plan)) || !mounted) return;
      final index = g.plans.indexWhere((p) => p.id == plan.id);
      if (original == null
          ? index != -1 || _hbAtCap(g)
          : index < 0 || g.plans[index] != original) {
        setState(() => error = original == null ? l.hb_cap : l.hb_stale);
        return;
      }
      next.revision = (original?.revision ?? 0) + 1;
      setState(() => saving = true);
      if (!g.save(() {
        if (index < 0) {
          g.plans.add(next);
        } else {
          g.plans[index] = next;
        }
        g.replan();
      })) {
        setState(() => error = l.common_save_error);
        toast(context, l.common_save_error);
        return;
      }
      if (g._store != null && !await g.committed()) return;
      if (!mounted) return;
      final timeChanged = original?.minute != next.minute || original?.remind != next.remind;
      toast(
        context,
        timeChanged
            ? next.remind
                  ? l.hb_rem_pend
                  : l.hb_time_saved
            : l.hb_saved,
      );
      context.pop();
    } finally {
      busy = false;
      if (mounted && saving) setState(() => saving = false);
    }
  }

  Future<void> _actions(CareStep s) async {
    final w = ComponentStrings.of(context);
    final i = plan.steps.indexOf(s);
    final choices = <String, VoidCallback>{
      w.edit: () => _edit(s),
      if (i > 0) w.moveUp: () => _move(i, i - 1),
      if (i + 1 < plan.steps.length) w.moveDown: () => _move(i, i + 1),
      w.duplicate: () => _repeat(s),
      w.delete: () => _remove(s),
    };
    final action = await sheet<String>(
      context,
      (b) => GlowSheet(
        title: s.title,
        actions: const [],
        child: _hbStack([
          for (final key in choices.keys)
            _hbButton(
              key,
              () => Navigator.pop(b, key),
              key == w.delete ? ButtonVariant.destructive : ButtonVariant.secondary,
            ),
        ], gap: 8),
      ),
    );
    if (mounted && action != null && plan.steps.contains(s)) choices[action]?.call();
  }

  Widget _step(BuildContext c, int index) {
    final s = plan.steps[index], l = c.l, w = ComponentStrings.of(c);
    final details = [
      if (s.product.isNotEmpty) s.product else _hbTypes(l)[s.type] ?? s.type,
      if (s.seconds > 0) _hbDuration(c, s.seconds),
      if (s.days != null) _hbSchedule(c, s.days!),
      if (s.strong) _hbTags(l)[s.tag] ?? s.tag,
      if (s.strong && g.paused) w.paused,
      if (g.pregnant && s.tag == 'Retinoid') w.safetyDoctor,
    ].join(' · ');
    final row = Column(
      children: [
        Row(
          spacing: 8,
          children: [
            Tooltip(
              message: l.hb_reorder(s.title),
              child: ReorderableDragStartListener(
                index: index,
                child: SizedBox.square(
                  dimension: 48,
                  child: Icon(Icons.drag_indicator_rounded, color: c.ink.text2),
                ),
              ),
            ),
            Expanded(
              child: Semantics(
                button: true,
                label: '${w.stepPosition(index + 1, plan.steps.length)}, ${s.title}, $details',
                onTap: () => _edit(s),
                customSemanticsActions: {
                  if (index > 0)
                    CustomSemanticsAction(label: w.moveUp): () => _move(index, index - 1),
                  if (index + 1 < plan.steps.length)
                    CustomSemanticsAction(label: w.moveDown): () => _move(index, index + 1),
                  CustomSemanticsAction(label: w.edit): () => _edit(s),
                  CustomSemanticsAction(label: w.duplicate): () => _repeat(s),
                  CustomSemanticsAction(label: w.delete): () => _remove(s),
                },
                child: ExcludeSemantics(
                  child: InkWell(
                    onTap: () => _edit(s),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        spacing: 12,
                        children: [
                          GlowIcon(glyph: s.icon, tone: s.tone),
                          Expanded(
                            child: _hbStack([
                              _hbHeading(c, s.title),
                              _hbText(c, details),
                            ], gap: 4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            GlowIconButton(
              label: w.menu(s.title),
              glyph: GlowGlyph.menu,
              onPressed: () => _actions(s),
            ),
          ],
        ),
        const Divider(height: 1, indent: 56),
      ],
    );
    final reveal = insert.drive(CurveTween(curve: Curves.easeOutCubic));
    return Material(
      key: ValueKey(s.id),
      type: MaterialType.transparency,
      child: s.id != insertedId || c.motion.reduce
          ? row
          : SizeTransition(
              sizeFactor: reveal,
              child: FadeTransition(opacity: reveal, child: row),
            ),
    );
  }

  Future<void> _reminder(bool value) async {
    if (value && !await _hbEnable(context)) return;
    if (mounted) change(() => plan.remind = value);
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l, w = ComponentStrings.of(c);
    c.log;
    final dirty = original == null || _hbDiff(c, original, plan).isNotEmpty;
    final large = MediaQuery.textScalerOf(c).scale(16) > 20;
    final title = original == null
        ? l.hb_custom
        : plan.custom
        ? l.hb_edit_label(original!.name)
        : l.today_routine(plan.name);
    final inset = MediaQuery.sizeOf(c).width >= 600 ? 24.0 : 16.0;
    final options = '${l.hb_snooze} · ${l.hb_minutes(plan.snooze)}';
    final header = _hbStack([
      if (large) _hbHeading(c, title, TypeRole.headline),
      _editorReveal(
        c,
        _hbStack([
          if (error != null &&
              error != l.hb_invalid_day &&
              (!plan.custom || error != l.hb_invalid_name))
            GlowBanner(kind: BannerKind.error, text: error!),
          if (plan.custom)
            GlowField(
              label: l.hb_name,
              controller: name,
              focusNode: nameFocus,
              limit: 30,
              error: error == l.hb_invalid_name ? error : null,
            ),
        ]),
      ),
      Row(
        spacing: 12,
        children: [
          _hbIdentity(plan),
          Expanded(
            child: _hbLink(c, clockText(c, plan.minute), () async {
              final next = await showTimePicker(context: c, initialTime: _hbTime(plan.minute));
              if (next != null && mounted) change(() => plan.minute = _hbMinutes(next));
            }, detail: _hbSchedule(c, plan.days)),
          ),
        ],
      ),
      _hbHeading(c, l.hb_days),
      _editorDays(c, plan.days, (v) => change(() => plan.days = v)),
      GlowSwitch(
        label: w.reminder,
        value: plan.remind,
        onChanged: plan.steps.isEmpty ? null : _reminder,
      ),
      if (plan.steps.isEmpty) _hbText(c, l.hb_rem_need_step),
      if (plan.remind) ...[
        if (g.permission != 'exact') _hbLink(c, _hbTimingNote(c, g), () => _hbPermission(c)),
        GlowAccordion(
          title: expanded ? l.hb_rem_options : options,
          expanded: expanded,
          onChanged: (v) => setState(() => expanded = v),
          child: GlowSegments<int>(
            items: [
              for (final n in [5, 10, 15]) Choice(n, l.hb_minutes(n)),
            ],
            value: plan.snooze,
            onChanged: (v) => change(() => plan.snooze = v),
          ),
        ),
      ],
      if (_hbRunning(g, plan)) _hbText(c, l.hb_in_progress),
      const SizedBox(height: 4),
      _hbHeading(c, l.hb_steps, TypeRole.title),
      if (plan.steps.isEmpty) _hbText(c, l.hb_no_steps),
    ]);
    final footer = Padding(
      padding: const EdgeInsets.only(top: 16),
      child: _hbStack([
        if (plan.steps.length >= 20) _hbText(c, l.hb_step_cap),
        _hbButton(l.hb_add_step, () => _edit(null), ButtonVariant.tonal, GlowGlyph.plus),
        if (original != null && !dirty) ...[
          _hbButton(
            l.hb_duplicate,
            _hbAtCap(g) ? null : () => _hbDuplicate(c, plan),
            ButtonVariant.text,
          ),
          if (_hbAtCap(g)) _hbText(c, l.hb_cap),
          _hbButton(l.hb_archive, () async {
            if (await _hbArchive(c, original!) && c.mounted) c.pop();
          }, ButtonVariant.destructive),
        ],
      ]),
    );
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (done, _) {
        if (!done) _close();
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: _hbCenter(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(8, 4, inset, 8),
                  child: Row(
                    spacing: 8,
                    children: [
                      IconButton(
                        tooltip: l.common_close,
                        onPressed: _close,
                        icon: const Icon(Icons.close_rounded),
                      ),
                      if (!large)
                        Expanded(child: _hbHeading(c, title, TypeRole.title))
                      else
                        const Spacer(),
                      if (dirty)
                        Flexible(fit: FlexFit.loose, child: _editorSave(c, _save, saving)),
                    ],
                  ),
                ),
                Expanded(
                  child: AbsorbPointer(
                    absorbing: saving,
                    child: ReorderableListView.builder(
                      padding: EdgeInsets.fromLTRB(inset, 8, inset, 32),
                      header: header,
                      footer: footer,
                      buildDefaultDragHandles: false,
                      onReorderItem: _move,
                      onReorderStart: (_) {
                        if (g.haptics) HapticFeedback.lightImpact();
                      },
                      proxyDecorator: (child, i, a) => AnimatedBuilder(
                        animation: a,
                        child: child,
                        builder: (context, row) => Material(
                          color: c.ink.surface,
                          borderRadius: BorderRadius.circular(16),
                          animationDuration: Duration.zero,
                          elevation: c.motion.reduce ? 4 : 4 * a.value,
                          child: row,
                        ),
                      ),
                      itemCount: plan.steps.length,
                      itemBuilder: _step,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Map<String, String> _hbTypes(AppLocalizations l) => {
  'Cleanser': l.template_type_cleanser,
  'Moisturizer': l.template_type_moisturizer,
  'Sunscreen': l.template_sunscreen,
  'Treatment': l.template_type_treatment,
  'Mask': l.template_type_mask,
  'Other': l.template_type_other,
};
Map<String, String> _hbTags(AppLocalizations l) => {
  '': l.common_none,
  'Retinoid': l.template_tag_retinoid,
  'AHA': l.template_tag_aha,
  'BHA': l.template_tag_bha,
  'Benzoyl peroxide': l.template_tag_peroxide,
  'Vitamin C': l.template_tag_vitamin,
  'Other': l.template_tag_other,
};

class _StepEdit extends StatefulWidget {
  const _StepEdit({required this.plan, required this.original, required this.target});
  final Plan plan;
  final CareStep? original;
  final _StepTarget? target;
  @override
  State<_StepEdit> createState() => _StepEditState();
}

class _StepEditState extends State<_StepEdit> {
  late final Log g;
  late final CareStep step;
  late final Object initial;
  final name = TextEditingController(),
      product = TextEditingController(),
      notes = TextEditingController();
  final nameFocus = FocusNode(), productFocus = FocusNode(), notesFocus = FocusNode();
  final scroll = ScrollController();
  bool busy = false, closing = false, expanded = false, saving = false;
  String? error;
  bool get dirty => initial != _hbStepKey(step);
  @override
  void initState() {
    super.initState();
    g = context.readLog;
    step = widget.original?.copy() ?? CareStep(id: _habits(g).nextId(), title: '');
    initial = _hbStepKey(step);
    name.text = step.title;
    product.text = step.product;
    notes.text = step.notes;
    for (final field in [name, product, notes]) {
      field.addListener(_text);
    }
  }

  @override
  void dispose() {
    for (final field in [name, product, notes, nameFocus, productFocus, notesFocus, scroll]) {
      field.dispose();
    }
    super.dispose();
  }

  void change(VoidCallback fn) {
    if (mounted)
      setState(() {
        fn();
        error = null;
      });
  }

  void _text() {
    if (step.title == name.text && step.product == product.text && step.notes == notes.text)
      return;
    change(() {
      step.title = name.text;
      step.product = product.text;
      step.notes = notes.text;
    });
  }

  Future<void> _close() async {
    if (busy || closing) return;
    closing = true;
    final action = dirty ? await _hbExit(context) : _HbExit.discard;
    if (!mounted) return;
    closing = false;
    if (action == _HbExit.save) await _save();
    if (action == _HbExit.discard && mounted) context.pop();
  }

  Future<void> _save({bool remove = false}) async {
    if (busy || !mounted) return;
    final c = context, l = c.l;
    FocusManager.instance.primaryFocus?.unfocus();
    if (!remove) {
      if (step.title.trim().isEmpty || step.title.characters.length > 40) {
        setState(() => error = l.hb_invalid_title);
        nameFocus.requestFocus();
        return;
      }
      if (step.days?.isEmpty == true) {
        setState(() {
          expanded = true;
          error = l.hb_invalid_day;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
        });
        return;
      }
    }
    busy = true;
    try {
      if (remove &&
          (!await confirm(
                c,
                l.hb_remove_title,
                l.hb_remove_impact(step.title),
                l.hb_remove_step,
                destructive: true,
              ) ||
              !mounted))
        return;
      final next = remove
          ? null
          : (step.copy()
              ..title = step.title.trim()
              ..product = step.product.trim());
      final target = widget.target;
      if (target != null) {
        if (!target.apply(next)) {
          setState(() => error = l.hb_changed);
          return;
        }
        if (c.mounted) c.pop();
        return;
      }
      // A direct route has no parent draft callback. Preserve the same version guard.
      final plan = widget.plan.copy();
      final i = g.plans.indexWhere((p) => p.id == plan.id && p.revision == plan.revision);
      if (i < 0) {
        setState(() => error = l.hb_stale);
        return;
      }
      final j = plan.steps.indexWhere((s) => s.id == step.id);
      if (next == null) {
        if (j < 0) {
          setState(() => error = l.hb_changed);
          return;
        }
        plan.steps.removeAt(j);
        if (plan.steps.isEmpty) plan.remind = false;
      } else if (j < 0) {
        plan.steps.add(next);
      } else {
        plan.steps[j] = next;
      }
      final old = g.plans[i];
      if (!c.mounted ||
          !await _hbReview(c, _hbDiff(c, old, plan), _hbRunning(g, plan)) ||
          !mounted)
        return;
      if (g.plans.indexOf(old) != i) {
        setState(() => error = l.hb_stale);
        return;
      }
      setState(() => saving = true);
      if (!g.save(() {
        plan.revision++;
        g.plans[i] = plan;
        g.replan();
      })) {
        setState(() => error = l.common_save_error);
        return;
      }
      if (g._store != null && !await g.committed()) return;
      if (c.mounted) c.go('/routine');
    } finally {
      busy = false;
      if (mounted && saving) setState(() => saving = false);
    }
  }

  Future<void> _select(bool tag) async {
    final l = context.l;
    final choices = tag ? _hbTags(l) : _hbTypes(l);
    final result = await sheet<String>(
      context,
      (b) => GlowSheet(
        title: tag ? l.hb_active : l.hb_type,
        actions: const [],
        child: _hbStack([
          _hbText(b, tag ? l.hb_active_help : l.hb_type_help),
          _hbRadio<String>(
            [for (final pair in choices.entries) Choice(pair.key, pair.value)],
            tag ? step.tag : step.type,
            (id) => Navigator.pop(b, id),
          ),
        ]),
      ),
    );
    if (result == null || !mounted) return;
    change(() {
      if (tag) {
        step.tag = result;
        return;
      }
      if (widget.original == null && step.icon == GlowGlyph.drop) {
        step.icon = switch (result) {
          'Cleanser' => GlowGlyph.droplets,
          'Moisturizer' => GlowGlyph.jar,
          'Sunscreen' => GlowGlyph.sun,
          'Treatment' => GlowGlyph.dropper,
          'Mask' => GlowGlyph.towel,
          _ => GlowGlyph.dotGrid,
        };
        if (result == 'Sunscreen') step.tone = Tone.dawn;
      }
      step.type = result;
    });
  }

  Future<void> _duration() async {
    int value = step.seconds == 0 ? 5 : step.seconds;
    final result = await sheet<int>(
      context,
      (b) => StatefulBuilder(
        builder: (b, update) {
          final l = b.l;
          final minutes = value ~/ 60;
          return GlowSheet(
            title: l.hb_timer,
            child: _hbStack([
              _hbText(b, l.hb_duration_note),
              GlowStepper(
                label: l.hb_min_unit,
                value: minutes,
                min: 0,
                max: 10,
                onChanged: (m) => update(() => value = math.min(600, m * 60 + value % 60)),
              ),
              GlowStepper(
                label: l.hb_sec_unit,
                value: value % 60,
                min: 0,
                max: minutes == 10 ? 0 : 59,
                onChanged: (s) => update(() => value = minutes * 60 + s),
              ),
            ]),
            actions: [
              _hbButton(l.common_save, value < 5 ? null : () => Navigator.pop(b, value)),
            ],
          );
        },
      ),
    );
    if (result != null) change(() => step.seconds = result);
  }

  Future<void> _icon() async {
    var icon = step.icon;
    var tone = step.tone;
    final ok = await sheet<bool>(
      context,
      (b) => StatefulBuilder(
        builder: (b, update) => GlowSheet(
          title: b.l.hb_icon,
          child: StepIconPicker(
            selected: icon,
            tone: tone,
            onGlyph: (g) => update(() => icon = g),
            onTone: (t) => update(() => tone = t),
          ),
          actions: [_hbButton(b.l.common_done, () => Navigator.pop(b, true))],
        ),
      ),
    );
    if (ok == true)
      change(() {
        step.icon = icon;
        step.tone = tone;
      });
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l, w = ComponentStrings.of(c);
    c.log;
    final type = _hbTypes(l)[step.type] ?? step.type;
    final tag = _hbTags(l)[step.tag] ?? step.tag;
    final days = step.days;
    final title = widget.original == null ? l.hb_add_step : l.hb_edit_step;
    final large = MediaQuery.textScalerOf(c).scale(16) > 20;
    const presets = [0, 15, 30, 60, 120];
    final custom = !presets.contains(step.seconds);
    final details = [
      if (step.product.isNotEmpty) step.product,
      if (step.seconds != 0) _hbDuration(c, step.seconds),
      type,
    ];
    final summary = [
      if (step.notes.isNotEmpty) l.hb_notes,
      if (step.icon != widget.original?.icon || step.tone != widget.original?.tone) l.hb_icon,
      if (days != null) _hbSchedule(c, days),
    ];
    final preview = GlowCard(
      kind: CardKind.standard,
      child: Row(
        spacing: 12,
        children: [
          GlowIcon(glyph: step.icon, tone: step.tone),
          Expanded(
            child: _hbStack([
              _hbHeading(
                c,
                step.title.trim().isEmpty ? l.hb_unnamed : step.title,
                TypeRole.title,
              ),
              _hbText(c, details.join(' · ')),
              if (step.strong && g.paused) _hbBadge(c, w.paused),
              if (g.pregnant && step.tag == 'Retinoid')
                _hbBadge(c, w.safetyDoctor, warning: true),
            ], gap: 4),
          ),
        ],
      ),
    );
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (done, _) {
        if (!done) _close();
      },
      child: _hbPage(
        c,
        title: large ? '' : title,
        controller: scroll,
        close: _close,
        action: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(c).width * 0.46),
          child: _editorSave(c, dirty ? _save : null, saving),
        ),
        children: [
          if (large) _hbHeading(c, title, TypeRole.headline),
          preview,
          _editorReveal(
            c,
            _hbStack([
              if (error != null && error != l.hb_invalid_title && error != l.hb_invalid_day)
                GlowBanner(kind: BannerKind.error, text: error!),
              GlowField(
                label: l.hb_name,
                controller: name,
                focusNode: nameFocus,
                limit: 40,
                error: error == l.hb_invalid_title ? error : null,
              ),
            ]),
          ),
          GlowField(
            label: l.hb_product,
            controller: product,
            focusNode: productFocus,
            limit: 60,
          ),
          _hbHeading(c, l.hb_timer),
          _hbWrap([
            for (final n in presets)
              GlowChip(
                label: _hbDuration(c, n),
                selected: step.seconds == n,
                onChanged: (_) => change(() => step.seconds = n),
              ),
            GlowChip(
              label: custom ? _hbDuration(c, step.seconds) : l.hb_custom_timer,
              selected: custom,
              onChanged: (_) => _duration(),
            ),
          ]),
          const Divider(height: 1),
          _hbLink(c, l.hb_type, () => _select(false), detail: type),
          const Divider(height: 1),
          _hbLink(c, l.hb_active, () => _select(true), detail: tag),
          const Divider(height: 1),
          GlowAccordion(
            title: l.hb_more,
            expanded: expanded,
            onChanged: (open) => setState(() => expanded = open),
            child: _hbStack([
              GlowField(
                label: l.hb_notes,
                controller: notes,
                focusNode: notesFocus,
                limit: 280,
                multiline: true,
              ),
              _hbLink(c, l.hb_icon, _icon, leading: step.icon),
              GlowSwitch(
                label: l.hb_override,
                value: days != null,
                onChanged: (v) => change(() => step.days = v ? {...widget.plan.days} : null),
              ),
              if (days == null)
                _hbText(c, l.hb_every)
              else
                _editorDays(c, days, (v) => change(() => step.days = v)),
            ]),
          ),
          if (!expanded && summary.isNotEmpty) _hbText(c, summary.join(' · ')),
          if (widget.original != null)
            _hbButton(l.hb_remove_step, () => _save(remove: true), ButtonVariant.destructive),
        ],
      ),
    );
  }
}
