part of 'components.dart';

enum CheckResult { pass, adjust, unknown }

class GuideCheck {
  const GuideCheck(this.label, this.result);
  final String label;
  final CheckResult result;
}

/// The preview adapter provides a same-angle ghost and a shared fitted crop.
/// Apply mirroring to the ghost only when the preview is mirrored.
class GuideOvalPainter extends CustomPainter {
  const GuideOvalPainter({
    required this.checks,
    required this.angle,
    this.ghost,
    required this.ghostOpacity,
  });
  final List<GuideCheck> checks;
  final Angle angle;
  final ui.Image? ghost;
  final double ghostOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    canvas.save();
    canvas.clipRect(bounds);
    final image = ghost;
    if (image != null && ghostOpacity.isFinite && ghostOpacity > 0) {
      paintImage(
        canvas: canvas,
        rect: bounds,
        image: image,
        fit: BoxFit.cover,
        flipHorizontally: angle != Angle.closeUp,
        opacity: ghostOpacity.clamp(0.0, .6),
        filterQuality: FilterQuality.medium,
      );
    }
    final r = Rect.fromCenter(
      center: bounds.center,
      width: size.width * .74,
      height: size.height * .77,
    );
    final guide = angle == Angle.closeUp
        ? (Path()..addRRect(RRect.fromRectAndRadius(r, const Radius.circular(GlowRadius.l))))
        : (Path()..addOval(r));
    final unknown = checks.isEmpty || checks.any((v) => v.result == CheckResult.unknown);
    final adjust = checks.any((v) => v.result == CheckResult.adjust);
    final color = unknown
        ? GlowStage.guideError
        : adjust
        ? GlowStage.guideWarn
        : GlowStage.guideOk;
    final path = Path();
    if (unknown || adjust) {
      final length = unknown ? 1.0 : GlowSpace.s12;
      for (final m in guide.computeMetrics()) {
        for (double d = 0; d < m.length; d += length + GlowSpace.s8) {
          path.addPath(m.extractPath(d, math.min(m.length, d + length)), Offset.zero);
        }
      }
    } else {
      path.addPath(guide, Offset.zero);
    }
    final brush = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      path,
      brush
        ..strokeWidth = GlowSpace.s4
        ..color = GlowStage.stage,
    );
    canvas.drawPath(
      path,
      brush
        ..strokeWidth = GlowSize.focus
        ..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(GuideOvalPainter old) =>
      angle != old.angle ||
      ghost != old.ghost ||
      ghostOpacity != old.ghostOpacity ||
      !listEquals(checks, old.checks);
}

class CheckStrip extends StatelessWidget {
  const CheckStrip({
    super.key,
    required this.checks,
    required this.summary,
    required this.onDetails,
  });
  final List<GuideCheck> checks;
  final String summary;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext c) {
    if (!c.mediaReady) return const SizedBox.shrink();
    final names = [c.words.ok, c.words.adjust, c.words.unknown];
    return _wrap([
      for (final v in checks)
        Semantics(
          label: [v.label, names[v.result.index]].join(', '),
          child: ExcludeSemantics(
            child: Text(
              ['✓', '!', '–'][v.result.index],
              style: c.type[TypeRole.titleSmall].copyWith(
                color: [
                  GlowStage.guideOk,
                  GlowStage.guideWarn,
                  GlowStage.onStage2,
                ][v.result.index],
              ),
            ),
          ),
        ),
      Text(summary),
      _button(c.words.details, onDetails, ButtonVariant.text),
    ]);
  }
}

enum CaptureGate {
  ready,
  quality,
  noFace,
  modelUnavailable,
  multipleFaces,
  locked,
  denied,
  unavailable,
  storageFull,
  capturing,
}

class CaptureState {
  const CaptureState(this.gate, this.hint, {this.allowOverride = false});
  final CaptureGate gate;
  final String hint;
  final bool allowOverride;
  bool get mayOverride =>
      allowOverride &&
      const {
        CaptureGate.quality,
        CaptureGate.noFace,
        CaptureGate.modelUnavailable,
      }.contains(gate);
}

class CameraHint extends StatefulWidget {
  const CameraHint({super.key, required this.state});
  final CaptureState state;
  @override
  State<CameraHint> createState() => _CameraHintState();
}

class _CameraHintState extends State<CameraHint> {
  late String visible, spoken;
  Timer? displayTimer, speechTimer;
  @override
  void initState() {
    super.initState();
    visible = spoken = widget.state.hint;
    _holdVisual();
    _holdSpeech();
  }

  void _holdVisual() {
    displayTimer = Timer(const Duration(milliseconds: 800), () {
      displayTimer = null;
      if (mounted && widget.state.hint != visible) _change();
    });
  }

  void _holdSpeech() {
    speechTimer = Timer(const Duration(seconds: 2), () {
      speechTimer = null;
      if (mounted && spoken != visible) {
        setState(() => spoken = visible);
        _holdSpeech();
      }
    });
  }

  void _change() {
    setState(() => visible = widget.state.hint);
    _holdVisual();
    if (speechTimer == null) {
      spoken = visible;
      _holdSpeech();
    }
  }

  @override
  void didUpdateWidget(CameraHint old) {
    super.didUpdateWidget(old);
    if (displayTimer == null && widget.state.hint != visible) _change();
  }

  @override
  void dispose() {
    displayTimer?.cancel();
    speechTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) => !c.mediaReady
      ? const SizedBox.shrink()
      : Semantics(
          liveRegion: true,
          label: spoken,
          child: ExcludeSemantics(
            child: AnimatedSwitcher(
              duration: c.motion.standard,
              child: Text(visible, key: ValueKey(visible)),
            ),
          ),
        );
}

class GhostControl extends StatelessWidget {
  const GhostControl({
    super.key,
    required this.visible,
    required this.opacity,
    required this.onVisible,
    required this.onOpacity,
    this.available = true,
  });
  final bool visible;
  final double opacity;
  final ValueChanged<bool> onVisible;
  final ValueChanged<double> onOpacity;
  final bool available;

  @override
  Widget build(BuildContext c) {
    if (!c.mediaReady) return const SizedBox.shrink();
    if (!available) return Text(c.words.ghostFirst);
    return _stack([
      GlowSwitch(label: c.words.ghost, value: visible, onChanged: onVisible),
      if (visible)
        GlowSlider(
          value: opacity,
          min: 0,
          max: .60,
          label: c.words.opacity,
          step: .05,
          valueText: c.words.opacityPercent((opacity.clamp(0, .6) * 100).round()),
          onChanged: onOpacity,
        ),
    ]);
  }
}

class CameraOptionsSheet extends StatelessWidget {
  const CameraOptionsSheet({
    super.key,
    required this.ghost,
    required this.onAngles,
    required this.onImport,
  });
  final Widget ghost;
  final VoidCallback onAngles;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext c) => GlowSheet(
    stage: true,
    title: c.words.options,
    child: ghost,
    actions: [_button(c.words.changeAngles, onAngles), _button(c.words.importPhotos, onImport)],
  );
}

class Shutter extends StatelessWidget {
  const Shutter({
    super.key,
    required this.state,
    this.onCapture,
    this.onOverride,
    this.onExplain,
  });
  final CaptureState state;
  final VoidCallback? onCapture;
  final VoidCallback? onOverride;
  final VoidCallback? onExplain;

  @override
  Widget build(BuildContext c) {
    if (!c.mediaReady) return const SizedBox.shrink();
    final ready = state.gate == CaptureGate.ready;
    final busy = state.gate == CaptureGate.capturing;
    return _stack([
      Center(
        child: Semantics(
          label: busy ? c.words.capturing : c.words.shutter,
          hint: ready || busy ? null : state.hint,
          button: true,
          enabled: ready && onCapture != null,
          child: Material(
            color: GlowStage.stage,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: busy
                  ? null
                  : ready && onCapture != null
                  ? () {
                      if (c.mediaReady) onCapture!();
                    }
                  : onExplain,
              child: Container(
                width: GlowSize.shutter,
                height: GlowSize.shutter,
                padding: const EdgeInsets.all(GlowSpace.s4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: GlowStage.onStage, width: GlowSize.focus),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ready ? GlowStage.guideOk : GlowStage.stageThumbPlaceholder,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      if (state.mayOverride && onOverride != null) ...[
        Text(c.words.qualityPoor),
        _button(c.words.overrideLabel, () {
          if (c.mediaReady && state.mayOverride) onOverride!();
        }, ButtonVariant.text),
      ],
    ]);
  }
}

enum Grade { good, okay, needsWork }

class ReviewQuality {
  const ReviewQuality(this.overall, this.lighting, this.pose, this.sharpness, this.reason);
  final PhotoQuality overall;
  final Grade lighting, pose, sharpness;
  final String reason;
}

class QualityBreakdown extends StatelessWidget {
  const QualityBreakdown({super.key, required this.result, this.onLastTime});
  final ReviewQuality result;
  final VoidCallback? onLastTime;

  @override
  Widget build(BuildContext c) {
    if (!c.mediaReady) return const SizedBox.shrink();
    final l = c.words;
    final names = [l.good, l.okay, l.needsWork];
    return _stack([
      QualityPill(quality: result.overall, reason: result.reason),
      for (final row in [
        (l.lighting, result.lighting),
        (l.pose, result.pose),
        (l.sharpness, result.sharpness),
      ])
        Text([row.$1, names[row.$2.index]].join(' · ')),
      if (onLastTime != null) _button(l.lastTime, onLastTime),
    ]);
  }
}

class CaptureCompareBand extends StatelessWidget {
  const CaptureCompareBand({
    super.key,
    required this.eligible,
    required this.onCapture,
    this.onCompare,
    this.qualityCheck,
  });
  final bool eligible;
  final VoidCallback onCapture;
  final VoidCallback? onCompare;
  final ActionSpec? qualityCheck;

  @override
  Widget build(BuildContext c) => !c.mediaReady
      ? const SizedBox.shrink()
      : _stack([
          _wrap([
            _button(c.words.capture, onCapture, ButtonVariant.primary),
            if (eligible) _button(c.words.compare, onCompare),
          ]),
          if (!eligible) Text(c.words.needPair),
          if (qualityCheck != null) qualityCheck!.build(ButtonVariant.text),
        ]);
}

class ViewportActions {
  const ViewportActions({
    required this.mode,
    required this.originals,
    required this.zoom,
    required this.pan,
  });
  final CompareMode mode;
  final List<ActionSpec> originals, zoom, pan;
}

class CompareControls extends StatelessWidget {
  const CompareControls({
    super.key,
    required this.earlierFraction,
    required this.onChanged,
    required this.onMode,
    required this.viewport,
  });
  final double earlierFraction;
  final ValueChanged<double> onChanged;
  final ValueChanged<CompareMode> onMode;
  final ViewportActions viewport;

  @override
  Widget build(BuildContext c) {
    if (!c.mediaReady || !earlierFraction.isFinite) return const SizedBox.shrink();
    final l = c.words;
    final v = earlierFraction.clamp(0.0, 1.0);
    void change(double next) {
      if (c.mediaReady) onChanged(next.clamp(0.0, 1.0));
    }

    return _stack([
      _wrap([
        _button(l.earlier, () => change(1)),
        _button(l.split, () => change(.5)),
        _button(l.later, () => change(0)),
      ]),
      _wrap([
        _button(l.lessEarlier, v <= 0 ? null : () => change(v - .1)),
        _button(l.moreEarlier, v >= 1 ? null : () => change(v + .1)),
      ]),
      GlowSegments<CompareMode>(
        items: [
          Choice(CompareMode.split, l.slider),
          Choice(CompareMode.sideBySide, l.sideBySide),
        ],
        value: viewport.mode,
        onChanged: onMode,
      ),
      for (final group in [viewport.originals, viewport.zoom, viewport.pan])
        if (group.isNotEmpty) _wrap([for (final a in group) a.build(ButtonVariant.text)]),
    ]);
  }
}
