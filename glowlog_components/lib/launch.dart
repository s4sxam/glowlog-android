// Product v1.1 only. Keep this entry point out of private beta imports.
import 'package:material_ui/material_ui.dart';

import 'design_system.dart';

class EvidenceView {
  const EvidenceView({
    required this.label,
    required this.quality,
    required this.before,
    required this.tracking,
    required this.rules,
    required this.caveats,
    this.safety,
  });
  final String label, quality, before, tracking, rules;
  final List<String> caveats;
  final WidgetBuilder? safety;
}

class EvidenceBlock extends StatelessWidget {
  const EvidenceBlock({super.key, required this.evidence, required this.onMethod});
  final EvidenceView evidence;
  final VoidCallback onMethod;

  @override
  Widget build(BuildContext c) {
    if (evidence.safety != null) return Builder(builder: evidence.safety!);
    final l = ComponentStrings.of(c);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: GlowSize.gap,
      children: [
        Semantics(header: true, child: Text(evidence.label, style: c.type[TypeRole.headline])),
        Text(evidence.quality),
        Text(evidence.before, style: c.type.tabular(TypeRole.body)),
        Text(evidence.tracking, style: c.type.tabular(TypeRole.body)),
        for (final line in evidence.caveats) Text(line),
        Text(l.safetyEvidence),
        Text(evidence.rules),
        GlowButton(variant: ButtonVariant.text, label: l.method, onPressed: onMethod),
        Disclaimer(text: l.safetyDisclaimer, placement: DisclaimerUse.verdict),
      ],
    );
  }
}

class BadgeView {
  const BadgeView(
    this.title,
    this.progressOrDate, {
    this.earned = false,
    this.glyph = GlowGlyph.badge,
  });
  final String title, progressOrDate;
  final bool earned;
  final GlowGlyph glyph;
}

class BadgeMedallion extends StatelessWidget {
  const BadgeMedallion({super.key, required this.badge, this.newlyEarned = false});
  final BadgeView badge;
  final bool newlyEarned;

  @override
  Widget build(BuildContext c) {
    final active = badge.earned && newlyEarned && c.motion.ceremonies;
    return Semantics(
      container: true,
      liveRegion: active,
      label: [badge.title, badge.progressOrDate].join(', '),
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: active ? 0 : 1, end: 1),
              duration: active ? c.motion.ceremonyM : Duration.zero,
              curve: GlowMotion.cCeremony,
              builder: (c, t, child) => Container(
                padding: const EdgeInsets.all(GlowSpace.s16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: badge.earned
                      ? Color.lerp(c.ink.bg, c.ink.accentContainer, t)
                      : c.ink.bg,
                  border: Border.all(color: badge.earned ? c.ink.accent : c.ink.outlineStrong),
                ),
                child: child,
              ),
              child: GlowIcon(glyph: badge.glyph, selected: badge.earned),
            ),
            Text(badge.title, style: c.type[TypeRole.titleSmall], textAlign: TextAlign.center),
            Text(badge.progressOrDate, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
