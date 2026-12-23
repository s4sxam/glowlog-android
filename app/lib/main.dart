import 'dart:async';
import 'dart:convert';

import 'data/journal.dart';
import 'data/updates.dart';
import 'data/core_api.g.dart';
import 'reminder_api.g.dart';

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:glowlog_components/design_system.dart';

import 'l10n/app_localizations.dart';
import 'expanded_english.dart';

part 'common.dart';
part 'first_theme.dart';
part 'updates.dart';
part 'model.dart';
part 'journal_model.dart';
part 'reminders.dart';
part 'insights.dart';
part 'today.dart';
part 'gallery.dart';
part 'gallery_components.dart';
part 'art.dart';
part 'habits.dart';
part 'habits_editor.dart';
part 'habits_reminders.dart';
part 'habits_session.dart';
part 'motion.dart';
part 'progress.dart';
part 'vault.dart';
part 'vault_media.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: GlowApp()));
}

final logProvider = Provider<Log>((ref) {
  final model = Log();
  ref.onDispose(model.dispose);
  return model;
});

class _Session extends InheritedNotifier<Log> {
  const _Session({required Log model, required super.child})
    : super(notifier: model);
}

final _expandedEnglish = ExpandedEnglish();

extension GlowHost on BuildContext {
  AppLocalizations get l => kDebugMode && readLog.debug.pseudo
      ? _expandedEnglish
      : AppLocalizations.of(this);
  Log get log => dependOnInheritedWidgetOfExactType<_Session>()!.notifier!;
  Log get readLog => getInheritedWidgetOfExactType<_Session>()!.notifier!;
}

class GlowApp extends ConsumerStatefulWidget {
  const GlowApp({
    super.key,
    this.initial = '/launch',
    this.fixture,
    this.releaseFeed,
    this.media,
    this.direction,
  });
  final String initial;
  final Log? fixture;
  final ReleaseFeed? releaseFeed;
  final MediaQueryData? media;
  final TextDirection? direction;
  @override
  ConsumerState<GlowApp> createState() => _GlowAppState();
}

class _GlowAppState extends ConsumerState<GlowApp> with WidgetsBindingObserver {
  late final Log g;
  late final GoRouter router;
  late final _AppPrompts prompts;
  static const _clockEvents = MethodChannel('dev.quietlight.glowlog/clock');
  bool _foreground = true;
  bool _brandPending = false;
  Timer? ticker;
  @override
  void initState() {
    super.initState();
    g = widget.fixture ?? ref.read(logProvider);
    _brandPending = widget.initial == '/launch';
    router = _router(g, widget.initial);
    prompts = _AppPrompts(
      this,
      widget.releaseFeed ?? (widget.fixture == null ? ReleaseFeed() : null),
    );
    router.routerDelegate.addListener(prompts.schedule);
    WidgetsBinding.instance.addObserver(this);
    if (widget.fixture == null) {
      unawaited(prompts.readInstalledVersion());
      _clockEvents.setMethodCallHandler((call) async {
        if (call.method == 'changed' &&
            _foreground &&
            !g.opening &&
            g._store != null) {
          await _resume();
        }
      });
      g.reopen = _open;
      unawaited(_open());
    }
  }

  Future<void> _open() async {
    if (g.opening) return;
    g.opening = true;
    g.launchError = null;
    if (router.routeInformationProvider.value.uri.path == '/launch')
      g._publish();
    JournalStore? store;
    var stage = OpenStage.lease;
    try {
      final opened = await JournalDatabase.open();
      store = opened.store;
      if (!mounted) {
        await store.close();
        return;
      }
      stage = OpenStage.window;
      g.secureWindow = await external(HostAction.secure);
      stage = OpenStage.history;
      await g.attach(store, zone: opened.zone);
    } catch (error) {
      g._store = null;
      g._saved = null;
      g.savingFailed = false;
      await store?.close();
      if (mounted) {
        g.launchError =
            (error is JournalOpenFailure
                    ? error
                    : JournalOpenFailure(stage, error))
                .code;
        g.opening = false;
        g._publish();
      }
      return;
    }
    if (!mounted) return;
    g.opening = false;
    g._publish();
    router.go(
      !g.adult
          ? '/onboarding/welcome'
          : g.onboarded
          ? '/today'
          : g.stage,
    );
    _scheduleMinute();
    unawaited(vaultRefresh(g));
    await Reminders.start(g, (route) {
      if (!mounted || !g.onboarded) return;
      if (route.startsWith('/session/')) {
        final id = Uri.parse(route).pathSegments.last;
        final item = g.find(id);
        if (item == null || item.closed) return;
        if (!item.started) g.change(() => item.started = true);
        if (router.routeInformationProvider.value.uri.path != '/session/$id') {
          router.push(route);
        }
      } else {
        router.go(route);
      }
    });
  }

  Future<void> _resume() async {
    try {
      g.currentZone = await CoreHost().zone();
    } on PlatformException {
      // Retain the last native zone. Civil dates are always local.
    }
    if (!mounted || !_foreground || g._store == null) return;
    g.tick(snap: true);
    _scheduleMinute();
    unawaited(vaultRefresh(g));
    await Reminders.resume(g);
  }

  void _scheduleMinute() {
    ticker?.cancel();
    if (!_foreground) return;
    final now = g.now;
    final delay = Duration(
      milliseconds: 60000 - now.second * 1000 - now.millisecond,
    );
    ticker = Timer(delay, () {
      g.tick(minuteOnly: true);
      _scheduleMinute();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (state != AppLifecycleState.resumed) {
      prompts.suspend();
      vaultLock();
      ticker?.cancel();
    } else {
      prompts.schedule();
      if (widget.fixture == null) {
        if (!g.opening && g._store != null) unawaited(_resume());
      } else {
        g.tick(snap: true);
      }
    }
  }

  @override
  void dispose() {
    ticker?.cancel();
    router.routerDelegate.removeListener(prompts.schedule);
    prompts.suspend();
    if (widget.fixture == null) _clockEvents.setMethodCallHandler(null);
    WidgetsBinding.instance.removeObserver(this);
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Session(
    model: g,
    child: ListenableBuilder(
      listenable: g,
      builder: (c, _) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        routerConfig: router,
        theme: GlowTheme.light,
        darkTheme: GlowTheme.dark,
        themeMode: kDebugMode ? g.debugTheme : g.appearanceTheme,
        themeAnimationDuration:
            g.reduce ||
                (widget.media?.disableAnimations ??
                    MediaQuery.disableAnimationsOf(c)) ||
                (widget.media?.accessibleNavigation ??
                    MediaQuery.accessibleNavigationOf(c))
            ? Duration.zero
            : const Duration(milliseconds: 180),
        themeAnimationCurve: Curves.easeOutCubic,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...ComponentStrings.localizationsDelegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        onGenerateTitle: (c) => c.l.brand_name,
        builder: (c, n) {
          final l = c.l;
          var media = widget.media ?? MediaQuery.of(c);
          if (kDebugMode) media = g.previewMedia(media);
          g.systemReduced =
              media.disableAnimations || media.accessibleNavigation;
          final reduced = g.systemReduced || g.reduce;
          final dark =
              ThemeData.estimateBrightnessForColor(c.ink.bg) == Brightness.dark;
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value:
                (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
                    .copyWith(
                      statusBarColor: Colors.transparent,
                      systemNavigationBarColor: Colors.transparent,
                      systemNavigationBarIconBrightness: dark
                          ? Brightness.light
                          : Brightness.dark,
                    ),
            child: MediaQuery(
              data: media.copyWith(disableAnimations: reduced),
              child: Directionality(
                textDirection:
                    widget.direction ??
                    (kDebugMode && g.rtl
                        ? TextDirection.rtl
                        : Directionality.of(c)),
                child: MotionScope(
                  motion: GlowMotion(
                    reduce: reduced,
                    ceremoniesEnabled: !kDebugMode || g.debug.ceremonies,
                  ),
                  child: ControlBindings(
                    draw: drawGlyph,
                    pending: (_) => l.common_saving,
                    ratingLabel: l.rate_label,
                    question: l.today_rating_prompt,
                    number: (n) =>
                        NumberFormat.decimalPattern(l.localeName).format(n),
                    counter: (n, max) => l.common_count(max, n),
                    increase: l.common_increase,
                    decrease: l.common_decrease,
                    safety: l.today_irritated,
                    shortSafety: l.today_irritated_short,
                    stateWord: (v) => v ? l.common_on : l.common_off,
                    none: l.common_none,
                    beginCount: l.rate_breakouts_cta,
                    breakouts: l.rate_count,
                    child: ReportTitles(
                      label: (s) => s == ReportSection.progress
                          ? l.g_progress
                          : l.g_details,
                      child: PickerHost(
                        time: (c, t) =>
                            showTimePicker(context: c, initialTime: t),
                        date: (c, d, lo, hi) => showDatePicker(
                          context: c,
                          initialDate: d,
                          firstDate: lo ?? DateTime(1900),
                          lastDate: hi ?? g.today,
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ExcludeSemantics(
                              excluding: g.savingFailed,
                              child: IgnorePointer(
                                ignoring: g.savingFailed,
                                child: n!,
                              ),
                            ),
                            if (g.savingFailed && !g.opening)
                              Navigator(
                                onGenerateRoute: (_) => MaterialPageRoute<void>(
                                  builder: (retryContext) => PopScope(
                                    canPop: false,
                                    child: Scaffold(
                                      body: SafeArea(
                                        child: Center(
                                          child: SingleChildScrollView(
                                            padding: const EdgeInsets.all(24),
                                            child: ConstrainedBox(
                                              constraints: const BoxConstraints(
                                                maxWidth: 480,
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                spacing: 20,
                                                children: [
                                                  const GlowIllustration(
                                                    art: Art.pausedLeaf,
                                                  ),
                                                  Semantics(
                                                    liveRegion: true,
                                                    child: Text(
                                                      l.journal_retry,
                                                    ),
                                                  ),
                                                  GlowButton(
                                                    variant:
                                                        ButtonVariant.primary,
                                                    label: l.common_retry,
                                                    onPressed: g.retrySave,
                                                  ),
                                                  if (g.adult)
                                                    SafetyAction(
                                                      onPressed: () =>
                                                          showSafety(
                                                            retryContext,
                                                          ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

GoRouter _router(Log g, String initial) {
  const onboarding = [
    '/onboarding/welcome',
    '/age-confirm',
    '/under18',
    '/skin',
    '/times',
    '/reminders',
    '/ready',
  ];
  GoRoute route(
    String path,
    GoRouterWidgetBuilder builder, {
    List<RouteBase> routes = const [],
    bool root = false,
  }) => GoRoute(
    path: path,
    routes: routes,
    pageBuilder: (c, s) {
      final child = builder(c, s);
      if (root ||
          onboarding.contains(path) ||
          path.startsWith('/vault') ||
          path == '/launch' ||
          path == 'vault' ||
          path == 'recovery')
        return NoTransitionPage(key: s.pageKey, child: child);
      return CustomTransitionPage<void>(
        key: s.pageKey,
        child: child,
        transitionDuration: c.motion.emphasized,
        reverseTransitionDuration: c.motion.fast,
        transitionsBuilder: (c, a, b, w) {
          if (c.motion.reduce) return w;
          final p = GlowMotion.cEnter.transform(a.value);
          final sign = Directionality.of(c) == TextDirection.ltr ? 1 : -1;
          return Opacity(
            opacity: p,
            child: Transform.translate(
              offset: Offset(sign * ((1 - p) * 24 - b.value * 8), 0),
              child: w,
            ),
          );
        },
      );
    },
  );
  return GoRouter(
    initialLocation: initial,
    overridePlatformDefaultLocation: true,
    redirect: (c, s) {
      final p = s.uri.path;
      if (g.opening || g.launchError != null)
        return p == '/launch' ? null : '/launch';
      if (p == '/launch') return null;
      if (!g.adult && !onboarding.take(3).contains(p))
        return '/onboarding/welcome';
      if (!g.onboarded && !onboarding.contains(p)) return g.stage;
      if (g.onboarded && onboarding.contains(p)) return '/today';
      if (p.startsWith('/session/')) {
        final item = g.find(s.pathParameters['occurrenceId'] ?? '');
        final gen = s.uri.queryParameters['generation'];
        if (item == null ||
            gen != null && int.tryParse(gen) != item.plan.revision) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (c.mounted) toast(c, c.l.today_stale);
          });
          return '/today';
        }
      }
      return null;
    },
    errorBuilder: (c, s) => const _Launch(),
    routes: [
      route('/launch', (c, s) => const _Launch()),
      for (final p in onboarding) route(p, habitsPage),
      if (kDebugMode)
        route('/debug/gallery', (c, s) => const DesignGalleryPage()),
      StatefulShellRoute(
        navigatorContainerBuilder: (c, s, branches) =>
            _BranchViews(active: s.currentIndex, branches: branches),
        builder: (c, s, shell) => _Shell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              route('/today', (c, s) => const TodayScreen(), root: true),
            ],
          ),
          StatefulShellBranch(
            routes: [
              route(
                '/routine',
                habitsPage,
                root: true,
                routes: [
                  route('templates', habitsPage),
                  route(
                    'products',
                    progressPage,
                    routes: [route('new', progressPage)],
                  ),
                  route(
                    ':id',
                    habitsPage,
                    routes: [route('step/:stepId', habitsPage)],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(routes: [route('/vault', vaultPage, root: true)]),
          StatefulShellBranch(
            routes: [
              route(
                '/reports',
                progressPage,
                root: true,
                routes: [
                  route('weekly/:periodStart', progressPage),
                  route('history', progressPage),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              route(
                '/more',
                progressPage,
                root: true,
                routes: [
                  for (final p in [
                    'skin',
                    'privacy',
                    'appearance',
                    'language',
                    'data',
                    'diagnostics',
                    'about',
                  ])
                    route(p, progressPage),
                  for (final p in ['vault', 'recovery']) route(p, vaultPage),
                  for (final p in ['reminders', 'reminder-status'])
                    route(p, habitsPage),
                ],
              ),
            ],
          ),
        ],
      ),
      route('/session/:occurrenceId', habitsPage),
      for (final p in [
        'setup/:stage',
        'camera/:angle',
        'photo/:photoId',
        'compare',
        'import',
        'export/:photoId',
      ])
        route('/vault/$p', vaultPage),
    ],
  );
}

class _Shell extends StatefulWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;
  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  @override
  Widget build(BuildContext c) {
    final shell = widget.shell;
    final index = shell.currentIndex;
    final rail = MediaQuery.sizeOf(c).width >= GlowWindow.medium;
    c.log;
    void select(int i) {
      if (i == index) {
        final key = shell.route.branches[index].navigatorKey;
        final nav = key.currentState;
        ScrollPosition? vertical;
        void search(Element e) {
          if (e.widget is Offstage && (e.widget as Offstage).offstage) return;
          if (e is StatefulElement && e.state is ScrollableState) {
            final pos = (e.state as ScrollableState).position;
            if (pos.axis == Axis.vertical && pos.hasPixels && pos.pixels > 0)
              vertical = pos;
          }
          if (vertical == null) e.visitChildren(search);
        }

        key.currentContext?.visitChildElements(search);
        if (vertical != null) {
          if (c.motion.reduce) {
            vertical!.jumpTo(0);
          } else {
            vertical!.animateTo(
              0,
              duration: c.motion.standard,
              curve: GlowMotion.cStandard,
            );
          }
          return;
        }
        if (nav != null && nav.canPop()) {
          nav.maybePop();
          return;
        }
        shell.goBranch(i, initialLocation: true);
        return;
      }
      vaultLock();
      shell.goBranch(i);
    }

    final locked = !vaultUnlocked;
    return Scaffold(
      bottomNavigationBar: rail
          ? null
          : ColoredBox(
              color: c.ink.surface,
              child: SafeArea(
                top: false,
                child: GlowNavBar(
                  index: index,
                  vaultLocked: locked,
                  onSelect: select,
                ),
              ),
            ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (rail)
            SafeArea(
              right: false,
              child: GlowRail(
                index: index,
                vaultLocked: locked,
                onSelect: select,
              ),
            ),
          Expanded(child: shell),
        ],
      ),
    );
  }
}

/// The first ready route consumes this once, even if motion was disabled.
Widget readyBrand(Widget child) => _ReadyBrand(child);

class _ReadyBrand extends StatefulWidget {
  const _ReadyBrand(this.child);
  final Widget child;
  @override
  State<_ReadyBrand> createState() => _ReadyBrandState();
}

class _ReadyBrandState extends State<_ReadyBrand> {
  late bool play;
  @override
  void initState() {
    super.initState();
    final app = context.findAncestorStateOfType<_GlowAppState>();
    play = app?._brandPending ?? false;
    app?._brandPending = false;
    app?.prompts.schedule();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.motion.reduce) play = false;
  }

  @override
  Widget build(BuildContext c) {
    if (!play) return widget.child;
    return TweenAnimationBuilder<double>(
      key: const ValueKey('cold-brand'),
      duration: c.motion.duration(220),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0, end: 1),
      child: widget.child,
      builder: (_, t, child) => Opacity(
        opacity: .92 + .08 * t,
        child: Transform.scale(scale: .96 + .04 * t, child: child),
      ),
    );
  }
}

class _Launch extends StatefulWidget {
  const _Launch();
  @override
  State<_Launch> createState() => _LaunchState();
}

class _LaunchState extends State<_Launch> {
  Timer? _progress;
  bool _slow = false;

  @override
  void dispose() {
    _progress?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _progress = Timer(
      const Duration(milliseconds: 500),
      () => setState(() => _slow = true),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _open();
    });
  }

  void _open() {
    final g = context.readLog;
    if (g.opening || g.launchError != null) return;
    context.go(
      !g.adult
          ? '/onboarding/welcome'
          : g.onboarded
          ? '/today'
          : g.stage,
    );
  }

  @override
  Widget build(BuildContext c) {
    final g = c.log, l = c.l;
    if (g.launchError == null)
      return Scaffold(
        body: SafeArea(
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Center(child: BrandMark(use: MarkUse.splash, extent: 288)),
              if (_slow)
                Align(
                  alignment: const Alignment(0, .78),
                  child: FractionallySizedBox(
                    widthFactor: .64,
                    child: DelayedPlaceholder(
                      kind: PlaceholderKind.migration,
                      elapsed: const Duration(milliseconds: 500),
                      status: l.launch_opening,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    final migrating = g.launchError == 'migration';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 16,
                children: [
                  const GlowIllustration(art: Art.pausedLeaf),
                  Text(
                    migrating ? l.launch_update : l.launch_error,
                    style: c.type[TypeRole.headline],
                  ),
                  if (migrating)
                    LinearProgressIndicator(value: c.motion.reduce ? 0 : null)
                  else
                    Text(
                      g.launchError == 'storage'
                          ? l.launch_storage
                          : l.launch_recovery,
                    ),
                  if (!kDebugMode)
                    GlowButton(
                      variant: ButtonVariant.secondary,
                      label: l.common_close,
                      onPressed: () => SystemNavigator.pop(),
                    ),
                  if (!migrating)
                    GlowButton(
                      variant: ButtonVariant.primary,
                      label: l.common_retry,
                      onPressed: () {
                        if (g.reopen != null) {
                          unawaited(g.reopen!());
                        } else {
                          g.launchError = null;
                          _open();
                        }
                      },
                    ),
                  if (!migrating)
                    GlowButton(
                      variant: ButtonVariant.text,
                      label: l.launch_diagnostics,
                      onPressed: () => sheet<void>(
                        c,
                        (b) => GlowSheet(
                          title: l.pref_diagnostics,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 16,
                            children: [
                              Text(_deviceLabel(g, l)),
                              Text(
                                l.pref_diag_errors,
                                style: c.type[TypeRole.titleSmall],
                              ),
                              SelectableText(
                                g.launchError == 'storage'
                                    ? 'START_STORAGE'
                                    : g.launchError?.startsWith('START_') ==
                                          true
                                    ? g.launchError!
                                    : 'START_OPEN',
                              ),
                              Text(l.pref_diag_intro),
                            ],
                          ),
                          actions: [
                            GlowButton(
                              variant: ButtonVariant.secondary,
                              label: l.common_close,
                              onPressed: () => Navigator.pop(b),
                            ),
                          ],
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
}

class _BranchViews extends StatefulWidget {
  const _BranchViews({required this.active, required this.branches});
  final int active;
  final List<Widget> branches;
  @override
  State<_BranchViews> createState() => _BranchViewsState();
}

class _BranchViewsState extends State<_BranchViews>
    with SingleTickerProviderStateMixin {
  late final AnimationController fade = AnimationController(
    vsync: this,
    value: 1,
  );
  int? previous;
  @override
  void didUpdateWidget(_BranchViews old) {
    super.didUpdateWidget(old);
    if (widget.active == old.active) return;
    final protected = [widget.active, old.active].any((i) => i == 2 || i == 3);
    if (protected || context.motion.reduce) {
      previous = null;
      fade.value = 1;
      return;
    }
    previous = old.active;
    fade.duration = context.motion.fast;
    fade.forward(from: 0);
  }

  @override
  void dispose() {
    fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => AnimatedBuilder(
    animation: fade,
    builder: (c, child) => Stack(
      fit: StackFit.expand,
      children: [
        for (final (i, branch) in widget.branches.indexed)
          Offstage(
            offstage: i != widget.active && (i != previous || fade.isCompleted),
            child: TickerMode(
              enabled: i == widget.active,
              child: ExcludeFocus(
                excluding: i != widget.active,
                child: ExcludeSemantics(
                  excluding: i != widget.active,
                  child: IgnorePointer(
                    ignoring: i != widget.active,
                    child: Opacity(
                      opacity: i == widget.active
                          ? fade.value
                          : i == previous
                          ? 1 - fade.value
                          : 0.0,
                      child: branch,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
