part of 'components.dart';

enum WipeScope { photos, all }

enum BannerKind { info, warning, error, emergency }

enum DisclaimerUse { welcome, safety, report, verdict, about }

enum PlaceholderKind { normal, report, photo, credential, migration }

enum Failure {
  permissionDenied,
  locked,
  invalidInput,
  unavailable,
  corrupt,
  storageFull,
  canceled,
  unsupported,
}

/// Present in a modal route with OS drag dismissal disabled. Back and the
/// barrier use maybePop. A committed action may pop explicitly from its host.
class GlowSheet extends StatefulWidget {
  const GlowSheet({
    super.key,
    required this.title,
    required this.child,
    required this.actions,
    this.dirtyGuard,
    this.stage = false,
  });
  final String title;
  final Widget child;
  final List<Widget> actions;
  final Future<bool> Function()? dirtyGuard;
  final bool stage;
  @override
  State<GlowSheet> createState() => _GlowSheetState();
}

class _GlowSheetState extends State<GlowSheet> {
  bool checking = false;
  Future<void> _requestClose() async {
    if (checking) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) return;
    checking = true;
    try {
      final ok = await widget.dirtyGuard?.call() ?? true;
      if (ok && mounted && route.isCurrent && (!widget.stage || context.mediaReady))
        Navigator.of(context).pop();
    } finally {
      checking = false;
    }
  }

  @override
  Widget build(BuildContext c) {
    final w = widget;
    if (w.stage && !c.mediaReady) return const SizedBox.shrink();
    final max =
        MediaQuery.sizeOf(c).height * GlowSize.sheetFraction -
        MediaQuery.viewInsetsOf(c).bottom;
    final ink = w.stage ? GlowStage.onStage : c.ink.text;
    final panel = Material(
      color: w.stage ? GlowStage.stage : c.ink.surface,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(GlowRadius.l)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(GlowSpace.s16),
          child: LayoutBuilder(
            builder: (c, b) {
              final header = GestureDetector(
                onVerticalDragEnd: (e) {
                  if ((e.primaryVelocity ?? 0) > 0) _requestClose();
                },
                child: _stack([
                  Center(
                    child: Container(
                      width: GlowSpace.s32,
                      height: GlowSpace.s4,
                      color: w.stage ? GlowStage.onStage2 : c.ink.outlineStrong,
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            w.title,
                            style: c.type[TypeRole.title].copyWith(color: ink),
                          ),
                        ),
                      ),
                      if (ModalRoute.of(c)?.canPop ?? false)
                        _button(c.words.close, _requestClose, ButtonVariant.text),
                    ],
                  ),
                ]),
              );
              final all = [header, w.child, ...w.actions];
              final compact =
                  b.maxHeight < GlowSize.target * (4 + w.actions.length * 2) ||
                  MediaQuery.textScalerOf(c).scale(16) > 20;
              return compact
                  ? SingleChildScrollView(child: _stack(all))
                  : _stack([
                      header,
                      Flexible(child: SingleChildScrollView(child: w.child)),
                      ...w.actions,
                    ]);
            },
          ),
        ),
      ),
    );
    return PopScope<Object?>(
      canPop: w.dirtyGuard == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _requestClose();
      },
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: math.max(0, max)),
        child: w.stage ? Theme(data: GlowTheme.stage, child: panel) : panel,
      ),
    );
  }
}

class DirtyExitSheet extends StatelessWidget {
  const DirtyExitSheet({
    super.key,
    required this.onSave,
    required this.onDiscard,
    required this.onStay,
    this.saving = false,
  });
  final VoidCallback onSave;
  final VoidCallback onDiscard;
  final VoidCallback onStay;
  final bool saving;

  @override
  Widget build(BuildContext c) => GlowSheet(
    title: c.words.changes,
    child: const SizedBox.shrink(),
    dirtyGuard: () async {
      if (!saving) onStay();
      return false;
    },
    actions: [
      GlowButton(
        variant: ButtonVariant.primary,
        label: c.words.save,
        loading: saving,
        onPressed: saving ? null : onSave,
      ),
      _button(c.words.discard, saving ? null : onDiscard, ButtonVariant.destructive),
      _button(c.words.stay, saving ? null : onStay, ButtonVariant.text),
    ],
  );
}

class GlowDialog extends StatelessWidget {
  const GlowDialog({
    super.key,
    required this.title,
    required this.impact,
    required this.confirm,
    required this.cancel,
    this.destructive = false,
    this.content,
  });
  final String title;
  final String impact;
  final ActionSpec confirm;
  final ActionSpec cancel;
  final bool destructive;
  final Widget? content;

  @override
  Widget build(BuildContext c) => Dialog(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(GlowSpace.s24),
      child: _stack([
        _heading(c, title),
        Text(impact),
        ?content,
        OverflowBar(
          spacing: GlowSize.gap,
          overflowSpacing: GlowSize.gap,
          alignment: MainAxisAlignment.end,
          children: [
            cancel.build(),
            confirm.build(destructive ? ButtonVariant.finalDestructive : ButtonVariant.primary),
          ],
        ),
      ]),
    ),
  );
}

class WipeImpactDialog extends StatefulWidget {
  const WipeImpactDialog({
    super.key,
    required this.scope,
    required this.impact,
    required this.confirmationWord,
    required this.onConfirm,
    required this.onCancel,
    this.busy = false,
  });
  final WipeScope scope;
  final String impact;
  final String confirmationWord;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final bool busy;
  @override
  State<WipeImpactDialog> createState() => _WipeImpactDialogState();
}

class _WipeImpactDialogState extends State<WipeImpactDialog> {
  final input = TextEditingController();
  final focus = FocusNode();
  bool valid = false;
  @override
  void didUpdateWidget(WipeImpactDialog old) {
    super.didUpdateWidget(old);
    if (widget.scope != old.scope ||
        widget.confirmationWord != old.confirmationWord ||
        widget.impact != old.impact) {
      valid = false;
      input.clear();
    }
  }

  @override
  void dispose() {
    input.dispose();
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    if (!c.protected) return const SizedBox.shrink();
    final w = widget;
    final title = w.scope == WipeScope.photos ? c.words.wipePhotos : c.words.wipeAll;
    return GlowDialog(
      title: title,
      impact: [w.impact, c.words.wipeWarning].join('\n'),
      content: TextField(
        controller: input,
        focusNode: focus,
        enabled: !w.busy,
        autocorrect: false,
        enableSuggestions: false,
        decoration: InputDecoration(labelText: c.words.typeWord(w.confirmationWord)),
        onChanged: (v) => setState(() => valid = v.isNotEmpty && v == w.confirmationWord),
      ),
      cancel: ActionSpec(c.words.cancel, w.busy ? null : w.onCancel),
      confirm: ActionSpec(
        title,
        valid && !w.busy
            ? () {
                if (c.protected && valid && input.text == widget.confirmationWord) {
                  setState(() => valid = false);
                  input.clear();
                  widget.onConfirm();
                }
              }
            : null,
        busy: w.busy,
      ),
      destructive: true,
    );
  }
}

class GlowSnackbar extends StatelessWidget {
  const GlowSnackbar({super.key, required this.text, this.action});
  final String text;
  final ActionSpec? action;

  void show(BuildContext c) {
    final host = ScaffoldMessenger.of(c);
    host.removeCurrentSnackBar();
    host.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: action == null ? 4 : 6),
        persist: action != null && MediaQuery.accessibleNavigationOf(c),
        backgroundColor: c.ink.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(GlowRadius.m)),
        elevation: 0,
        content: this,
      ),
    );
  }

  @override
  Widget build(BuildContext c) => Semantics(
    liveRegion: true,
    child: _wrap([
      Text(text, style: c.type[TypeRole.body]),
      if (action != null) action!.build(ButtonVariant.text),
    ]),
  );
}

class GlowBanner extends StatelessWidget {
  const GlowBanner({super.key, required this.kind, required this.text, this.action});
  final BannerKind kind;
  final String text;
  final ActionSpec? action;

  @override
  Widget build(BuildContext c) {
    final p = c.ink;
    final (bg, ink) = switch (kind) {
      BannerKind.emergency => (p.emergency, p.onEmergency),
      BannerKind.error => (p.errorContainer, p.onErrorContainer),
      BannerKind.warning => (p.warningContainer, p.warning),
      BannerKind.info => (p.accentContainer, p.onAccentContainer),
    };
    return DecoratedBox(
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(GlowRadius.m)),
      child: Padding(
        padding: const EdgeInsets.all(GlowSpace.s16),
        child: _stack([
          Semantics(
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconTheme(
                  data: IconThemeData(color: ink),
                  child: GlowIcon(
                    glyph: kind == BannerKind.info ? GlowGlyph.info : GlowGlyph.warning,
                  ),
                ),
                const SizedBox(width: GlowSize.gap),
                Expanded(
                  child: Text(text, style: c.type[TypeRole.body].copyWith(color: ink)),
                ),
              ],
            ),
          ),
          if (action != null) action!.build(),
        ]),
      ),
    );
  }
}

class Disclaimer extends StatelessWidget {
  const Disclaimer({super.key, required this.text, required this.placement});
  final String text;
  final DisclaimerUse placement;

  @override
  Widget build(BuildContext c) => Padding(
    padding: const EdgeInsets.symmetric(vertical: GlowSpace.s12),
    child: Text(
      text,
      style: c.type[placement == DisclaimerUse.about ? TypeRole.body : TypeRole.bodySmall]
          .copyWith(color: c.ink.text2),
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.art,
    required this.headline,
    required this.body,
    this.primary,
  });
  final Art? art;
  final String headline;
  final String body;
  final ActionSpec? primary;

  @override
  Widget build(BuildContext c) => _stack([
    if (art != null) GlowIllustration(art: art!),
    _heading(c, headline),
    Text(body),
    if (primary != null) primary!.build(ButtonVariant.primary),
  ]);
}

class SafeReadError extends StatelessWidget {
  const SafeReadError({
    super.key,
    required this.failure,
    this.onRetry,
    this.alternative,
    this.fullScreen = false,
  });
  final Failure failure;
  final VoidCallback? onRetry;
  final ActionSpec? alternative;
  final bool fullScreen;

  @override
  Widget build(BuildContext c) {
    final l = c.words;
    final message = switch (failure) {
      Failure.permissionDenied => l.denied,
      Failure.locked => l.lockedError,
      Failure.invalidInput => l.invalid,
      Failure.unavailable => l.unavailable,
      Failure.corrupt => l.corrupt,
      Failure.storageFull => l.storageFull,
      Failure.unsupported => l.unsupported,
      Failure.canceled => null,
    };
    if (message == null) return const SizedBox.shrink();
    final panel = _stack([
      GlowBanner(
        kind: BannerKind.error,
        text: message,
        action: onRetry == null ? null : ActionSpec(l.retry, onRetry),
      ),
      if (alternative != null) alternative!.build(ButtonVariant.text),
    ]);
    return fullScreen ? Center(child: SingleChildScrollView(child: panel)) : panel;
  }
}

class DelayedPlaceholder extends StatelessWidget {
  const DelayedPlaceholder({
    super.key,
    required this.elapsed,
    required this.status,
    required this.kind,
  });
  final Duration elapsed;
  final String status;
  final PlaceholderKind kind;

  @override
  Widget build(BuildContext c) {
    final ms = elapsed.inMilliseconds;
    if (kind == PlaceholderKind.photo)
      return const ColoredBox(
        color: GlowStage.stageThumbPlaceholder,
        child: AspectRatio(aspectRatio: 1),
      );
    if (kind == PlaceholderKind.credential || kind == PlaceholderKind.migration) {
      if (ms < (kind == PlaceholderKind.credential ? 400 : 500)) return const SizedBox.shrink();
      return OperationProgress(label: status, completed: 0);
    }
    return ms < 300
        ? const SizedBox.shrink()
        : _stack([
            for (int i = 0; i < 2; i++)
              Container(
                height: GlowSize.target,
                decoration: BoxDecoration(
                  color: c.ink.surfaceAlt,
                  borderRadius: BorderRadius.circular(GlowRadius.m),
                ),
              ),
            if (ms >= 2000) Semantics(liveRegion: true, child: Text(status)),
          ]);
  }
}

class OperationProgress extends StatelessWidget {
  const OperationProgress({
    super.key,
    required this.label,
    required this.completed,
    this.total,
    this.onCancel,
  });
  final String label;
  final int completed;
  final int? total;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext c) {
    final n = total;
    return _stack([
      Text(label),
      if (c.motion.reduce && (n == null || n <= 0))
        ColoredBox(color: c.ink.accentContainer, child: const SizedBox(height: 4))
      else
        LinearProgressIndicator(
          value: n != null && n > 0 ? (completed / n).clamp(0.0, 1.0) : null,
          color: c.ink.accent,
          backgroundColor: c.ink.accentContainer,
        ),
      if (n != null)
        Text(c.words.progressCount(completed, n), style: c.type.tabular(TypeRole.body)),
      if (onCancel != null) _button(c.words.cancel, onCancel, ButtonVariant.text),
    ]);
  }
}

enum FlagId { breathing, swelling, faint, severe, eye, rash, fever }

enum AlertTier { none, urgent, emergency }

AlertTier severityOf(Set<FlagId> flags) => flags.isEmpty
    ? AlertTier.none
    : flags.any(const {FlagId.breathing, FlagId.swelling, FlagId.faint}.contains)
    ? AlertTier.emergency
    : AlertTier.urgent;

class RedFlagChecklist extends StatelessWidget {
  const RedFlagChecklist({
    super.key,
    required this.selected,
    required this.onToggle,
    required this.onNone,
    required this.onDialer,
    this.dialerUnavailable = false,
  });
  final Set<FlagId> selected;
  final ValueChanged<FlagId> onToggle;
  final VoidCallback onNone;
  final VoidCallback onDialer;
  final bool dialerUnavailable;

  @override
  Widget build(BuildContext c) {
    final l = c.words;
    final labels = [
      l.safetyBreathing,
      l.safetySwelling,
      l.safetyFaint,
      l.safetySevere,
      l.safetyEye,
      l.safetyRash,
      l.safetyFever,
    ];
    final tier = severityOf(selected);
    final body = _stack([
      _heading(c, l.safetyChecklist),
      for (final flag in FlagId.values)
        GlowCheckbox(
          label: labels[flag.index],
          checked: selected.contains(flag),
          onChanged: (_) => onToggle(flag),
        ),
      _button(l.safetyNone, selected.isEmpty ? onNone : null),
      Disclaimer(text: l.safetyDisclaimer, placement: DisclaimerUse.safety),
    ]);
    return LayoutBuilder(
      builder: (c, b) {
        final sticky = b.hasBoundedHeight && b.maxHeight >= GlowSize.target * 6;
        return _stack([
          if (tier != AlertTier.none)
            GlowBanner(
              key: ValueKey(tier),
              kind: BannerKind.emergency,
              text: tier == AlertTier.emergency ? l.safetyEmergency : l.safetyUrgent,
              action: tier == AlertTier.emergency ? ActionSpec(l.safetyDialer, onDialer) : null,
            ),
          if (tier == AlertTier.emergency && dialerUnavailable) Text(l.safetyPhone),
          if (sticky) Flexible(child: SingleChildScrollView(child: body)) else body,
        ]);
      },
    );
  }
}

class PauseView {
  const PauseView(this.message, {this.lastDay = false});
  final String message;
  final bool lastDay;
}

class PauseBanner extends StatelessWidget {
  const PauseBanner({super.key, required this.pause, required this.onEnd, this.onExtend});
  final PauseView pause;
  final VoidCallback onEnd;
  final VoidCallback? onExtend;

  @override
  Widget build(BuildContext c) => _stack([
    GlowBanner(
      kind: BannerKind.warning,
      text: pause.message,
      action: ActionSpec(c.words.safetyEnd, onEnd),
    ),
    if (pause.lastDay && onExtend != null) _button(c.words.safetyExtend, onExtend),
  ]);
}
