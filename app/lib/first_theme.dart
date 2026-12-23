part of 'main.dart';

/// Offer the choice at most once per launch. Back leaves the preference
/// untouched, while confirming System prevents another prompt on restart.
Future<bool> promptFirstTheme(BuildContext context) async {
  if (!context.mounted) return false;
  final g = context.readLog;
  if (!g.needsFirstTheme || ModalRoute.of(context)?.isCurrent == false) return false;
  g._themeOffered = true;
  final accepted = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    animationStyle: context.motion.reduce ? AnimationStyle.noAnimation : null,
    builder: (_) => const _FirstThemeDialog(),
  );
  // A disk error is handled by the same blocking retry screen as other writes.
  return accepted == true && await g.committed();
}

class _FirstThemeDialog extends StatefulWidget {
  const _FirstThemeDialog();

  @override
  State<_FirstThemeDialog> createState() => _FirstThemeDialogState();
}

class _FirstThemeDialogState extends State<_FirstThemeDialog> {
  ThemeMode _selected = ThemeMode.system;
  bool _failed = false;

  void _confirm() {
    if (ModalRoute.of(context)?.isCurrent != true) return;
    final g = context.readLog;
    if (!g.save(() => g.appearanceTheme = _selected)) {
      setState(() => _failed = true);
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, ink = context.ink;
    final light = GlowColors.light.surface, dark = GlowColors.dark.bg;
    Widget choice(ThemeMode mode, String label, Color start, Color end) =>
        RadioListTile<ThemeMode>(
          key: ValueKey(mode),
          value: mode,
          title: Text(label, style: context.type[TypeRole.label]),
          controlAffinity: ListTileControlAffinity.trailing,
          selected: mode == _selected,
          activeColor: ink.accent,
          selectedTileColor: ink.accentContainer,
          tileColor: ink.surfaceAlt,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(GlowRadius.m)),
          contentPadding: const EdgeInsetsDirectional.only(start: GlowSpace.s12),
          secondary: Container(
            width: GlowSize.icon,
            height: GlowSize.icon,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: ink.outlineStrong),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [start, end],
                stops: const [.5, .5],
              ),
            ),
          ),
        );

    return Dialog(
      key: const ValueKey('first-theme'),
      backgroundColor: ink.surface,
      insetPadding: const EdgeInsets.all(GlowSpace.s16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 412),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(GlowSpace.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: GlowSpace.s16,
            children: [
              Semantics(
                header: true,
                child: Text(l.first_theme_title, style: context.type[TypeRole.title]),
              ),
              Text(l.first_theme_hint, style: context.type[TypeRole.bodySmall]),
              RadioGroup<ThemeMode>(
                groupValue: _selected,
                onChanged: (value) {
                  if (value != null) setState(() => _selected = value);
                },
                child: Column(
                  spacing: GlowSpace.s8,
                  children: [
                    choice(ThemeMode.system, l.first_theme_default, light, dark),
                    choice(ThemeMode.light, l.pref_light, light, light),
                    choice(ThemeMode.dark, l.pref_dark, dark, dark),
                  ],
                ),
              ),
              if (_failed) GlowBanner(kind: BannerKind.error, text: l.pref_setting_error),
              GlowButton(
                variant: ButtonVariant.primary,
                label: _failed ? l.common_retry : l.common_continue,
                onPressed: _confirm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
