part of 'components.dart';

enum PickerKind { time, date }

/// Pickers are opened by the owner. Return null for cancellation.
class PickerHost extends InheritedWidget {
  const PickerHost({super.key, required super.child, required this.time, required this.date});
  final Future<TimeOfDay?> Function(BuildContext, TimeOfDay) time;
  final Future<LocalDate?> Function(BuildContext, LocalDate, LocalDate?, LocalDate?) date;
  static PickerHost? of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<PickerHost>();
  @override
  bool updateShouldNotify(PickerHost old) => time != old.time || date != old.date;
}

class PickerRow<T> extends StatefulWidget {
  const PickerRow({
    super.key,
    required this.label,
    required this.value,
    required this.display,
    this.onPicked,
    required this.kind,
    this.firstDate,
    this.lastDate,
  });
  final String label;
  final T value;
  final String display;
  final ValueChanged<T>? onPicked;
  final PickerKind kind;
  final DateTime? firstDate;
  final DateTime? lastDate;
  @override
  State<PickerRow<T>> createState() => _PickerRowState<T>();
}

class _PickerRowState<T> extends State<PickerRow<T>> {
  bool pending = false;
  Future<void> _pick(PickerHost host) async {
    if (pending || widget.onPicked == null) return;
    setState(() => pending = true);
    final owner = widget.value;
    try {
      final Object? result = switch (widget.kind) {
        PickerKind.time => await host.time(context, owner as TimeOfDay),
        PickerKind.date => await host.date(
          context,
          owner as LocalDate,
          widget.firstDate,
          widget.lastDate,
        ),
      };
      if (!mounted || result == null || result is! T || widget.value != owner) return;
      if (result is DateTime &&
          ((widget.firstDate != null && result.isBefore(widget.firstDate!)) ||
              (widget.lastDate != null && result.isAfter(widget.lastDate!))))
        return;
      widget.onPicked?.call(result as T);
    } finally {
      if (mounted) setState(() => pending = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    final host = PickerHost.of(c);
    return GlowRow(
      title: widget.label,
      detail: widget.display,
      leading: widget.kind == PickerKind.time ? GlowGlyph.clock : null,
      onTap: host != null && !pending && widget.onPicked != null ? () => _pick(host) : null,
    );
  }
}

class StepView {
  const StepView({
    required this.title,
    required this.order,
    required this.total,
    required this.icon,
    required this.type,
    this.tone = Tone.neutral,
    this.product,
    this.duration,
    this.days,
    this.activeTag,
    this.notes,
    this.paused = false,
    this.caution = false,
  });
  final String title, type;
  final int order, total;
  final GlowGlyph icon;
  final Tone tone;
  final String? product, duration, days, activeTag, notes;
  final bool paused, caution;
}

class StepActions {
  const StepActions({this.up, this.down, this.duplicate, this.delete});
  final VoidCallback? up, down, duplicate, delete;
}

class StepCard extends StatelessWidget {
  const StepCard({
    super.key,
    required this.step,
    this.onEdit,
    this.reorderHandle,
    this.actions,
  });
  final StepView step;
  final VoidCallback? onEdit;
  final Widget? reorderHandle;
  final StepActions? actions;

  @override
  Widget build(BuildContext c) {
    final l = c.words;
    final commands = <String, VoidCallback?>{
      if (step.order > 1) l.moveUp: actions?.up,
      if (step.order < step.total) l.moveDown: actions?.down,
      l.duplicate: actions?.duplicate,
      l.delete: actions?.delete,
    }..removeWhere((_, v) => v == null);
    final details = [
      step.type,
      ?step.product,
      ?step.duration,
      ?step.days,
      ?step.activeTag,
      if (step.paused) l.paused,
      if (step.caution) l.safetyDoctor,
      ?step.notes,
    ];
    return GlowCard(
      kind: CardKind.inset,
      child: _stack([
        _wrap([
          GlowIcon(glyph: step.icon, tone: step.tone),
          Text(l.stepPosition(step.order, step.total)),
          ?reorderHandle,
        ]),
        Semantics(
          customSemanticsActions: {
            if (onEdit != null) CustomSemanticsAction(label: l.edit): onEdit!,
            for (final e in commands.entries) CustomSemanticsAction(label: e.key): e.value!,
          },
          child: GlowRow(title: step.title, detail: details.join(' · '), onTap: onEdit),
        ),
        if (commands.isNotEmpty)
          _wrap([
            for (final e in commands.entries)
              _button(
                e.key,
                e.value,
                e.key == l.delete ? ButtonVariant.destructive : ButtonVariant.text,
              ),
          ]),
      ]),
    );
  }
}

class RoutineSummary {
  const RoutineSummary({
    required this.name,
    required this.time,
    required this.schedule,
    required this.enabled,
    this.status,
    this.paused = false,
  });
  final String name, time, schedule;
  final String? status;
  final bool enabled, paused;
}

class RoutineRow extends StatelessWidget {
  const RoutineRow({
    super.key,
    required this.routine,
    required this.onEdit,
    required this.onReminder,
    required this.onMenu,
  });
  final RoutineSummary routine;
  final VoidCallback onEdit;
  final ValueChanged<bool> onReminder;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext c) => _stack([
    GlowRow(
      title: [routine.name, c.words.edit].join(' · '),
      detail: [
        routine.time,
        ?routine.status,
        routine.schedule,
        if (routine.paused) c.words.paused,
      ].join(' · '),
      onTap: onEdit,
    ),
    GlowSwitch(
      label: c.words.reminderName(routine.name),
      value: routine.enabled,
      onChanged: onReminder,
    ),
    Align(
      alignment: AlignmentDirectional.centerEnd,
      child: GlowIconButton(
        glyph: GlowGlyph.menu,
        label: c.words.menu(routine.name),
        onPressed: onMenu,
      ),
    ),
  ]);
}

class RoutineTimeRow extends StatelessWidget {
  const RoutineTimeRow({
    super.key,
    required this.label,
    required this.time,
    required this.enabled,
    required this.onTime,
    required this.onEnabled,
    this.status,
  });
  final String label;
  final TimeOfDay time;
  final bool enabled;
  final ValueChanged<TimeOfDay> onTime;
  final ValueChanged<bool> onEnabled;
  final String? status;

  @override
  Widget build(BuildContext c) => _stack([
    PickerRow<TimeOfDay>(
      label: label,
      value: time,
      display: c.timeOfDay(time),
      onPicked: onTime,
      kind: PickerKind.time,
    ),
    if (status != null) Text(status!),
    GlowSwitch(label: c.words.reminderName(label), value: enabled, onChanged: onEnabled),
  ]);
}

class ProductEventView {
  const ProductEventView(this.date, this.title, {this.note});
  final LocalDate date;
  final String title;
  final String? note;
}

class ProductEventRow extends StatelessWidget {
  const ProductEventRow({super.key, required this.event, this.onTap});
  final ProductEventView event;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext c) => GlowRow(
    title: event.title,
    detail: [c.dateOfDay(event.date), ?event.note].join(' · '),
    onTap: onTap,
  );
}
