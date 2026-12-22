part of 'main.dart';

extension _DevSettings on Log {
  static final _view = Expando<_Preview>();
  _Preview get debug => _view[this] ??= _Preview();
  ThemeMode get debugTheme => debug.theme ?? appearanceTheme;
  bool get rtl => debug.rtl;
  MediaQueryData previewMedia(MediaQueryData m) => m.copyWith(
    boldText: debug.bold || m.boldText,
    textScaler: debug.scale == null ? m.textScaler : TextScaler.linear(debug.scale!),
  );
  String? get launchError => debug.error;
  set launchError(String? s) => debug.error = s;
}

class _Preview {
  bool rtl = false, bold = false, pseudo = false, ceremonies = true;
  double? scale;
  ThemeMode? theme;
  String? error;
}

Log sampleLog() => Log(at: DateTime(2026, 12, 16, 9, 15), secureWindow: true)..loadSample();

extension _Sample on Log {
  void loadSample() {
    if (!kDebugMode) return;
    _fixed = DateTime(2026, 12, 16, 9, 15);
    adult = onboarded = true;
    permission = 'exact';
    plans = [
      for (final morning in [true, false])
        Plan(
          id: morning ? 'morning' : 'night',
          name: morning ? 'Morning' : 'Night',
          minute: morning ? 450 : 1320,
          steps: [
            CareStep(
              id: 'wash',
              title: 'Cleanse',
              type: 'Cleanser',
              icon: GlowGlyph.droplets,
              seconds: 60,
            ),
            CareStep(
              id: 'water',
              title: 'Moisturize',
              type: 'Moisturizer',
              icon: GlowGlyph.jar,
            ),
            if (morning)
              CareStep(
                id: 'spf',
                title: 'Apply sunscreen',
                type: 'Sunscreen',
                icon: GlowGlyph.sun,
                tone: Tone.dawn,
              )
            else
              CareStep(
                id: 'care',
                title: 'Night care',
                type: 'Treatment',
                icon: GlowGlyph.moon,
                tone: Tone.dusk,
                tag: 'Retinoid',
              ),
          ],
        ),
    ];
    for (int i = 16; i > 0; i--) {
      final d = dayOffset(today, -i);
      history[d] = [for (final p in plans) snapshot(p, d)..started = true];
      for (final o in history[d]!) {
        for (final s in o.steps) {
          s.outcome = Outcome.done;
        }
      }
      if (i == 13 || i == 16) {
        history[d]!.first.steps.first
          ..outcome = Outcome.skipped
          ..reason = 'No time';
      }
      if (i != 5)
        checks[d] = Checkin(
          rating: [4, 3, 4, 3, 5, 3, 3][i % 7],
          count: i % 5 == 0 ? null : i % 3,
        );
    }
    replan();
    occurrences.first.started = true;
    for (final s in occurrences.first.steps.take(2)) {
      s.outcome = Outcome.done;
    }
    refresh();
  }
}

void configurePreview(
  Log g, {
  bool dark = false,
  bool bold = false,
  bool rtl = false,
  bool expanded = false,
  double scale = 1,
}) {
  if (!kDebugMode) return;
  g.debug
    ..theme = dark ? ThemeMode.dark : ThemeMode.light
    ..bold = bold
    ..rtl = rtl
    ..pseudo = expanded
    ..scale = scale;
}

const _journeys = <String, String>{
  'S1 · First routine': '/today',
  'S2 · Morning in progress': '/today',
  'S3 · All done': '/today',
  'S4 · Unscheduled': '/today',
  'S5a · Reminder passed': '/today',
  'S5b · Welcome back': '/today',
  'S6 · Pause active': '/today',
  'Q1 · Pause, late reminders and rating': '/today',
  'Q2 · Clustered times': '/today',
  'Q2 · Long names': '/today',
  'Q3 · Freeze available': '/today',
  'Q4 · Adjacent flags': '/today',
  'Q5 · Locked Vault': '/vault',
  'Q5 · Delayed retry': '/vault',
  'Q5 · Storage unavailable': '/vault',
  'Q6 · Compare eligible': '/vault',
  'Q7 · Worked week': '/reports',
  'Q7 · Insufficient data': '/reports',
  'Test reminder failed': '/more/reminder-status',
  'Denied reminders': '/more/reminders',
  'Fail next save': '/today',
  'In-progress session': '/session',
  'Notification · current': '/session',
  'Notification · stale': '/session/expired?generation=0',
  'Launch · error': '/launch',
  'Launch · storage full': '/launch',
  'Launch · migration': '/launch',
  'Routine editor': '/routine/morning',
  'More': '/more',
};
String applyScenario(Log g, String scenario) {
  if (!kDebugMode) return '/launch';
  g.launchError = null;
  final all = g.occurrences;
  final morning = all.first;
  final previous = g.yesterday;
  final item = _journeys[scenario] ?? '/today';
  void pending() {
    for (final o in all) {
      o.started = false;
      for (final s in o.steps) {
        s.outcome = Outcome.pending;
      }
    }
  }

  if (scenario.startsWith('S1')) {
    pending();
    g.history = {g.today: all};
    g.checks.clear();
  } else if (scenario.startsWith('S3')) {
    for (final o in all) {
      o.started = true;
      for (final s in o.steps) {
        s.outcome = Outcome.done;
      }
    }
  } else if (scenario.startsWith('S4')) {
    g.history[g.today] = [];
  } else if (scenario.startsWith('S5')) {
    pending();
    if (scenario.startsWith('S5b')) {
      for (final d in [previous, dayOffset(previous, -1)]) {
        for (final o in g.history[d]!) {
          for (final s in o.steps) {
            s.outcome = Outcome.missed;
          }
        }
      }
    }
  } else if (scenario.startsWith('S6') || scenario.startsWith('Q1')) {
    g.pause(7);
    if (scenario.startsWith('Q1')) {
      g.permission = 'approximate';
      g.checks[g.today] = Checkin(rating: 4);
    }
  } else if (scenario.contains('Clustered')) {
    g.plans = [
      for (int i = 0; i < 7; i++)
        morning.plan.copy()
          ..id = 'c$i'
          ..custom = true
          ..name = 'Routine ${i + 1}'
          ..minute = [0, 450, 450, 455, 555, 1300, 1420][i],
    ];
    g.history[g.today] = [];
    g.replan();
  } else if (scenario.contains('Long names')) {
    morning.plan
      ..custom = true
      ..name = 'A very long morning routine name for a small screen';
  } else if (scenario.startsWith('Q3')) {
    g.history[previous]!.first.steps.first.outcome = Outcome.missed;
  } else if (scenario.startsWith('Q4')) {
    g.checks[previous] = Checkin(irritated: true);
    g.checks[g.today] = Checkin(irritated: true);
  } else if (scenario.startsWith('Q5') || scenario.startsWith('Q6')) {
    vaultDemo(
      g,
      lockedOut: scenario.contains('Delayed'),
      storageError: scenario.contains('Storage'),
    );
  } else if (scenario.contains('Insufficient')) {
    g.checks = {};
    g.history = {g.today: all};
  } else if (scenario.contains('Worked week')) {
    final start = dayOffset(weekOf(g.today, g.weekStart), -7);
    for (int i = 0; i < 7; i++) {
      final d = dayOffset(start, i);
      final plan = morning.plan.copy()
        ..steps = morning.steps.take(2).map((s) => s.copy()).toList();
      final o = g.snapshot(plan, d)..started = true;
      o.steps[0].outcome = Outcome.done;
      o.steps[1].outcome = i == 6
          ? Outcome.excused
          : i >= 4
          ? Outcome.skipped
          : Outcome.done;
      g.history[d] = [o];
      g.checks[d] = Checkin(rating: [4, 3, 4, 3, 3, 4, null][i], count: i < 4 ? i : null);
      g.checks[dayOffset(d, -7)] = Checkin(rating: [4, 3, 4, 3, 4, 3, 3][i], count: i % 2);
    }
    return '/reports/weekly/${DateFormat('yyyy-MM-dd').format(start)}';
  } else if (scenario.startsWith('Test')) {
    g.testFailed = true;
  } else if (scenario.startsWith('Denied')) {
    g.permission = 'denied';
  } else if (scenario.startsWith('Fail')) {
    g.failNext = true;
  } else if (scenario.startsWith('Launch')) {
    g.launchError = scenario.endsWith('migration')
        ? 'migration'
        : scenario.endsWith('full')
        ? 'storage'
        : 'error';
  }
  if (item == '/session') return '/session/${morning.id}?generation=${morning.plan.revision}';
  return item;
}

class DesignGalleryPage extends StatefulWidget {
  const DesignGalleryPage({super.key});
  @override
  State<DesignGalleryPage> createState() => _GalleryState();
}

class _GalleryState extends State<DesignGalleryPage> {
  String search = '';
  final lease = _GalleryLease();
  final input = TextEditingController();
  final focus = FocusNode();
  bool locked = false;
  String? choice;
  double? viewport;
  @override
  void dispose() {
    lease.revoke();
    lease.dispose();
    input.dispose();
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final g = c.log;
    final d = g.debug;
    final width = MediaQuery.sizeOf(c).width;
    final wide = width >= 840;
    final list = _catalog(c, lease, input, focus, math.min(viewport ?? 360, width - 32));
    final labels = [
      ..._journeys.keys,
      ...list.keys,
    ].where((s) => s.toLowerCase().contains(search.toLowerCase()));
    void toggle(VoidCallback change) => g.change(change);
    Widget option(String label, bool selected, VoidCallback change) =>
        GlowChip(label: label, selected: selected, onChanged: (_) => toggle(change));
    void open(String name) {
      if (!_journeys.containsKey(name)) {
        setState(() => choice = name);
        return;
      }
      vaultEnterPreview();
      final copy = sampleLog()..secureWindow = g.secureWindow;
      copy.debug
        ..theme = d.theme
        ..rtl = d.rtl
        ..scale = d.scale
        ..bold = d.bold
        ..pseudo = d.pseudo
        ..ceremonies = d.ceremonies;
      copy.reduce = g.reduce;
      final route = applyScenario(copy, name);
      Navigator.of(c, rootNavigator: true)
          .push(
            MaterialPageRoute<void>(
              builder: (panel) => Scaffold(
                body: SafeArea(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: c.l.common_close,
                            onPressed: () => Navigator.of(panel).pop(),
                            icon: const Icon(Icons.close_rounded),
                          ),
                          Expanded(child: Text(name, style: c.type[TypeRole.label])),
                          if (name.startsWith('Q5') || name.startsWith('Q6'))
                            IconButton(
                              tooltip: 'Fixture sign-in',
                              icon: const Icon(Icons.key_outlined),
                              onPressed: () => showDialog<void>(
                                context: panel,
                                builder: (b) => AlertDialog(
                                  title: const Text('Synthetic Vault only'),
                                  content: const Text(
                                    'Use the disposable sample PIN 482716. Do not enter personal details.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(b),
                                      child: Text(c.l.common_close),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: viewport ?? double.infinity),
                            child: GlowApp(fixture: copy, initial: route),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
          .whenComplete(() {
            vaultExitPreview();
            copy.dispose();
          });
    }

    final contents = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Synthetic fixtures only. Component examples are read-only.',
          style: c.type[TypeRole.bodySmall],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final v in ThemeMode.values) option(v.name, d.theme == v, () => d.theme = v),
            for (final v in [1.0, 1.3, 1.5, 2.0])
              option('$v×', d.scale == v, () => d.scale = d.scale == v ? null : v),
            option('RTL', d.rtl, () => d.rtl = !d.rtl),
            option('Bold', d.bold, () => d.bold = !d.bold),
            option('en-XA +40%', d.pseudo, () => d.pseudo = !d.pseudo),
            option('Reduce motion', g.reduce, () => g.reduce = !g.reduce),
            option('Ceremonies', d.ceremonies, () => d.ceremonies = !d.ceremonies),
            for (final v in [320.0, 360.0, 412.0, 600.0, 840.0])
              option(
                '${v.toInt()} dp',
                viewport == v,
                () => viewport = viewport == v ? null : v,
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          decoration: const InputDecoration(
            hintText: 'Search journeys or components',
            prefixIcon: Icon(Icons.search_rounded),
          ),
          onChanged: (v) => setState(() => search = v),
        ),
        const SizedBox(height: 16),
        if (labels.isEmpty) const Text('No matches'),
        for (final s in labels)
          GlowRow(
            title: s,
            leading: _journeys.containsKey(s) ? GlowGlyph.today : null,
            onTap: () => open(s),
          ),
      ],
    );
    final name = choice;
    final view = name == null
        ? Center(child: Text(c.l.g_debug, style: c.type[TypeRole.title]))
        : Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Return to cases',
                    onPressed: () => setState(() => choice = null),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Expanded(child: Text(name, style: c.type[TypeRole.titleSmall])),
                  IconButton(
                    tooltip: 'Toggle secure placeholder',
                    onPressed: () => setState(() => locked = !locked),
                    icon: Icon(locked ? Icons.lock_outline : Icons.lock_open_rounded),
                  ),
                ],
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: viewport ?? 560),
                    child: LayoutBuilder(
                      builder: (p, b) {
                        final built = _catalog(p, lease, input, focus, b.maxWidth)[name];
                        if (built == null) return const Text('Unknown fixture');
                        const bounded = {
                          'AdaptiveScaffold',
                          'OnboardingFrame',
                          'GlowRail',
                          'PhotoStageScaffold',
                          'CompareDivider',
                          'PrivacyCover',
                        };
                        final preview = bounded.contains(name)
                            ? built
                            : SingleChildScrollView(child: built);
                        return AbsorbPointer(
                          child: locked || !g.secureWindow
                              ? const PrivacyCover(visible: true, child: SizedBox())
                              : SecureSurface(
                                  lease: lease,
                                  fallback: const SizedBox(),
                                  builder: (_) =>
                                      KeyedSubtree(key: ValueKey(name), child: preview),
                                ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          );
    return Scaffold(
      appBar: AppBar(title: Text(c.l.g_debug)),
      body: SafeArea(
        child: wide
            ? Row(
                children: [
                  Expanded(child: contents),
                  Expanded(child: view),
                ],
              )
            : name == null
            ? contents
            : view,
      ),
    );
  }
}
