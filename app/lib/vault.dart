part of 'main.dart';

// The Android host never returns a photo handle, a proof, a count or a secret.
// A native Activity owns its secure window and always exits back to a locked UI.
const _vaultHost = MethodChannel('dev.quietlight.glowlog/host');
bool _configuredOnDevice = false;
bool _openingVault = false;
bool get _vaultFixture => kDebugMode && (_v.sample || _vSnapshots.isNotEmpty);

Future<void> vaultRefresh(Log g) async {
  if (kDebugMode && _vaultFixture) return;
  try {
    final configured = await _vaultHost.invokeMethod<bool>('vaultStatus') == true;
    if (configured != _configuredOnDevice) {
      _configuredOnDevice = configured;
      g.refresh();
    }
  } on PlatformException {
    _configuredOnDevice = false;
  } on MissingPluginException {
    _configuredOnDevice = false;
  }
}

Future<void> _openVault(BuildContext c, String action, {DateTime? week}) async {
  final g = c.readLog;
  if (_openingVault || !g.secureWindow || !g.adult || !g.onboarded) return;
  _openingVault = true;
  try {
    final markers = <String, String>{};
    if (const {'home', 'capture', 'import'}.contains(action)) {
      for (final p in g.products) {
        final day = p.date.toIso8601String().split('T').first;
        markers.update(day, (old) => '$old\n${p.title(c)}', ifAbsent: () => p.title(c));
      }
    }
    final opened = await _vaultHost.invokeMethod<bool>('vaultOpen', {
      'action': action,
      if (g.appearanceTheme != ThemeMode.system) 'appearance': g.appearanceTheme.name,
      if (c.motion.reduce) 'reduce': true,
      if (week != null) 'week': week.toIso8601String().split('T').first,
      if (markers.isNotEmpty) 'markers': markers,
    });
    if (c.mounted && opened != true) toast(c, c.l.vlt_unavailable);
  } on PlatformException {
    if (c.mounted) toast(c, c.l.vlt_unavailable);
  } on MissingPluginException {
    if (c.mounted) toast(c, c.l.vlt_unavailable);
  } finally {
    _openingVault = false;
  }
}

Widget _nativeVaultEntry(BuildContext c, GoRouterState state) {
  final g = c.log, l = c.l, s = ComponentStrings.of(c);
  if (!g.secureWindow || !g.adult || !g.onboarded) return _vDenied(c);
  final settings = state.uri.path.startsWith('/more/');
  final capture = state.uri.queryParameters['capture'] == '1';
  final action = settings && vaultConfigured
      ? 'settings'
      : capture
      ? 'capture'
      : 'home';
  return _vPage(
    c,
    [
      SizedBox(
        height: 112,
        child: FittedBox(
          child: GlowIllustration(art: Art.quietRoom, description: l.vlt_intro_alt),
        ),
      ),
      _vTitle(c, vaultConfigured ? l.vlt_locked : l.vlt_intro_title, TypeRole.title),
      if (vaultConfigured) ...[
        Text(settings ? l.vlt_idle_desc : l.vlt_intro_align, style: c.type[TypeRole.body]),
      ] else ...[
        Text(l.vlt_intro_align, style: c.type[TypeRole.body]),
        const Divider(),
        for (final (index, label) in [
          l.vlt_setup_lock,
          l.vlt_setup_write,
          l.vlt_setup_confirm,
        ].indexed)
          Row(
            spacing: GlowSpace.s12,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: c.ink.accentContainer,
                child: Text(
                  '${index + 1}',
                  style: c.type
                      .tabular(TypeRole.label)
                      .copyWith(color: c.ink.onAccentContainer),
                ),
              ),
              Expanded(child: _vTitle(c, label, TypeRole.titleSmall)),
            ],
          ),
        _vHint(c, l.vlt_prep),
        _vHint(c, l.vlt_setup_trade),
      ],
      _vHint(
        c,
        'Internal test build. Use fictional data and synthetic images until security review is complete.',
      ),
      _vAction(
        !vaultConfigured
            ? l.vlt_setup_start
            : settings
            ? l.vlt_settings
            : capture
            ? 'Unlock to take photos'
            : 'Unlock Vault',
        () => _openVault(c, action),
        ButtonVariant.primary,
      ),
      if (!settings) _vAction(l.vlt_setup_import, () => _openVault(c, 'import')),
      _vAction(l.vlt_limits, () => showPrivacy(c), ButtonVariant.text),
      _vHint(c, l.vlt_intro_2),
    ],
    title: settings ? l.vlt_settings : s.vault,
    back: settings ? () => c.go('/more') : null,
  );
}

// Debug gallery and supplied widget fixtures only. Never grant authority over
// native storage from a Dart fixture, URI, or a previous screen's state.
class _VaultGrant extends ChangeNotifier implements SecureLease {
  _VaultGrant(this.purpose, this.owner);
  @override
  final SurfacePurpose purpose;
  final Log owner;
  @override
  bool revoked = false;
  @override
  bool get windowReady => kDebugMode && owner.secureWindow;
  @override
  bool get acceptsCurrentSession => !revoked && windowReady && owner.adult && owner.onboarded;
  void revoke() {
    if (!revoked) {
      revoked = true;
      notifyListeners();
    }
  }
}

class _VaultPreview {
  _VaultGrant? credential, media, report;
  Timer? timer;
  final epoch = ValueNotifier<int>(0);
  int attempt = 0, idle = 0, sequence = 0;
  bool pass = false, sample = false, storageError = false;
  String? secret;
  List<String> recovery = [];
  DateTime? created;
  final clock = Stopwatch()..start();
  Duration until = Duration.zero;
  Duration get remaining => until - clock.elapsed;
  final photos = <_Still>[];
  List<Angle> angles = [Angle.front, Angle.left, Angle.right];
  List<Angle> incomplete = [];
  _VaultGrant entry(Log g) {
    if (credential?.owner != g || credential?.revoked == true) {
      credential = _VaultGrant(SurfacePurpose.credentials, g);
    }
    return credential!;
  }

  void touch() {
    timer?.cancel();
    if (idle > 0 && (media != null || report != null))
      timer = Timer(Duration(seconds: idle), vaultLock);
  }

  void open(Log g, {bool week = false}) {
    if (!kDebugMode ||
        !g.secureWindow ||
        secret == null ||
        storageError ||
        remaining > Duration.zero)
      return;
    final lease = _VaultGrant(SurfacePurpose.media, g);
    if (week) {
      report?.revoke();
      report = lease;
    } else {
      media?.revoke();
      media = lease;
    }
    touch();
    g.refresh();
  }

  void drop() {
    timer?.cancel();
    final dropping = [credential, media, report];
    credential = media = report = null;
    for (final l in dropping) {
      l?.revoke();
    }
    epoch.value++;
  }

  void wrong() {
    if (++attempt >= 5)
      until =
          clock.elapsed +
          Duration(seconds: [30, 60, 300, 900, 1800, 3600][math.min(attempt - 5, 5)]);
  }

  void correct() {
    attempt = 0;
    until = Duration.zero;
  }

  void project(Log g) {
    g.photoDays = {for (final item in photos) dateOnly(item.when)};
  }
}

var _v = _VaultPreview();
final _vSnapshots = <_VaultPreview>[];
void vaultEnterPreview() {
  if (!kDebugMode) return;
  _v.drop();
  _vSnapshots.add(_v);
  _v = _VaultPreview();
}

void vaultExitPreview() {
  if (!kDebugMode || _vSnapshots.isEmpty) return;
  _v.drop();
  _v = _vSnapshots.removeLast();
}

bool get vaultConfigured =>
    kDebugMode && _vaultFixture ? _v.secret != null : _configuredOnDevice;
bool get vaultUnlocked => kDebugMode && _v.media?.acceptsCurrentSession == true;
void vaultLock() {
  if (!kDebugMode) return;
  final owner = _v.media?.owner;
  _v.drop();
  owner?.refresh();
}

void vaultReset() {
  if (!kDebugMode) return;
  vaultLock();
  _v
    ..secret = null
    ..sample = false
    ..created = null
    ..pass = false
    ..sample = false
    ..storageError = false
    ..idle = 0
    ..sequence = 0
    ..correct();
  _v.angles = [Angle.front, Angle.left, Angle.right];
  _v.incomplete.clear();
  _v.recovery.clear();
  _v.photos.clear();
}

void vaultDemo(Log g, {bool photos = true, bool lockedOut = false, bool storageError = false}) {
  if (!kDebugMode) return;
  vaultReset();
  _v
    ..secret = '482716'
    ..sample = true
    ..created = g.today
    ..storageError = storageError;
  _v.recovery = ['34DE', '1C95', 'EE10', '42AF', 'E990', '20BD', '334D', '7AEA'];
  if (lockedOut) {
    _v.attempt = 4;
    _v.wrong();
  }
  if (photos) {
    for (final days in [14, 7, 0]) {
      for (final angle in _v.angles) {
        _v.photos.add(
          _Still(
            dayOffset(g.today, -days).add(Duration(hours: 8, minutes: angle.index)),
            angle,
            days == 7 && angle == Angle.right ? PhotoQuality.poor : PhotoQuality.good,
          ),
        );
      }
    }
    _v.photos.add(_Still(dayOffset(g.today, -15), Angle.closeUp, PhotoQuality.unchecked));
    _v.photos.add(
      _Still(dayOffset(g.today, -22), Angle.closeUp, PhotoQuality.unchecked)..readable = false,
    );
  }
  _v.project(g);
  g.refresh();
}

Widget _vAction(
  String label,
  VoidCallback? onPressed, [
  ButtonVariant variant = ButtonVariant.secondary,
]) => GlowButton(variant: variant, label: label, onPressed: onPressed);
Widget _vWrap(List<Widget> children) => Wrap(
  spacing: GlowSize.gap,
  runSpacing: GlowSize.gap,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children,
);
Widget _vTitle(BuildContext c, String text, [TypeRole role = TypeRole.headline]) =>
    Semantics(header: true, child: Text(text, style: c.type[role]));
Widget _vHint(BuildContext c, String text) =>
    Text(text, style: c.type[TypeRole.bodySmall].copyWith(color: c.ink.text2));
Widget _vIcon(String label, IconData icon, VoidCallback? tap) => SizedBox.square(
  dimension: GlowSize.target,
  child: IconButton(tooltip: label, onPressed: tap, icon: Icon(icon)),
);
Widget _vColumn(List<Widget> children, {double gap = GlowSpace.s12}) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: gap,
  children: children,
);
Widget _vBody(
  BuildContext c,
  List<Widget> children, {
  Object? identity,
  double max = GlowWindow.prose,
}) => SingleChildScrollView(
  key: ValueKey(identity),
  primary: false,
  padding: EdgeInsets.all(
    MediaQuery.sizeOf(c).width < GlowWindow.medium ? GlowSpace.s16 : GlowSpace.s24,
  ),
  child: Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: max),
      child: _vColumn(children),
    ),
  ),
);
Widget _vPage(
  BuildContext c,
  List<Widget> children, {
  VoidCallback? back,
  String? title,
  Object? identity,
}) => Scaffold(
  body: SafeArea(
    child: _vBody(c, [
      if (title != null)
        Row(
          children: [
            if (back != null) ...[
              _vIcon(c.l.common_back, Icons.arrow_back_rounded, back),
              const SizedBox(width: GlowSpace.s8),
            ],
            Expanded(
              child: _vTitle(c, title, back == null ? TypeRole.headline : TypeRole.title),
            ),
          ],
        ),
      ...children,
    ], identity: identity),
  ),
);
Widget _vDenied(BuildContext c) => _vPage(c, [
  const GlowIcon(glyph: GlowGlyph.lock),
  Text(c.l.vlt_unavailable),
  _vAction(c.l.vlt_to_today, () => c.go('/today'), ButtonVariant.primary),
], title: ComponentStrings.of(c).vault);

/// A revoked route must not leave a modal scrim or intercept Back. Replacing
/// its entire tree first removes every old label and input on that same frame.
class _EndVaultRoute extends StatefulWidget {
  const _EndVaultRoute();
  @override
  State<_EndVaultRoute> createState() => _EndVaultRouteState();
}

class _EndVaultRouteState extends State<_EndVaultRoute> {
  bool dismissed = false;
  @override
  Widget build(BuildContext context) {
    // When several private pages were stacked, remove them from the top.
    // isCurrentOf rebuilds this cover as each older page becomes visible.
    final current = ModalRoute.isCurrentOf(context) ?? false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || dismissed) return;
      final route = ModalRoute.of(context);
      if (current && route?.isCurrent == true) {
        dismissed = true;
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        } else {
          context.go('/vault');
        }
      } else if (route?.isActive == true && route!.settings is! Page) {
        dismissed = true;
        route.navigator?.removeRoute(route);
      }
    });
    return const PrivacyCover(visible: true, child: SizedBox.shrink());
  }
}

Widget _vGuard(_VaultGrant lease, WidgetBuilder builder) => SecureSurface(
  lease: lease,
  fallback: const _EndVaultRoute(),
  builder: (c) => Listener(
    onPointerDown: (_) => _v.touch(),
    onPointerMove: (_) => _v.touch(),
    child: Focus(
      onKeyEvent: (_, event) {
        _v.touch();
        return KeyEventResult.ignored;
      },
      child: Builder(builder: builder),
    ),
  ),
);
Future<T?> _vModal<T>(BuildContext c, _VaultGrant lease, WidgetBuilder builder) {
  if (!lease.acceptsCurrentSession) return Future.value();
  return Navigator.of(c, rootNavigator: true).push<T>(
    PageRouteBuilder<T>(
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (c, a, b) => _vGuard(lease, builder),
    ),
  );
}

Future<T?> _vSheet<T>(
  BuildContext c,
  _VaultGrant lease,
  WidgetBuilder builder, {
  bool dismissible = true,
}) {
  if (!lease.acceptsCurrentSession) return Future.value();
  return showModalBottomSheet<T>(
    context: c,
    useRootNavigator: true,
    useSafeArea: true,
    backgroundColor: GlowStage.stage,
    isScrollControlled: true,
    enableDrag: dismissible,
    isDismissible: dismissible,
    sheetAnimationStyle: AnimationStyle.noAnimation,
    builder: (b) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(b).bottom),
      child: _vGuard(
        lease,
        (inner) => Theme(
          data: GlowTheme.stage,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

Future<bool> _vConfirm(
  BuildContext c,
  _VaultGrant lease,
  String title,
  String body,
  String action, {
  bool destructive = false,
}) async {
  if (!lease.acceptsCurrentSession) return false;
  final ok = await showDialog<bool>(
    context: c,
    useRootNavigator: true,
    builder: (b) => _vGuard(
      lease,
      (b) => GlowDialog(
        title: title,
        impact: body,
        destructive: destructive,
        confirm: ActionSpec(action, () => Navigator.pop(b, true)),
        cancel: ActionSpec(b.l.common_cancel, () => Navigator.pop(b, false)),
      ),
    ),
  );
  return ok == true && lease.acceptsCurrentSession && c.mounted;
}

Widget vaultPage(BuildContext c, GoRouterState s) {
  if (!kDebugMode || !_vaultFixture) return _nativeVaultEntry(c, s);
  final g = c.log;
  if (!kDebugMode || !g.secureWindow) return _vDenied(c);
  final path = s.uri.path;
  if (path == '/more/vault' || path == '/more/recovery')
    return VaultSettings(recovery: path == '/more/recovery');
  if (path == '/vault') return _VaultGate(capture: s.uri.queryParameters['capture'] == '1');
  if (path.startsWith('/vault/setup/')) {
    if (s.extra is _SetupRequest && !vaultConfigured && path == '/vault/setup/lock') {
      final req = s.extra as _SetupRequest;
      if (req.lease.acceptsCurrentSession && identical(req.lease, _v.credential)) {
        return _vGuard(
          req.lease,
          (c) =>
              _LockJourney(lease: req.lease, mode: _LockMode.create, importing: req.importing),
        );
      }
    }
  } else if (s.extra is _MediaRequest) {
    final request = s.extra as _MediaRequest;
    if (request.lease.acceptsCurrentSession &&
        request.lease.owner == g &&
        identical(request.lease, _v.media)) {
      return _vGuard(request.lease, (c) => _mediaDestination(c, s, request));
    }
  }
  return const _EndVaultRoute();
}

class _SetupRequest {
  const _SetupRequest(this.lease, this.importing);
  final _VaultGrant lease;
  final bool importing;
}

class _VaultGate extends StatelessWidget {
  const _VaultGate({required this.capture});
  final bool capture;
  @override
  Widget build(BuildContext c) {
    final g = c.log;
    return ValueListenableBuilder<int>(
      valueListenable: _v.epoch,
      builder: (c, epoch, _) {
        final l = c.l, s = ComponentStrings.of(c);
        if (!kDebugMode || !g.secureWindow) return _vDenied(c);
        if (_v.storageError)
          return _vPage(c, [
            Text(l.vlt_storage_err),
            _vAction(
              l.common_retry,
              () => g.change(() => _v.storageError = false),
              ButtonVariant.primary,
            ),
            _vAction(l.launch_diagnostics, () {
              vaultLock();
              c.go('/more/diagnostics');
            }),
          ], title: s.vault);
        if (vaultUnlocked) {
          final lease = _v.media!;
          return SecureSurface(
            lease: lease,
            fallback: const SizedBox.shrink(),
            builder: (b) => Listener(
              onPointerDown: (_) => _v.touch(),
              child: _Timeline(lease: lease),
            ),
          );
        }
        final cred = _v.entry(g);
        return SecureSurface(
          lease: cred,
          fallback: const SizedBox.shrink(),
          builder: (b) {
            if (vaultConfigured)
              return _VAuth(
                lease: cred,
                canRecover: true,
                onVerified: () {
                  _v.open(g);
                  if (capture && vaultUnlocked) _startSet(b, _v.media!);
                },
              );
            void start(bool importing) =>
                c.push('/vault/setup/lock', extra: _SetupRequest(cred, importing));
            return _vPage(b, [
              SizedBox(
                height: 104,
                child: FittedBox(
                  child: GlowIllustration(art: Art.quietRoom, description: l.vlt_intro_alt),
                ),
              ),
              _vTitle(b, l.vlt_intro_title, TypeRole.title),
              Text(l.vlt_intro_align, style: b.type[TypeRole.body]),
              _vHint(b, l.vlt_preview),
              const Divider(),
              for (final (i, label) in [
                l.vlt_setup_lock,
                l.vlt_setup_write,
                l.vlt_setup_confirm,
              ].indexed)
                Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: b.ink.accentContainer,
                      child: Text(
                        NumberFormat.decimalPattern().format(i + 1),
                        style: b.type
                            .tabular(TypeRole.label)
                            .copyWith(color: b.ink.onAccentContainer),
                      ),
                    ),
                    const SizedBox(width: GlowSpace.s12),
                    Expanded(child: Text(label, style: b.type[TypeRole.titleSmall])),
                  ],
                ),
              _vHint(b, l.vlt_prep),
              _vHint(b, l.vlt_setup_trade),
              _vAction(l.vlt_setup_start, () => start(false), ButtonVariant.primary),
              _vWrap([
                _vAction(l.vlt_setup_import, () => start(true)),
                _vAction(l.common_not_now, () => c.go('/today'), ButtonVariant.text),
              ]),
              _vAction(l.vlt_limits, () => showPrivacy(c), ButtonVariant.text),
              _vHint(b, l.vlt_intro_2),
            ], title: s.vault);
          },
        );
      },
    );
  }
}

// Keep disclosure state local so opening help preserves every active field.
// Only instructions and one-based group positions enter this widget.
class _VaultCodeHelp extends StatefulWidget {
  const _VaultCodeHelp(this.explanation);
  final String explanation;

  @override
  State<_VaultCodeHelp> createState() => _VaultCodeHelpState();
}

class _VaultCodeHelpState extends State<_VaultCodeHelp> {
  bool expanded = false;

  @override
  Widget build(BuildContext c) => _vColumn([
    MergeSemantics(
      child: Semantics(
        expanded: expanded,
        child: GlowButton(
          variant: ButtonVariant.text,
          icon: GlowGlyph.info,
          label: c.l.vlt_code_help,
          onPressed: () => setState(() => expanded = !expanded),
        ),
      ),
    ),
    if (expanded) Semantics(liveRegion: true, child: Text(widget.explanation)),
  ], gap: GlowSpace.s4);
}

class _VAuth extends StatefulWidget {
  const _VAuth({
    required this.lease,
    required this.onVerified,
    this.canRecover = false,
    this.cancel,
  });
  final _VaultGrant lease;
  final VoidCallback onVerified;
  final bool canRecover;
  final VoidCallback? cancel;
  @override
  State<_VAuth> createState() => _VAuthState();
}

class _VAuthState extends State<_VAuth> {
  Timer? countdown;
  String? error;
  bool help = false, checking = false, submitted = false;
  int revision = 0;
  @override
  void initState() {
    super.initState();
    _arm();
  }

  void _arm() {
    countdown?.cancel();
    if (_v.remaining > Duration.zero) {
      countdown = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted || !widget.lease.acceptsCurrentSession) {
          t.cancel();
          return;
        }
        if (_v.remaining <= Duration.zero) t.cancel();
        setState(() {});
      });
    }
  }

  @override
  void dispose() {
    countdown?.cancel();
    super.dispose();
  }

  Future<void> submit(SecretDraft draft) async {
    if (checking ||
        submitted ||
        _v.remaining > Duration.zero ||
        !widget.lease.acceptsCurrentSession) {
      draft.clear();
      return;
    }
    final valid = draft.take() == _v.secret;
    setState(() {
      checking = true;
      error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 320));
    if (!mounted || !widget.lease.acceptsCurrentSession) return;
    if (valid) {
      submitted = true;
      _v.correct();
      widget.onVerified();
      return;
    }
    _v.wrong();
    _arm();
    setState(() {
      checking = false;
      revision++;
      error = context.l.vlt_wrong(_v.pass ? context.l.vlt_pass : context.l.vlt_pin);
    });
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l, s = ComponentStrings.of(c), method = _v.pass ? l.vlt_pass : l.vlt_pin;
    if (help)
      return _vPage(
        c,
        [
          Text(l.vlt_no_access),
          if (_v.remaining > Duration.zero)
            LockoutCountdown(remaining: _v.remaining, method: method)
          else
            _vAction(
              l.vlt_try_rec,
              () => _vModal<void>(
                c,
                widget.lease,
                (c) => _LockJourney(lease: widget.lease, mode: _LockMode.recover),
              ),
              ButtonVariant.primary,
            ),
          _vAction(l.vlt_to_today, () {
            vaultLock();
            c.go('/today');
          }),
        ],
        title: l.vlt_forgot(method),
        back: () => setState(() => help = false),
      );
    return _vPage(c, [
      Row(
        children: [
          if (widget.cancel != null) ...[
            _vIcon(l.common_back, Icons.arrow_back_rounded, widget.cancel),
            const SizedBox(width: GlowSpace.s8),
          ],
          Expanded(child: _vTitle(c, widget.canRecover ? s.vault : l.vlt_verify)),
          const SizedBox(width: GlowSpace.s8),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              spacing: 8,
              children: [
                const GlowIcon(glyph: GlowGlyph.lock),
                Flexible(child: _vHint(c, l.vlt_locked)),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: GlowSpace.s8),
      Center(
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(shape: BoxShape.circle, color: c.ink.accentContainer),
          child: Icon(Icons.lock_outline_rounded, size: 32, color: c.ink.accent),
        ),
      ),
      Center(child: _vTitle(c, l.vlt_enter(method), TypeRole.title)),
      if (_v.sample) Center(child: _vHint(c, l.vlt_demo_lock)),
      if (_v.remaining > Duration.zero)
        LockoutCountdown(remaining: _v.remaining, method: method)
      else ...[
        if (_v.attempt >= 3) _vHint(c, l.vlt_attempts),
        _VaultCodeHelp(l.vlt_lock_help(method)),
        if (_v.pass)
          AbsorbPointer(
            absorbing: checking,
            child: PassphraseField(
              key: ValueKey(revision),
              draft: SecretDraft(),
              onSubmit: submit,
              error: error,
            ),
          )
        else
          PinPad(
            key: ValueKey(revision),
            length: 0,
            state: PinState(
              checking
                  ? PinPhase.verifying
                  : error == null
                  ? PinPhase.entering
                  : PinPhase.wrong,
              message: error,
              attempt: revision,
            ),
            onSubmit: submit,
            showBiometric: false,
          ),
      ],
      if (widget.canRecover)
        _vAction(l.vlt_forgot(method), () => setState(() => help = true), ButtonVariant.text),
    ]);
  }
}

enum _LockMode { create, recover, change, regenerate }

class _LockJourney extends StatefulWidget {
  const _LockJourney({required this.lease, required this.mode, this.importing = false});
  final _VaultGrant lease;
  final _LockMode mode;
  final bool importing;
  @override
  State<_LockJourney> createState() => _LockJourneyState();
}

class _LockJourneyState extends State<_LockJourney> {
  int step = 1, revision = 0;
  String? first, error;
  bool pass = false, reveal = false, written = false, saving = false, failed = false;
  List<String> groups = [];
  List<int> indices = [];
  bool get creating => widget.mode == _LockMode.create;
  bool get recovering => widget.mode == _LockMode.recover;
  @override
  void initState() {
    super.initState();
    if (recovering) step = 0;
    if (widget.mode == _LockMode.regenerate) {
      pass = _v.pass;
      generate();
    }
  }

  @override
  void dispose() {
    first = null;
    groups = [];
    super.dispose();
  }

  void generate() {
    final random = math.Random.secure();
    groups = List.generate(
      8,
      (_) => random.nextInt(65536).toRadixString(16).toUpperCase().padLeft(4, '0'),
    );
    indices = ([1, 2, 3, 4, 5, 6, 7, 8]..shuffle(random)).take(2).toList()..sort();
    step = 2;
    reveal = written = false;
    error = null;
  }

  void choose(SecretDraft draft) {
    final v = draft.take();
    if (!widget.lease.acceptsCurrentSession || saving) return;
    setState(() {
      error = null;
      revision++;
      if (!pass && first == null) {
        if (v.length < 6 ||
            v.length > 12 ||
            v.split('').toSet().length == 1 ||
            '01234567890123456789'.contains(v) ||
            '98765432109876543210'.contains(v) ||
            {
              '121212',
              '112233',
              '123123',
              '654321',
              '123321',
              '101010',
              '000001',
              '696969',
              '159753',
              '147258',
              '258025',
              '111222',
            }.contains(v)) {
          error = context.l.vlt_pin_weak;
          return;
        }
        first = v;
        return;
      }
      if (!pass && v != first) {
        error = context.l.vlt_mismatch;
        return;
      }
      first = v;
      if (creating) generate();
    });
    if (!creating && first == v && error == null && (pass || _repeated)) commit();
  }

  bool _repeated = false;
  void confirmCode(SecretDraft draft) {
    final v = draft.take();
    if (!widget.lease.acceptsCurrentSession || saving) return;
    if (step == 0) {
      if (_v.remaining > Duration.zero) return;
      if (v != _v.recovery.join()) {
        _v.wrong();
        if (_v.remaining > Duration.zero) {
          vaultLock();
          return;
        }
        setState(() => error = context.l.vlt_rec_error);
        return;
      }
      _v.correct();
      setState(() {
        error = null;
        step = 1;
      });
      return;
    }
    if (v != indices.map((n) => groups[n - 1]).join()) {
      setState(() => error = context.l.vlt_rec_wrong);
      return;
    }
    commit();
  }

  Future<void> commit() async {
    if (saving || !widget.lease.acceptsCurrentSession) return;
    setState(() {
      saving = true;
      failed = false;
      error = null;
    });
    final g = context.readLog, l = context.l;
    await Future<void>.delayed(const Duration(milliseconds: 240));
    if (!mounted || !widget.lease.acceptsCurrentSession) return;
    if (!g.save(() {
      if (first != null) {
        _v.secret = first;
        _v.pass = pass;
        _v.sample = false;
      }
      if (groups.isNotEmpty) {
        _v.recovery = [...groups];
        _v.created = g.today;
      }
      _v.correct();
    })) {
      setState(() {
        failed = true;
        saving = false;
      });
      return;
    }
    if (creating || recovering) {
      _v.open(g);
      final router = GoRouter.of(context);
      final importing = widget.importing;
      final lease = _v.media!;
      Navigator.pop(context);
      if (creating) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!lease.acceptsCurrentSession) return;
          final gate = router.routerDelegate.navigatorKey.currentContext;
          if (gate == null) return;
          if (importing) {
            router.push('/vault/import', extra: _MediaRequest(lease));
          } else {
            _startSet(gate, lease);
          }
        });
      }
    } else {
      toast(context, widget.mode == _LockMode.regenerate ? l.vlt_code_success : l.vlt_success);
      Navigator.pop(context);
    }
  }

  Future<void> back() async {
    if (saving) return;
    if (step == 3 && !failed) {
      setState(() {
        step = 2;
        reveal = written = false;
        error = null;
      });
      return;
    }
    if (step == 2 && creating) {
      setState(() {
        step = 1;
        first = null;
        groups = [];
        _repeated = false;
        error = null;
        revision++;
      });
      return;
    }
    if (!creating ||
        await _vConfirm(
          context,
          widget.lease,
          context.l.vlt_setup_exit,
          context.l.vlt_stop_body,
          context.l.vlt_stop_action,
        )) {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l;
    final title = switch (step) {
      0 => l.vlt_try_rec,
      1 =>
        !pass && first != null
            ? l.vlt_repeat
            : recovering
            ? l.vlt_enter_new
            : l.vlt_setup_lock,
      2 => l.vlt_rec_title,
      _ => l.vlt_setup_confirm,
    };
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) back();
      },
      child: _vPage(
        c,
        [
          if (creating) ...[
            LinearProgressIndicator(
              value: step / 3,
              minHeight: GlowSpace.s4,
              backgroundColor: c.ink.outline,
            ),
            _vHint(c, l.vlt_setup_progress(step)),
          ],
          if (error != null)
            Semantics(
              liveRegion: true,
              child: Text(error!, style: c.type[TypeRole.body].copyWith(color: c.ink.error)),
            ),
          if (saving)
            Text(l.common_saving)
          else if (failed) ...[
            Text(l.common_save_error),
            _vAction(l.common_retry, commit, ButtonVariant.primary),
            _vAction(l.common_cancel, () => Navigator.pop(c)),
          ] else if (step == 0) ...[
            Text(l.vlt_rec_enter),
            _vHint(c, l.vlt_rec_replace),
            _VaultCodeHelp(l.vlt_recovery_help),
            RecoveryEntry(
              mode: RecoveryMode.recover,
              indices: const [1, 2, 3, 4, 5, 6, 7, 8],
              onSubmit: confirmCode,
            ),
          ] else if (step == 1) ...[
            if (!pass) _vHint(c, l.vlt_digits) else _vHint(c, l.vlt_preview),
            _VaultCodeHelp(l.vlt_choose_help(pass ? l.vlt_pass : l.vlt_pin)),
            if (pass)
              PassphraseField(
                draft: SecretDraft(),
                creating: true,
                onSubmit: choose,
                strengthCheck: (v) => (
                  fraction: (v.length / 20).clamp(0.0, 1.0),
                  guidance: v.length < 10 ? l.vlt_pass_low : l.vlt_pass_ok,
                ),
              )
            else
              PinPad(
                key: ValueKey(revision),
                length: 0,
                state: const PinState(PinPhase.entering),
                showBiometric: false,
                onSubmit: (d) {
                  _repeated = first != null;
                  choose(d);
                },
              ),
            if (!recovering)
              _vAction(
                pass ? l.vlt_use_pin : l.vlt_use_pass,
                () => setState(() {
                  pass = !pass;
                  first = null;
                  error = null;
                  revision++;
                }),
                ButtonVariant.text,
              ),
          ] else if (step == 2) ...[
            Text(l.vlt_rec_body(pass ? l.vlt_pass : l.vlt_pin)),
            if (!creating) _vHint(c, l.vlt_old_code),
            RecoveryCodeGrid(
              groups: CodeGroups((n) => groups[n - 1]),
              revealed: reveal,
              onToggleReveal: () => setState(() => reveal = !reveal),
            ),
            Text(l.vlt_rec_paper),
            GlowCheckbox(
              label: l.vlt_paper_done,
              checked: written,
              onChanged: reveal || written ? (v) => setState(() => written = v) : null,
            ),
            _vAction(
              l.common_continue,
              written
                  ? () => setState(() {
                      reveal = false;
                      step = 3;
                    })
                  : null,
              ButtonVariant.primary,
            ),
          ] else ...[
            Text(l.vlt_rec_confirm(indices[0], indices[1])),
            _VaultCodeHelp(l.vlt_confirm_help(indices[0], indices[1])),
            RecoveryEntry(
              mode: RecoveryMode.confirm,
              indices: indices,
              onSubmit: confirmCode,
              onShowAgain: back,
            ),
          ],
        ],
        title: title,
        back: back,
        identity: (step, first != null, pass, failed),
      ),
    );
  }
}

class VaultSettings extends StatelessWidget {
  const VaultSettings({super.key, this.recovery = false});
  final bool recovery;
  @override
  Widget build(BuildContext c) {
    final g = c.log, l = c.l, s = ComponentStrings.of(c);
    if (!g.secureWindow || !kDebugMode) return _vDenied(c);
    final configured = vaultConfigured;
    void change(_LockMode mode) {
      vaultLock();
      final cred = _v.entry(g);
      _vModal<void>(
        c,
        cred,
        (b) => _VerifiedTask(
          lease: cred,
          builder: (ctx) => _LockJourney(lease: cred, mode: mode),
        ),
      );
    }

    return _vPage(
      c,
      [
        GlowRow(
          leading: GlowGlyph.lock,
          title: l.vlt_code,
          detail: configured
              ? l.vlt_created(DateFormat.yMMMd().format(_v.created!))
              : l.vlt_not_set,
        ),
        if (recovery) ...[
          Text(l.vlt_rec_body(_v.pass ? l.vlt_pass : l.vlt_pin)),
          const Divider(),
          _vTitle(c, l.vlt_backup, TypeRole.titleSmall),
          Text(l.vlt_backup_body),
        ],
        if (!configured)
          _vAction(s.setUp, () => c.go('/vault'), ButtonVariant.primary)
        else ...[
          if (!recovery)
            GlowRow(
              leading: GlowGlyph.shield,
              title: l.vlt_change,
              onTap: () => change(_LockMode.change),
            ),
          GlowRow(
            leading: GlowGlyph.droplets,
            title: l.vlt_new_code,
            onTap: () => change(_LockMode.regenerate),
          ),
          if (!recovery) ...[
            const Divider(),
            _vTitle(c, l.vlt_idle, TypeRole.titleSmall),
            GlowSegments<int>(
              items: [
                Choice(0, l.common_off),
                Choice(30, l.vlt_idle_short),
                Choice(60, l.vlt_idle_long),
              ],
              value: _v.idle,
              onChanged: (n) {
                if (!g.save(() {
                  _v.idle = n;
                  _v.touch();
                }))
                  toast(c, l.common_save_error);
              },
            ),
            _vHint(c, l.vlt_idle_desc),
          ],
        ],
        if (!recovery) ...[
          GlowRow(leading: GlowGlyph.shield, title: l.vlt_protect, detail: l.vlt_on),
          if (configured)
            _vAction(l.vlt_lock_now, () {
              vaultLock();
              toast(c, l.g_locked);
            }),
        ],
        _vHint(c, l.vlt_preview),
      ],
      back: () => c.canPop() ? c.pop() : c.go('/more'),
      title: recovery ? l.vlt_recovery : l.vlt_settings,
    );
  }
}

class _VerifiedTask extends StatefulWidget {
  const _VerifiedTask({required this.lease, required this.builder});
  final _VaultGrant lease;
  final WidgetBuilder builder;
  @override
  State<_VerifiedTask> createState() => _VerifiedTaskState();
}

class _VerifiedTaskState extends State<_VerifiedTask> {
  bool verified = false;
  @override
  Widget build(BuildContext c) => verified && widget.lease.acceptsCurrentSession
      ? widget.builder(c)
      : _VAuth(
          lease: widget.lease,
          onVerified: () => setState(() => verified = true),
          cancel: () => Navigator.pop(c),
        );
}

class VaultWipe extends StatefulWidget {
  const VaultWipe({super.key, required this.all, required this.onWiped});
  final bool all;
  final VoidCallback onWiped;
  @override
  State<VaultWipe> createState() => _VaultWipeState();
}

class _VaultWipeState extends State<VaultWipe> {
  _VaultGrant? bound;
  bool busy = false;
  Future<void> erase() async {
    final lease = bound!;
    if (busy || !lease.acceptsCurrentSession) return;
    final g = context.readLog;
    setState(() => busy = true);
    await Future<void>.delayed(const Duration(milliseconds: 360));
    if (!mounted || !lease.acceptsCurrentSession) return;
    if (!g.save(() {
      _v.photos.clear();
      _v.incomplete.clear();
      _v.project(g);
      if (widget.all) {
        _v.secret = null;
        _v.recovery.clear();
        _v.created = null;
      }
    })) {
      setState(() => busy = false);
      toast(context, context.l.vlt_wipe_failed);
      return;
    }
    widget.onWiped();
    if (!widget.all) vaultLock();
  }

  @override
  Widget build(BuildContext c) {
    final g = c.log, l = c.l, s = ComponentStrings.of(c);
    if (!kDebugMode || !_vaultFixture) {
      final title = widget.all ? s.wipeAll : s.wipePhotos;
      return _vPage(c, [
        Text(
          widget.all ? 'This removes all GlowLog data from this device. GlowLog will close.' : 'This removes all Vault photos and notes. Routines, ratings and your lock stay.',
        ),
        _vHint(c, 'Original imports and exported copies stay outside GlowLog.'),
        if (g.secureWindow && (widget.all || vaultConfigured))
          _vAction(l.vlt_verify, () {
            _openVault(c, widget.all ? 'wipeAll' : 'wipePhotos');
            Navigator.pop(c);
          }, ButtonVariant.primary)
        else
          Text(vaultConfigured || widget.all ? l.vlt_wipe_unavailable : l.vlt_empty),
        _vAction(l.common_cancel, () => Navigator.pop(c)),
      ], title: title);
    }
    if (!g.secureWindow || !vaultConfigured || _v.storageError)
      return _vPage(c, [
        Text(l.vlt_wipe_unavailable),
        _vAction(l.common_cancel, () => Navigator.pop(c)),
      ], title: widget.all ? s.wipeAll : s.wipePhotos);
    final lease = bound ??= _v.entry(g);
    return _vGuard(
      lease,
      (b) => _VerifiedTask(
        lease: lease,
        builder: (b) => Scaffold(
          body: SafeArea(
            child: PopScope<Object?>(
              canPop: !busy,
              child: WipeImpactDialog(
                scope: widget.all ? WipeScope.all : WipeScope.photos,
                impact: widget.all ? l.vlt_wipe_all : l.vlt_wipe_photos(_v.photos.length),
                confirmationWord: l.vlt_wipe_word,
                onConfirm: erase,
                onCancel: () => Navigator.pop(c),
                busy: busy,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class VaultWeek extends StatefulWidget {
  const VaultWeek({super.key, required this.start});
  final DateTime start;
  @override
  State<VaultWeek> createState() => _VaultWeekState();
}

class _VaultWeekState extends State<VaultWeek> {
  _VaultGrant? active;
  void detach() {
    if (!kDebugMode) return;
    if (active != null && identical(active, _v.report)) {
      _v.report = null;
      final previous = active!;
      scheduleMicrotask(previous.revoke);
    }
    active = null;
  }

  @override
  void didUpdateWidget(VaultWeek old) {
    super.didUpdateWidget(old);
    if (old.start != widget.start) detach();
  }

  @override
  void dispose() {
    detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final g = c.log, l = c.l, week = widget.start;
    if (!kDebugMode || !_vaultFixture) {
      return WeeklyPhotosPanel(
        state: ReportPhotoState.locked(configured: vaultConfigured),
        onUnlock: () {
          if (!g.secureWindow) {
            toast(c, l.vlt_unavailable);
          } else if (!vaultConfigured) {
            c.go('/vault');
          } else {
            _openVault(c, 'week', week: week);
          }
        },
        onLock: vaultLock,
        onCompare: () => _openVault(c, 'week', week: week),
      );
    }
    final lease = active;
    final visible = lease != null && lease.acceptsCurrentSession;
    final pair = visible ? _compatible(period: week) : null;
    return WeeklyPhotosPanel(
      state: visible
          ? ReportPhotoState.authorized(
              lease,
              (b) => Column(
                children: [
                  Text(
                    l.today_time_join(
                      l.rep_photo_days,
                      NumberFormat.decimalPattern().format(
                        _v.photos
                            .where((p) => _inWindow(p, week))
                            .map((p) => dateOnly(p.when))
                            .toSet()
                            .length,
                      ),
                    ),
                  ),
                  Expanded(
                    child: pair == null
                        ? Center(child: SingleChildScrollView(child: Text(l.vlt_no_week)))
                        : Row(
                            spacing: 8,
                            children: [
                              for (final p in [pair.$1, pair.$2])
                                Expanded(
                                  child: Semantics(
                                    image: true,
                                    label: _photoName(b, p),
                                    child: _stillArt(p),
                                  ),
                                ),
                            ],
                          ),
                  ),
                ],
              ),
              eligible: pair != null,
            )
          : ReportPhotoState.locked(configured: vaultConfigured),
      onUnlock: () {
        if (!g.secureWindow || _v.storageError) {
          toast(c, l.vlt_unavailable);
          return;
        }
        if (!vaultConfigured) {
          c.go('/vault');
          return;
        }
        final cred = _v.entry(g);
        _vModal<void>(
          c,
          cred,
          (b) => _VAuth(
            lease: cred,
            cancel: () => Navigator.pop(b),
            onVerified: () {
              Navigator.pop(b);
              if (!mounted || widget.start != week || !cred.acceptsCurrentSession) return;
              _v.open(g, week: true);
              setState(() => active = _v.report);
            },
          ),
        );
      },
      onLock: () {
        vaultLock();
        if (mounted) setState(() => active = null);
      },
      onCompare: pair == null || lease == null
          ? null
          : () => _compareNow(c, lease, pair, period: week),
    );
  }
}
