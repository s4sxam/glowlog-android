part of 'components.dart';

class PrivacyCover extends StatelessWidget {
  const PrivacyCover({super.key, required this.visible, required this.child});
  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext c) => visible
      ? ColoredBox(
          color: c.ink.bg,
          child: const Center(
            child: BrandMark(use: MarkUse.cover, extent: GlowSize.brandLarge),
          ),
        )
      : child;
}

/// Short-lived input container. Never use it as a provider key or route argument.
/// Consume submitted values once and clear them on cancellation.
class SecretDraft {
  SecretDraft([String initial = '']) : _value = initial;
  String _value;
  void replace(String value) => _value = value;
  String take() {
    final value = _value;
    clear();
    return value;
  }

  void clear() => _value = '';
  @override
  String toString() => '[protected]';
}

enum PinPhase { idle, entering, verifying, wrong, lockedOut, storageError }

class PinState {
  const PinState(this.phase, {this.message, this.remaining = Duration.zero, this.attempt = 0});
  final PinPhase phase;
  final String? message;
  final Duration remaining;
  final int attempt;
  bool get enabled =>
      phase == PinPhase.idle || phase == PinPhase.entering || phase == PinPhase.wrong;
}

class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.length,
    required this.state,
    required this.onSubmit,
    required this.showBiometric,
    this.onBiometric,
    this.onLengthChanged,
    this.verifyingFor = Duration.zero,
  });
  final int length;
  final PinState state;
  final ValueChanged<SecretDraft> onSubmit;
  final bool showBiometric;
  final VoidCallback? onBiometric;
  final ValueChanged<int>? onLengthChanged;
  final Duration verifyingFor;
  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  final List<int> _digits = [];
  final keyboard = FocusNode();
  bool submitted = false;
  @override
  void dispose() {
    _digits.clear();
    keyboard.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(PinPad old) {
    super.didUpdateWidget(old);
    if (widget.state.phase != old.state.phase || widget.state.attempt != old.state.attempt) {
      if (widget.state.phase != PinPhase.entering) _digits.clear();
      submitted = false;
    }
    if (widget.length == 0 && old.length != 0) _digits.clear();
  }

  bool get enabled => !submitted && widget.state.enabled && context.protected;
  void _press(int n) {
    if (!enabled) return;
    if (n == -1 && _digits.isNotEmpty) {
      _digits.removeLast();
    } else if (n >= 0 && n <= 9 && _digits.length < 12) {
      _digits.add(n);
    } else {
      return;
    }
    setState(() {});
    widget.onLengthChanged?.call(_digits.length);
  }

  void _submit() {
    if (!enabled || _digits.length < 6) return;
    final value = SecretDraft(_digits.join());
    setState(() {
      submitted = true;
      _digits.clear();
    });
    widget.onSubmit(value);
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || !enabled) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.backspace) {
      _press(-1);
    } else if (event.logicalKey == LogicalKeyboardKey.enter && node.hasPrimaryFocus) {
      _submit();
    } else {
      final n = int.tryParse(event.character ?? '');
      if (n == null) return KeyEventResult.ignored;
      _press(n);
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext c) {
    if (!c.protected) return const SizedBox.shrink();
    final w = widget, l = c.words;
    if (w.state.phase == PinPhase.lockedOut)
      return LockoutCountdown(remaining: w.state.remaining, method: l.locked);
    Widget key(int i) {
      final digit = i == 10 ? 0 : i + 1;
      final bio = i == 9, erase = i == 11;
      if (bio && !w.showBiometric) return const SizedBox.square(dimension: GlowSize.pinKey);
      final name = bio
          ? l.biometric
          : erase
          ? l.backspace
          : c.number(digit);
      final VoidCallback? tap = !enabled
          ? null
          : bio
          ? w.onBiometric
          : erase
          ? (_digits.isEmpty ? null : () => _press(-1))
          : (_digits.length == 12 ? null : () => _press(digit));
      return SizedBox.square(
        dimension: GlowSize.pinKey,
        child: Material(
          color: c.ink.surfaceAlt,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: tap,
            splashFactory: NoSplash.splashFactory,
            highlightColor: c.ink.text.withValues(alpha: GlowSize.pressedAlpha),
            child: Semantics(
              label: name,
              button: true,
              enabled: tap != null,
              child: ExcludeSemantics(
                child: Center(
                  child: bio || erase
                      ? GlowIcon(glyph: bio ? GlowGlyph.fingerprint : GlowGlyph.backspace)
                      : Text(name, style: c.type[TypeRole.title]),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Focus(
      focusNode: keyboard,
      autofocus: true,
      onKeyEvent: _key,
      child: _stack([
        Semantics(
          label: l.pinLength(_digits.length),
          child: ExcludeSemantics(
            child: Text(
              '•' * _digits.length,
              textAlign: TextAlign.center,
              style: c.type[TypeRole.title],
            ),
          ),
        ),
        if (w.state.message != null)
          Semantics(
            liveRegion: true,
            child: Text(
              w.state.message!,
              style: c.type[TypeRole.body].copyWith(color: c.ink.error),
            ),
          ),
        if (!enabled && (submitted || w.state.phase == PinPhase.verifying))
          DelayedPlaceholder(
            elapsed: w.verifyingFor,
            status: l.verify,
            kind: PlaceholderKind.credential,
          ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: _stack([
            for (int r = 0; r < 4; r++)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: GlowSize.gap,
                children: [for (int i = 0; i < 3; i++) key(r * 3 + i)],
              ),
          ]),
        ),
        if (_digits.length >= 6)
          _button(l.continueButton, enabled ? _submit : null, ButtonVariant.primary),
      ]),
    );
  }
}

/// A synchronous, on-device strength assessment. The host supplies approved
/// policy and localized guidance without retaining the input.
typedef StrengthCheck = ({double fraction, String guidance}) Function(String);

class PassphraseField extends StatefulWidget {
  const PassphraseField({
    super.key,
    required this.draft,
    required this.onSubmit,
    this.creating = false,
    this.strengthCheck,
    this.error,
  });
  final SecretDraft draft;
  final ValueChanged<SecretDraft> onSubmit;
  final bool creating;
  final StrengthCheck? strengthCheck;
  final String? error;
  @override
  State<PassphraseField> createState() => _PassphraseFieldState();
}

class _PassphraseFieldState extends State<PassphraseField> {
  final first = TextEditingController(), second = TextEditingController();
  bool revealed = false, mismatch = false;
  @override
  void initState() {
    super.initState();
    first.text = widget.draft.take();
  }

  @override
  void dispose() {
    first.dispose();
    second.dispose();
    widget.draft.clear();
    super.dispose();
  }

  void submit() {
    if (!context.protected || first.text.isEmpty) return;
    if (widget.creating && first.text != second.text) {
      setState(() {
        mismatch = true;
        second.clear();
      });
      return;
    }
    final value = SecretDraft(first.text);
    setState(() {
      first.clear();
      second.clear();
      revealed = false;
      mismatch = false;
    });
    widget.onSubmit(value);
  }

  @override
  Widget build(BuildContext c) {
    if (!c.protected) return const SizedBox.shrink();
    final l = c.words;
    final strength = widget.creating && first.text.isNotEmpty
        ? widget.strengthCheck?.call(first.text)
        : null;
    Widget field(TextEditingController input, String label) => TextField(
      controller: input,
      obscureText: !revealed,
      autocorrect: false,
      enableSuggestions: false,
      smartDashesType: SmartDashesType.disabled,
      smartQuotesType: SmartQuotesType.disabled,
      keyboardType: TextInputType.visiblePassword,
      autofillHints: [widget.creating ? AutofillHints.newPassword : AutofillHints.password],
      decoration: InputDecoration(labelText: label),
      onChanged: (_) => setState(() => mismatch = false),
    );
    return _stack([
      field(first, l.passphrase),
      _button(
        revealed ? l.hide : l.reveal,
        () => setState(() => revealed = !revealed),
        ButtonVariant.text,
      ),
      if (widget.creating) ...[
        Text(l.minimumLength(10)),
        if (strength != null) ...[
          ExcludeSemantics(
            child: LinearProgressIndicator(value: strength.fraction.clamp(0.0, 1.0)),
          ),
          Text(strength.guidance),
        ],
        field(second, l.repeatPhrase),
      ],
      if (mismatch || widget.error != null)
        Semantics(liveRegion: true, child: Text(mismatch ? l.mismatch : widget.error!)),
      _button(
        l.continueButton,
        first.text.isEmpty ||
                widget.creating && (first.text.characters.length < 10 || second.text.isEmpty)
            ? null
            : submit,
        ButtonVariant.primary,
      ),
    ]);
  }
}

class LockoutCountdown extends StatelessWidget {
  const LockoutCountdown({
    super.key,
    required this.remaining,
    required this.method,
    this.onAlternative,
  });
  final Duration remaining;
  final String method;
  final VoidCallback? onAlternative;

  @override
  Widget build(BuildContext c) {
    if (!c.protected) return const SizedBox.shrink();
    final s = math.max(0, (remaining.inMilliseconds / 1000).ceil());
    final l = c.words;
    final text = s == 0 ? l.retryNow : l.retrySeconds(s);
    return _stack([
      Text(method),
      Semantics(
        liveRegion: s % 10 == 0,
        label: text,
        child: ExcludeSemantics(child: Text(text, style: c.type.tabular(TypeRole.title))),
      ),
      if (onAlternative != null) _button(l.tryAlternative, onAlternative),
    ]);
  }
}

class CodeGroups {
  CodeGroups(this._read);
  final String Function(int oneBasedIndex) _read;
  String group(int n) {
    final text = _read(n).toUpperCase();
    if (!RegExp(r'^[0-9A-F]{4}$').hasMatch(text)) throw StateError('Invalid recovery group');
    return text;
  }

  @override
  String toString() => '[protected]';
}

class RecoveryCodeGrid extends StatelessWidget {
  const RecoveryCodeGrid({
    super.key,
    required this.groups,
    required this.revealed,
    required this.onToggleReveal,
  });
  final CodeGroups groups;
  final bool revealed;
  final VoidCallback onToggleReveal;

  @override
  Widget build(BuildContext c) {
    if (!c.protected) return const SizedBox.shrink();
    final l = c.words;
    Widget group(int i) {
      final value = revealed ? groups.group(i) : null;
      return GlowCard(
        kind: CardKind.inset,
        child: Semantics(
          container: true,
          label: l.groupNumber(i),
          value: value?.split('').join(' '),
          child: ExcludeSemantics(
            child: _stack([
              Text(c.number(i)),
              Text(
                value ?? '••••',
                textDirection: TextDirection.ltr,
                style: c.type[TypeRole.code],
              ),
            ]),
          ),
        ),
      );
    }

    return _stack([
      _button(revealed ? l.hideCode : l.showCode, onToggleReveal),
      LayoutBuilder(
        builder: (c, b) {
          final one =
              MediaQuery.textScalerOf(c).scale(20) >= 30 ||
              b.maxWidth <
                  2 * (_width(c, 'FFFF', c.type[TypeRole.code]) + GlowSpace.s32) + GlowSize.gap;
          return Directionality(
            textDirection: TextDirection.ltr,
            child: Wrap(
              spacing: GlowSize.gap,
              runSpacing: GlowSize.gap,
              children: [
                for (int i = 1; i <= 8; i++)
                  SizedBox(
                    width: one ? b.maxWidth : (b.maxWidth - GlowSize.gap) / 2,
                    child: group(i),
                  ),
              ],
            ),
          );
        },
      ),
    ]);
  }
}

enum RecoveryMode { confirm, recover }

class RecoveryEntry extends StatefulWidget {
  const RecoveryEntry({
    super.key,
    required this.mode,
    required this.indices,
    required this.onSubmit,
    this.onShowAgain,
  });
  final RecoveryMode mode;
  final List<int> indices;
  final ValueChanged<SecretDraft> onSubmit;
  final VoidCallback? onShowAgain;
  @override
  State<RecoveryEntry> createState() => _RecoveryEntryState();
}

class _RecoveryEntryState extends State<RecoveryEntry> {
  final inputs = List.generate(8, (_) => TextEditingController());
  bool invalid = false;
  @override
  void dispose() {
    for (final input in inputs) {
      input.dispose();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(RecoveryEntry old) {
    super.didUpdateWidget(old);
    if (old.mode != widget.mode || !listEquals(old.indices, widget.indices)) {
      for (final input in inputs) {
        input.clear();
      }
      invalid = false;
    }
  }

  void submit() {
    if (!context.protected) return;
    final parts = widget.indices.map((i) => inputs[i - 1].text.toUpperCase()).toList();
    if (parts.any((p) => !RegExp(r'^[0-9A-F]{4}$').hasMatch(p))) {
      setState(() => invalid = true);
      return;
    }
    final result = SecretDraft(parts.join());
    for (final input in inputs) {
      input.clear();
    }
    setState(() => invalid = false);
    widget.onSubmit(result);
  }

  @override
  Widget build(BuildContext c) {
    if (!c.protected) return const SizedBox.shrink();
    final indices = widget.indices;
    final confirm = widget.mode == RecoveryMode.confirm;
    if (indices.length != (confirm ? 2 : 8) ||
        indices.toSet().length != indices.length ||
        indices.any((i) => i < 1 || i > 8) ||
        !confirm && !listEquals(indices, [1, 2, 3, 4, 5, 6, 7, 8]))
      return const SizedBox.shrink();
    return FocusTraversalGroup(
      child: _stack([
        for (final i in indices)
          TextField(
            key: ValueKey(i),
            controller: inputs[i - 1],
            obscureText: true,
            textDirection: TextDirection.ltr,
            enableSuggestions: false,
            enableInteractiveSelection: false,
            autocorrect: false,
            autofillHints: null,
            keyboardType: TextInputType.visiblePassword,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[A-Fa-f0-9]')),
              LengthLimitingTextInputFormatter(4),
            ],
            decoration: InputDecoration(labelText: c.words.groupNumber(i)),
          ),
        if (invalid) Text(c.words.invalidCode),
        _button(c.words.continueButton, submit, ButtonVariant.primary),
        if (confirm && widget.onShowAgain != null)
          _button(c.words.showAgain, widget.onShowAgain, ButtonVariant.text),
      ]),
    );
  }
}
