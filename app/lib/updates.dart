part of 'main.dart';

const _updateHost = MethodChannel('dev.quietlight.glowlog/host');

String _deviceLabel(Log g, AppLocalizations l) {
  final installed = g.installedVersion;
  return installed == null
      ? l.pref_diag_device
      : 'GlowLog ${installed.name} (${installed.code}) · Android';
}

/// One coordinator for the foreground session. A dialog can only be offered
/// on a resting screen, even if a request finishes after a navigation.
class _AppPrompts {
  _AppPrompts(this.app, this.feed);
  final _GlowAppState app;
  final ReleaseFeed? feed;
  Timer? _timer;
  bool _queued = false, _busy = false;
  Log get g => app.g;

  Future<void> readInstalledVersion() async {
    try {
      final info = await _updateHost.invokeMapMethod<String, dynamic>('appVersion');
      final name = info?['name'], code = info?['code'];
      if (app.mounted && name is String && code is int) {
        g.installedVersion = (name: name, code: code);
        g._publish();
        schedule();
      }
    } on Exception {
      // Missing package metadata must never prevent offline startup.
    }
  }

  void suspend() {
    _timer?.cancel();
    _timer = null;
  }

  void schedule() {
    if (!app.mounted || !app._foreground || _queued || _busy) return;
    _queued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _queued = false;
      if (!app.mounted || !app._foreground) return;
      if (app.widget.fixture == null) {
        _timer ??= Timer.periodic(const Duration(minutes: 15), (_) => schedule());
      }
      unawaited(_offer());
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  BuildContext? _safeScreen() {
    if (!app.mounted ||
        !app._foreground ||
        g.opening ||
        g.savingFailed ||
        g.launchError != null ||
        vaultUnlocked ||
        app.router.canPop())
      return null;
    final route = app.router.routerDelegate.currentConfiguration.uri.path;
    if (route != '/today' && route != '/onboarding/welcome') return null;
    return app.router.routerDelegate.navigatorKey.currentState?.overlay?.context;
  }

  bool get _eligible =>
      g.adult &&
      g.onboarded &&
      g.autoUpdates &&
      !g.suggest &&
      !g.occurrences.any((o) => !o.closed && o.started) &&
      app.router.routerDelegate.currentConfiguration.uri.path == '/today';

  Future<void> _offer() async {
    final c = _safeScreen();
    if (c == null || _busy) return;
    _busy = true;
    try {
      if (g.needsFirstTheme) {
        await promptFirstTheme(c);
        // Don't stack the update prompt directly over a theme decision.
        return;
      }
      final version = g.installedVersion;
      if (feed == null || version == null || !_eligible) return;
      AndroidRelease? release;
      try {
        release = await feed!.check(version.name, g.now);
      } on Exception {
        // Background failures are silent. About offers an explicit retry.
        return;
      }
      final safe = _safeScreen();
      if (safe == null || release == null || !_eligible) return;
      final deferred = g.updateDeferredAt;
      if (deferred != null &&
          g.deferredUpdate == release.version &&
          !g.now.isBefore(deferred) &&
          g.now.difference(deferred) < const Duration(days: 1))
        return;
      if (MediaQuery.viewInsetsOf(safe).bottom != 0) return;
      await _showUpdate(safe, release);
    } finally {
      _busy = false;
    }
  }
}

class _UpdatePanel extends StatefulWidget {
  const _UpdatePanel();
  @override
  State<_UpdatePanel> createState() => _UpdatePanelState();
}

class _UpdatePanelState extends State<_UpdatePanel> {
  bool _checking = false;
  String? _status;

  Future<void> _check() async {
    if (_checking) return;
    final app = context.findAncestorStateOfType<_GlowAppState>();
    final feed = app?.prompts.feed;
    final g = context.readLog, l = context.l;
    setState(() {
      _checking = true;
      _status = null;
    });
    try {
      if (g.installedVersion == null) await app?.prompts.readInstalledVersion();
      if (!mounted) return;
      final installed = g.installedVersion;
      if (installed == null || feed == null) {
        _status = l.common_unavailable;
        return;
      }
      final available = await feed.check(installed.name, g.now, manual: true);
      if (!mounted ||
          app == null ||
          !app._foreground ||
          g.savingFailed ||
          app.router.routerDelegate.currentConfiguration.uri.path != '/more/about' ||
          ModalRoute.of(context)?.isCurrent != true ||
          Navigator.of(context, rootNavigator: true).canPop())
        return;
      if (available == null) {
        _status = l.upd_current;
      } else {
        await _showUpdate(context, available);
      }
    } on FormatException {
      _status = l.upd_invalid;
    } on Exception {
      _status = l.upd_network;
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l, g = c.log;
    return GlowCard(
      kind: CardKind.inset,
      child: _pStack([
        _pTitle(c, l.upd_title, TypeRole.titleSmall),
        GlowSwitch(
          label: l.upd_auto,
          value: g.autoUpdates,
          onChanged: (v) => _pSetting(c, () => g.autoUpdates = v),
        ),
        _pNote(c, l.upd_note),
        GlowButton(
          variant: ButtonVariant.secondary,
          label: _checking ? l.upd_checking : l.upd_check,
          onPressed: _checking ? null : _check,
        ),
        if (_status != null) Semantics(liveRegion: true, child: Text(_status!)),
      ], GlowSpace.s12),
    );
  }
}

Future<void> _showUpdate(BuildContext c, AndroidRelease release) async {
  final g = c.readLog;
  await showDialog<void>(
    context: c,
    barrierDismissible: false,
    animationStyle: c.motion.reduce ? AnimationStyle.noAnimation : null,
    builder: (_) => _UpdateDialog(release),
  );
  if (c.mounted && !g._disposed && g.onboarded && !g.savingFailed) {
    g.save(() {
      g.deferredUpdate = release.version;
      g.updateDeferredAt = g.now;
    });
  }
}

class _UpdateDialog extends StatefulWidget {
  const _UpdateDialog(this.release);
  final AndroidRelease release;
  @override
  State<_UpdateDialog> createState() => _UpdateDialogState();
}

class _UpdateDialogState extends State<_UpdateDialog> {
  bool _busy = false, _cancelled = false;
  String? _status;

  Future<void> _cancel() async {
    _cancelled = true;
    try {
      await _updateHost.invokeMethod<bool>('cancelUpdate');
    } on Exception {
      // Android also closes an unfinished download when the host loses focus.
    }
  }

  @override
  void dispose() {
    if (_busy && !_cancelled) unawaited(_cancel());
    super.dispose();
  }

  Future<void> _install() async {
    if (_busy) return;
    final g = context.readLog;
    final settings = _status == 'permission';
    setState(() => _busy = true);
    try {
      if (!await g.committed() || g.savingFailed) {
        _status = 'unsaved';
        return;
      }
      if (!mounted || _cancelled) return;
      if (await _updateHost.invokeMethod<bool>('canInstallUpdate') != true) {
        if (!mounted || _cancelled) return;
        if (settings) {
          final opened = await _updateHost.invokeMethod<bool>('updateSettings');
          _status = opened == true ? null : 'failed';
        } else {
          _status = 'permission';
        }
        return;
      }
      if (!mounted || _cancelled || ModalRoute.of(context)?.isCurrent != true) return;
      _status =
          await _updateHost.invokeMethod<String>('installUpdate', widget.release.arguments) ??
          'failed';
    } on Exception {
      _status = 'failed';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l, release = widget.release;
    final status = switch (_status) {
      'permission' => l.upd_allow,
      'invalid' => l.upd_invalid,
      'storage' => l.upd_full,
      'cancelled' => l.upd_cancelled,
      'network' => l.upd_network,
      'busy' => l.upd_busy,
      'installed' => l.upd_done,
      'unsaved' => l.upd_unsaved,
      null => l.upd_impact,
      _ => l.upd_failed,
    };
    return PopScope(
      onPopInvokedWithResult: (popped, _) {
        if (popped && _busy) unawaited(_cancel());
      },
      child: Dialog(
        key: const ValueKey('update-dialog'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 412),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(GlowSpace.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: GlowSpace.s16,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: CircleAvatar(
                    backgroundColor: c.ink.accentContainer,
                    child: Icon(Icons.system_update_rounded, color: c.ink.onAccentContainer),
                  ),
                ),
                Semantics(
                  header: true,
                  child: Text(
                    release.preview ? l.upd_preview : l.upd_available,
                    style: c.type[TypeRole.title],
                  ),
                ),
                Text(
                  l.upd_version(release.version, (release.size / 1000000).toStringAsFixed(1)),
                  style: c.type[TypeRole.label].copyWith(color: c.ink.accent),
                ),
                Semantics(liveRegion: true, child: Text(_busy ? l.upd_working : status)),
                if (_busy && !c.motion.reduce) const LinearProgressIndicator(),
                if (!_busy && _status != 'installed')
                  GlowButton(
                    variant: ButtonVariant.primary,
                    label: _status == 'permission' ? l.upd_settings : l.upd_action,
                    onPressed: _install,
                  ),
                GlowButton(
                  variant: ButtonVariant.secondary,
                  label: _busy
                      ? l.upd_cancel
                      : _status == null
                      ? l.upd_later
                      : l.upd_close,
                  onPressed: () => Navigator.of(c).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
