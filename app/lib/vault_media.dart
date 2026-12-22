part of 'main.dart';

// Synthetic media lives inside _VaultPreview only. The real camera, picker,
// document stream and protected image store remain unavailable in this host.
class _Still {
  _Still(this.when, this.angle, this.quality) : id = 'p${++_v.sequence}';
  final DateTime when;
  final Angle angle;
  final String id;
  PhotoQuality quality;
  bool readable = true;
  String note = '';
  bool get eligible =>
      readable && quality != PhotoQuality.unchecked && _v.photos.contains(this);
}

String _vAngle(BuildContext c, Angle a) {
  final s = ComponentStrings.of(c);
  return [s.front, s.left, s.right, s.closeUp][a.index];
}

String _vQuality(BuildContext c, PhotoQuality q) {
  final s = ComponentStrings.of(c);
  return [s.qualityGood, s.okay, s.qualityPoor, s.pending][q.index];
}

String _vDate(BuildContext c, _Still p) {
  final t = p.when;
  return c.l.today_time_join(
    DateFormat.yMMMd().format(t),
    clockText(c, t.hour * 60 + t.minute),
  );
}

String _photoName(BuildContext c, _Still p) =>
    c.l.vlt_photo_desc(_vAngle(c, p.angle), _vDate(c, p), _vQuality(c, p.quality));

List<_Still> _vNewest({Angle? angle}) =>
    _v.photos.where((p) => angle == null || p.angle == angle).toList()..sort((a, b) {
      final diff = b.when.compareTo(a.when);
      return diff == 0 ? _v.photos.indexOf(b).compareTo(_v.photos.indexOf(a)) : diff;
    });
typedef _Pair = (_Still, _Still);
bool _inWindow(_Still photo, DateTime start) =>
    !photo.when.isBefore(start) && photo.when.isBefore(dayOffset(start, 7));
bool _usable(_Pair pair, DateTime? period) {
  final (a, b) = pair;
  return a != b &&
      a.eligible &&
      b.eligible &&
      a.angle == b.angle &&
      !a.when.isAfter(b.when) &&
      (period == null || _inWindow(a, dayOffset(period, -7)) && _inWindow(b, period));
}

_Pair? _compatible({Angle? angle, _Still? anchor, DateTime? period}) {
  if (anchor != null && !anchor.eligible) return null;
  final items = _vNewest(angle: anchor?.angle ?? angle).where((p) => p.eligible).toList();
  _Pair? latest;
  for (final a in Angle.values) {
    final matches = items.where((p) => p.angle == a).toList();
    if (matches.length < 2) continue;
    final _Still? right = period == null
        ? matches.first
        : matches.where((p) => _inWindow(p, period)).firstOrNull;
    final _Still? left = period == null
        ? (anchor != null && anchor != right ? anchor : matches[1])
        : matches.where((p) => _inWindow(p, dayOffset(period, -7))).firstOrNull;
    if (left == null || right == null || !_usable((left, right), period)) continue;
    if (a == Angle.front) return (left, right);
    if (latest == null || latest.$2.when.isBefore(right.when)) latest = (left, right);
  }
  return latest;
}

// A static, face-free botanical study for development. Distinct specimen,
// crop and leaf positions make comparisons visible without any photo files.
class _SpecimenPainter extends CustomPainter {
  const _SpecimenPainter(this.angle, this.variant);
  final Angle angle;
  final int variant;
  @override
  void paint(Canvas c, Size s) {
    c.save();
    c.clipRect(Offset.zero & s);
    c.drawRect(Offset.zero & s, Paint()..color = GlowStage.stageThumbPlaceholder);
    final scale = math.max(s.width / 240, s.height / 320);
    c.translate(s.width / 2, s.height / 2);
    c.scale(scale);
    c.translate(-120, -160);
    final line = Paint()
      ..color = GlowStage.onStage2
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final fill = Paint()..color = GlowStage.onStage2.withValues(alpha: .14);
    c.drawCircle(const Offset(120, 134), 98, fill);
    c.drawCircle(
      const Offset(120, 134),
      91,
      line..color = GlowStage.onStage2.withValues(alpha: .27),
    );
    c.translate(120, 240);
    if (angle == Angle.closeUp) {
      c.scale(1.75);
      c.translate(0, 32);
    }
    c.rotate(switch (angle) {
      Angle.left => -.28,
      Angle.right => .28,
      _ => 0.0,
    });
    c.drawPath(
      Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(14, -82, 0, -182),
      line..color = GlowStage.onStage2,
    );
    for (int i = 0; i < 7; i++) {
      c.save();
      final sign = i.isEven ? -1.0 : 1.0;
      c.translate(6, -24 - i * 22);
      c.rotate(sign * (.94 - i * .05 + variant % 4 * .035));
      final len = 65 - i * 3.0 + variant % 5;
      final leaf = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(-32, -28, 0, -len)
        ..quadraticBezierTo(35, -35, 0, 0);
      c.drawPath(leaf, fill..color = GlowStage.onStage2.withValues(alpha: .12 + i * .045));
      c.drawPath(leaf, line);
      c.drawLine(Offset.zero, Offset(0, -len * .76), line);
      c.restore();
    }
    c.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-32, -6, 64, 64), const Radius.circular(14)),
      line,
    );
    c.drawLine(
      const Offset(-105, 58),
      const Offset(105, 58),
      line..color = GlowStage.onStage2.withValues(alpha: .55),
    );
    c.restore();
  }

  @override
  bool shouldRepaint(_SpecimenPainter old) => old.angle != angle || old.variant != variant;
}

Widget _stillArt(_Still p) => p.readable
    ? RepaintBoundary(
        child: CustomPaint(
          painter: _SpecimenPainter(p.angle, p.when.day),
          child: const SizedBox.expand(),
        ),
      )
    : const Center(child: Icon(Icons.broken_image_outlined, color: GlowStage.onStage2));

class _MediaRequest {
  const _MediaRequest(this.lease, {this.photo, this.pair, this.angles});
  final _VaultGrant lease;
  final _Still? photo;
  final _Pair? pair;
  final List<Angle>? angles;
}

Widget _mediaDestination(BuildContext c, GoRouterState s, _MediaRequest r) {
  final p = r.photo, pair = r.pair, angles = r.angles, lease = r.lease;
  if (s.uri.path == '/vault/import') return _ImportPage(lease);
  if (angles != null && angles.isNotEmpty && s.pathParameters['angle'] == angles.first.name)
    return _CameraPage(lease, angles);
  if (p != null && s.pathParameters['photoId'] == p.id && _v.photos.contains(p)) {
    if (s.uri.path.startsWith('/vault/photo/')) return _PhotoDetail(lease, p);
    if (s.uri.path.startsWith('/vault/export/') && p.readable) return _ExportPage(lease, p);
  }
  if (s.uri.path == '/vault/compare' &&
      pair != null &&
      _usable(pair, null) &&
      pair.$1.id == s.uri.queryParameters['a'] &&
      pair.$2.id == s.uri.queryParameters['b']) {
    return _ComparePage(lease, pair);
  }
  return const _EndVaultRoute();
}

void _backVault(BuildContext c) {
  if (Navigator.canPop(c)) {
    Navigator.pop(c);
  } else {
    c.go('/vault');
  }
}

Widget _stage(
  BuildContext c,
  _VaultGrant lease,
  WidgetBuilder body, {
  WidgetBuilder? top,
  WidgetBuilder? bottom,
  bool inset = false,
}) {
  if (!lease.acceptsCurrentSession) return const SizedBox.shrink();
  return Theme(
    data: GlowTheme.stage,
    child: Builder(
      builder: (b) => Scaffold(
        backgroundColor: GlowStage.stage,
        body: PhotoStageScaffold(
          inset: inset,
          topBand: top == null ? const SizedBox.shrink() : Builder(builder: top),
          bottomBand: bottom == null ? const SizedBox.shrink() : Builder(builder: bottom),
          child: Builder(builder: body),
        ),
      ),
    ),
  );
}

Widget _band(BuildContext b, {String? title, VoidCallback? back, Widget? end}) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: GlowSpace.s8, vertical: GlowSpace.s4),
  child: Row(
    spacing: 8,
    children: [
      if (back != null) _vIcon(b.l.common_back, Icons.arrow_back_rounded, back),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) _vTitle(b, title, TypeRole.titleSmall),
            Row(
              spacing: 4,
              children: [
                const Icon(Icons.lock_outline_rounded, size: 16),
                Expanded(child: _vHint(b, ComponentStrings.of(b).onDevice)),
              ],
            ),
          ],
        ),
      ),
      if (end != null) end,
    ],
  ),
);

Future<bool> _deletePhotos(BuildContext c, _VaultGrant lease, List<_Still> pictures) async {
  if (!lease.acceptsCurrentSession || pictures.isEmpty || !pictures.every(_v.photos.contains))
    return false;
  final l = c.l, one = pictures.length == 1;
  if (!await _vConfirm(
    c,
    lease,
    one ? l.vlt_delete_photo : l.vlt_delete_number(pictures.length),
    one ? l.del_photo_body : l.vlt_delete_body,
    l.common_delete,
    destructive: true,
  ))
    return false;
  if (!c.mounted || !lease.acceptsCurrentSession || !pictures.every(_v.photos.contains))
    return false;
  final g = c.readLog;
  final ok = g.save(() {
    _v.photos.removeWhere(pictures.contains);
    _v.project(g);
  });
  if (!ok) toast(c, l.common_save_error);
  return ok;
}

void _checkPhotos(BuildContext c, _VaultGrant lease, Iterable<_Still> photos) {
  if (!lease.acceptsCurrentSession) return;
  if (!c.readLog.save(() {
    for (final p in photos) {
      if (p.readable && _v.photos.contains(p) && p.quality == PhotoQuality.unchecked)
        p.quality = PhotoQuality.okay;
    }
  }))
    toast(c, c.l.common_save_error);
}

Future<void> _compareNow(
  BuildContext c,
  _VaultGrant lease,
  _Pair pair, {
  DateTime? period,
}) async {
  if (!lease.acceptsCurrentSession || !_usable(pair, period)) return;
  if (pair.$1.angle == Angle.closeUp &&
      !await _vConfirm(
        c,
        lease,
        c.l.cmp_area,
        c.l.cam_unchecked,
        ComponentStrings.of(c).sameArea,
      ))
    return;
  if (!c.mounted || !lease.acceptsCurrentSession || !_usable(pair, period)) return;
  if (period != null) {
    await _vModal<void>(c, lease, (b) => _ComparePage(lease, pair, period: period));
  } else {
    await c.push(
      '/vault/compare?a=${pair.$1.id}&b=${pair.$2.id}',
      extra: _MediaRequest(lease, pair: pair),
    );
  }
}

class _Timeline extends StatefulWidget {
  const _Timeline({required this.lease});
  final _VaultGrant lease;
  @override
  State<_Timeline> createState() => _TimelineState();
}

class _TimelineState extends State<_Timeline> {
  Angle? filter;
  bool month = false, selecting = false;
  _Still? showing;
  int limit = 48;
  final chosen = <_Still>{};
  _VaultGrant get lease => widget.lease;
  void choose(_Still p) => setState(() {
    selecting = true;
    if (!chosen.add(p)) chosen.remove(p);
  });
  void open(_Still p, bool split) {
    if (!lease.acceptsCurrentSession) return;
    if (selecting) {
      choose(p);
      return;
    }
    if (split) {
      setState(() => showing = p);
      return;
    }
    context.push('/vault/photo/${p.id}', extra: _MediaRequest(lease, photo: p));
  }

  Future<void> compare(BuildContext c) async {
    final pair = _compatible(angle: filter);
    if (pair != null) {
      await _compareNow(c, lease, pair);
      return;
    }
    final picked = await _vSheet<Angle>(
      c,
      lease,
      (b) => GlowSheet(
        stage: true,
        title: b.l.vlt_select_diff,
        child: _vColumn([
          for (final a in Angle.values)
            if (_compatible(angle: a) != null)
              _vAction(_vAngle(b, a), () => Navigator.pop(b, a)),
        ]),
        actions: const [],
      ),
    );
    if (!c.mounted || picked == null || !lease.acceptsCurrentSession) return;
    final alt = _compatible(angle: picked);
    if (alt != null) await _compareNow(c, lease, alt);
  }

  Future<void> menu(BuildContext c) async {
    final choice = await _vSheet<int>(
      c,
      lease,
      (b) => GlowSheet(
        title: b.l.common_more,
        stage: true,
        actions: const [],
        child: _vColumn([
          GlowRow(title: ComponentStrings.of(b).importPhotos, onTap: () => Navigator.pop(b, 1)),
          if (_v.photos.isNotEmpty)
            GlowRow(title: b.l.vlt_select, onTap: () => Navigator.pop(b, 2)),
          GlowRow(title: b.l.vlt_settings, onTap: () => Navigator.pop(b, 3)),
        ]),
      ),
    );
    if (!mounted || !c.mounted || !lease.acceptsCurrentSession) return;
    if (choice == 1) c.push('/vault/import', extra: _MediaRequest(lease));
    if (choice == 2) setState(() => selecting = true);
    if (choice == 3) {
      vaultLock();
      c.go('/more/vault');
    }
  }

  @override
  Widget build(BuildContext c) {
    final g = c.log, l = c.l, s = ComponentStrings.of(c);
    final all = _vNewest(angle: filter);
    final unchecked = _v.photos.where((p) => p.quality == PhotoQuality.unchecked && p.readable);
    final compact =
        MediaQuery.textScalerOf(c).scale(16) > 20 || MediaQuery.sizeOf(c).height < 610;
    Widget actions(BuildContext b) => selecting
        ? _vWrap([
            _vAction(
              l.common_cancel,
              () => setState(() {
                chosen.clear();
                selecting = false;
              }),
            ),
            _vAction(
              l.common_delete,
              chosen.isEmpty
                  ? null
                  : () async {
                      if (await _deletePhotos(b, lease, chosen.toList()) && mounted)
                        setState(() {
                          chosen.clear();
                          selecting = false;
                        });
                    },
              ButtonVariant.destructive,
            ),
          ])
        : CaptureCompareBand(
            eligible: _compatible() != null,
            onCapture: () => _startSet(b, lease),
            onCompare: () => compare(b),
          );
    Widget grid(BuildContext b, bool split) {
      DateTime group(DateTime d) => month ? DateTime(d.year, d.month) : weekOf(d, g.weekStart);
      final groups = <DateTime, List<_Still>>{};
      for (final p in all.take(limit)) {
        (groups[group(p.when)] ??= []).add(p);
      }
      return _vBody(b, [
        if (compact) actions(b),
        if (!selecting && _v.incomplete.isNotEmpty)
          _vAction(
            l.vlt_continue,
            () => _openCamera(b, lease, [..._v.incomplete]),
            ButtonVariant.tonal,
          ),
        if (_v.photos.isNotEmpty) ...[
          if (unchecked.isNotEmpty)
            _vAction(l.vlt_check, () => _checkPhotos(b, lease, unchecked), ButtonVariant.text),
          _vWrap([
            for (final a in <Angle?>[null, ...Angle.values])
              GlowChip(
                label: a == null ? l.vlt_all : _vAngle(b, a),
                selected: filter == a,
                onChanged: (_) => setState(() {
                  filter = a;
                  limit = 48;
                }),
              ),
          ]),
          GlowSegments<bool>(
            items: [Choice(false, l.vlt_photo_week), Choice(true, l.vlt_photo_month)],
            value: month,
            onChanged: (v) => setState(() => month = v),
          ),
        ],
        if (groups.isEmpty) ...[
          const GlowIllustration(art: Art.emptyFrame),
          _vTitle(b, _v.photos.isEmpty ? l.vlt_empty : l.vlt_empty_angle, TypeRole.title),
          _vAction(s.importPhotos, () => b.push('/vault/import', extra: _MediaRequest(lease))),
        ],
        for (final entry in groups.entries) ...[
          _vTitle(
            b,
            month
                ? DateFormat.yMMMM().format(entry.key)
                : entry.key == group(g.today)
                ? l.vlt_week_now
                : entry.key == group(dayOffset(g.today, -7))
                ? l.vlt_week_last
                : DateFormat.yMMMd().format(entry.key),
            TypeRole.title,
          ),
          for (final day in entry.value.map((p) => dateOnly(p.when)).toSet()) ...[
            _vHint(b, DateFormat.MMMEd().format(day)),
            _thumbs(b, entry.value.where((p) => dateOnly(p.when) == day).toList(), split),
          ],
          for (final item in g.products.where((e) => group(e.date) == entry.key))
            ProductEventRow(event: ProductEventView(item.date, item.title(b))),
        ],
        if (all.length > limit) _vAction(l.common_more, () => setState(() => limit += 48)),
      ], max: GlowWindow.dashboard);
    }

    return _stage(
      c,
      lease,
      (b) => LayoutBuilder(
        builder: (b, box) {
          final split =
              box.maxWidth >= GlowWindow.expanded &&
              showing != null &&
              _v.photos.contains(showing);
          if (!split) return grid(b, box.maxWidth >= GlowWindow.expanded);
          return Row(
            children: [
              Expanded(child: grid(b, true)),
              Expanded(
                child: _PhotoDetail(
                  lease,
                  showing!,
                  key: ValueKey(showing),
                  onClose: () => setState(() => showing = null),
                ),
              ),
            ],
          );
        },
      ),
      top: (b) => _vColumn([
        _band(
          b,
          title: selecting ? l.vlt_select_n(chosen.length) : s.vault,
          end: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              _vIcon(l.vlt_lock_now, Icons.lock_outline_rounded, vaultLock),
              _vIcon(l.common_more, Icons.more_vert_rounded, () => menu(b)),
            ],
          ),
        ),
        if (!compact)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: actions(b)),
      ], gap: 4),
    );
  }

  Widget _thumbs(BuildContext c, List<_Still> photos, bool split) => LayoutBuilder(
    builder: (b, box) {
      final cols = box.maxWidth < 240 ? 2 : 3;
      final width = (box.maxWidth - 8 * (cols - 1)) / cols;
      return _vWrap([
        for (final p in photos)
          SizedBox(
            width: width,
            child: Semantics(
              label: p.readable ? _photoName(c, p) : c.l.vlt_unreadable,
              button: true,
              selected: chosen.contains(p),
              child: InkWell(
                overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                onTap: () => open(p, split),
                onLongPress: () => choose(p),
                child: ExcludeSemantics(
                  child: _vColumn([
                    AspectRatio(
                      aspectRatio: 1,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _stillArt(p),
                      ),
                    ),
                    Row(
                      spacing: 4,
                      children: [
                        Expanded(
                          child: Text(_vAngle(c, p.angle), style: c.type[TypeRole.label]),
                        ),
                        Icon(
                          selecting
                              ? (chosen.contains(p)
                                    ? Icons.check_circle_rounded
                                    : Icons.circle_outlined)
                              : !p.readable
                              ? Icons.broken_image_outlined
                              : switch (p.quality) {
                                  PhotoQuality.good => Icons.check_rounded,
                                  PhotoQuality.okay => Icons.remove_rounded,
                                  PhotoQuality.poor => Icons.info_outline_rounded,
                                  PhotoQuality.unchecked => Icons.schedule_rounded,
                                },
                          size: 18,
                        ),
                      ],
                    ),
                  ], gap: 4),
                ),
              ),
            ),
          ),
      ]);
    },
  );
}

Future<void> _editPhotoNote(
  BuildContext c,
  _VaultGrant lease,
  _Still p, {
  bool review = false,
}) async {
  if (!lease.acceptsCurrentSession || !p.readable) return;
  await _vSheet<void>(c, lease, (b) => _NoteEditor(lease, p, review), dismissible: false);
}

class _NoteEditor extends StatefulWidget {
  const _NoteEditor(this.lease, this.photo, this.review);
  final _VaultGrant lease;
  final _Still photo;
  final bool review;
  @override
  State<_NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<_NoteEditor> {
  late final controller = TextEditingController(text: widget.photo.note);
  bool failed = false;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => ValueListenableBuilder<TextEditingValue>(
    valueListenable: controller,
    builder: (b, value, _) {
      final s = ComponentStrings.of(c), l = c.l;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (failed)
            Text(
              l.common_save_error,
              style: b.type[TypeRole.bodySmall].copyWith(color: b.ink.error),
            ),
          Flexible(
            child: PhotoNoteSheet(
              controller: controller,
              dirty: value.text != widget.photo.note,
              onDiscard: () {
                if (ModalRoute.of(b)?.isCurrent == true) Navigator.pop(b);
              },
              confirmDiscard: () => _vConfirm(
                b,
                widget.lease,
                l.vlt_discard,
                l.vlt_discard_text,
                s.discard,
                destructive: true,
              ),
              onSave: () {
                if (!widget.lease.acceptsCurrentSession ||
                    !widget.review && !_v.photos.contains(widget.photo))
                  return;
                if (widget.review)
                  widget.photo.note = controller.text;
                else if (!b.readLog.save(() => widget.photo.note = controller.text)) {
                  setState(() => failed = true);
                  return;
                }
                Navigator.pop(b);
              },
            ),
          ),
        ],
      );
    },
  );
}

class _PhotoDetail extends StatefulWidget {
  const _PhotoDetail(this.lease, this.photo, {super.key, this.onClose});
  final _VaultGrant lease;
  final _Still photo;
  final VoidCallback? onClose;
  @override
  State<_PhotoDetail> createState() => _PhotoDetailState();
}

class _PhotoDetailState extends State<_PhotoDetail> {
  late _Still p = widget.photo;
  _VaultGrant get lease => widget.lease;
  final transform = TransformationController();
  @override
  void dispose() {
    transform.dispose();
    super.dispose();
  }

  void close() => widget.onClose != null ? widget.onClose!() : _backVault(context);
  void swap(_Still n) => setState(() {
    p = n;
    transform.value = Matrix4.identity();
  });
  Future<void> info(BuildContext c) async {
    final edit = await _vSheet<bool>(
      c,
      lease,
      (b) => PhotoInfoSheet(
        photo: PhotoSummary(
          p.when,
          p.angle,
          p.quality,
          note: p.note.isEmpty ? null : p.note,
          reason: p.quality == PhotoQuality.poor ? b.l.cam_quality_needs : null,
        ),
        events: [
          for (final e in b.log.products)
            ProductEventView(e.date, e.title(b), note: e.note.isEmpty ? null : e.note),
        ],
        onEditNote: () => Navigator.pop(b, true),
      ),
    );
    if (c.mounted && edit == true) await _editPhotoNote(c, lease, p);
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l, s = ComponentStrings.of(c);
    c.log;
    final all = _vNewest(angle: p.angle);
    final i = all.indexOf(p);
    final pair = _compatible(anchor: p);
    if (i < 0) return const SizedBox.shrink();
    return _stage(
      c,
      lease,
      (b) => _vBody(b, [
        if (p.readable) ...[
          AspectRatio(
            aspectRatio: .9,
            child: LayoutBuilder(
              builder: (b, box) => GestureDetector(
                onHorizontalDragEnd: (e) {
                  if (transform.value.getMaxScaleOnAxis() != 1) return;
                  final n = i + ((e.primaryVelocity ?? 0) > 0 ? 1 : -1);
                  if (n >= 0 && n < all.length) swap(all[n]);
                },
                onDoubleTap: () {
                  final zoomed = transform.value.getMaxScaleOnAxis() > 1;
                  transform.value = zoomed
                      ? Matrix4.identity()
                      : (Matrix4.identity()
                          ..translateByDouble(-.75 * box.maxWidth, -.75 * box.maxHeight, 0, 1)
                          ..scaleByDouble(2.5, 2.5, 1, 1));
                },
                child: InteractiveViewer(
                  transformationController: transform,
                  maxScale: 4,
                  child: Semantics(image: true, label: _photoName(b, p), child: _stillArt(p)),
                ),
              ),
            ),
          ),
          _vTitle(b, l.vlt_angled(_vAngle(b, p.angle), _vDate(b, p)), TypeRole.titleSmall),
          QualityPill(quality: p.quality),
          if (p.note.isNotEmpty) Text(p.note),
          if (p.quality == PhotoQuality.unchecked)
            _vAction(l.vlt_check, () => _checkPhotos(b, lease, [p])),
          _vWrap([
            if (pair != null)
              _vAction(s.compare, () => _compareNow(b, lease, pair), ButtonVariant.primary),
            _vAction(s.editNote, () => _editPhotoNote(b, lease, p)),
            _vAction(
              l.vlt_export,
              () => b.push('/vault/export/${p.id}', extra: _MediaRequest(lease, photo: p)),
            ),
          ]),
          if (all.length > 1)
            _vWrap([
              _vAction(l.vlt_detail_prev, i + 1 < all.length ? () => swap(all[i + 1]) : null),
              _vAction(l.vlt_detail_next, i > 0 ? () => swap(all[i - 1]) : null),
            ]),
        ] else
          Text(l.vlt_unreadable),
        _vAction(l.common_delete, () async {
          if (await _deletePhotos(b, lease, [p]) && mounted) close();
        }, ButtonVariant.destructive),
      ], identity: p.id),
      top: (b) => _band(
        b,
        back: close,
        end: p.readable ? _vIcon(s.details, Icons.info_outline_rounded, () => info(b)) : null,
      ),
    );
  }
}

class _PairView implements PhotoPair {
  _PairView(
    this.lease,
    this.items,
    this.earlierLabel,
    this.laterLabel,
    this.dividerLabel,
    this.words,
    this.zoom,
    this.pan,
  );
  @override
  final _VaultGrant lease;
  final _Pair items;
  final AppLocalizations words;
  final double zoom;
  final Offset pan;
  @override
  final String earlierLabel, laterLabel, dividerLabel;
  @override
  String fractionLabel(double fraction) =>
      words.cmp_fraction(NumberFormat('0.#').format(fraction * 100));
  Widget side(_Still p) => ClipRect(
    child: FractionalTranslation(
      translation: pan,
      child: Transform.scale(scale: zoom, child: _stillArt(p)),
    ),
  );
  @override
  Widget earlier(BuildContext context) => side(items.$1);
  @override
  Widget later(BuildContext context) => side(items.$2);
}

class _ComparePage extends StatefulWidget {
  const _ComparePage(this.lease, this.initial, {this.period});
  final _VaultGrant lease;
  final _Pair initial;
  final DateTime? period;
  @override
  State<_ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<_ComparePage> {
  late _Pair pair = widget.initial;
  double fraction = .5, zoom = 1;
  Offset pan = Offset.zero;
  CompareMode mode = CompareMode.split;
  _VaultGrant get lease => widget.lease;
  void changeZoom(double z) => setState(() {
    zoom = z;
    pan = Offset.zero;
  });
  void move(double x, double y) {
    final max = (zoom - 1) / 2;
    setState(() => pan = Offset((pan.dx + x).clamp(-max, max), (pan.dy + y).clamp(-max, max)));
  }

  Future<void> replaceSide(BuildContext c, bool earlier) async {
    final target = earlier ? pair.$1 : pair.$2;
    final anchor = earlier ? pair.$2 : pair.$1;
    final period = widget.period;
    final options = _vNewest(angle: target.angle)
        .where(
          (p) =>
              p.eligible &&
              p != anchor &&
              (period == null || _inWindow(p, earlier ? dayOffset(period, -7) : period)),
        )
        .toList();
    final id = await _vSheet<String>(
      c,
      lease,
      (b) => PairPickerSheet(
        candidates: [
          for (final p in options)
            PhotoChoice(
              id: p.id,
              angle: p.angle,
              dateTimeLabel: _vDate(b, p),
              quality: p.quality,
              eligible: p.eligible,
            ),
        ],
        current: target.id,
        angle: target.angle,
        other: anchor.id,
        onSelect: (id) => Navigator.pop(b, id),
      ),
    );
    if (!mounted || !lease.acceptsCurrentSession || id == null) return;
    final p = options.where((p) => p.id == id).firstOrNull;
    if (p == null) return;
    final next = p.when.isBefore(anchor.when) ? (p, anchor) : (anchor, p);
    if (!_usable(next, period)) return;
    setState(() {
      pair = next;
      fraction = .5;
      pan = Offset.zero;
      zoom = 1;
    });
  }

  void original(BuildContext c, _Still p) {
    if (!lease.acceptsCurrentSession || !_usable(pair, widget.period)) return;
    _vModal<void>(
      c,
      lease,
      (b) => _stage(
        b,
        lease,
        (inner) => Center(
          child: AspectRatio(aspectRatio: .75, child: InteractiveViewer(child: _stillArt(p))),
        ),
        top: (b) => _band(b, title: _vDate(b, p), back: () => Navigator.pop(b)),
      ),
    );
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l, s = ComponentStrings.of(c);
    c.log;
    if (!_usable(pair, widget.period))
      return _vPage(c, [Text(l.vlt_pair_gone)], title: s.compare, back: () => _backVault(c));
    final (a, b) = pair;
    final same = dateOnly(a.when) == dateOnly(b.when);
    String label(_Still p) => same ? _vDate(c, p) : DateFormat.yMMMd().format(p.when);
    return _stage(
      c,
      lease,
      (v) => _vBody(v, [
        _vWrap([
          _vAction(l.cmp_earlier(label(a)), () => replaceSide(v, true), ButtonVariant.text),
          _vAction(l.cmp_later(label(b)), () => replaceSide(v, false), ButtonVariant.text),
        ]),
        SizedBox(
          height: math.max(200.0, math.min(480.0, MediaQuery.sizeOf(v).height * .42)),
          child: CompareDivider(
            key: ValueKey((a.id, b.id)),
            pair: _PairView(
              lease,
              pair,
              _photoName(v, a),
              _photoName(v, b),
              s.compare,
              l,
              zoom,
              pan,
            ),
            earlierFraction: fraction,
            mode: mode,
            direction: Directionality.of(v),
            onChanged: (f) => setState(() => fraction = f),
          ),
        ),
        if (a.quality == PhotoQuality.poor || b.quality == PhotoQuality.poor)
          Text(
            l.cmp_flagged,
            style: v.type[TypeRole.bodySmall].copyWith(color: GlowStage.guideWarn),
          ),
        CompareControls(
          earlierFraction: fraction,
          onChanged: (f) => setState(() => fraction = f),
          onMode: (m) => setState(() => mode = m),
          viewport: ViewportActions(
            mode: mode,
            originals: [
              ActionSpec(l.cmp_earlier(l.cmp_original), () => original(v, a)),
              ActionSpec(l.cmp_later(l.cmp_original), () => original(v, b)),
            ],
            zoom: [
              ActionSpec(l.cmp_zoom_out, zoom <= 1 ? null : () => changeZoom(zoom - .5)),
              ActionSpec(l.cmp_zoom_in, zoom >= 3 ? null : () => changeZoom(zoom + .5)),
              ActionSpec(l.cmp_reset, zoom == 1 ? null : () => changeZoom(1)),
            ],
            pan: zoom == 1
                ? []
                : [
                    ActionSpec(
                      l.cmp_pan_left,
                      pan.dx <= -(zoom - 1) / 2 ? null : () => move(-.2, 0),
                    ),
                    ActionSpec(
                      l.cmp_pan_right,
                      pan.dx >= (zoom - 1) / 2 ? null : () => move(.2, 0),
                    ),
                    ActionSpec(
                      l.cmp_pan_up,
                      pan.dy <= -(zoom - 1) / 2 ? null : () => move(0, -.2),
                    ),
                    ActionSpec(
                      l.cmp_pan_down,
                      pan.dy >= (zoom - 1) / 2 ? null : () => move(0, .2),
                    ),
                  ],
          ),
        ),
      ]),
      top: (v) => _band(
        v,
        title: l.today_time_join(s.compare, _vAngle(v, a.angle)),
        back: () => _backVault(v),
      ),
    );
  }
}

class _ExportPage extends StatefulWidget {
  const _ExportPage(this.lease, this.p);
  final _VaultGrant lease;
  final _Still p;
  @override
  State<_ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends State<_ExportPage> {
  bool requested = false, failed = false, complete = false;
  int attempt = 0;
  Future<void> save(BuildContext b) async {
    if (requested || !widget.lease.acceptsCurrentSession || !_v.photos.contains(widget.p))
      return;
    requested = true;
    final approved = await _vConfirm(
      b,
      widget.lease,
      b.l.vlt_export_fixture,
      b.l.vlt_export_body,
      b.l.vlt_export_test,
    );
    if (!mounted || !widget.lease.acceptsCurrentSession || !_v.photos.contains(widget.p))
      return;
    setState(() {
      attempt++;
      requested = false;
      if (approved) {
        failed = !context.readLog.save(() {});
        complete = !failed;
      }
    });
  }

  @override
  Widget build(BuildContext c) => _stage(
    c,
    widget.lease,
    (b) => _vBody(b, [
      AspectRatio(aspectRatio: 1, child: _stillArt(widget.p)),
      _vHint(b, b.l.vlt_export_body),
      if (complete) ...[
        Text(b.l.vlt_export_preview),
        _vAction(b.l.common_done, () => _backVault(b), ButtonVariant.primary),
      ] else
        ExportWarning(
          key: ValueKey(attempt),
          kind: ExportKind.single,
          interrupted: failed,
          onCancel: () => _backVault(b),
          onSaveTo: () => save(b),
        ),
    ]),
    top: (b) => _band(b, title: b.l.vlt_export, back: () => _backVault(b)),
  );
}

class _ImportPage extends StatefulWidget {
  const _ImportPage(this.lease);
  final _VaultGrant lease;
  @override
  State<_ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends State<_ImportPage> {
  final batch = <_Still>[];
  final errors = <_Still>{};
  int count = 1, progress = 0;
  bool working = false;
  bool get active => mounted && widget.lease.acceptsCurrentSession;
  Future<void> choose() async {
    if (working || !active) return;
    final g = context.readLog;
    final entries = <_Still>[];
    for (int i = 0; i < count; i++) {
      if (!active) return;
      var day = dayOffset(g.today, -i * 7);
      Angle? a;
      final confirmed = await _vSheet<bool>(
        context,
        widget.lease,
        (c) => PickerHost(
          time: (_, _) async => null,
          date: (b, initial, lo, hi) => showDatePicker(
            context: b,
            initialDate: initial,
            firstDate: DateTime(1900),
            lastDate: g.today,
            currentDate: g.today,
            builder: (picker, child) =>
                _vGuard(widget.lease, (_) => child ?? const SizedBox.shrink()),
          ),
          child: StatefulBuilder(
            builder: (b, update) => ImportDetailsSheet(
              position: i + 1,
              total: count,
              date: day,
              angle: a,
              preview: (_) => SizedBox(
                height: 124,
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: _stillArt(_Still(day, a ?? Angle.front, PhotoQuality.unchecked)),
                  ),
                ),
              ),
              onAngle: (value) => update(() => a = value),
              onDate: (d) => update(() => day = dateOnly(d)),
              onConfirm: a == null || day.isAfter(g.today)
                  ? null
                  : () => Navigator.pop(b, true),
            ),
          ),
        ),
      );
      if (!active || confirmed != true || a == null) return;
      entries.add(_Still(day.add(Duration(minutes: i)), a!, PhotoQuality.unchecked));
    }
    setState(() {
      batch.addAll(entries);
      working = true;
    });
    for (final p in entries) {
      await Future<void>.delayed(const Duration(milliseconds: 280));
      if (!active) return;
      commit(g, p);
      setState(() => progress++);
    }
    if (active) setState(() => working = false);
  }

  void commit(Log g, _Still p) {
    if (!active || _v.photos.contains(p)) return;
    if (!g.save(() {
      _v.photos.add(p);
      _v.project(g);
    })) {
      errors.add(p);
    } else {
      errors.remove(p);
    }
  }

  @override
  Widget build(BuildContext c) {
    final g = c.log, l = c.l, s = ComponentStrings.of(c);
    final pending = batch.where(
      (p) => p.eligible == false && !errors.contains(p) && _v.photos.contains(p),
    );
    return _stage(
      c,
      widget.lease,
      (b) => _vBody(b, [
        if (batch.isEmpty) ...[
          const GlowIllustration(art: Art.emptyFrame),
          Text(l.vlt_import_intro),
          GlowStepper(
            label: l.vlt_import_count,
            value: count,
            min: 1,
            max: 20,
            onChanged: (n) => setState(() => count = n),
          ),
          _vAction(l.vlt_import_choose, choose, ButtonVariant.primary),
        ] else ...[
          if (working) ...[
            Text(l.vlt_import_busy),
            LinearProgressIndicator(value: progress / count),
          ],
          for (final p in batch)
            GlowRow(
              title: l.vlt_angled(_vAngle(b, p.angle), DateFormat.yMMMd().format(p.when)),
              detail: errors.contains(p)
                  ? l.vlt_import_problem
                  : !_v.photos.contains(p)
                  ? l.vlt_import_busy
                  : _vQuality(b, p.quality),
              trailing: errors.contains(p) && !working
                  ? _vAction(l.common_retry, () => setState(() => commit(g, p)))
                  : null,
            ),
          if (pending.isNotEmpty && !working)
            _vAction(l.vlt_check, () => _checkPhotos(b, widget.lease, pending.toList())),
          if (!working) _vAction(l.common_done, () => _backVault(b), ButtonVariant.primary),
        ],
        _vHint(b, l.vlt_import_warning),
      ]),
      top: (b) => _band(
        b,
        back: () => _backVault(b),
        title: batch.isEmpty ? s.importPhotos : l.vlt_import_result,
      ),
    );
  }
}

Future<List<Angle>?> _selectAngles(BuildContext c, _VaultGrant lease) async {
  var angles = {..._v.angles};
  return _vSheet<List<Angle>>(
    c,
    lease,
    (b) => StatefulBuilder(
      builder: (inner, update) {
        final s = ComponentStrings.of(inner);
        return GlowSheet(
          title: s.photoSet,
          stage: true,
          child: _vColumn([
            for (final a in Angle.values)
              GlowCheckbox(
                label: _vAngle(inner, a),
                checked: angles.contains(a),
                onChanged: (v) => update(() {
                  if (v) {
                    angles.add(a);
                  } else {
                    angles.remove(a);
                  }
                }),
              ),
            _vAction(
              s.frontOnly,
              () => update(() => angles = {Angle.front}),
              ButtonVariant.text,
            ),
            Text(inner.l.cam_try),
            _vHint(inner, inner.l.cam_preview_only),
          ]),
          actions: [
            _vAction(
              s.start,
              angles.isEmpty
                  ? null
                  : () => Navigator.pop(b, Angle.values.where(angles.contains).toList()),
              ButtonVariant.primary,
            ),
          ],
        );
      },
    ),
  );
}

void _openCamera(BuildContext c, _VaultGrant lease, List<Angle> angles) {
  if (angles.isEmpty || !lease.acceptsCurrentSession) return;
  GoRouter.of(c)
      .push('/vault/camera/${angles.first.name}', extra: _MediaRequest(lease, angles: angles));
}

Future<void> _startSet(BuildContext c, _VaultGrant lease) async {
  if (!lease.acceptsCurrentSession) return;
  // A credential gate may be replaced by the timeline while this sheet is open.
  final nav = Navigator.of(c, rootNavigator: true);
  final angles = await _selectAngles(c, lease);
  if (!nav.mounted || angles == null || angles.isEmpty || !lease.acceptsCurrentSession) return;
  _v.angles = [...angles];
  _openCamera(nav.context, lease, angles);
}

class _CameraPage extends StatefulWidget {
  const _CameraPage(this.lease, this.angles);
  final _VaultGrant lease;
  final List<Angle> angles;
  @override
  State<_CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<_CameraPage> {
  late List<Angle> angles = [...widget.angles];
  final List<_Still> kept = [];
  _Still? shot;
  int index = 0;
  bool visible = true,
      previous = false,
      busy = false,
      failed = false,
      rear = false,
      stable = false;
  Timer? hold;
  double opacity = .30;
  CaptureGate condition = CaptureGate.ready;
  _VaultGrant get lease => widget.lease;
  Angle get angle => angles[index];
  bool get complete => index == angles.length;
  bool get active => mounted && lease.acceptsCurrentSession;
  _Still? get prior => _vNewest(angle: angle).where((p) => p.readable).firstOrNull;
  @override
  void initState() {
    super.initState();
    settle();
  }

  @override
  void dispose() {
    hold?.cancel();
    super.dispose();
  }

  void settle() {
    hold?.cancel();
    stable = false;
    if (condition != CaptureGate.ready || complete) return;
    hold = Timer(const Duration(milliseconds: 600), () {
      if (!active || shot != null || complete || condition != CaptureGate.ready) return;
      setState(() => stable = true);
      if (context.readLog.haptics) HapticFeedback.selectionClick();
    });
  }

  String hint(BuildContext c, CaptureGate state) {
    final l = c.l;
    return switch (state) {
      CaptureGate.multipleFaces => l.cam_many,
      CaptureGate.noFace => l.cam_no_face,
      CaptureGate.quality => l.cam_hint_dark,
      CaptureGate.modelUnavailable => l.cam_model,
      CaptureGate.denied => l.cam_perm_denied,
      CaptureGate.unavailable => l.cam_busy,
      CaptureGate.storageFull => l.cam_storage_low,
      _ => switch (angle) {
        Angle.left => l.cam_hint_left,
        Angle.right => l.cam_hint_right,
        _ => l.cam_hint_ok,
      },
    };
  }

  List<GuideCheck> checks(BuildContext c) {
    final l = c.l;
    final labels = angle == Angle.closeUp
        ? [l.cam_steady, l.cam_focus, l.cam_light]
        : [
            l.cam_distance,
            l.cam_center,
            l.cam_head,
            if (angle == Angle.front) l.cam_eyes,
            l.cam_light,
          ];
    return [
      for (final label in labels)
        GuideCheck(
          label,
          condition == CaptureGate.ready
              ? CheckResult.pass
              : condition == CaptureGate.quality
              ? (label == l.cam_light ? CheckResult.adjust : CheckResult.pass)
              : CheckResult.unknown,
        ),
    ];
  }

  Future<void> capture(BuildContext c, {bool override = false}) async {
    if (!active || busy || shot != null || complete) return;
    final state = CaptureState(condition, hint(c, condition), allowOverride: true);
    if (!override && condition != CaptureGate.ready) return;
    if (override &&
        (!state.mayOverride ||
            !await _vConfirm(
              c,
              lease,
              c.l.cam_override,
              c.l.cam_quality_needs,
              ComponentStrings.of(c).overrideLabel,
            )))
      return;
    if (!active || busy || shot != null || complete || condition != state.gate) return;
    hold?.cancel();
    setState(() {
      previous = false;
      failed = false;
      shot = _Still(
        context.readLog.now,
        angle,
        override ? PhotoQuality.poor : PhotoQuality.good,
      );
    });
  }

  void resetPreview() {
    shot = null;
    busy = previous = failed = rear = false;
    condition = CaptureGate.ready;
    settle();
  }

  Future<void> keep() async {
    final frame = shot;
    if (busy || !active || frame == null || _v.photos.contains(frame)) return;
    final g = context.readLog;
    setState(() => busy = true);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (!active || frame != shot || _v.photos.contains(frame)) return;
    if (!g.save(() {
      _v.photos.add(frame);
      _v.incomplete = angles.skip(index + 1).toList();
      _v.project(g);
    })) {
      setState(() {
        busy = false;
        failed = true;
      });
      return;
    }
    setState(() {
      kept.add(frame);
      index++;
      resetPreview();
    });
  }

  Future<void> options(BuildContext c) async {
    final l = c.l;
    final pick = await _vSheet<int>(
      c,
      lease,
      (b) => StatefulBuilder(
        builder: (b, update) {
          void change(VoidCallback fn) {
            if (active) {
              setState(fn);
              update(() {});
            }
          }

          return CameraOptionsSheet(
            ghost: _vColumn([
              if (prior != null)
                GhostControl(
                  visible: visible,
                  opacity: opacity,
                  onVisible: (v) => change(() => visible = v),
                  onOpacity: (v) => change(() => opacity = v),
                ),
              if (angle == Angle.closeUp)
                _vAction(rear ? l.cam_front : l.cam_rear, () => change(() => rear = !rear)),
              _vTitle(b, l.cam_demo_choice, TypeRole.titleSmall),
              _vHint(b, l.cam_preview_only),
              for (final gate in [
                CaptureGate.ready,
                CaptureGate.quality,
                CaptureGate.noFace,
                CaptureGate.multipleFaces,
                CaptureGate.modelUnavailable,
                CaptureGate.denied,
                CaptureGate.unavailable,
                CaptureGate.storageFull,
              ])
                GlowChip(
                  label: hint(b, gate),
                  selected: gate == condition,
                  onChanged: (_) {
                    change(() {
                      condition = gate;
                      settle();
                    });
                    Navigator.pop(b);
                  },
                ),
            ]),
            onAngles: () => Navigator.pop(b, 1),
            onImport: () => Navigator.pop(b, 2),
          );
        },
      ),
    );
    if (!active || !c.mounted) return;
    if (pick == 1) {
      final chosen = await _selectAngles(c, lease);
      if (!active || chosen == null || chosen.isEmpty) return;
      _v.angles = chosen;
      setState(() {
        angles = [
          ...kept.map((p) => p.angle),
          ...chosen.where((a) => kept.every((p) => p.angle != a)),
        ];
        index = kept.length;
        _v.incomplete = angles.skip(index).toList();
        resetPreview();
      });
    } else if (pick == 2) {
      c.push('/vault/import', extra: _MediaRequest(lease));
    }
  }

  Widget preview(BuildContext b) {
    final l = b.l, s = ComponentStrings.of(b);
    final checkList = checks(b);
    final state = CaptureState(condition, hint(b, condition), allowOverride: true);
    final hardStop = const [
      CaptureGate.denied,
      CaptureGate.storageFull,
      CaptureGate.unavailable,
    ].contains(condition);
    final ghost = prior;
    final live = _Still(context.readLog.now, angle, PhotoQuality.good);
    final height = (MediaQuery.sizeOf(b).height * .48).clamp(180.0, 480.0);
    if (hardStop)
      return _vColumn([
        const GlowIllustration(art: Art.emptyFrame),
        Text(state.hint),
        if (condition == CaptureGate.denied)
          _vAction(l.common_settings, () async {
            final ok = await external(HostAction.settings);
            if (!ok && b.mounted && active) toast(b, l.common_unavailable);
          }),
        _vAction(l.common_retry, () => setState(resetPreview), ButtonVariant.primary),
        if (condition != CaptureGate.storageFull)
          _vAction(
            l.vlt_setup_import,
            () => b.push('/vault/import', extra: _MediaRequest(lease)),
          ),
        _vHint(b, l.cam_preview_only),
      ]);
    return _vColumn([
      SizedBox(
        height: height,
        child: Center(
          child: AspectRatio(
            aspectRatio: .75,
            child: ClipRect(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Transform.flip(flipX: !rear, child: _stillArt(live)),
                  if (ghost != null && visible)
                    Transform.flip(
                      flipX: !rear,
                      child: Opacity(opacity: opacity, child: _stillArt(ghost)),
                    ),
                  CustomPaint(
                    painter: GuideOvalPainter(checks: checkList, angle: angle, ghostOpacity: 0),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      CameraHint(state: state),
      CheckStrip(
        checks: checkList,
        summary: condition == CaptureGate.ready
            ? l.cam_checks
            : condition == CaptureGate.quality
            ? l.cam_adjust
            : s.unknown,
        onDetails: () {
          _vSheet<void>(
            b,
            lease,
            (d) => GlowSheet(
              stage: true,
              title: s.details,
              actions: const [],
              child: _vColumn([
                for (final e in checkList)
                  GlowRow(title: e.label, detail: [s.ok, s.adjust, s.unknown][e.result.index]),
              ]),
            ),
          );
        },
      ),
      if (state.mayOverride) ...[
        Shutter(
          state: state,
          onExplain: () => toast(b, state.hint),
          onOverride: () => capture(b, override: true),
        ),
        _vAction(s.options, () => options(b)),
      ] else
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: ghost == null
                  ? const SizedBox()
                  : _vIcon(
                      s.ghost,
                      visible ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      () => setState(() => visible = !visible),
                    ),
            ),
            SizedBox(
              width: GlowSize.shutter,
              child: Shutter(
                state: state,
                onCapture: () => capture(b),
                onExplain: () => toast(b, state.hint),
              ),
            ),
            Expanded(child: _vIcon(s.options, Icons.tune_rounded, () => options(b))),
          ],
        ),
      if (ghost == null)
        _vHint(b, s.ghostFirst)
      else if (visible)
        _vHint(b, l.cam_ghost(NumberFormat.percentPattern().format(opacity))),
      _vHint(b, l.cam_preview_only),
    ], gap: 8);
  }

  Widget review(BuildContext b) {
    final frame = shot!, last = prior, l = b.l, s = ComponentStrings.of(b);
    final poor = frame.quality == PhotoQuality.poor;
    return _vColumn([
      AspectRatio(aspectRatio: .9, child: _stillArt(previous && last != null ? last : frame)),
      if (last != null)
        _vWrap([
          _vTitle(b, previous ? l.cam_prev : l.cam_now, TypeRole.titleSmall),
          _vAction(
            previous ? l.cam_now : l.cam_prev,
            () => setState(() => previous = !previous),
          ),
        ]),
      QualityBreakdown(
        result: ReviewQuality(
          frame.quality,
          condition == CaptureGate.quality ? Grade.needsWork : Grade.good,
          poor ? Grade.needsWork : Grade.good,
          Grade.good,
          poor ? l.cam_quality_needs : l.cam_quality_ok,
        ),
      ),
      if (frame.note.isNotEmpty) Text(frame.note),
      _vAction(
        s.photoNote,
        busy
            ? null
            : () async {
                await _editPhotoNote(b, lease, frame, review: true);
                if (active) setState(() {});
              },
        ButtonVariant.text,
      ),
      if (failed)
        Text(
          l.cam_save_fail,
          style: b.type[TypeRole.bodySmall].copyWith(color: GlowStage.guideError),
        ),
      _vWrap([
        _vAction(l.cam_retake, busy ? null : () => setState(resetPreview)),
        GlowButton(
          variant: ButtonVariant.primary,
          label: l.cam_keep,
          loading: busy,
          onPressed: busy ? null : keep,
        ),
      ]),
    ]);
  }

  Widget summary(BuildContext b) {
    final l = b.l, g = b.log;
    final week = weekOf(g.today, g.weekStart);
    final pair = _compatible(period: week);
    return _vColumn([
      _vTitle(b, l.cam_done),
      _vWrap([
        for (final p in kept)
          SizedBox(
            width: 84,
            child: _vColumn([
              AspectRatio(aspectRatio: 1, child: _stillArt(p)),
              Text(_vAngle(b, p.angle), style: b.type[TypeRole.label]),
              Icon(
                p.quality == PhotoQuality.poor
                    ? Icons.info_outline_rounded
                    : Icons.check_rounded,
              ),
            ]),
          ),
      ]),
      Text(
        l.cam_saved(
          kept.length,
          kept.where((p) => p.quality == PhotoQuality.poor).length,
          angles.length,
        ),
      ),
      if (pair != null)
        _vAction(
          l.cmp_last,
          () => _compareNow(b, lease, pair, period: week),
          ButtonVariant.primary,
        ),
      _vAction(
        l.common_done,
        () => _backVault(b),
        pair == null ? ButtonVariant.primary : ButtonVariant.text,
      ),
      _vHint(b, l.cam_preview_only),
    ]);
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l;
    return _stage(
      c,
      lease,
      (b) => _vBody(
        b,
        [
          complete
              ? summary(b)
              : shot == null
              ? preview(b)
              : review(b),
        ],
        identity: (index, shot != null),
      ),
      top: (b) => _band(
        b,
        title: complete
            ? l.cam_sample
            : l.cam_step(_vAngle(b, angle), index + 1, angles.length),
        back: () => _backVault(b),
        end: !complete && stable && shot == null
            ? Tooltip(
                message: l.vlt_locked,
                child: const Icon(Icons.center_focus_strong_rounded),
              )
            : null,
      ),
    );
  }
}
