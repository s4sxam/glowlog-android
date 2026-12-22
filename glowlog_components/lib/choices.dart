part of 'components.dart';

class Choice<T> {
  const Choice(this.value, this.label, {this.semanticLabel, this.enabled = true, this.detail});
  final T value;
  final String label;
  final String? semanticLabel, detail;
  final bool enabled;
}

class DayItem {
  const DayItem(
    this.date,
    this.label,
    this.description, {
    this.enabled = true,
    this.symbol,
    this.statusIcon,
    this.hasRating,
  });
  final LocalDate date;
  final String label, description;
  final bool enabled;
  final String? symbol;
  final IconData? statusIcon;
  final bool? hasRating;
}

class DayChip extends StatelessWidget {
  const DayChip({
    super.key,
    required this.day,
    required this.selected,
    this.onPressed,
    this.showDate = false,
  });
  final bool showDate;
  final DayItem day;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext c) => ControlTarget(
    label: day.description,
    tap: day.enabled ? onPressed : null,
    selected: selected,
    chip: true,
    pill: !showDate,
    fill: showDate && selected
        ? c.ink.accent
        : selected
        ? c.ink.accentContainer
        : c.ink.surfaceAlt,
    ink: showDate && selected ? c.ink.onAccent : c.ink.text,
    edge: showDate ? null : c.ink.outlineStrong,
    child: Padding(
      padding: const EdgeInsets.all(GlowSpace.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDate) ...[
            Text(
              day.label,
              style: c.type[TypeRole.caption].copyWith(
                color: selected ? c.ink.onAccent : c.ink.text2,
              ),
            ),
            Text(
              c.number(day.date.day),
              style: c.type
                  .tabular(TypeRole.titleSmall)
                  .copyWith(color: selected ? c.ink.onAccent : c.ink.text),
            ),
          ] else
            Wrap(
              alignment: WrapAlignment.center,
              spacing: GlowSpace.s4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (selected)
                  const SizedBox.square(
                    dimension: 16,
                    child: FittedBox(child: GlowIcon(glyph: GlowGlyph.check)),
                  ),
                Text(day.label, textAlign: TextAlign.center, style: c.type[TypeRole.label]),
              ],
            ),
          if (day.statusIcon != null)
            SizedBox(
              height: 20,
              child: Center(
                widthFactor: 1,
                child: Icon(
                  day.statusIcon,
                  size: 16,
                  color: showDate && selected ? c.ink.onAccent : c.ink.accent,
                ),
              ),
            ),
          if (day.symbol != null)
            Text(
              day.symbol!,
              style: c.type[TypeRole.label].copyWith(
                color: showDate && selected ? c.ink.onAccent : c.ink.text,
              ),
            ),
          if (!showDate && day.hasRating == false) const Text('○'),
        ],
      ),
    ),
  );
}

class WeekdaySelector extends StatelessWidget {
  const WeekdaySelector({
    super.key,
    required this.days,
    required this.selected,
    required this.width,
    required this.scaler,
    required this.onToggle,
  });
  final List<DayItem> days;
  final Set<LocalDate> selected;
  final double width;
  final TextScaler scaler;
  final ValueChanged<LocalDate> onToggle;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (c, box) {
      if (days.length != 7 || days.map((d) => d.date).toSet().length != 7)
        throw ArgumentError('Expected seven distinct dates');
      final available = math.min(width, box.maxWidth);
      final count = dayColumns(available, [
        for (final d in days)
          _width(c, d.label, c.type[TypeRole.label], scaler: scaler) + 2 * GlowSpace.s8,
      ]);
      final cell = (available - (count - 1) * GlowSize.gap) / count;
      return Wrap(
        spacing: GlowSize.gap,
        runSpacing: GlowSize.gap,
        children: [
          for (final d in days)
            SizedBox(
              key: ValueKey(d.date),
              width: cell,
              child: DayChip(
                day: d,
                selected: selected.contains(d.date),
                onPressed: () => onToggle(d.date),
              ),
            ),
        ],
      );
    },
  );
}

class GlowSegments<T> extends StatelessWidget {
  const GlowSegments({super.key, required this.items, required this.value, this.onChanged});
  final List<Choice<T>> items;
  final T value;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext c) => LayoutBuilder(
    builder: (context, box) {
      if (items.isEmpty) return const SizedBox.shrink();
      final w = (box.maxWidth - (items.length - 1) * GlowSize.gap) / items.length;
      final fits =
          w >= GlowSize.target &&
          items.every(
            (v) => _width(c, v.label, c.type[TypeRole.label]) + 2 * GlowSpace.s8 <= w,
          );
      return Material(
        color: c.ink.surfaceAlt,
        borderRadius: BorderRadius.circular(GlowRadius.m),
        child: Wrap(
          spacing: GlowSize.gap,
          runSpacing: GlowSize.gap,
          children: [
            for (final v in items)
              SizedBox(
                key: ValueKey(v.value),
                width: fits ? w : box.maxWidth,
                child: ControlTarget(
                  label: v.semanticLabel ?? v.label,
                  checked: v.value == value,
                  fill: v.value == value ? c.ink.surface : Colors.transparent,
                  ink: c.ink.text,
                  edge: v.value == value ? c.ink.outlineStrong : null,
                  tap: v.enabled && onChanged != null ? () => onChanged!(v.value) : null,
                  child: Padding(
                    padding: const EdgeInsets.all(GlowSpace.s8),
                    child: Text(
                      v.label,
                      style: c.type[TypeRole.label],
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class GlowRadio<T> extends StatelessWidget {
  const GlowRadio({super.key, required this.item, this.selected, this.onChanged});
  final Choice<T> item;
  final T? selected;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext c) {
    final owner = RadioGroup.maybeOf<T>(c);
    final tile = RadioListTile<T>(
      value: item.value,
      enabled: item.enabled && (owner != null || onChanged != null),
      contentPadding: EdgeInsets.zero,
      activeColor: c.ink.accent,
      title: Text(item.label, semanticsLabel: item.semanticLabel),
      subtitle: item.detail == null ? null : Text(item.detail!),
    );
    // One registry for the whole list preserves arrow traversal across tiles.
    if (owner != null) return tile;
    return RadioGroup<T>(
      groupValue: selected,
      onChanged: (v) {
        if (v != null && item.enabled) onChanged?.call(v);
      },
      child: tile,
    );
  }
}

enum RatingPlacement { today, finish }

class QuickRating extends StatelessWidget {
  const QuickRating({
    super.key,
    this.value,
    required this.placement,
    required this.onRate,
    required this.onEdit,
    this.onDefer,
    this.saving = false,
    this.error,
  });
  final int? value;
  final RatingPlacement placement;
  final ValueChanged<int> onRate;
  final VoidCallback onEdit;
  final VoidCallback? onDefer;
  final bool saving;
  final String? error;

  @override
  Widget build(BuildContext c) {
    final l = c.words, words = [l.veryRough, l.rough, l.okay, l.good, l.veryGood];
    final n = value;
    if (n != null && !saving && error == null)
      return Semantics(
        liveRegion: true,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _wrap([
              const GlowIcon(glyph: GlowGlyph.check, tone: Tone.sage),
              Text(
                l.savedRating(n, n == 0 ? '' : words[n - 1]).trim(),
                style: c.type[TypeRole.titleSmall],
              ),
            ]),
            _button(l.edit, onEdit, ButtonVariant.text),
          ],
        ),
      );
    return _stack([
      ExcludeSemantics(
        child: Text(ControlBindings.of(c).question, style: c.type[TypeRole.titleSmall]),
      ),
      RatingControl(value: n, words: words, onChanged: saving ? null : onRate, saving: saving),
      if (error != null) GlowBanner(kind: BannerKind.error, text: error!),
      if (placement == RatingPlacement.finish && onDefer != null)
        _button(l.notNow, saving ? null : onDefer, ButtonVariant.text),
    ]);
  }
}

class StepIconPicker extends StatelessWidget {
  const StepIconPicker({
    super.key,
    required this.selected,
    required this.tone,
    required this.onGlyph,
    required this.onTone,
  });
  final GlowGlyph selected;
  final Tone tone;
  final ValueChanged<GlowGlyph> onGlyph;
  final ValueChanged<Tone> onTone;

  @override
  Widget build(BuildContext c) {
    const glyphs = [
      GlowGlyph.drop,
      GlowGlyph.droplets,
      GlowGlyph.jar,
      GlowGlyph.tube,
      GlowGlyph.dropper,
      GlowGlyph.sun,
      GlowGlyph.moon,
      GlowGlyph.leaf,
      GlowGlyph.flask,
      GlowGlyph.sprayBottle,
      GlowGlyph.sponge,
      GlowGlyph.towel,
      GlowGlyph.timer,
      GlowGlyph.clock,
      GlowGlyph.shield,
      GlowGlyph.heart,
      GlowGlyph.wave,
      GlowGlyph.cloud,
      GlowGlyph.snowflake,
      GlowGlyph.hand,
      GlowGlyph.cottonPad,
      GlowGlyph.brush,
      GlowGlyph.circle,
      GlowGlyph.dotGrid,
    ];
    final l = c.words;
    final names = [
      l.glyph0,
      l.glyph1,
      l.glyph2,
      l.glyph3,
      l.glyph4,
      l.glyph5,
      l.glyph6,
      l.glyph7,
      l.glyph8,
      l.glyph9,
      l.glyph10,
      l.glyph11,
      l.glyph12,
      l.glyph13,
      l.glyph14,
      l.glyph15,
      l.glyph16,
      l.glyph17,
      l.glyph18,
      l.glyph19,
      l.glyph20,
      l.glyph21,
      l.glyph22,
      l.glyph23,
    ];
    final tones = [l.sage, l.dawn, l.dusk, l.neutral];
    return _stack([
      _heading(c, l.stepIcons),
      _wrap([
        for (final (i, g) in glyphs.indexed)
          Tooltip(
            message: names[i],
            excludeFromSemantics: true,
            child: ControlTarget(
              label: names[i],
              checked: g == selected,
              tap: () => onGlyph(g),
              fill: c.ink.surface,
              ink: c.ink.text,
              edge: selected == g ? c.ink.accent : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlowIcon(glyph: g, tone: tone, selected: selected == g),
                  if (g == selected) const GlowIcon(glyph: GlowGlyph.check),
                ],
              ),
            ),
          ),
      ]),
      _heading(c, l.stepTones),
      _wrap([
        for (final t in Tone.values)
          GlowChip(label: tones[t.index], selected: tone == t, onChanged: (_) => onTone(t)),
      ]),
    ]);
  }
}

class GlowSlider extends StatelessWidget {
  const GlowSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.label,
    required this.valueText,
    this.onChanged,
    this.step,
  });
  final double value;
  final double min;
  final double max;
  final String label;
  final String valueText;
  final ValueChanged<double>? onChanged;
  final double? step;

  @override
  Widget build(BuildContext c) {
    if (!min.isFinite ||
        !max.isFinite ||
        max <= min ||
        !value.isFinite ||
        (step != null && (!step!.isFinite || step! <= 0)))
      throw ArgumentError('Invalid slider bounds');
    final v = value.clamp(min, max).toDouble(), delta = step ?? (max - min) / 10;
    final b = ControlBindings.of(c);
    void send(double n) => onChanged?.call(n.clamp(min, max).toDouble());
    return _stack([
      Text(label),
      Text(valueText, style: c.type.tabular(TypeRole.body)),
      Semantics(
        label: label,
        value: valueText,
        child: Slider(
          value: v,
          min: min,
          max: max,
          onChanged: onChanged == null ? null : send,
          activeColor: c.ink.accent,
          inactiveColor: c.ink.outlineStrong,
        ),
      ),
      _wrap([
        GlowIconButton(
          glyph: GlowGlyph.minus,
          label: b.decrease(label),
          onPressed: onChanged == null || v <= min ? null : () => send(v - delta),
        ),
        GlowIconButton(
          glyph: GlowGlyph.plus,
          label: b.increase(label),
          onPressed: onChanged == null || v >= max ? null : () => send(v + delta),
        ),
      ]),
    ]);
  }
}
