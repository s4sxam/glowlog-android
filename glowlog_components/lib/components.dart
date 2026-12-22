import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show ValueListenable, listEquals;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart' as fl;

import 'foundation.dart';
import 'controls.dart';
import 'math.dart';
import 'protection.dart';
import 'compare.dart';
import 'l10n/component_strings.dart';

part 'structure.dart';
part 'choices.dart';
part 'rows.dart';
part 'feedback.dart';
part 'schedule.dart';
part 'session.dart';
part 'credentials.dart';
part 'photos.dart';
part 'camera.dart';
part 'reports.dart';
part 'charts.dart';

extension _Words on BuildContext {
  ComponentStrings get words => ComponentStrings.of(this);
  String number(int n) => ControlBindings.of(this).number(n);
  String timeOfDay(TimeOfDay time) => MaterialLocalizations.of(this)
      .formatTimeOfDay(time, alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(this));
  String dateOfDay(LocalDate date) => MaterialLocalizations.of(this).formatMediumDate(date);
  bool get mediaReady {
    final l = SecureSurface.current(this);
    return l != null &&
        l.purpose == SurfacePurpose.media &&
        !l.revoked &&
        l.windowReady &&
        l.acceptsCurrentSession;
  }

  bool get protected {
    final l = SecureSurface.current(this);
    return l != null &&
        !l.revoked &&
        l.windowReady &&
        (l.purpose == SurfacePurpose.credentials || l.acceptsCurrentSession);
  }
}

typedef LocalDate = DateTime;
typedef PhotoId = String;

class ActionSpec {
  const ActionSpec(this.label, this.onPressed, {this.icon, this.busy = false, this.reason});
  final String label;
  final VoidCallback? onPressed;
  final GlowGlyph? icon;
  final bool busy;
  final String? reason;
  Widget build([ButtonVariant variant = ButtonVariant.secondary]) => _stack([
    GlowButton(
      variant: variant,
      label: label,
      icon: icon,
      loading: busy,
      onPressed: busy ? null : onPressed,
    ),
    if (reason != null) Text(reason!),
  ]);
}

Widget _stack(List<Widget> children, {double gap = GlowSize.gap}) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: gap,
  children: children,
);
Widget _wrap(List<Widget> children) => Wrap(
  spacing: GlowSize.gap,
  runSpacing: GlowSize.gap,
  crossAxisAlignment: WrapCrossAlignment.center,
  children: children,
);
Widget _heading(BuildContext c, String text) =>
    Semantics(header: true, child: Text(text, style: c.type[TypeRole.title]));
Widget _button(
  String label,
  VoidCallback? callback, [
  ButtonVariant variant = ButtonVariant.secondary,
]) => GlowButton(variant: variant, label: label, onPressed: callback);
double _width(BuildContext c, String label, TextStyle style, {TextScaler? scaler}) {
  final painter = TextPainter(
    text: TextSpan(
      text: label,
      style: DefaultTextStyle.of(c).style
          .merge(style)
          .copyWith(fontWeight: MediaQuery.boldTextOf(c) ? FontWeight.bold : style.fontWeight),
    ),
    locale: Localizations.localeOf(c),
    textScaler: scaler ?? MediaQuery.textScalerOf(c),
    textDirection: Directionality.of(c),
  )..layout();
  final width = painter.width.ceilToDouble();
  painter.dispose();
  return width;
}

// The caller owns the command. Dismissing a ceremony never consumes the tap.
class _Once extends StatefulWidget {
  const _Once(this.duration, this.builder, {this.enabled = true});
  final Duration duration;
  final bool enabled;
  final Widget Function(double) builder;
  @override
  State<_Once> createState() => _OnceState();
}

class _OnceState extends State<_Once> with SingleTickerProviderStateMixin {
  AnimationController? animation;
  @override
  void initState() {
    super.initState();
    if (widget.enabled && widget.duration > Duration.zero) {
      animation = AnimationController(vsync: this, duration: widget.duration)..forward();
    }
  }

  @override
  void didUpdateWidget(_Once old) {
    super.didUpdateWidget(old);
    if (!widget.enabled || widget.duration == Duration.zero) animation?.value = 1;
  }

  @override
  void dispose() {
    animation?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = animation;
    if (a == null) return widget.builder(1);
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        if (a.isAnimating) a.value = 1;
      },
      child: RepaintBoundary(
        child: AnimatedBuilder(animation: a, builder: (_, _) => widget.builder(a.value)),
      ),
    );
  }
}
