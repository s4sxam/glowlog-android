part of 'components.dart';

enum MarkUse { normal, splash, notification, adaptive, monochrome, cover }

enum Art {
  dawnHorizon,
  quietRoom,
  emptyFrame,
  calmWeek,
  openWindow,
  restingDay,
  pausedLeaf,
  closedDoor,
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, required this.use, required this.extent});
  final MarkUse use;
  final double extent;

  @override
  Widget build(BuildContext context) {
    final mark = SizedBox.square(
      dimension: extent,
      child: CustomPaint(
        painter: _Brand(
          use == MarkUse.adaptive || use == MarkUse.notification
              ? GlowColors.light.surface
              : context.ink.accent,
          use == MarkUse.adaptive ||
              use == MarkUse.monochrome ||
              (use == MarkUse.splash && extent >= 192),
        ),
      ),
    );
    return use == MarkUse.normal
        ? Semantics(label: context.words.brand, image: true, child: mark)
        : ExcludeSemantics(child: mark);
  }
}

class _Brand extends CustomPainter {
  const _Brand(this.ink, this.padded);
  final Color ink;
  final bool padded;
  @override
  void paint(Canvas canvas, Size size) {
    // Launcher and splash use the complete 108-unit source viewport. Small
    // in-app marks frame the same two paths more closely, without clipping.
    final p = Paint()..color = ink;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.shortestSide / (padded ? 108 : 52));
    canvas.translate(-54, padded ? -54 : -51);
    canvas.drawPath(
      Path()
        ..moveTo(68, 30)
        ..cubicTo(68, 44, 62, 56, 48, 57)
        ..cubicTo(40, 57, 36, 52, 37, 46)
        ..cubicTo(39, 36, 53, 31, 68, 30)
        ..close(),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(36, 68)
        ..quadraticBezierTo(54, 57, 72, 68),
      p
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 6,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Brand old) => ink != old.ink || padded != old.padded;
}

class GlowIllustration extends StatelessWidget {
  const GlowIllustration({super.key, required this.art, this.description});
  final Art art;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final graphic = Center(
      child: SizedBox.square(
        dimension: GlowSize.illustration,
        child: CustomPaint(painter: _HorizonArt(art, context.ink)),
      ),
    );
    return description == null
        ? ExcludeSemantics(child: graphic)
        : Semantics(image: true, label: description, child: graphic);
  }
}

class _HorizonArt extends CustomPainter {
  const _HorizonArt(this.art, this.colors);
  final Art art;
  final GlowColors colors;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.shortestSide / 160);
    final line = Paint()
      ..color = colors.text2
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final wash = Paint()
      ..color = switch (art) {
        Art.dawnHorizon || Art.openWindow => colors.dawnContainer,
        Art.restingDay || Art.quietRoom => colors.duskContainer,
        _ => colors.accentContainer,
      };
    void frame(double x, double y, double w, double h) {
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), const Radius.circular(8));
      canvas.drawRRect(r, wash);
      canvas.drawRRect(r, line);
    }

    void stroke(double x, double y, double a, double b) =>
        canvas.drawLine(Offset(x, y), Offset(a, b), line);
    switch (art) {
      case Art.dawnHorizon:
      case Art.restingDay:
        final sun = art == Art.dawnHorizon;
        final path = Path()
          ..moveTo(40, 112)
          ..arcToPoint(const Offset(120, 112), radius: const Radius.circular(40));
        if (!sun)
          path.arcToPoint(
            const Offset(40, 112),
            radius: const Radius.circular(60),
            clockwise: false,
          );
        canvas.drawPath(path, wash);
        canvas.drawPath(path, line);
        for (int i = 1; i < 6; i++) {
          final v = Offset.fromDirection(-i * math.pi / 6);
          canvas.drawLine(
            const Offset(80, 112) + v * 50,
            const Offset(80, 112) + v * (sun ? 60 : 52),
            line,
          );
        }
      case Art.quietRoom:
        for (final x in [19.0, 87.0]) {
          frame(x, 36, 54, 76);
          final guide = Rect.fromCenter(center: Offset(x + 27, 74), width: 30, height: 44);
          canvas.drawOval(guide, line);
          if (x > 50)
            for (int i = 0; i < 20; i++) {
              canvas.drawArc(
                guide.shift(const Offset(6, 0)),
                i * math.pi / 10,
                math.pi / 18,
                false,
                line,
              );
            }
        }
      case Art.emptyFrame:
        frame(40, 28, 80, 84);
        stroke(50, 95, 70, 72);
        stroke(70, 72, 84, 85);
        stroke(84, 85, 100, 70);
        stroke(100, 70, 110, 80);
        canvas.drawCircle(const Offset(95, 52), 7, line);
      case Art.calmWeek:
        frame(27, 45, 106, 67);
        stroke(27, 64, 133, 64);
        stroke(50, 36, 50, 52);
        stroke(110, 36, 110, 52);
        for (int i = 0; i < 7; i++) {
          canvas.drawCircle(Offset(41 + 13.0 * i, 84), 3, line);
        }
      case Art.openWindow:
        frame(43, 32, 74, 80);
        stroke(80, 32, 80, 112);
        stroke(43, 68, 117, 68);
        canvas.drawPath(
          Path()
            ..moveTo(43, 32)
            ..lineTo(21, 44)
            ..lineTo(21, 102)
            ..lineTo(43, 112),
          line,
        );
        canvas.drawPath(
          Path()
            ..moveTo(117, 32)
            ..lineTo(139, 44)
            ..lineTo(139, 102)
            ..lineTo(117, 112),
          line,
        );
      case Art.pausedLeaf:
        final leaf = Path()
          ..moveTo(53, 99)
          ..quadraticBezierTo(20, 49, 119, 28)
          ..quadraticBezierTo(132, 111, 53, 99)
          ..close();
        canvas.drawPath(leaf, wash);
        canvas.drawPath(leaf, line);
        stroke(40, 112, 98, 51);
        stroke(75, 75, 75, 57);
        stroke(75, 75, 98, 75);
      case Art.closedDoor:
        frame(48, 21, 64, 91);
        canvas.drawCircle(const Offset(97, 72), 4, line);
        stroke(63, 36, 63, 98);
    }
    stroke(12, 112, 148, 112);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HorizonArt old) => old.art != art || old.colors != colors;
}

class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    required this.body,
    this.secondary,
    this.navigation,
    this.pinned,
  });
  final Widget body;
  final Widget? secondary;
  final Widget? navigation;
  final Widget? pinned;

  @override
  Widget build(BuildContext context) => AdaptiveContent(
    builder: (c, size) {
      final compact = size == WindowClass.compact;
      final split = size == WindowClass.expanded && secondary != null;
      final margin = compact ? GlowSpace.s16 : GlowSpace.s24;
      Widget pane(Widget child) => Padding(
        padding: EdgeInsets.symmetric(horizontal: margin),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: size == WindowClass.medium
                  ? GlowWindow.mediumPane
                  : GlowWindow.dashboard,
            ),
            child: child,
          ),
        ),
      );
      return Scaffold(
        bottomNavigationBar: compact && navigation != null
            ? SafeArea(top: false, child: navigation!)
            : null,
        body: SafeArea(
          bottom: !compact || navigation == null,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!compact && navigation != null) navigation!,
              Expanded(
                key: const ValueKey('primaryPane'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: pane(body)),
                    if (pinned != null) pinned!,
                  ],
                ),
              ),
              if (split) Expanded(child: pane(secondary!)),
            ],
          ),
        ),
      );
    },
  );
}

class OnboardingFrame extends StatelessWidget {
  const OnboardingFrame({
    super.key,
    required this.stage,
    required this.title,
    required this.child,
    required this.primary,
    this.onBack,
  });
  final int stage;
  final String title;
  final Widget child;
  final Widget primary;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => AdaptiveScaffold(
    pinned: StickyActionBar(primary: primary),
    body: SingleChildScrollView(
      child: _stack([
        _wrap([
          if (stage > 1 && onBack != null)
            _button(context.words.back, onBack, ButtonVariant.text),
          Text(context.words.stageProgress(stage, 5)),
        ]),
        _heading(context, title),
        child,
      ], gap: GlowSpace.s16),
    ),
  );
}

class GlowNavBar extends StatelessWidget {
  const GlowNavBar({
    super.key,
    required this.index,
    required this.vaultLocked,
    required this.onSelect,
  });
  final int index;
  final bool vaultLocked;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => _Destinations(index, vaultLocked, onSelect, false);
}

class GlowRail extends StatelessWidget {
  const GlowRail({
    super.key,
    required this.index,
    required this.vaultLocked,
    required this.onSelect,
  });
  final int index;
  final bool vaultLocked;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => _Destinations(index, vaultLocked, onSelect, true);
}

class _Destinations extends StatelessWidget {
  const _Destinations(this.index, this.locked, this.select, this.rail);
  final int index;
  final bool locked, rail;
  final ValueChanged<int> select;
  @override
  Widget build(BuildContext c) {
    final l = c.words;
    final labels = [l.today, l.routine, l.vault, l.reports, l.more];
    final icons = [
      GlowGlyph.today,
      GlowGlyph.routine,
      locked ? GlowGlyph.lock : GlowGlyph.unlocked,
      GlowGlyph.reports,
      GlowGlyph.more,
    ];
    final style = c.type[TypeRole.label];
    Widget tab(int i, bool show) {
      final active = i == index;
      final label = i == 2 ? (locked ? l.locked : l.unlocked) : labels[i];
      final ink = active ? c.ink.onAccentContainer : c.ink.text2;
      return Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: ControlTarget(
          label: label,
          tap: () => select(i),
          selected: active,
          fill: Colors.transparent,
          ink: ink,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: c.motion.duration(160),
                curve: Curves.easeOutCubic,
                decoration: ShapeDecoration(
                  color: active ? c.ink.accentContainer : Colors.transparent,
                  shape: const StadiumBorder(),
                ),
                padding: EdgeInsets.symmetric(
                  vertical: GlowSpace.s4,
                  horizontal: active ? GlowSpace.s16 : GlowSpace.s12,
                ),
                child: IconTheme(
                  data: IconThemeData(color: ink),
                  child: GlowIcon(glyph: icons[i], selected: active),
                ),
              ),
              if (show)
                Text(
                  labels[i],
                  textAlign: TextAlign.center,
                  style: style.copyWith(
                    color: ink,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    if (rail)
      return ColoredBox(
        color: c.ink.surface,
        child: SizedBox(
          width: GlowSize.target * 2,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(GlowSpace.s8),
            child: _stack([for (int i = 0; i < 5; i++) tab(i, true)]),
          ),
        ),
      );
    return ColoredBox(
      color: c.ink.surface,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: GlowSize.nav),
        child: LayoutBuilder(
          builder: (c, box) {
            final w = (box.maxWidth - 4 * GlowSize.gap) / 5;
            final show =
                w >= GlowSize.target && labels.every((label) => _width(c, label, style) <= w);
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: GlowSpace.s4),
              child: _stack([
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: GlowSize.gap,
                  runSpacing: GlowSize.gap,
                  children: [
                    for (int i = 0; i < 5; i++)
                      SizedBox(width: math.max(GlowSize.target, w), child: tab(i, show)),
                  ],
                ),
                if (!show)
                  ExcludeSemantics(
                    child: Text(labels[index], style: style, textAlign: TextAlign.center),
                  ),
              ], gap: 0),
            );
          },
        ),
      ),
    );
  }
}
