part of 'components.dart';

enum PhotoQuality { good, okay, poor, unchecked }

enum Angle { front, left, right, closeUp }

enum TileState { waiting, ready, unreadable, deleted }

enum ExportKind { single }

String _angle(BuildContext c, Angle a) =>
    [c.words.front, c.words.left, c.words.right, c.words.closeUp][a.index];
String _quality(BuildContext c, PhotoQuality q) =>
    [c.words.qualityGood, c.words.okay, c.words.qualityPoor, c.words.pending][q.index];

/// One owned handle per mounted image. The repository revokes the handle
/// before any key, frame or object becomes stale. Release is idempotent.
abstract interface class PhotoLease implements Listenable {
  SecureLease get session;
  bool get valid;
  ui.Image get pixels;
  String get label;
  void release();
}

class PhotoTile extends StatefulWidget {
  const PhotoTile({
    super.key,
    this.image,
    required this.state,
    required this.onOpen,
    this.onSelect,
    this.selected = false,
    this.quality,
  });
  final PhotoLease? image;
  final TileState state;
  final VoidCallback onOpen;
  final VoidCallback? onSelect;
  final bool selected;
  final PhotoQuality? quality;
  @override
  State<PhotoTile> createState() => _PhotoTileState();
}

class _PhotoTileState extends State<PhotoTile> {
  @override
  void didUpdateWidget(PhotoTile old) {
    super.didUpdateWidget(old);
    if (!identical(old.image, widget.image)) old.image?.release();
  }

  @override
  void dispose() {
    widget.image?.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final w = widget;
    if (!c.mediaReady || w.state == TileState.deleted) return const SizedBox.shrink();
    if (w.state == TileState.unreadable) return _button(c.words.unablePhoto, w.onOpen);
    final lease = w.image;
    const blank = AspectRatio(
      aspectRatio: 1,
      child: ColoredBox(color: GlowStage.stageThumbPlaceholder),
    );
    if (lease == null || w.state != TileState.ready) return blank;
    return ListenableBuilder(
      listenable: lease,
      builder: (c, _) {
        bool allowed() =>
            c.mounted &&
            c.mediaReady &&
            identical(lease.session, SecureSurface.current(c)) &&
            lease.valid;
        if (!allowed()) return blank;
        return _stack([
          Semantics(
            label: lease.label,
            selected: w.selected,
            button: true,
            child: Material(
              color: GlowStage.stage,
              child: InkWell(
                overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                onTap: () {
                  if (allowed()) w.onOpen();
                },
                onLongPress: w.onSelect == null
                    ? null
                    : () {
                        if (allowed()) w.onSelect!();
                      },
                child: AspectRatio(
                  aspectRatio: 1,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(GlowRadius.m),
                    child: RawImage(image: lease.pixels, fit: BoxFit.contain),
                  ),
                ),
              ),
            ),
          ),
          if (w.quality != null) QualityPill(quality: w.quality!),
          if (w.onSelect != null)
            GlowChip(
              label: c.words.selection,
              selected: w.selected,
              onChanged: (_) {
                if (allowed()) w.onSelect!();
              },
            ),
        ]);
      },
    );
  }
}

class QualityPill extends StatelessWidget {
  const QualityPill({super.key, required this.quality, this.reason});
  final PhotoQuality quality;
  final String? reason;

  @override
  Widget build(BuildContext c) {
    final glyph = switch (quality) {
      PhotoQuality.good => GlowGlyph.check,
      PhotoQuality.okay => GlowGlyph.minus,
      PhotoQuality.poor => GlowGlyph.info,
      PhotoQuality.unchecked => GlowGlyph.clock,
    };
    return _stack([
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: DecoratedBox(
          decoration: const ShapeDecoration(
            color: GlowStage.stageThumbPlaceholder,
            shape: StadiumBorder(),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: GlowSpace.s4,
              horizontal: GlowSpace.s12,
            ),
            child: _wrap([
              IconTheme(
                data: const IconThemeData(color: GlowStage.onStage),
                child: GlowIcon(glyph: glyph),
              ),
              Text(
                _quality(c, quality),
                style: c.type[TypeRole.label].copyWith(color: GlowStage.onStage),
              ),
            ]),
          ),
        ),
      ),
      if (reason != null) Text(reason!),
    ]);
  }
}

class AngleSetSheet extends StatelessWidget {
  const AngleSetSheet({
    super.key,
    required this.selected,
    required this.onChanged,
    this.onStart,
  });
  final Set<Angle> selected;
  final ValueChanged<Set<Angle>> onChanged;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext c) => GlowSheet(
    stage: true,
    title: c.words.photoSet,
    child: _stack([
      for (final angle in Angle.values)
        GlowCheckbox(
          label: _angle(c, angle),
          checked: selected.contains(angle),
          onChanged: (yes) {
            final next = {...selected};
            if (yes) {
              next.add(angle);
            } else {
              next.remove(angle);
            }
            onChanged(Set.unmodifiable(next));
          },
        ),
      _button(c.words.frontOnly, () => onChanged(const {Angle.front}), ButtonVariant.text),
      Text(c.words.permissionReason),
    ]),
    actions: [_button(c.words.start, selected.isEmpty ? null : onStart, ButtonVariant.primary)],
  );
}

class PhotoChoice {
  const PhotoChoice({
    required this.id,
    required this.angle,
    required this.dateTimeLabel,
    required this.quality,
    required this.eligible,
    this.sameAreaConfirmed = false,
  });
  final PhotoId id;
  final Angle angle;
  final String dateTimeLabel;
  final PhotoQuality quality;
  // Owner evaluates authenticated readability, commit status and period bounds.
  final bool eligible, sameAreaConfirmed;
}

class PairPickerSheet extends StatefulWidget {
  const PairPickerSheet({
    super.key,
    required this.candidates,
    required this.current,
    required this.onSelect,
    this.other,
    this.angle,
  });
  final List<PhotoChoice> candidates;
  final PhotoId current;
  final ValueChanged<PhotoId> onSelect;
  final PhotoId? other;
  final Angle? angle;
  @override
  State<PairPickerSheet> createState() => _PairPickerSheetState();
}

class _PairPickerSheetState extends State<PairPickerSheet> {
  PhotoId? pending;
  @override
  void didUpdateWidget(PairPickerSheet old) {
    super.didUpdateWidget(old);
    if (old.current != widget.current || old.other != widget.other || old.angle != widget.angle)
      pending = null;
  }

  @override
  Widget build(BuildContext c) {
    if (!c.mediaReady) return const SizedBox.shrink();
    final w = widget;
    final angle = w.angle ?? w.candidates.where((p) => p.id == w.current).firstOrNull?.angle;
    final allowed = w.candidates
        .where(
          (p) =>
              p.angle == angle &&
              p.id != w.other &&
              p.eligible &&
              p.quality != PhotoQuality.unchecked,
        )
        .toList();
    void select(PhotoChoice item, {bool confirm = false}) {
      if (!c.mediaReady || item.id == w.current || !allowed.contains(item)) return;
      if (item.angle == Angle.closeUp &&
          !item.sameAreaConfirmed &&
          !(confirm && pending == item.id)) {
        setState(() => pending = item.id);
        return;
      }
      w.onSelect(item.id);
    }

    return GlowSheet(
      stage: true,
      title: c.words.different,
      actions: const [],
      child: _stack([
        if (allowed.isEmpty) Text(c.words.needPair),
        for (final p in allowed)
          _stack([
            GlowChip(
              label: [_angle(c, p.angle), p.dateTimeLabel].join(' · '),
              selected: p.id == w.current,
              onChanged: p.id == w.current ? null : (_) => select(p),
            ),
            QualityPill(
              quality: p.quality,
              reason: p.quality == PhotoQuality.poor ? c.words.differentLight : null,
            ),
            if (pending == p.id) _button(c.words.sameArea, () => select(p, confirm: true)),
          ]),
      ]),
    );
  }
}

class PhotoSummary {
  const PhotoSummary(this.date, this.angle, this.quality, {this.note, this.reason});
  final LocalDate date;
  final Angle angle;
  final PhotoQuality quality;
  final String? note, reason;
}

DateTime _calendarDay(DateTime v) => DateTime.utc(v.year, v.month, v.day);

class PhotoInfoSheet extends StatelessWidget {
  const PhotoInfoSheet({
    super.key,
    required this.photo,
    required this.events,
    required this.onEditNote,
  });
  final PhotoSummary photo;
  final List<ProductEventView> events;
  final VoidCallback onEditNote;

  @override
  Widget build(BuildContext c) {
    if (!c.mediaReady) return const SizedBox.shrink();
    return GlowSheet(
      stage: true,
      title: c.words.photoDetails,
      child: _stack([
        Text([_angle(c, photo.angle), c.dateOfDay(photo.date)].join(' · ')),
        QualityPill(quality: photo.quality, reason: photo.reason),
        if (photo.note != null) Text(photo.note!),
        for (final e in events)
          if (_calendarDay(e.date).difference(_calendarDay(photo.date)).inDays.abs() <= 14)
            ProductEventRow(event: e),
      ]),
      actions: [_button(c.words.editNote, onEditNote)],
    );
  }
}

class ExportWarning extends StatefulWidget {
  const ExportWarning({
    super.key,
    required this.kind,
    required this.onCancel,
    this.onSaveTo,
    this.interrupted = false,
  });
  final ExportKind kind;
  final VoidCallback onCancel;
  final VoidCallback? onSaveTo;
  final bool interrupted;
  @override
  State<ExportWarning> createState() => _ExportWarningState();
}

class _ExportWarningState extends State<ExportWarning> {
  bool requested = false;
  @override
  void didUpdateWidget(ExportWarning old) {
    super.didUpdateWidget(old);
    if (old.onSaveTo == null && widget.onSaveTo != null ||
        !old.interrupted && widget.interrupted)
      requested = false;
  }

  @override
  Widget build(BuildContext c) {
    if (!c.mediaReady) return const SizedBox.shrink();
    return _stack([
      Text(c.words.copyWarning),
      if (widget.interrupted) Text(c.words.copyFailed),
      _button(
        c.words.destination,
        requested || widget.onSaveTo == null
            ? null
            : () {
                if (requested || !c.mediaReady) return;
                setState(() => requested = true);
                widget.onSaveTo!();
              },
        ButtonVariant.primary,
      ),
      _button(c.words.cancel, widget.onCancel, ButtonVariant.text),
    ]);
  }
}

class ImportDetailsSheet extends StatelessWidget {
  const ImportDetailsSheet({
    super.key,
    required this.position,
    required this.total,
    this.angle,
    required this.date,
    required this.onAngle,
    required this.onDate,
    this.onConfirm,
    this.preview,
  });
  final int position;
  final int total;
  final Angle? angle;
  final LocalDate date;
  final ValueChanged<Angle> onAngle;
  final ValueChanged<LocalDate> onDate;
  final VoidCallback? onConfirm;
  final WidgetBuilder? preview;

  @override
  Widget build(BuildContext c) {
    if (!c.mediaReady || total < 1 || total > 20 || position < 1 || position > total)
      return const SizedBox.shrink();
    return GlowSheet(
      stage: true,
      title: c.words.importItem(position, total),
      child: _stack([
        if (preview != null) Builder(builder: preview!),
        _wrap([
          for (final a in Angle.values)
            GlowChip(label: _angle(c, a), selected: a == angle, onChanged: (_) => onAngle(a)),
        ]),
        PickerRow<LocalDate>(
          label: c.words.photoDate,
          value: date,
          kind: PickerKind.date,
          display: c.dateOfDay(date),
          onPicked: onDate,
        ),
        Text(c.words.sourceCopy),
      ]),
      actions: [
        _button(c.words.confirm, angle == null ? null : onConfirm, ButtonVariant.primary),
      ],
    );
  }
}

class PhotoNoteSheet extends StatefulWidget {
  const PhotoNoteSheet({
    super.key,
    required this.controller,
    required this.dirty,
    this.onSave,
    required this.onDiscard,
    this.confirmDiscard,
  });
  final TextEditingController controller;
  final bool dirty;
  final VoidCallback? onSave;
  final VoidCallback onDiscard;
  final Future<bool> Function()? confirmDiscard;
  @override
  State<PhotoNoteSheet> createState() => _PhotoNoteSheetState();
}

class _PhotoNoteSheetState extends State<PhotoNoteSheet> {
  final focus = FocusNode();
  SecureLease? _lease;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = SecureSurface.current(context);
    if (identical(next, _lease)) return;
    _lease?.removeListener(_onAccessChange);
    _lease = next;
    _lease?.addListener(_onAccessChange);
  }

  void _onAccessChange() {
    final lease = _lease;
    if (lease == null ||
        lease.revoked ||
        !lease.windowReady ||
        lease.purpose != SurfacePurpose.media ||
        !lease.acceptsCurrentSession) {
      widget.controller.clear();
    }
  }

  @override
  void dispose() {
    _lease?.removeListener(_onAccessChange);
    focus.dispose();
    super.dispose();
  }

  Future<bool> guard() async {
    if (!widget.dirty) return true;
    final confirmed = await widget.confirmDiscard?.call() ?? false;
    if (!mounted || !context.mediaReady || !confirmed) return false;
    widget.onDiscard();
    return true;
  }

  @override
  Widget build(BuildContext c) {
    if (!c.mediaReady) return const SizedBox.shrink();
    final l = c.words, w = widget;
    return GlowSheet(
      stage: true,
      title: l.photoNote,
      dirtyGuard: guard,
      child: _stack([
        GlowField(
          label: l.photoNote,
          controller: w.controller,
          focusNode: focus,
          multiline: true,
          limit: 140,
          helper: w.dirty ? l.unsaved : null,
        ),
        _wrap([
          for (final hint in [l.newProduct, l.roughPatch, l.afterSun, l.poorSleep])
            _button(hint, () {
              final text = [
                if (w.controller.text.isNotEmpty) w.controller.text,
                hint,
              ].join(' · ');
              if (text.characters.length <= 140)
                w.controller.value = TextEditingValue(
                  text: text,
                  selection: TextSelection.collapsed(offset: text.length),
                );
            }, ButtonVariant.text),
        ]),
      ]),
      actions: [
        _button(
          l.save,
          w.dirty && w.controller.text.characters.length <= 140 ? w.onSave : null,
          ButtonVariant.primary,
        ),
        _button(l.discard, w.onDiscard, ButtonVariant.text),
      ],
    );
  }
}
