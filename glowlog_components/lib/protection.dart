import 'package:material_ui/material_ui.dart';

import 'controls.dart';
import 'foundation.dart';

// The coordinator issues one immutable identity per lease, and never reopens a revoked lease.
enum SurfacePurpose { credentials, media }

abstract interface class SecureLease implements Listenable {
  SurfacePurpose get purpose;
  bool get windowReady;
  bool get revoked;
  bool get acceptsCurrentSession;
}

class SecureSurface extends StatelessWidget {
  const SecureSurface({
    super.key,
    required this.lease,
    required this.builder,
    required this.fallback,
  });
  final SecureLease lease;
  static SecureLease? current(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WindowScope>()?.lease;
  final WidgetBuilder builder;
  final Widget fallback;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: lease,
    builder: (context, _) {
      if (lease.revoked ||
          !lease.windowReady ||
          (lease.purpose == SurfacePurpose.media && !lease.acceptsCurrentSession)) {
        return fallback;
      }
      return _WindowScope(
        lease: lease,
        key: ObjectKey(lease),
        child: Builder(builder: builder),
      );
    },
  );
}

class PhotoStageScaffold extends StatelessWidget {
  const PhotoStageScaffold({
    super.key,
    required this.topBand,
    required this.child,
    required this.bottomBand,
    this.inset = false,
  });
  final Widget topBand, child, bottomBand;
  final bool inset;
  @override
  Widget build(BuildContext context) {
    final lease = SecureSurface.current(context);
    if (lease == null ||
        lease.purpose != SurfacePurpose.media ||
        !lease.acceptsCurrentSession ||
        lease.revoked ||
        !lease.windowReady)
      return const ColoredBox(color: GlowStage.stage);
    final bands = IconTheme(
      data: const IconThemeData(color: GlowStage.onStage, size: GlowSize.icon),
      child: DefaultTextStyle(
        style: context.type[TypeRole.body].copyWith(color: GlowStage.onStage),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            topBand,
            Expanded(child: child),
            bottomBand,
          ],
        ),
      ),
    );
    return ColoredBox(
      color: GlowStage.stage,
      child: Theme(
        data: GlowTheme.stage,
        child: inset ? bands : SafeArea(child: bands),
      ),
    );
  }
}

// Bind each instance to one period. The owner locks before replacing the key.
enum ReportSection { progress, details }

typedef PeriodKey = DateTime;

class ReportDisclosure extends StatelessWidget {
  const ReportDisclosure({
    super.key,
    required this.section,
    required this.period,
    required this.expanded,
    required this.onLock,
    required this.onChanged,
    required this.builder,
  });
  final ReportSection section;
  final PeriodKey period;
  final bool expanded;
  final VoidCallback onLock;
  final ValueChanged<bool> onChanged;
  final WidgetBuilder builder;
  @override
  Widget build(BuildContext context) {
    final label = ReportTitles.of(context).label(section);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: expanded,
          child: GlowButton(
            variant: ButtonVariant.secondary,
            label: label,
            icon: expanded ? GlowGlyph.chevronUp : GlowGlyph.chevronDown,
            onPressed: () {
              if (expanded && section == ReportSection.progress) onLock();
              onChanged(!expanded);
            },
          ),
        ),
        if (expanded) Builder(key: ValueKey((period, section)), builder: builder),
      ],
    );
  }
}

class ReportTitles extends InheritedWidget {
  const ReportTitles({super.key, required super.child, required this.label});
  final String Function(ReportSection) label;
  static ReportTitles of(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<ReportTitles>()!;
  @override
  bool updateShouldNotify(ReportTitles oldWidget) => true;
}

class _WindowScope extends InheritedWidget {
  const _WindowScope({required super.key, required this.lease, required super.child});
  final SecureLease lease;
  @override
  bool updateShouldNotify(_WindowScope old) => old.lease != lease;
}
