import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'foundation.dart';
import 'math.dart';
import 'protection.dart';

enum CompareMode { split, sideBySide }

// Scope this adapter to one checked pair. Its media lease also expires on pair invalidation.
abstract interface class PhotoPair {
  SecureLease get lease;
  Widget earlier(BuildContext context);
  Widget later(BuildContext context);
  String get earlierLabel;
  String get laterLabel;
  String get dividerLabel;
  String fractionLabel(double fraction);
}

class _Half extends CustomClipper<Rect> {
  const _Half(this.fraction, this.fromLeft);
  final double fraction;
  final bool fromLeft;
  @override
  Rect getClip(Size size) {
    final x = size.width * fraction;
    return Rect.fromLTRB(fromLeft ? 0 : x, 0, fromLeft ? x : size.width, size.height);
  }

  @override
  bool shouldReclip(_Half oldClipper) =>
      fraction != oldClipper.fraction || fromLeft != oldClipper.fromLeft;
}

class CompareDivider extends StatefulWidget {
  const CompareDivider({
    super.key,
    required this.pair,
    required this.earlierFraction,
    required this.mode,
    required this.direction,
    required this.onChanged,
  });
  final PhotoPair pair;
  final double earlierFraction;
  final CompareMode mode;
  final TextDirection direction;
  final ValueChanged<double> onChanged;
  @override
  State<CompareDivider> createState() => _CompareDividerState();
}

class _CompareDividerState extends State<CompareDivider> {
  bool focus = false, dragging = false;
  @override
  Widget build(BuildContext context) {
    final w = widget;
    final pair = w.pair;
    final lease = pair.lease;
    final rtl = w.direction == TextDirection.rtl;
    final f = w.earlierFraction;
    const cover = ColoredBox(color: GlowStage.stage);
    if (lease.purpose != SurfacePurpose.media || !f.isFinite || f < 0 || f > 1) return cover;
    return SecureSurface(
      lease: lease,
      fallback: cover,
      builder: (context) => LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          if (!box.hasBoundedHeight ||
              !width.isFinite ||
              width < GlowSize.target ||
              box.maxHeight <= GlowSize.target)
            return cover;
          final split = w.mode == CompareMode.split;
          final target = rtl ? 1 - f : f;
          const half = GlowSize.target / 2;
          void change(double value) {
            if (!mounted ||
                widget.pair != pair ||
                lease.revoked ||
                !lease.windowReady ||
                !lease.acceptsCurrentSession ||
                widget.mode != CompareMode.split)
              return;
            w.onChanged(value.clamp(0.0, 1.0));
          }

          void move(double x) {
            if (x.isFinite) change(earlierAt(x, width, w.direction));
          }

          void increase() => change(f + 0.01);
          void decrease() => change(f - 0.01);
          final left = RepaintBoundary(child: Builder(builder: pair.earlier));
          final right = RepaintBoundary(child: Builder(builder: pair.later));
          // Animate the clip, seam and handle together, inside the live lease.
          // The two image widgets are reused on every frame of a key/button move.
          final instant = dragging || context.motion.reduce;
          return TweenAnimationBuilder<double>(
            tween: Tween(begin: target, end: target),
            duration: instant ? Duration.zero : context.motion.duration(160),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) {
              final position = instant ? target : value;
              final center = (width * position).clamp(half, width - half);
              return ColoredBox(
                color: GlowStage.stage,
                child: Column(
                  children: [
                    Expanded(
                      child: Semantics(
                        container: true,
                        explicitChildNodes: true,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ExcludeSemantics(
                              child: split
                                  ? Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        ClipRect(clipper: _Half(position, !rtl), child: left),
                                        ClipRect(clipper: _Half(position, rtl), child: right),
                                        if (position > 0 && position < 1)
                                          Positioned(
                                            left: position * width - GlowSize.border / 2,
                                            top: 0,
                                            bottom: 0,
                                            width: GlowSize.border,
                                            child: const ColoredBox(color: GlowStage.onStage),
                                          ),
                                      ],
                                    )
                                  : Row(
                                      textDirection: w.direction,
                                      children: [
                                        Expanded(child: left),
                                        Expanded(child: right),
                                      ],
                                    ),
                            ),
                            IgnorePointer(
                              child: Row(
                                textDirection: w.direction,
                                children: [
                                  Expanded(
                                    child: Semantics(
                                      container: true,
                                      image: true,
                                      label: pair.earlierLabel,
                                      child: const SizedBox.expand(),
                                    ),
                                  ),
                                  Expanded(
                                    child: Semantics(
                                      container: true,
                                      image: true,
                                      label: pair.laterLabel,
                                      child: const SizedBox.expand(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (split)
                      Semantics(
                        container: true,
                        slider: true,
                        label: pair.dividerLabel,
                        value: pair.fractionLabel(f),
                        increasedValue: f < 1
                            ? pair.fractionLabel((f + 0.01).clamp(0.0, 1.0))
                            : null,
                        decreasedValue: f > 0
                            ? pair.fractionLabel((f - 0.01).clamp(0.0, 1.0))
                            : null,
                        onIncrease: f < 1 ? increase : null,
                        onDecrease: f > 0 ? decrease : null,
                        child: CallbackShortcuts(
                          bindings: {
                            const SingleActivator(LogicalKeyboardKey.arrowRight): rtl
                                ? decrease
                                : increase,
                            const SingleActivator(LogicalKeyboardKey.arrowLeft): rtl
                                ? increase
                                : decrease,
                            const SingleActivator(LogicalKeyboardKey.arrowUp): increase,
                            const SingleActivator(LogicalKeyboardKey.arrowDown): decrease,
                          },
                          child: Focus(
                            onFocusChange: (v) {
                              if (mounted) setState(() => focus = v);
                            },
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              excludeFromSemantics: true,
                              onHorizontalDragStart: (_) => setState(() => dragging = true),
                              onHorizontalDragUpdate: (event) => move(event.localPosition.dx),
                              onHorizontalDragEnd: (_) => setState(() => dragging = false),
                              onHorizontalDragCancel: () => setState(() => dragging = false),
                              child: SizedBox(
                                width: width,
                                height: GlowSize.target,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    border: focus
                                        ? Border.all(
                                            color: GlowStage.onStage,
                                            width: GlowSize.focus,
                                          )
                                        : null,
                                  ),
                                  child: Stack(
                                    children: [
                                      Positioned(
                                        left: center - half,
                                        top: 0,
                                        child: const SizedBox.square(
                                          dimension: GlowSize.target,
                                          child: Center(
                                            child: SizedBox(
                                              width: GlowSpace.s4,
                                              height: GlowSpace.s24,
                                              child: ColoredBox(color: GlowStage.onStage),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
