part of 'main.dart';

Widget drawGlyph(GlowGlyph g, Color color, bool selected) {
  if (_LineGlyph.supports.contains(g))
    return CustomPaint(size: const Size.square(24), painter: _LineGlyph(g, color, selected));
  final icon = switch (g) {
    GlowGlyph.check => Icons.check_rounded,
    GlowGlyph.lock => Icons.lock_outline_rounded,
    GlowGlyph.sun => Icons.wb_sunny_outlined,
    GlowGlyph.clock => Icons.schedule_rounded,
    GlowGlyph.warning => Icons.warning_amber_rounded,
    GlowGlyph.minus => Icons.remove_rounded,
    GlowGlyph.plus => Icons.add_rounded,
    GlowGlyph.safety => Icons.health_and_safety_outlined,
    GlowGlyph.forward => Icons.chevron_right_rounded,
    GlowGlyph.chevronUp => Icons.keyboard_arrow_up_rounded,
    GlowGlyph.chevronDown => Icons.keyboard_arrow_down_rounded,
    GlowGlyph.today => selected ? Icons.wb_twilight_rounded : Icons.wb_twilight_outlined,
    GlowGlyph.routine => Icons.checklist_rounded,
    GlowGlyph.unlocked => Icons.lock_open_rounded,
    GlowGlyph.reports => Icons.insights_rounded,
    GlowGlyph.more => Icons.more_horiz_rounded,
    GlowGlyph.moon => Icons.dark_mode_outlined,
    GlowGlyph.drop => Icons.water_drop_outlined,
    GlowGlyph.droplets => Icons.bubble_chart_outlined,
    GlowGlyph.jar => Icons.takeout_dining_outlined,
    GlowGlyph.tube => Icons.sanitizer_outlined,
    GlowGlyph.dropper => Icons.colorize_rounded,
    GlowGlyph.leaf => Icons.eco_outlined,
    GlowGlyph.flask => Icons.science_outlined,
    GlowGlyph.sprayBottle => Icons.sanitizer_outlined,
    GlowGlyph.sponge => Icons.bubble_chart_rounded,
    GlowGlyph.towel => Icons.dry_cleaning_outlined,
    GlowGlyph.timer => Icons.timer_outlined,
    GlowGlyph.shield => Icons.shield_outlined,
    GlowGlyph.heart => Icons.favorite_border_rounded,
    GlowGlyph.wave => Icons.waves_rounded,
    GlowGlyph.cloud => Icons.cloud_outlined,
    GlowGlyph.snowflake => Icons.ac_unit_rounded,
    GlowGlyph.hand => Icons.back_hand_outlined,
    GlowGlyph.cottonPad => Icons.blur_circular_rounded,
    GlowGlyph.brush => Icons.brush_outlined,
    GlowGlyph.circle => Icons.circle_outlined,
    GlowGlyph.dotGrid => Icons.apps_rounded,
    GlowGlyph.pause => Icons.pause_rounded,
    GlowGlyph.partial => Icons.contrast_rounded,
    GlowGlyph.skipped => Icons.remove_done_rounded,
    GlowGlyph.backspace => Icons.backspace_outlined,
    GlowGlyph.fingerprint => Icons.fingerprint_rounded,
    GlowGlyph.info => Icons.info_outline_rounded,
    GlowGlyph.menu => Icons.more_vert_rounded,
    GlowGlyph.badge => Icons.verified_outlined,
  };
  return Icon(icon, color: color, size: 24);
}

class _LineGlyph extends CustomPainter {
  const _LineGlyph(this.glyph, this.color, this.selected);
  final GlowGlyph glyph;
  final Color color;
  final bool selected;
  static const supports = {
    GlowGlyph.safety,
    GlowGlyph.lock,
    GlowGlyph.unlocked,
    GlowGlyph.today,
    GlowGlyph.routine,
    GlowGlyph.reports,
    GlowGlyph.more,
    GlowGlyph.jar,
    GlowGlyph.tube,
    GlowGlyph.droplets,
    GlowGlyph.cottonPad,
    GlowGlyph.sprayBottle,
    GlowGlyph.towel,
    GlowGlyph.sponge,
    GlowGlyph.dropper,
  };
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    final line = Paint()
      ..color = color
      ..strokeWidth = selected ? 2.1 : 1.75
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final solid = Paint()..color = color;
    void stroke(double x, double y, double dx, double dy) =>
        canvas.drawLine(Offset(x, y), Offset(dx, dy), line);
    void circle(double x, double y, double r, {bool fill = false}) =>
        canvas.drawCircle(Offset(x, y), r, fill ? solid : line);
    void box(double x, double y, double w, double h, double r) => canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
      line,
    );
    switch (glyph) {
      case GlowGlyph.today:
        stroke(2, 17, 22, 17);
        stroke(6, 21, 18, 21);
        canvas.drawPath(
          Path()
            ..moveTo(6, 17)
            ..cubicTo(6, 9, 18, 9, 18, 17),
          selected ? solid : line,
        );
        for (int i = 0; i < 5; i++) {
          final angle = math.pi * (i / 4 + 1);
          const p = Offset(12, 15);
          canvas.drawLine(
            p + Offset.fromDirection(angle, 8.6),
            p + Offset.fromDirection(angle, 10.5),
            line,
          );
        }
      case GlowGlyph.routine:
        for (final y in [7.0, 16.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(2.5, y)
              ..relativeLineTo(2, 2)
              ..relativeLineTo(4, -4),
            line,
          );
          stroke(12, y, 21, y);
        }
      case GlowGlyph.reports:
        stroke(3, 20.5, 21, 20.5);
        for (final (x, y) in [(6.0, 12.0), (12.0, 5.0), (18.0, 9.0)]) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTRB(x - 1.6, y, x + 1.6, 17),
              const Radius.circular(1.2),
            ),
            selected ? solid : line,
          );
        }
      case GlowGlyph.more:
        for (int i = 0; i < 3; i++) {
          circle(5 + i * 7, 12, selected ? 2.2 : 1.8, fill: true);
        }
      case GlowGlyph.lock || GlowGlyph.unlocked || GlowGlyph.safety:
        final shield = Path()
          ..moveTo(12, 2)
          ..lineTo(20, 5.4)
          ..lineTo(20, 11)
          ..quadraticBezierTo(20, 17.8, 12, 22)
          ..quadraticBezierTo(4, 17.8, 4, 11)
          ..lineTo(4, 5.4)
          ..close();
        canvas.drawPath(shield, line);
        if (glyph == GlowGlyph.safety) {
          stroke(12, 8.5, 12, 15.5);
          stroke(8.5, 12, 15.5, 12);
        } else {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(8.3, 10.7, 7.4, 5.5),
              const Radius.circular(1.5),
            ),
            solid,
          );
          canvas.drawPath(
            Path()
              ..moveTo(9.6, 11)
              ..lineTo(9.6, 9.6)
              ..cubicTo(9.6, 6.1, 14.4, 6.1, 14.4, 9.6)
              ..lineTo(14.4, glyph == GlowGlyph.lock ? 11 : 9.6),
            line,
          );
        }
      case GlowGlyph.jar:
        box(3.5, 5, 17, 4.5, 1.5);
        box(4.5, 9.5, 15, 10.5, 2.5);
        stroke(9, 14, 15, 14);
      case GlowGlyph.tube:
        canvas.drawPath(
          Path()
            ..moveTo(4.8, 3)
            ..lineTo(19.2, 3)
            ..lineTo(16.2, 17.5)
            ..lineTo(7.8, 17.5)
            ..close(),
          line,
        );
        box(8, 17.5, 8, 4, 1);
        stroke(6, 6.5, 18, 6.5);
        stroke(10, 11, 14, 11);
      case GlowGlyph.droplets:
        circle(8, 15, 5.5);
        circle(16.5, 7, 4);
        circle(18.5, 16.5, 2.1);
        circle(6.5, 6, 1.5);
      case GlowGlyph.cottonPad:
        circle(12, 12, 9);
        circle(12, 12, 6.2);
      case GlowGlyph.sprayBottle:
        box(6, 9, 12, 12, 2);
        box(9, 5, 6, 4, 1);
        stroke(12, 5, 12, 2);
        stroke(12, 2, 5, 2);
        stroke(9, 14, 15, 14);
      case GlowGlyph.towel:
        box(5, 3, 14, 18, 2);
        stroke(5, 16, 19, 16);
        stroke(5, 18.5, 19, 18.5);
        stroke(2, 6, 5, 6);
        stroke(19, 6, 22, 6);
      case GlowGlyph.sponge:
        canvas.drawPath(
          Path()
            ..moveTo(7, 20)
            ..cubicTo(-2, 14, 7, 1, 15, 4)
            ..cubicTo(25, 6, 22, 22, 7, 20)
            ..close(),
          line,
        );
        for (final p in [const Offset(9, 13), const Offset(15, 9), const Offset(14, 16)]) {
          canvas.drawCircle(p, 1, solid);
        }
      case GlowGlyph.dropper:
        canvas.translate(12, 12);
        canvas.rotate(math.pi / 4);
        box(-2.5, -11, 5, 6, 2);
        stroke(-4, -5, 4, -5);
        canvas.drawPath(
          Path()
            ..moveTo(-2.5, -5)
            ..lineTo(-2.5, 5)
            ..lineTo(0, 8)
            ..lineTo(2.5, 5)
            ..lineTo(2.5, -5),
          line,
        );
        circle(0, 11, 1, fill: true);
      default:
        break;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LineGlyph old) =>
      old.glyph != glyph || old.color != color || old.selected != selected;
}
