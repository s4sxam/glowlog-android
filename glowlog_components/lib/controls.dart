import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'foundation.dart';

enum ButtonVariant { primary, secondary, tonal, text, destructive, finalDestructive }

enum Tone { sage, dawn, dusk, neutral }

enum GlowGlyph {
  check,
  lock,
  sun,
  clock,
  warning,
  minus,
  plus,
  safety,
  forward,
  chevronUp,
  chevronDown,
  today,
  routine,
  unlocked,
  reports,
  more,
  moon,
  drop,
  droplets,
  jar,
  tube,
  dropper,
  leaf,
  flask,
  sprayBottle,
  sponge,
  towel,
  timer,
  shield,
  heart,
  wave,
  cloud,
  snowflake,
  hand,
  cottonPad,
  brush,
  circle,
  dotGrid,
  pause,
  partial,
  skipped,
  backspace,
  fingerprint,
  info,
  menu,
  badge,
}

enum CardKind { hero, standard, inset }

enum WindowClass { compact, medium, expanded }

typedef PaneBuilder = Widget Function(BuildContext context, WindowClass size);

// Supply reviewed local vectors and gen-l10n functions at the composition root.
class ControlBindings extends InheritedWidget {
  const ControlBindings({
    super.key,
    required super.child,
    required this.draw,
    required this.pending,
    required this.ratingLabel,
    required this.question,
    required this.number,
    required this.counter,
    required this.increase,
    required this.decrease,
    required this.safety,
    required this.shortSafety,
    required this.stateWord,
    required this.none,
    required this.beginCount,
    required this.breakouts,
  });
  final Widget Function(GlowGlyph, Color, bool) draw;
  final String Function(String) pending, increase, decrease;
  final String Function(int, String) ratingLabel;
  final String Function(int) number;
  final String Function(int, int) counter;
  final String question, safety, shortSafety, none, beginCount, breakouts;
  final String Function(bool) stateWord;
  static ControlBindings of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<ControlBindings>()!;
  @override
  bool updateShouldNotify(ControlBindings oldWidget) => true;
}

class AdaptiveContent extends StatelessWidget {
  const AdaptiveContent({super.key, required this.builder});
  final PaneBuilder builder;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (c, box) => builder(c, switch (box.maxWidth) {
      < GlowWindow.medium => WindowClass.compact,
      < GlowWindow.expanded => WindowClass.medium,
      _ => WindowClass.expanded,
    }),
  );
}

(Color, Color) _tone(GlowColors c, Tone tone) => switch (tone) {
  Tone.dawn => (c.dawnContainer, c.onDawn),
  Tone.dusk => (c.duskContainer, c.onDusk),
  Tone.sage => (c.accentContainer, c.onAccentContainer),
  Tone.neutral => (c.surfaceAlt, c.text),
};

class GlowCard extends StatelessWidget {
  const GlowCard({super.key, required this.kind, required this.child, this.tone});
  final CardKind kind;
  final Widget child;
  final Tone? tone;
  @override
  Widget build(BuildContext context) {
    final c = context.ink;
    final hero = kind == CardKind.hero;
    final (bg, fg) = hero && tone != null
        ? _tone(c, tone!)
        : (kind == CardKind.inset ? c.surfaceAlt : c.surface, c.text);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(hero ? GlowRadius.l : GlowRadius.m),
      ),
      child: Padding(
        padding: EdgeInsets.all(hero ? GlowSpace.s24 : GlowSpace.s16),
        child: DefaultTextStyle.merge(
          style: context.type[TypeRole.body].copyWith(color: fg),
          child: child,
        ),
      ),
    );
  }
}

Widget _glyph(BuildContext c, GlowGlyph glyph, Color ink, [bool selected = false]) =>
    ExcludeSemantics(
      child: SizedBox.square(
        dimension: GlowSize.icon,
        child: ControlBindings.of(c).draw(glyph, ink, selected),
      ),
    );

class GlowIcon extends StatelessWidget {
  const GlowIcon({
    super.key,
    required this.glyph,
    this.tone,
    this.label,
    this.selected = false,
  });
  final GlowGlyph glyph;
  final Tone? tone;
  final String? label;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final c = context.ink;
    final icon = tone == null
        ? _glyph(context, glyph, IconTheme.of(context).color ?? c.text, selected)
        : DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: _tone(c, tone!).$1),
            child: Padding(
              padding: const EdgeInsets.all(GlowSpace.s8),
              child: _glyph(context, glyph, _tone(c, tone!).$2, selected),
            ),
          );
    return label == null ? icon : Semantics(image: true, label: label, child: icon);
  }
}

// Scale the paint layer only. Material and InkWell keep their full hit rectangle.
class _Target extends StatefulWidget {
  const _Target({
    super.key,
    required this.label,
    required this.tap,
    required this.fill,
    required this.ink,
    required this.child,
    this.checked,
    this.toggled,
    this.exclusive = true,
    this.selected,
    this.edge,
    this.pill = false,
    this.chip = false,
    this.busy = false,
    this.height = GlowSize.target,
    this.expanded,
  });
  final String label;
  final VoidCallback? tap;
  final Color fill, ink;
  final Color? edge;
  final bool? checked, selected, expanded, toggled;
  final bool exclusive;
  final bool pill, chip, busy;
  final double height;
  final Widget child;
  @override
  State<_Target> createState() => _TargetState();
}

class _TargetState extends State<_Target> {
  bool down = false, focused = false;
  @override
  Widget build(BuildContext context) {
    final w = widget;
    final m = context.motion;
    final active = w.tap != null;
    final press = active && down;
    final choice = w.toggled != null || w.checked != null || w.selected != null;
    final shape = w.pill
        ? const StadiumBorder()
        : RoundedRectangleBorder(borderRadius: BorderRadius.circular(GlowRadius.m));
    final layer = press
        ? Color.alphaBlend(w.ink.withValues(alpha: GlowSize.pressedAlpha), w.fill)
        : w.fill;
    const offset = GlowSize.focus + GlowSize.focusGap;
    return Semantics(
      container: true,
      button: w.checked == null && w.toggled == null ? true : null,
      toggled: w.toggled,
      inMutuallyExclusiveGroup: w.checked != null && w.exclusive,
      checked: w.checked,
      selected: w.selected,
      expanded: w.expanded,
      label: w.label,
      enabled: active,
      liveRegion: w.busy,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: w.tap,
          canRequestFocus: active,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          onFocusChange: (v) {
            if (mounted) setState(() => focused = v);
          },
          onHighlightChanged: (v) {
            if (mounted) setState(() => down = v);
          },
          child: ExcludeSemantics(
            child: Stack(
              fit: StackFit.passthrough,
              clipBehavior: Clip.none,
              children: [
                Opacity(
                  opacity: active || w.busy ? 1 : GlowSize.disabledAlpha,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: w.chip ? GlowSpace.s4 : 0),
                    child: AnimatedScale(
                      duration: press ? m.press : m.release,
                      curve: GlowMotion.cStandard,
                      scale: press && !m.reduce && !choice ? GlowSize.pressScale : 1,
                      child: AnimatedContainer(
                        duration: m.micro,
                        curve: Curves.easeOut,
                        decoration: ShapeDecoration(
                          color: layer,
                          shape: shape.copyWith(
                            side: w.edge == null
                                ? BorderSide.none
                                : BorderSide(color: w.edge!, width: GlowSize.border),
                          ),
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: GlowSize.target,
                            minHeight: w.chip ? GlowSize.chip : w.height,
                          ),
                          child: Center(widthFactor: 1, heightFactor: 1, child: w.child),
                        ),
                      ),
                    ),
                  ),
                ),
                if (focused && active)
                  Positioned.fill(
                    left: -offset,
                    right: -offset,
                    top: -offset,
                    bottom: -offset,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: shape.copyWith(
                            side: BorderSide(color: context.ink.accent, width: GlowSize.focus),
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
    );
  }
}

class GlowButton extends StatelessWidget {
  const GlowButton({
    super.key,
    required this.variant,
    required this.label,
    this.loading = false,
    this.icon,
    this.onPressed,
  });
  final ButtonVariant variant;
  final String label;
  final bool loading;
  final GlowGlyph? icon;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final c = context.ink;
    final (fill, ink) = switch (variant) {
      ButtonVariant.primary => (c.accent, c.onAccent),
      ButtonVariant.secondary => (c.surfaceAlt, c.text),
      ButtonVariant.tonal => (c.accentContainer, c.onAccentContainer),
      ButtonVariant.text => (Colors.transparent, c.accent),
      ButtonVariant.destructive => (c.errorContainer, c.onErrorContainer),
      ButtonVariant.finalDestructive => (c.error, Theme.of(context).colorScheme.onError),
    };
    final pending = ControlBindings.of(context).pending(label);
    Widget content(String text, Widget? prefix) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: GlowSpace.s16, vertical: GlowSpace.s8),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: GlowSize.gap,
        children: [
          if (prefix != null) prefix,
          Text(
            text,
            textAlign: TextAlign.center,
            style: context.type[TypeRole.label].copyWith(color: ink),
          ),
        ],
      ),
    );
    return _Target(
      label: loading ? pending : label,
      tap: loading ? null : onPressed,
      busy: loading,
      fill: fill,
      ink: ink,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Reserve the idle size throughout the busy state.
          AnimatedOpacity(
            duration: context.motion.fast,
            opacity: loading ? 0 : 1,
            child: content(label, icon == null ? null : _glyph(context, icon!, ink)),
          ),
          AnimatedSwitcher(
            duration: context.motion.fast,
            child: KeyedSubtree(
              key: ValueKey(loading),
              child: loading
                  ? content(
                      pending,
                      SizedBox.square(
                        dimension: GlowSize.spinner,
                        child: CircularProgressIndicator(
                          color: ink,
                          strokeWidth: GlowSize.focus,
                          value: context.motion.reduce ? GlowSize.staticSpinner : null,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

class GlowIconButton extends StatelessWidget {
  const GlowIconButton({super.key, required this.glyph, required this.label, this.onPressed});
  final GlowGlyph glyph;
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: _Target(
      label: label,
      tap: onPressed,
      pill: true,
      fill: Colors.transparent,
      ink: context.ink.text,
      child: GlowIcon(glyph: glyph),
    ),
  );
}

class GlowChip extends StatelessWidget {
  const GlowChip({super.key, required this.label, required this.selected, this.onChanged});
  final String label;
  final bool selected;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) {
    final c = context.ink;
    final fg = selected ? c.onAccentContainer : c.text;
    return _Target(
      label: label,
      tap: onChanged == null ? null : () => onChanged!(!selected),
      fill: selected ? c.accentContainer : c.surface,
      ink: fg,
      selected: selected,
      edge: selected ? null : c.outlineStrong,
      pill: true,
      chip: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: GlowSpace.s12, vertical: GlowSpace.s4),
        child: Wrap(
          spacing: GlowSize.gap,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (selected)
              AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: context.motion.fast,
                child: _glyph(context, GlowGlyph.check, fg),
              ),
            Text(label, style: context.type[TypeRole.label].copyWith(color: fg)),
          ],
        ),
      ),
    );
  }
}

class GlowStepper extends StatelessWidget {
  const GlowStepper({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    this.showLabel = true,
    this.onChanged,
  }) : assert(min <= value && value <= max);
  final String label;
  final bool showLabel;
  final int value, min, max;
  final ValueChanged<int>? onChanged;
  @override
  Widget build(BuildContext context) {
    final l = ControlBindings.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLabel) Text(label, style: context.type[TypeRole.label]),
        Wrap(
          spacing: GlowSize.gap,
          runSpacing: GlowSize.gap,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            GlowIconButton(
              glyph: GlowGlyph.minus,
              label: l.decrease(label),
              onPressed: onChanged != null && value > min ? () => onChanged!(value - 1) : null,
            ),
            Semantics(
              liveRegion: true,
              child: Text(l.number(value), style: context.type.tabular(TypeRole.title)),
            ),
            GlowIconButton(
              glyph: GlowGlyph.plus,
              label: l.increase(label),
              onPressed: onChanged != null && value < max ? () => onChanged!(value + 1) : null,
            ),
          ],
        ),
      ],
    );
  }
}

class RatingControl extends StatelessWidget {
  const RatingControl({
    super.key,
    this.value,
    required this.words,
    this.onChanged,
    this.saving = false,
  }) : assert(value == null || value >= 0 && value <= 5);
  final int? value;
  final List<String> words;
  final ValueChanged<int>? onChanged;
  final bool saving;
  @override
  Widget build(BuildContext context) {
    if (words.length != 5) throw ArgumentError('Expected five localized rating words');
    final c = context.ink;
    final l = ControlBindings.of(context);
    final style = context.type[TypeRole.titleSmall];
    return LayoutBuilder(
      builder: (context, box) {
        const gap = GlowSize.gap;
        const ideal = 5 * GlowSize.preferredRating + 4 * gap;
        final width = math.min(box.maxWidth, ideal);
        final text = List.generate(5, (i) => l.number(i + 1));
        double measure(String s) {
          final p = TextPainter(
            text: TextSpan(
              text: s,
              style: MediaQuery.boldTextOf(context)
                  ? style.copyWith(fontWeight: FontWeight.bold)
                  : style,
            ),
            textDirection: Directionality.of(context),
            locale: Localizations.maybeLocaleOf(context),
            textScaler: MediaQuery.textScalerOf(context),
          )..layout();
          final w = p.width;
          p.dispose();
          return w;
        }

        final minCell = math.max(
          GlowSize.target,
          text.map(measure).reduce(math.max) + 2 * GlowSpace.s4,
        );
        final n = MediaQuery.textScalerOf(context).scale(12) > 18
            ? 1
            : width >= 5 * minCell + 4 * gap
            ? 5
            : width >= 3 * minCell + 2 * gap
            ? 3
            : 1;
        final cell = (width - (n - 1) * gap) / n;
        Widget option(int i) {
          final chosen = value == i + 1;
          final fg = chosen ? c.onAccent : c.text;
          final number = Text(text[i], style: style.copyWith(color: fg));
          final check = AnimatedOpacity(
            opacity: chosen ? 1 : 0,
            duration: context.motion.fast,
            child: _glyph(context, GlowGlyph.check, fg),
          );
          return SizedBox(
            key: ValueKey(i),
            width: cell,
            child: _Target(
              label: l.ratingLabel(i + 1, words[i]),
              checked: chosen,
              busy: false,
              tap: saving || onChanged == null ? null : () => onChanged!(i + 1),
              height: GlowSize.ratingHeight,
              fill: chosen ? c.accent : c.surfaceAlt,
              ink: fg,
              edge: chosen ? null : c.outlineStrong,
              child: Padding(
                padding: const EdgeInsets.all(GlowSpace.s4),
                child: n == 1
                    ? Wrap(
                        spacing: gap,
                        alignment: WrapAlignment.center,
                        children: [
                          number,
                          Text(words[i], style: style.copyWith(color: fg)),
                          check,
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          number,
                          Text(
                            words[i],
                            style: context.type[TypeRole.caption].copyWith(color: fg),
                            textAlign: TextAlign.center,
                          ),
                          if (chosen) check,
                        ],
                      ),
              ),
            ),
          );
        }

        return Center(
          heightFactor: 1,
          child: SizedBox(
            width: width,
            child: Semantics(
              container: true,
              explicitChildNodes: true,
              label: l.question,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    alignment: WrapAlignment.center,
                    children: List.generate(5, option),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class GlowField extends StatelessWidget {
  const GlowField({
    super.key,
    required this.label,
    required this.controller,
    required this.focusNode,
    this.helper,
    this.error,
    this.limit,
    this.multiline = false,
    this.enabled = true,
    this.readOnly = false,
  });
  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String? helper, error;
  final int? limit;
  final bool multiline, enabled, readOnly;
  @override
  Widget build(BuildContext context) {
    final l = ControlBindings.of(context);
    final c = context.ink;
    final note = context.type[TypeRole.bodySmall];
    OutlineInputBorder edge(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(GlowRadius.m),
      borderSide: BorderSide(color: color, width: width),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: Text(label, style: context.type[TypeRole.label])),
        const SizedBox(height: GlowSpace.s4),
        Semantics(
          label: label,
          hint: helper,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            enabled: enabled,
            readOnly: readOnly,
            minLines: 1,
            maxLines: multiline ? null : 1,
            maxLength: limit,
            style: context.type[TypeRole.body],
            buildCounter: (
              _, {
              required currentLength,
              required isFocused,
              required maxLength,
            }) => null,
            decoration: InputDecoration(
              filled: true,
              fillColor: c.surfaceAlt,
              constraints: const BoxConstraints(minHeight: GlowSize.field),
              contentPadding: const EdgeInsets.all(GlowSpace.s16),
              enabledBorder: edge(error == null ? c.outlineStrong : c.error, GlowSize.border),
              disabledBorder: edge(c.outlineStrong, GlowSize.border),
              focusedBorder: edge(error == null ? c.accent : c.error, GlowSize.focus),
            ),
          ),
        ),
        if (helper != null)
          ExcludeSemantics(
            child: Text(helper!, style: note.copyWith(color: c.text3)),
          ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _glyph(context, GlowGlyph.warning, c.error),
                const SizedBox(width: GlowSpace.s8),
                Expanded(
                  child: Text(error!, style: note.copyWith(color: c.error)),
                ),
              ],
            ),
          ),
        if (limit != null)
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, v, _) {
              final length = v.text.characters.length;
              if (length <= limit! * GlowSize.noteThreshold) return const SizedBox.shrink();
              return Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  l.counter(length, limit!),
                  style: context.type.tabular(TypeRole.bodySmall),
                ),
              );
            },
          ),
      ],
    );
  }
}

class StickyActionBar extends StatelessWidget {
  const StickyActionBar({super.key, required this.primary, this.secondary, this.above});
  final Widget primary;
  final Widget? secondary, above;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.ink.bg,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(GlowSpace.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (above != null) ...[above!, const SizedBox(height: GlowSize.gap)],
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: GlowSize.primary),
              child: primary,
            ),
            if (secondary != null) ...[const SizedBox(height: GlowSize.gap), secondary!],
          ],
        ),
      ),
    ),
  );
}

class GlowAccordion extends StatelessWidget {
  const GlowAccordion({
    super.key,
    required this.title,
    required this.expanded,
    required this.child,
    required this.onChanged,
  });
  final String title;
  final bool expanded;
  final Widget child;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Target(
        key: ValueKey(title),
        label: title,
        expanded: expanded,
        fill: context.ink.surface,
        ink: context.ink.text,
        tap: () => onChanged(!expanded),
        child: Row(
          children: [
            Expanded(child: Text(title, style: context.type[TypeRole.titleSmall])),
            AnimatedRotation(
              turns: expanded ? 0.5 : 0,
              duration: context.motion.standard,
              child: _glyph(context, GlowGlyph.chevronDown, context.ink.text),
            ),
          ],
        ),
      ),
      ClipRect(
        child: AnimatedAlign(
          alignment: Alignment.topCenter,
          heightFactor: expanded ? 1 : 0,
          duration: context.motion.standard,
          curve: GlowMotion.cStandard,
          child: ExcludeFocus(
            excluding: !expanded,
            child: ExcludeSemantics(
              excluding: !expanded,
              child: IgnorePointer(
                ignoring: !expanded,
                child: TickerMode(enabled: expanded, child: child),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class SafetyAction extends StatelessWidget {
  const SafetyAction({super.key, required this.onPressed, this.compact = false});
  final VoidCallback onPressed;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final l = ControlBindings.of(context);
    final c = context.ink;
    return _Target(
      label: l.safety,
      tap: onPressed,
      fill: Colors.transparent,
      ink: c.text,
      child: Row(
        children: [
          _glyph(context, GlowGlyph.safety, c.accent),
          const SizedBox(width: GlowSize.gap),
          Expanded(
            child: Text(
              compact ? l.shortSafety : l.safety,
              style: context.type[TypeRole.titleSmall],
            ),
          ),
          _glyph(context, GlowGlyph.forward, c.text2),
        ],
      ),
    );
  }
}

class GlowRow extends StatelessWidget {
  const GlowRow({
    super.key,
    required this.title,
    this.detail,
    this.leading,
    this.trailing,
    this.onTap,
  });
  final String title;
  final String? detail;
  final GlowGlyph? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.ink;
    final body = Row(
      children: [
        if (leading != null) ...[
          GlowIcon(glyph: leading!, tone: Tone.neutral),
          const SizedBox(width: GlowSpace.s12),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.type[TypeRole.titleSmall]),
              if (detail != null)
                Text(detail!, style: context.type[TypeRole.bodySmall].copyWith(color: c.text2)),
            ],
          ),
        ),
      ],
    );
    final action = onTap == null
        ? body
        : _Target(
            label: [title, ?detail].join('\n'),
            tap: onTap,
            fill: Colors.transparent,
            ink: c.text,
            height: GlowSize.field,
            child: body,
          );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: GlowSize.field),
          child: Align(alignment: AlignmentDirectional.centerStart, child: action),
        ),
        if (trailing != null) ...[
          const SizedBox(height: GlowSize.gap),
          Align(alignment: AlignmentDirectional.centerEnd, child: trailing!),
        ],
        Padding(
          padding: const EdgeInsetsDirectional.only(start: GlowSpace.s16),
          child: Divider(height: GlowSize.border, thickness: GlowSize.border, color: c.outline),
        ),
      ],
    );
  }
}

class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.title, required this.rows});
  final String title;
  final List<Widget> rows;
  @override
  Widget build(BuildContext context) => rows.isEmpty
      ? const SizedBox.shrink()
      : Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: GlowSize.gap,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: context.type[TypeRole.titleSmall]),
            ),
            ...rows,
          ],
        );
}

class GlowCheckbox extends StatelessWidget {
  const GlowCheckbox({super.key, required this.label, required this.checked, this.onChanged});
  final String label;
  final bool checked;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) {
    final c = context.ink;
    return _Target(
      label: label,
      tap: onChanged == null ? null : () => onChanged!(!checked),
      checked: checked,
      exclusive: false,
      fill: Colors.transparent,
      ink: c.text,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: context.motion.fast,
            width: GlowSize.icon,
            height: GlowSize.icon,
            decoration: BoxDecoration(
              color: checked ? c.accent : c.surface,
              border: Border.all(
                color: checked ? c.accent : c.outlineStrong,
                width: GlowSize.focus,
              ),
              borderRadius: BorderRadius.circular(GlowSpace.s4),
            ),
            child: checked ? _glyph(context, GlowGlyph.check, c.onAccent) : null,
          ),
          const SizedBox(width: GlowSize.gap),
          Expanded(child: Text(label, style: context.type[TypeRole.body])),
        ],
      ),
    );
  }
}

class GlowSwitch extends StatelessWidget {
  const GlowSwitch({super.key, required this.label, required this.value, this.onChanged});
  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) {
    final c = context.ink;
    final l = ControlBindings.of(context);
    final track = AnimatedContainer(
      duration: context.motion.fast,
      width: GlowSize.trackWidth,
      height: GlowSize.trackHeight,
      padding: const EdgeInsets.all(GlowSpace.s4),
      decoration: ShapeDecoration(
        shape: StadiumBorder(
          side: BorderSide(color: value ? c.accent : c.outlineStrong, width: GlowSize.border),
        ),
        color: value ? c.accent : c.surfaceAlt,
      ),
      child: AnimatedAlign(
        duration: context.motion.fast,
        curve: GlowMotion.cStandard,
        alignment: value ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
        child: SizedBox.square(
          dimension: GlowSize.icon,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? c.onAccent : c.outlineStrong,
            ),
          ),
        ),
      ),
    );
    return _Target(
      label: label,
      tap: onChanged == null ? null : () => onChanged!(!value),
      toggled: value,
      fill: Colors.transparent,
      ink: c.text,
      child: LayoutBuilder(
        builder: (c, b) {
          final title = Text(label, style: c.type[TypeRole.body]);
          final state = Text(
            l.stateWord(value),
            style: c.type[TypeRole.label].copyWith(color: c.ink.text2),
          );
          if (!b.hasBoundedWidth ||
              b.maxWidth < 220 ||
              MediaQuery.textScalerOf(c).scale(16) > 24) {
            return Wrap(
              spacing: GlowSize.gap,
              runSpacing: GlowSize.gap,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [title, state, track],
            );
          }
          return Row(
            spacing: GlowSpace.s8,
            children: [
              Expanded(child: title),
              state,
              track,
            ],
          );
        },
      ),
    );
  }
}

class BreakoutStepper extends StatefulWidget {
  const BreakoutStepper({super.key, this.count, required this.onCount, required this.onBegin});
  final int? count;
  final ValueChanged<int> onCount;
  final VoidCallback onBegin;
  @override
  State<BreakoutStepper> createState() => _BreakoutStepperState();
}

class _BreakoutStepperState extends State<BreakoutStepper> {
  bool editing = false;
  @override
  Widget build(BuildContext context) {
    final l = ControlBindings.of(context);
    final count = widget.count;
    if (count == null && !editing) {
      return GlowButton(
        variant: ButtonVariant.secondary,
        label: l.beginCount,
        onPressed: () {
          setState(() => editing = true);
          widget.onBegin();
        },
      );
    }
    // Starting a count does not write zero. The first positive choice is one.
    return Wrap(
      spacing: GlowSize.gap,
      runSpacing: GlowSize.gap,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        GlowChip(
          label: l.none,
          selected: count == 0,
          onChanged: (selected) {
            if (selected) widget.onCount(0);
          },
        ),
        if (count == null || count == 0)
          GlowButton(
            variant: ButtonVariant.secondary,
            label: l.number(1),
            onPressed: () => widget.onCount(1),
          )
        else
          GlowStepper(
            label: l.breakouts,
            showLabel: false,
            value: count,
            min: 1,
            max: 30,
            onChanged: widget.onCount,
          ),
      ],
    );
  }
}

// Reuse the same interaction surface across component families.
typedef ControlTarget = _Target;
