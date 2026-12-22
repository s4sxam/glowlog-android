part of 'main.dart';

// This draft is scoped to one installation. It never owns the
// entered year or an underage result. Plan drafts are deep copies until O5.
final _habitDrafts = Expando<_HabitDraft>();
_HabitDraft _habits(Log g) => _habitDrafts[g] ??= _HabitDraft();
void resetHabits(Log g) {
  _habitDrafts[g] = null;
}

class _HabitDraft {
  bool challenge = false, drawn = false;
  int? template;
  List<Plan> plans = [];
  int serial = 0;
  String nextId() => 'item${++serial}';
}

Widget habitsPage(BuildContext c, GoRouterState s) {
  final p = s.matchedLocation;
  if (p == '/routine') return const _RoutineList();
  if (p == '/routine/templates') return const _Templates();
  if (p == '/more/reminders') return const _Reminders();
  if (p == '/more/reminder-status') return const _Health();
  if (p.startsWith('/session/')) return _Guided(id: s.pathParameters['occurrenceId']!);
  final id = s.pathParameters['id'], step = s.pathParameters['stepId'];
  if (id != null) {
    final original = c.readLog.plans.where((p) => p.id == id).firstOrNull;
    if (step != null) {
      final parent = s.extra is _StepTarget ? s.extra as _StepTarget : null;
      final draft = parent?.plan ?? original?.copy();
      final row = draft?.steps.where((r) => r.id == step).firstOrNull;
      if (draft != null && (row != null || step == 'new'))
        return _StepEdit(plan: draft, original: row, target: parent);
    } else if (id == 'new' || original != null) {
      return _PlanEdit(
        original: original,
        initial: id == 'new' && s.extra is Plan ? s.extra as Plan : null,
      );
    }
    return _hbPage(
      c,
      title: c.l.hb_stale,
      children: [_hbButton(c.l.common_back, () => c.go('/routine'))],
    );
  }
  return _Welcome(key: ValueKey(p), path: p);
}

Widget _hbButton(
  String text,
  VoidCallback? tap, [
  ButtonVariant variant = ButtonVariant.primary,
  GlowGlyph? icon,
]) => GlowButton(label: text, onPressed: tap, variant: variant, icon: icon);
Widget _hbText(
  BuildContext c,
  String value, {
  TypeRole role = TypeRole.bodySmall,
  Color? color,
}) => Text(value, style: c.type.tabular(role).copyWith(color: color ?? c.ink.text2));
Widget _hbHeading(BuildContext c, String text, [TypeRole role = TypeRole.titleSmall]) =>
    Semantics(header: true, child: Text(text, style: c.type[role]));
Widget _hbStack(List<Widget> items, {double gap = 12}) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: gap,
  children: items,
);
Widget _hbWrap(List<Widget> items) => Wrap(
  spacing: 8,
  runSpacing: 8,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: items,
);
Widget _hbCenter(Widget child, {double width = GlowWindow.prose}) => Align(
  alignment: Alignment.topCenter,
  child: ConstrainedBox(
    constraints: BoxConstraints(maxWidth: width),
    child: child,
  ),
);
Widget _hbPage(
  BuildContext c, {
  required String title,
  required List<Widget> children,
  Widget? bottom,
  VoidCallback? close,
  Widget? action,
  bool root = false,
  ScrollController? controller,
}) {
  final edge = MediaQuery.sizeOf(c).width < 600 ? 16.0 : 24.0;
  return Scaffold(
    body: SafeArea(
      bottom: false,
      child: _hbCenter(
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(root ? edge : 8, root ? 16 : 4, edge, 8),
              child: Row(
                spacing: 8,
                children: [
                  if (!root)
                    IconButton(
                      tooltip: close == null ? c.l.common_back : c.l.common_close,
                      onPressed: close ?? () => c.pop(),
                      icon: Icon(
                        close == null ? Icons.arrow_back_rounded : Icons.close_rounded,
                      ),
                    ),
                  Expanded(
                    child: _hbHeading(c, title, root ? TypeRole.headline : TypeRole.title),
                  ),
                  if (action != null) Flexible(flex: 0, child: action),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: controller,
                padding: EdgeInsets.fromLTRB(edge, 8, edge, 32),
                child: _hbStack(children),
              ),
            ),
            if (bottom != null) StickyActionBar(primary: bottom),
          ],
        ),
      ),
    ),
  );
}

Widget _hbBadge(BuildContext c, String text, {bool warning = false}) => Align(
  alignment: AlignmentDirectional.centerStart,
  child: DecoratedBox(
    decoration: BoxDecoration(
      color: warning ? c.ink.warningContainer : c.ink.accentContainer,
      borderRadius: BorderRadius.circular(GlowRadius.m),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: _hbText(
        c,
        text,
        role: TypeRole.label,
        color: warning ? c.ink.warning : c.ink.onAccentContainer,
      ),
    ),
  ),
);
TimeOfDay _hbTime(int minute) => TimeOfDay(hour: minute ~/ 60, minute: minute % 60);
int _hbMinutes(TimeOfDay t) => t.hour * 60 + t.minute;
Widget _hbClock(BuildContext c, String title, int minute, ValueChanged<int> set) =>
    PickerRow<TimeOfDay>(
      label: title,
      display: clockText(c, minute),
      value: _hbTime(minute),
      kind: PickerKind.time,
      onPicked: (t) => set(_hbMinutes(t)),
    );
String _hbWeekday(int i, {bool short = false}) =>
    (short ? DateFormat.E() : DateFormat.EEEE()).format(DateTime(2024, 1, i));
String _hbSchedule(BuildContext c, Set<int> days) => days.length == 7
    ? c.l.hb_daily
    : (days.toList()..sort()).map((i) => _hbWeekday(i, short: true)).join(' · ');
Widget _hbIdentity(Plan p) => GlowIcon(
  glyph: p.custom
      ? GlowGlyph.routine
      : p.id == 'morning'
      ? GlowGlyph.sun
      : GlowGlyph.moon,
  tone: p.custom
      ? Tone.sage
      : p.id == 'morning'
      ? Tone.dawn
      : Tone.dusk,
);

List<String> _hbSkin(AppLocalizations l) => [
  l.template_oily,
  l.template_dry,
  l.template_combination,
  l.template_sensitive,
  l.template_normal,
  l.template_unsure,
];
List<String> _hbConcerns(AppLocalizations l) => [
  l.template_breakouts,
  l.template_dryness,
  l.template_oiliness,
  l.template_tone,
  l.template_redness,
  l.template_simple,
];
Widget skinChips(
  BuildContext c,
  String skin,
  Set<String> concerns,
  void Function(String, Set<String>) onChanged,
) {
  final l = c.l;
  return _hbStack([
    _hbHeading(c, l.onb_type),
    _hbWrap([
      for (final s in _hbSkin(l))
        GlowChip(label: s, selected: s == skin, onChanged: (_) => onChanged(s, {...concerns})),
    ]),
    const SizedBox(height: 4),
    _hbStack([_hbHeading(c, l.onb_concerns), _hbText(c, l.onb_skin_concern_hint)], gap: 4),
    _hbWrap([
      for (final s in _hbConcerns(l))
        GlowChip(
          label: s,
          selected: concerns.contains(s),
          onChanged: (v) {
            final next = {...concerns};
            if (!v) {
              next.remove(s);
            } else if (next.length < 2) {
              next.add(s);
            } else {
              toast(c, l.onb_skin_concern_hint);
              return;
            }
            onChanged(skin, next);
          },
        ),
    ]),
  ]);
}

int _hbTemplate(AppLocalizations l, String skin, Set<String> concerns) {
  if (skin == l.template_dry || skin == l.template_sensitive) return 2;
  if (skin == l.template_oily ||
      skin == l.template_combination ||
      concerns.contains(l.template_breakouts) ||
      concerns.contains(l.template_oiliness))
    return 1;
  return 0;
}

List<String> _hbNames(AppLocalizations l) => [
  l.template_basic,
  l.template_acne,
  l.template_gentle,
];
List<Plan> _hbPlans(BuildContext c, int which) {
  final l = c.l, w = ComponentStrings.of(c);
  return [
    for (final am in [true, false])
      Plan(
        id: am ? 'morning' : 'night',
        name: am ? w.morning : w.night,
        minute: am ? 450 : 1320,
        steps: [
          CareStep(
            id: 'wash',
            title: which == 2 ? l.template_gentle_cleanse : l.template_cleanse,
            type: 'Cleanser',
            icon: GlowGlyph.droplets,
            seconds: 60,
          ),
          if (!am)
            CareStep(
              id: 'care',
              title: l.template_treatment,
              type: 'Treatment',
              icon: GlowGlyph.dropper,
              tone: Tone.dusk,
            ),
          CareStep(
            id: 'water',
            title: [l.template_moisturize, l.template_light, l.template_rich][which],
            type: 'Moisturizer',
            icon: GlowGlyph.jar,
          ),
          if (am)
            CareStep(
              id: 'spf',
              title: l.template_sunscreen,
              type: 'Sunscreen',
              icon: GlowGlyph.sun,
              tone: Tone.dawn,
            ),
        ],
      ),
  ];
}

String _hbStepNames(Plan p) => p.steps.map((s) => s.title).join(' · ');
Widget _hbPreview(BuildContext c, List<Plan> plans, {bool times = false}) => _hbStack([
  for (final p in plans) ...[
    if (p != plans.first) const Divider(height: 1),
    Row(
      spacing: 12,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _hbIdentity(p),
        Expanded(
          child: _hbStack([
            Text(
              times ? c.l.today_time_join(p.name, clockText(c, p.minute)) : p.name,
              style: c.type.tabular(TypeRole.titleSmall),
            ),
            _hbText(c, _hbStepNames(p)),
            if (times && !p.remind) _hbText(c, c.l.today_reminders_off),
          ], gap: 4),
        ),
      ],
    ),
  ],
], gap: 16);
Widget _hbRadio<T>(List<Choice<T>> items, T? value, ValueChanged<T> change) => RadioGroup<T>(
  groupValue: value,
  onChanged: (v) {
    if (v != null) change(v);
  },
  child: _hbStack([for (final item in items) GlowRadio<T>(item: item)], gap: 8),
);
Widget _hbTemplates(BuildContext c, int index, ValueChanged<int> pick) => _hbStack([
  _hbRadio<int>([for (final (i, name) in _hbNames(c.l).indexed) Choice(i, name)], index, pick),
  _hbPreview(c, _hbPlans(c, index)),
  _hbText(c, c.l.onb_pending, role: TypeRole.caption),
]);

enum YearGate { invalid, adult, confirm, underage }

YearGate checkBirthYear(int year, int now) {
  if (year < 1900 || year > now) return YearGate.invalid;
  if (year <= now - 19) return YearGate.adult;
  return year == now - 18 ? YearGate.confirm : YearGate.underage;
}

class _Welcome extends StatefulWidget {
  const _Welcome({super.key, required this.path});
  final String path;
  @override
  State<_Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<_Welcome> {
  final year = TextEditingController(), focus = FocusNode();
  String? error;
  bool preview = false, alreadyDrawn = false, saving = false;
  int step = 1;
  late Log g;
  late _HabitDraft draft;
  late String skin;
  late Set<String> concerns;
  late int? choice;
  bool timing = false, denied = false;
  static const paths = ['/onboarding/welcome', '/skin', '/times', '/reminders', '/ready'];
  @override
  void initState() {
    super.initState();
    g = context.readLog;
    draft = _habits(g);
    step = paths.indexOf(widget.path) + 1;
    skin = g.skin;
    concerns = g.concerns.toSet();
    choice = draft.template;
    alreadyDrawn = draft.drawn;
    if (step == 1) draft.drawn = true;
    denied = g.permission == 'denied';
    focus.addListener(() {
      if (mounted && !focus.hasFocus && year.text.length < 4 && year.text.isNotEmpty)
        setState(() => error = context.l.onb_age_err_format);
    });
  }

  @override
  void dispose() {
    year.dispose();
    focus.dispose();
    super.dispose();
  }

  void go(int next) {
    if (!mounted || saving) return;
    final path = paths[next - 1];
    g.stage = path;
    if (next == 1) {
      g.adult = false;
      g.ageConfirmedAt = null;
      draft.challenge = false;
      year.clear();
    }
    g.refresh();
    context.go(path);
  }

  void answer(bool adult) {
    year.clear();
    draft.challenge = false;
    if (adult) {
      g.ageConfirmedAt = g.now;
      g.adult = true;
      go(2);
    } else {
      resetHabits(g);
      g.adult = false;
      g.ageConfirmedAt = null;
      g.skin = '';
      g.concerns.clear();
      g.permission = 'off';
      g.stage = paths.first;
      g.refresh();
      context.go('/under18');
    }
  }

  void validate() {
    if (year.text.length != 4 || !mounted) return;
    switch (checkBirthYear(int.parse(year.text), g.now.year)) {
      case YearGate.invalid:
        setState(() => error = context.l.onb_age_err_invalid);
      case YearGate.adult:
        answer(true);
      case YearGate.confirm:
        focus.unfocus();
        year.clear();
        draft.challenge = true;
        context.go('/age-confirm');
      case YearGate.underage:
        answer(false);
    }
  }

  void choose(int index) {
    final plans = _hbPlans(context, index);
    for (final old in draft.plans) {
      final item = plans.firstWhere((p) => p.id == old.id);
      item.minute = old.minute;
      item.remind = old.remind;
    }
    draft.plans = plans;
    draft.template = index;
    g.skin = skin;
    g.concerns = {...concerns};
    go(3);
  }

  Future<void> finish(String path) async {
    if (g.onboarded || saving || !g.adult || draft.plans.length != 2) return;
    saving = true;
    final ok = g.save(() {
      g.plans = draft.plans.map((p) => p.copy()).toList();
      if (!g.plans.any((p) => p.remind)) g.permission = 'off';
      g.replan();
      g.onboarded = true;
    });
    if (ok && g._store != null) await g.committed();
    if (!mounted) return;
    if (!ok) {
      setState(() {
        saving = false;
        error = context.l.common_save_error;
      });
      return;
    }
    context.go(path);
  }

  Future<void> pickTemplate(int current) async {
    var selected = current;
    final result = await sheet<int>(
      context,
      (b) => StatefulBuilder(
        builder: (c, update) => GlowSheet(
          title: c.l.hb_pick,
          child: _hbTemplates(c, selected, (i) => update(() => selected = i)),
          actions: [_hbButton(c.l.hb_use_template, () => Navigator.pop(c, selected))],
        ),
      ),
    );
    if (result != null && mounted) setState(() => choice = result);
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l, w = ComponentStrings.of(c);
    if (widget.path == '/under18') {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (ok, _) {
          if (!ok) go(1);
        },
        child: Scaffold(
          body: SafeArea(
            child: _hbCenter(
              SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: _hbStack([
                  const GlowIllustration(art: Art.closedDoor),
                  _hbHeading(c, l.onb_under18_title, TypeRole.headline),
                  Text(l.onb_under18_body),
                  _hbButton(l.onb_under18_close, () => SystemNavigator.pop()),
                  _hbButton(l.onb_wrong_year, () => go(1), ButtonVariant.text),
                ], gap: 16),
              ),
            ),
          ),
        ),
      );
    }
    if (widget.path == '/age-confirm') {
      if (!draft.challenge)
        return _hbPage(
          c,
          title: l.onb_age_label,
          children: [_hbButton(l.common_back, () => go(1))],
          root: true,
        );
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (ok, _) {
          if (!ok) go(1);
        },
        child: Scaffold(
          backgroundColor: c.ink.scrim,
          body: SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: GlowWindow.prose),
                child: GlowSheet(
                  title: l.onb_age_confirm_title,
                  child: Text(l.onb_age_confirm_body),
                  actions: [
                    _hbButton(
                      l.onb_age_confirm_yes,
                      () => answer(true),
                      ButtonVariant.secondary,
                    ),
                    _hbButton(
                      l.onb_age_confirm_no,
                      () => answer(false),
                      ButtonVariant.secondary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    if (step >= 3 && draft.plans.isEmpty)
      return _hbPage(
        c,
        title: l.onb_skin_title,
        root: true,
        children: [_hbButton(l.common_back, () => go(2))],
      );
    final current = choice ?? _hbTemplate(l, skin, concerns),
        ready = skin.isNotEmpty && concerns.isNotEmpty;
    final enabled = draft.plans.where((p) => p.remind);
    final allowed = _hbAllowed(g);
    final ask = step == 4 && enabled.isNotEmpty && !denied && !timing && !allowed;
    final titles = [
      l.onb_welcome_title,
      l.onb_skin_title,
      l.onb_times_title,
      timing
          ? l.rm_time
          : denied || enabled.isEmpty
          ? l.today_reminders_off
          : l.onb_rem_title,
      l.onb_ready_title,
    ];
    final primary = switch (step) {
      1 => _hbButton(l.common_continue, year.text.length == 4 ? validate : null),
      2 => _hbButton(l.common_continue, ready ? () => choose(current) : null),
      3 => _hbButton(l.common_continue, () => go(4)),
      4 =>
        ask
            ? _hbButton(l.onb_rem_allow, () async {
                final permission = await _hbNotification(c);
                if (!mounted || permission == null) return;
                final exact = Reminders.status(g)?.exact == true;
                setState(() {
                  denied = !permission;
                  timing = permission && !exact;
                  g.permission = !permission
                      ? 'denied'
                      : exact
                      ? 'exact'
                      : 'approximate';
                });
                if (permission && exact) go(5);
              })
            : timing
            ? _hbButton(l.rm_approx, () {
                g.permission = 'approximate';
                go(5);
              })
            : _hbButton(enabled.isEmpty ? l.onb_no_rem : l.common_continue, () => go(5)),
      _ => _hbButton(l.onb_ready_go, () => finish('/today')),
    };
    final secondary = switch (step) {
      2 => _hbButton(l.onb_skip, () {
        skin = '';
        concerns.clear();
        choose(0);
      }, ButtonVariant.text),
      4 when ask => _hbButton(
        l.common_not_now,
        () => setState(() {
          denied = true;
          g.permission = 'off';
        }),
        ButtonVariant.text,
      ),
      4 when timing => _hbButton(l.rm_alarm, () async {
        final result = await _hbExact(c);
        if (!mounted) return;
        g.permission = result;
        go(5);
      }, ButtonVariant.text),
      5 => _hbButton(l.onb_edit, () => finish('/routine'), ButtonVariant.text),
      _ => null,
    };
    final large = MediaQuery.textScalerOf(c).scale(16) > 22;
    final keyboard = MediaQuery.viewInsetsOf(c).bottom > 0;
    final header = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (step > 1)
          Flexible(child: _hbButton(l.common_back, () => go(step - 1), ButtonVariant.text))
        else
          Flexible(
            child: Row(
              children: [
                readyBrand(const BrandMark(use: MarkUse.splash, extent: 32)),
                const SizedBox(width: 8),
                Flexible(
                  child: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l.brand_name,
                        style: c.type[TypeRole.title].copyWith(color: c.ink.accent),
                      ),
                      if (kDebugMode && !large) _hbText(c, l.brand_dev, role: TypeRole.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
        Flexible(flex: 0, child: _hbText(c, l.onb_progress(step), role: TypeRole.label)),
      ],
    );
    final body = [
      if (step == 1 || step == 5)
        AnimatedSize(
          duration: c.motion.standard,
          child: DecorativeArc(
            moment: step == 1 ? ArcMoment.welcome : ArcMoment.ready,
            hasPlayed: step == 1 && alreadyDrawn,
          ),
        ),
      _hbHeading(c, titles[step - 1], step == 1 ? TypeRole.display : TypeRole.headline),
      if (step == 1) ...[
        _hbStack([
          _hbText(c, l.onb_welcome_body, role: TypeRole.body),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _hbButton(l.onb_privacy_link, () => showPrivacy(c), ButtonVariant.text),
          ),
        ], gap: 0),
        _hbStack([
          _hbHeading(c, l.onb_age_label),
          Semantics(
            label: l.onb_age_label,
            hint: l.onb_age_helper,
            child: TextField(
              controller: year,
              focusNode: focus,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              autocorrect: false,
              enableSuggestions: false,
              style: c.type.tabular(TypeRole.title),
              decoration: InputDecoration(
                hintText: l.onb_age_hint,
                contentPadding: const EdgeInsets.all(16),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(GlowRadius.m),
                  borderSide: BorderSide(color: c.ink.accent, width: 2),
                ),
              ),
              onChanged: (_) => setState(() => error = null),
              onSubmitted: (_) => validate(),
            ),
          ),
          if (error != null)
            Semantics(liveRegion: true, child: _hbText(c, error!, color: c.ink.error)),
          _hbText(c, l.onb_age_helper),
        ], gap: 8),
        Disclaimer(text: w.safetyDisclaimer, placement: DisclaimerUse.welcome),
        if (step == 1) _hbText(c, l.journal_test, role: TypeRole.caption),
      ],
      if (step == 2) ...[
        _hbText(c, l.onb_skin_body, role: TypeRole.body),
        skinChips(
          c,
          skin,
          concerns,
          (s, q) => setState(() {
            skin = s;
            concerns = q;
            choice = null;
          }),
        ),
        AnimatedSize(
          duration: c.motion.standard,
          child: ready
              ? GlowCard(
                  kind: CardKind.hero,
                  child: _hbStack([
                    _hbText(c, l.onb_starter),
                    _hbHeading(c, _hbNames(l)[current], TypeRole.title),
                    _hbText(
                      c,
                      _hbPlans(c, current)
                          .map(
                            (p) => l.hb_replace_diff(p.name, l.hb_step_count(p.steps.length)),
                          )
                          .join('\n'),
                    ),
                    GlowAccordion(
                      title: l.onb_preview,
                      expanded: preview,
                      onChanged: (v) => setState(() => preview = v),
                      child: _hbPreview(c, _hbPlans(c, current)),
                    ),
                    _hbButton(l.onb_choose, () => pickTemplate(current), ButtonVariant.text),
                    _hbText(c, l.onb_pending, role: TypeRole.caption),
                  ]),
                )
              : const SizedBox.shrink(),
        ),
      ],
      if (step == 3) ...[
        _hbText(c, l.onb_times_body, role: TypeRole.body),
        for (final p in draft.plans)
          GlowCard(
            kind: CardKind.inset,
            child: RoutineTimeRow(
              label: p.name,
              time: _hbTime(p.minute),
              enabled: p.remind,
              onTime: (t) {
                setState(() => p.minute = _hbMinutes(t));
                g.refresh();
              },
              onEnabled: (v) {
                setState(() => p.remind = v);
                g.refresh();
              },
            ),
          ),
        _hbText(c, l.onb_times_days),
      ],
      if (step == 4) ...[
        if (ask) ...[
          _hbText(
            c,
            l.onb_rem_chosen(enabled.map((p) => clockText(c, p.minute)).join(' · ')),
            role: TypeRole.body,
          ),
          GlowCard(
            kind: CardKind.inset,
            child: Row(
              spacing: 12,
              children: [
                const Icon(Icons.notifications_none_rounded),
                Expanded(
                  child: Text(enabled.last.id == 'night' ? l.onb_rem_night : l.onb_rem_morning),
                ),
              ],
            ),
          ),
        ] else if (timing) ...[
          Text(l.onb_rem_exact_body),
          GlowBanner(kind: BannerKind.info, text: l.rm_approx_warning),
        ] else if (denied || enabled.isEmpty)
          Text(l.onb_rem_denied)
        else
          _hbBadge(c, g.permission == 'exact' ? l.rm_exact : l.today_reminders_late),
        if (enabled.isNotEmpty && !denied) _hbText(c, l.rm_force),
      ],
      if (step == 5) ...[
        _hbPreview(c, draft.plans, times: true),
        _hbText(c, l.onb_ready_vault_note, role: TypeRole.body),
        if (error != null) GlowBanner(kind: BannerKind.error, text: error!),
      ],
    ];
    final gap = step == 1 ? 12.0 : 16.0;
    // GoRouter replaces a stage rather than stacking onboarding routes.
    // Only the active stage is mounted, with controls outside the fade.
    final content = TweenAnimationBuilder<double>(
      key: ValueKey((step, timing, denied)),
      tween: Tween(begin: step == 1 && !alreadyDrawn ? 1 : 0, end: 1),
      duration: c.motion.duration(180),
      curve: Curves.easeOut,
      child: _hbStack(body, gap: gap),
      builder: (_, t, child) => Opacity(opacity: t, child: child),
    );
    return PopScope(
      canPop: step == 1,
      onPopInvokedWithResult: (ok, _) {
        if (!ok && step > 1) go(step - 1);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: _hbCenter(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(16, keyboard ? 4 : 12, 16, 16),
                    child: _hbStack([
                      header,
                      content,
                      if (large && secondary != null) secondary,
                    ], gap: gap),
                  ),
                ),
                StickyActionBar(primary: primary, secondary: large ? null : secondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
