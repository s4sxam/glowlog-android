import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:glowlog_components/design_system.dart';
import 'package:glowlog_components/launch.dart';

import 'harness.dart';

void main() {
  for (final (width, scale, rtl) in [
    (360.0, 1.0, false),
    (288.0, 2.0, true),
    (840.0, 1.5, false),
  ]) {
    testWidgets('100 components at $width dp, scale $scale, RTL $rtl', (t) async {
      await t.binding.setSurfaceSize(const Size(900, 720));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final lease = Grant();
      final input = TextEditingController();
      final focus = FocusNode();
      addTearDown(input.dispose);
      addTearDown(focus.dispose);
      addTearDown(lease.dispose);
      const caption = Text('Read more');
      const action = ActionSpec('Action', noop);
      const button = GlowButton(variant: ButtonVariant.primary, label: 'Save', onPressed: noop);
      const clock = TimeOfDay(hour: 7, minute: 30);
      final date = days.first.date;
      final direction = rtl ? TextDirection.rtl : TextDirection.ltr;
      final colors = rtl ? GlowColors.dark : GlowColors.light;
      Widget paint(CustomPainter p) => CustomPaint(size: const Size(240, 160), painter: p);
      const choice = Choice(1, 'First');
      const checks = [
        GuideCheck('Light', CheckResult.pass),
        GuideCheck('Pose', CheckResult.adjust),
        GuideCheck('Focus', CheckResult.unknown),
      ];
      const ready = CaptureState(CaptureGate.ready, 'Ready');
      const data = [PlotPoint('Mon', 2), PlotPoint('Tue', null), PlotPoint('Wed', 3)];
      final table = TableData(
        ['Date', 'Rating'],
        [
          ['Mon', '2'],
          ['Tue', '—'],
          ['Wed', '3'],
        ],
      );
      final examples = <String, Widget>{
        'GlowIcon': const GlowIcon(glyph: GlowGlyph.plus, label: 'Add'),
        'BrandMark': const BrandMark(use: MarkUse.normal, extent: 48),
        'GlowIllustration': const GlowIllustration(art: Art.quietRoom),
        'AdaptiveScaffold': const AdaptiveScaffold(
          body: caption,
          secondary: caption,
          navigation: caption,
          pinned: button,
        ),
        'OnboardingFrame': const OnboardingFrame(
          stage: 2,
          title: 'Your routine',
          primary: button,
          onBack: noop,
          child: caption,
        ),
        'GlowNavBar': GlowNavBar(index: 1, vaultLocked: true, onSelect: ignore),
        'GlowRail': GlowRail(index: 2, vaultLocked: true, onSelect: ignore),
        'StickyActionBar': const StickyActionBar(primary: button, secondary: button),
        'GlowButton': button,
        'GlowIconButton': const GlowIconButton(
          glyph: GlowGlyph.plus,
          label: 'Add',
          onPressed: noop,
        ),
        'GlowChip': GlowChip(label: 'Mon', selected: true, onChanged: ignore),
        'DayChip': DayChip(day: days.first, selected: true, onPressed: noop),
        'WeekdaySelector': WeekdaySelector(
          days: days,
          selected: {date},
          width: width,
          scaler: TextScaler.linear(scale),
          onToggle: ignore,
        ),
        'GlowSegments': GlowSegments<int>(
          items: const [choice, Choice(2, 'Second')],
          value: 1,
          onChanged: ignore,
        ),
        'GlowSwitch': GlowSwitch(label: 'Reminder', value: true, onChanged: ignore),
        'GlowCheckbox': GlowCheckbox(label: 'Save', checked: false, onChanged: ignore),
        'GlowRadio': GlowRadio<int>(item: choice, selected: 1, onChanged: ignore),
        'RatingControl': RatingControl(
          words: const ['Bad', 'Poor', 'OK', 'Good', 'Great'],
          onChanged: ignore,
        ),
        'QuickRating': QuickRating(
          placement: RatingPlacement.today,
          onRate: ignore,
          onEdit: noop,
        ),
        'GlowStepper': GlowStepper(
          label: 'Minutes',
          value: 15,
          min: 0,
          max: 60,
          onChanged: ignore,
        ),
        'BreakoutStepper': BreakoutStepper(count: 0, onCount: ignore, onBegin: noop),
        'GlowField': GlowField(label: 'Label', controller: input, focusNode: focus, limit: 35),
        'PickerRow': PickerRow<TimeOfDay>(
          label: 'Time',
          value: clock,
          display: '7:30',
          kind: PickerKind.time,
          onPicked: ignore,
        ),
        'GlowCard': const GlowCard(kind: CardKind.hero, child: caption),
        'GlowRow': const GlowRow(title: 'Time', detail: '7:30', onTap: noop),
        'SettingsGroup': const SettingsGroup(title: 'More', rows: [caption]),
        'StepCard': const StepCard(
          step: StepView(
            title: 'Wash',
            order: 1,
            total: 2,
            icon: GlowGlyph.drop,
            type: 'Cleanse',
          ),
          onEdit: noop,
          actions: StepActions(down: noop, delete: noop),
        ),
        'RoutineRow': RoutineRow(
          routine: const RoutineSummary(
            name: 'Routine',
            time: '7:30',
            schedule: 'Every day',
            enabled: true,
          ),
          onEdit: noop,
          onReminder: ignore,
          onMenu: noop,
        ),
        'RoutineTimeRow': RoutineTimeRow(
          label: 'Morning',
          time: clock,
          enabled: true,
          onTime: ignore,
          onEnabled: ignore,
        ),
        'GlowAccordion': GlowAccordion(
          title: 'Details',
          expanded: true,
          onChanged: ignore,
          child: caption,
        ),
        'ProductEventRow': ProductEventRow(
          event: ProductEventView(date, 'First use'),
          onTap: noop,
        ),
        'GlowSheet': const GlowSheet(title: 'Title', actions: [button], child: caption),
        'DirtyExitSheet': const DirtyExitSheet(onSave: noop, onDiscard: noop, onStay: noop),
        'GlowDialog': const GlowDialog(
          title: 'Title',
          impact: 'Impact',
          confirm: action,
          cancel: action,
        ),
        'WipeImpactDialog': const WipeImpactDialog(
          scope: WipeScope.photos,
          impact: 'Two items',
          confirmationWord: 'WIPE',
          onConfirm: noop,
          onCancel: noop,
        ),
        'GlowSnackbar': const GlowSnackbar(text: 'Saved', action: action),
        'GlowBanner': const GlowBanner(kind: BannerKind.info, text: 'Saved', action: action),
        'Disclaimer': const Disclaimer(text: 'Information', placement: DisclaimerUse.report),
        'EmptyState': const EmptyState(headline: 'Start', body: 'Read', primary: action),
        'SafeReadError': const SafeReadError(failure: Failure.unavailable, onRetry: noop),
        'DelayedPlaceholder': const DelayedPlaceholder(
          elapsed: Duration(seconds: 1),
          status: 'Loading',
          kind: PlaceholderKind.normal,
        ),
        'OperationProgress': const OperationProgress(
          label: 'Saving',
          completed: 1,
          total: 3,
          onCancel: noop,
        ),
        'SafetyAction': const SafetyAction(onPressed: noop),
        'RedFlagChecklist': RedFlagChecklist(
          selected: const {FlagId.eye},
          onToggle: ignore,
          onNone: noop,
          onDialer: noop,
        ),
        'PauseBanner': const PauseBanner(
          pause: PauseView('Paused'),
          onEnd: noop,
          onExtend: noop,
        ),
        'DayArc': DayArc(nodes: nodes, localMinute: 610, onOpen: ignore, onCluster: ignore),
        'DayArcPainter': paint(
          DayArcPainter(
            layout: ArcLayout(
              plot: const Rect.fromLTWH(24, 20, 195, 92),
              marker: const Offset(62, 45),
              glyph: Path()..addOval(const Rect.fromLTWH(-4, -4, 8, 8)),
              sun: true,
              direction: direction,
            ),
            direction: direction,
            colors: colors,
          ),
        ),
        'RoutineNodeButton': RoutineNodeButton(members: [nodes.first], onPressed: noop),
        'DayLine': DayLine(nodes: nodes, localMinute: 610, onOpen: ignore),
        'ScheduleSheet': ScheduleSheet(nodes: nodes, onOpen: ignore),
        'RoutineHero': const RoutineHero(
          card: TodayCardView('Morning', '1 of 2'),
          primary: action,
        ),
        'StreakRow': const StreakRow(earned: 4, freezeAvailable: true, onHistory: noop),
        'ProgressSegments': const ProgressSegments(
          states: [StepStatus.done, StepStatus.current],
          current: 1,
          label: 'Second step',
        ),
        'TimerRing': const TimerRing(
          state: TimerView(TimerPhase.idle, 60000),
          onStart: noop,
          onPause: noop,
          onAdd30: noop,
          onReset: noop,
        ),
        'TimerRingPainter': paint(TimerRingPainter(progress: 0.25, colors: colors)),
        'CompletionBloom': const CompletionBloom(
          receipt: CompletionView(summary: 'Complete', eligible: 2, done: 2, earned: 1),
        ),
        'DecorativeArc': const DecorativeArc(moment: ArcMoment.ready),
        'SecureSurface': SecureSurface(
          lease: lease,
          builder: (_) => caption,
          fallback: const SizedBox(),
        ),
        'PrivacyCover': const PrivacyCover(visible: true, child: caption),
        'PinPad': PinPad(
          length: 0,
          state: const PinState(PinPhase.idle),
          onSubmit: ignore,
          showBiometric: true,
          onBiometric: noop,
        ),
        'PassphraseField': PassphraseField(
          draft: SecretDraft(),
          onSubmit: ignore,
          creating: true,
        ),
        'LockoutCountdown': const LockoutCountdown(
          remaining: Duration(seconds: 20),
          method: 'PIN',
          onAlternative: noop,
        ),
        'RecoveryCodeGrid': RecoveryCodeGrid(
          groups: CodeGroups((_) => 'ABCD'),
          revealed: true,
          onToggleReveal: noop,
        ),
        'RecoveryEntry': RecoveryEntry(
          mode: RecoveryMode.confirm,
          indices: const [2, 5],
          onSubmit: ignore,
          onShowAgain: noop,
        ),
        'PhotoStageScaffold': const PhotoStageScaffold(
          topBand: caption,
          bottomBand: button,
          child: caption,
        ),
        'PhotoTile': const PhotoTile(state: TileState.unreadable, onOpen: noop),
        'QualityPill': const QualityPill(quality: PhotoQuality.okay, reason: 'Light'),
        'AngleSetSheet': AngleSetSheet(
          selected: const {Angle.front},
          onChanged: ignore,
          onStart: noop,
        ),
        'GuideOvalPainter': paint(
          const GuideOvalPainter(checks: checks, angle: Angle.front, ghostOpacity: 0.3),
        ),
        'CheckStrip': const CheckStrip(checks: checks, summary: 'Check pose', onDetails: noop),
        'CameraHint': const CameraHint(state: ready),
        'GhostControl': GhostControl(
          visible: true,
          opacity: 0.3,
          onVisible: ignore,
          onOpacity: ignore,
        ),
        'CameraOptionsSheet': const CameraOptionsSheet(
          ghost: caption,
          onAngles: noop,
          onImport: noop,
        ),
        'Shutter': const Shutter(state: ready, onCapture: noop),
        'QualityBreakdown': const QualityBreakdown(
          result: ReviewQuality(PhotoQuality.okay, Grade.good, Grade.okay, Grade.good, 'Pose'),
        ),
        'CaptureCompareBand': const CaptureCompareBand(
          eligible: true,
          onCapture: noop,
          onCompare: noop,
        ),
        'CompareDivider': CompareDivider(
          pair: Pair(lease),
          earlierFraction: 0.45,
          mode: CompareMode.split,
          direction: direction,
          onChanged: ignore,
        ),
        'CompareControls': CompareControls(
          earlierFraction: 0.45,
          onChanged: ignore,
          onMode: ignore,
          viewport: const ViewportActions(
            mode: CompareMode.split,
            originals: [action],
            zoom: [action],
            pan: [action],
          ),
        ),
        'PairPickerSheet': PairPickerSheet(
          candidates: const [
            PhotoChoice(
              id: '2',
              angle: Angle.front,
              dateTimeLabel: 'Monday',
              quality: PhotoQuality.good,
              eligible: true,
            ),
          ],
          current: '1',
          onSelect: ignore,
        ),
        'PhotoInfoSheet': PhotoInfoSheet(
          photo: PhotoSummary(date, Angle.front, PhotoQuality.good),
          events: const [],
          onEditNote: noop,
        ),
        'ExportWarning': const ExportWarning(
          kind: ExportKind.single,
          onCancel: noop,
          onSaveTo: noop,
        ),
        'PeriodHeader': const PeriodHeader(
          period: PeriodView('This week'),
          onHistory: noop,
          onPrevious: noop,
        ),
        'ReportDisclosure': ReportDisclosure(
          section: ReportSection.details,
          period: date,
          expanded: true,
          onLock: noop,
          onChanged: ignore,
          builder: (_) => caption,
        ),
        'ChartCard': ChartCard(
          title: 'Rating',
          summary: 'Two ratings',
          plot: caption,
          table: table,
        ),
        'RatingLine': const RatingLine(points: data, seriesLabel: 'Rating'),
        'BreakoutBars': const BreakoutBars(counts: data, coverage: 'Two days'),
        'ActivityBars': const ActivityBars(
          days: [ActivityPoint('Mon', 2, 0), ActivityPoint('Tue', null, null)],
        ),
        'ConsistencyRing': const ConsistencyRing(done: 11, eligible: 13, excused: 1),
        'ConsistencyRingPainter': paint(ConsistencyRingPainter(progress: 0.85, colors: colors)),
        'DailyActivity': DailyActivity(days: days, onEdit: ignore),
        'TrendSummary': const TrendSummary(trend: TrendView(TrendKind.stable, '3.4', '3.5')),
        'WeeklyPhotosPanel': const WeeklyPhotosPanel(
          state: ReportPhotoState.locked(),
          onUnlock: noop,
          onLock: noop,
        ),
        'EvidenceBlock': const EvidenceBlock(
          evidence: EvidenceView(
            label: 'Summary',
            quality: 'Coverage',
            before: 'Previous',
            tracking: 'Now',
            rules: 'Method',
            caveats: ['Limited data'],
          ),
          onMethod: noop,
        ),
        'BadgeMedallion': const BadgeMedallion(badge: BadgeView('First week', '2 of 7')),
        'AdaptiveContent': AdaptiveContent(builder: (_, size) => Text(size.name)),
        'StepIconPicker': StepIconPicker(
          selected: GlowGlyph.drop,
          tone: Tone.dawn,
          onGlyph: ignore,
          onTone: ignore,
        ),
        'GlowSlider': GlowSlider(
          value: 20,
          min: 0,
          max: 100,
          label: 'Level',
          valueText: '20%',
          onChanged: ignore,
        ),
        'ImportDetailsSheet': ImportDetailsSheet(
          position: 1,
          total: 2,
          date: date,
          onAngle: ignore,
          onDate: ignore,
        ),
        'PhotoNoteSheet': PhotoNoteSheet(controller: input, dirty: false, onDiscard: noop),
        'ChartTable': ChartTable(data: table, caption: 'Weekly ratings'),
      };
      expect(examples, hasLength(100));
      const bounded = {
        'AdaptiveScaffold',
        'OnboardingFrame',
        'GlowRail',
        'PhotoStageScaffold',
        'CompareDivider',
        'PrivacyCover',
      };
      for (final item in examples.entries) {
        final widget = KeyedSubtree(key: ValueKey(item.key), child: item.value);
        await t.pumpWidget(
          harness(
            widget,
            width: width,
            scale: scale,
            rtl: rtl,
            dark: rtl,
            lease: lease,
            scroll: !bounded.contains(item.key),
          ),
        );
        expect(t.takeException(), isNull, reason: item.key);
        expect(find.byKey(ValueKey(item.key)), findsOneWidget);
      }
      await t.pumpWidget(const SizedBox());
    });
  }
}
