import 'package:material_ui/material_ui.dart';
import 'package:glowlog_components/design_system.dart';

void noop() {}
void ignore<T>(T value) {}

class Grant extends ChangeNotifier implements SecureLease {
  Grant([this.purpose = SurfacePurpose.media]);
  @override
  final SurfacePurpose purpose;
  @override
  bool revoked = false;
  @override
  bool windowReady = true;
  @override
  bool acceptsCurrentSession = true;
  void revoke() {
    revoked = true;
    notifyListeners();
  }

  void refresh() {
    notifyListeners();
  }
}

Widget harness(
  Widget child, {
  Grant? lease,
  double width = 360,
  double scale = 1,
  bool rtl = false,
  bool dark = false,
  bool motion = false,
  bool scroll = true,
}) {
  Widget content = child;
  if (scroll) content = SingleChildScrollView(child: content);
  if (lease != null) {
    final built = content;
    content = SecureSurface(
      lease: lease,
      fallback: const Text('closed'),
      builder: (_) => built,
    );
  }
  return MaterialApp(
    theme: dark ? GlowTheme.dark : GlowTheme.light,
    themeAnimationDuration: Duration.zero,
    localizationsDelegates: ComponentStrings.localizationsDelegates,
    supportedLocales: ComponentStrings.supportedLocales,
    builder: (c, n) => MotionScope(
      motion: GlowMotion(reduce: !motion, ceremoniesEnabled: true),
      child: ControlBindings(
        draw: (g, color, selected) => ColoredBox(key: ValueKey(g), color: color),
        pending: (_) => 'Saving…',
        ratingLabel: (n, s) => 'Rating $n $s',
        question: 'How does your skin feel today?',
        number: (n) => n.toString(),
        counter: (n, max) => '$n of $max',
        increase: (s) => 'Increase $s',
        decrease: (s) => 'Decrease $s',
        safety: 'My skin feels irritated',
        shortSafety: 'Irritated?',
        stateWord: (v) => v ? 'On' : 'Off',
        none: 'None',
        beginCount: 'Count them',
        breakouts: 'Breakouts',
        child: ReportTitles(label: (s) => s.name, child: n!),
      ),
    ),
    home: Builder(
      builder: (c) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: SizedBox(width: width, child: content),
            ),
          ),
        ),
      ),
    ),
  );
}

class Pair implements PhotoPair {
  Pair(this.lease);
  @override
  final SecureLease lease;
  @override
  String get earlierLabel => 'Start date';
  @override
  String get laterLabel => 'End date';
  @override
  String get dividerLabel => 'Earlier fraction';
  @override
  String fractionLabel(double f) => '$f';
  @override
  Widget earlier(BuildContext context) => const ColoredBox(color: GlowStage.stage);
  @override
  Widget later(BuildContext context) => const ColoredBox(color: GlowStage.onStage);
}

final days = List.generate(
  7,
  (i) => DayItem(
    DateTime(2026, 12, 7 + i),
    ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][i],
    'Date $i',
    enabled: i < 5,
  ),
);
final nodes = [
  const RoutineNode(
    id: 'morning',
    minute: 450,
    order: 0,
    name: 'Morning',
    status: RoutineStatus.inProgress,
    statusLabel: 'In progress',
    actionLabel: 'Continue',
    tone: Tone.dawn,
  ),
  const RoutineNode(
    id: 'night',
    minute: 1320,
    order: 1,
    name: 'Night',
    status: RoutineStatus.pending,
    statusLabel: '10 PM',
    actionLabel: 'Start',
    tone: Tone.dusk,
  ),
];
