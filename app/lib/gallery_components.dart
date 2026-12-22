part of 'main.dart';

// Development examples adapted from the supplied catalog. Only synthetic leases here.
void _galleryIgnore<T>(T _) {}
void _galleryNoop() {}

class _GalleryLease extends ChangeNotifier implements SecureLease {
  _GalleryLease() : purpose = SurfacePurpose.media;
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

class _GalleryPair implements PhotoPair {
  _GalleryPair(this.lease);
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

final _sampleDays = List.generate(
  7,
  (i) => DayItem(
    DateTime(2026, 12, 7 + i),
    ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][i],
    'Date $i',
    enabled: i < 5,
  ),
);
final _sampleNodes = [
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

Map<String, Widget> _catalog(
  BuildContext c,
  _GalleryLease lease,
  TextEditingController input,
  FocusNode focus,
  double width,
) {
  final days = _sampleDays, nodes = _sampleNodes;
  final rtl = Directionality.of(c) == TextDirection.rtl;
  final scale = MediaQuery.textScalerOf(c).scale(16) / 16;
  const caption = Text('Read more');
  const action = ActionSpec('Action', _galleryNoop);
  const button = GlowButton(
    variant: ButtonVariant.primary,
    label: 'Save',
    onPressed: _galleryNoop,
  );
  const clock = TimeOfDay(hour: 7, minute: 30);
  final date = days.first.date;
  final direction = rtl ? TextDirection.rtl : TextDirection.ltr;
  final colors = c.ink;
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
  return <String, Widget>{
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
      onBack: _galleryNoop,
      child: caption,
    ),
    'GlowNavBar': GlowNavBar(index: 1, vaultLocked: true, onSelect: _galleryIgnore),
    'GlowRail': GlowRail(index: 2, vaultLocked: true, onSelect: _galleryIgnore),
    'StickyActionBar': const StickyActionBar(primary: button, secondary: button),
    'GlowButton': button,
    'GlowIconButton': const GlowIconButton(
      glyph: GlowGlyph.plus,
      label: 'Add',
      onPressed: _galleryNoop,
    ),
    'GlowChip': GlowChip(label: 'Mon', selected: true, onChanged: _galleryIgnore),
    'DayChip': DayChip(day: days.first, selected: true, onPressed: _galleryNoop),
    'WeekdaySelector': WeekdaySelector(
      days: days,
      selected: {date},
      width: width,
      scaler: TextScaler.linear(scale),
      onToggle: _galleryIgnore,
    ),
    'GlowSegments': GlowSegments<int>(
      items: const [choice, Choice(2, 'Second')],
      value: 1,
      onChanged: _galleryIgnore,
    ),
    'GlowSwitch': GlowSwitch(label: 'Reminder', value: true, onChanged: _galleryIgnore),
    'GlowCheckbox': GlowCheckbox(label: 'Save', checked: false, onChanged: _galleryIgnore),
    'GlowRadio': GlowRadio<int>(item: choice, selected: 1, onChanged: _galleryIgnore),
    'RatingControl': RatingControl(
      words: const ['Very rough', 'Rough', 'Okay', 'Good', 'Very good'],
      onChanged: _galleryIgnore,
    ),
    'QuickRating': QuickRating(
      placement: RatingPlacement.today,
      onRate: _galleryIgnore,
      onEdit: _galleryNoop,
    ),
    'GlowStepper': GlowStepper(
      label: 'Minutes',
      value: 15,
      min: 0,
      max: 60,
      onChanged: _galleryIgnore,
    ),
    'BreakoutStepper': BreakoutStepper(
      count: 0,
      onCount: _galleryIgnore,
      onBegin: _galleryNoop,
    ),
    'GlowField': GlowField(label: 'Label', controller: input, focusNode: focus, limit: 35),
    'PickerRow': PickerRow<TimeOfDay>(
      label: 'Time',
      value: clock,
      display: '7:30',
      kind: PickerKind.time,
      onPicked: _galleryIgnore,
    ),
    'GlowCard': const GlowCard(kind: CardKind.hero, child: caption),
    'GlowRow': const GlowRow(title: 'Time', detail: '7:30', onTap: _galleryNoop),
    'SettingsGroup': const SettingsGroup(title: 'More', rows: [caption]),
    'StepCard': const StepCard(
      step: StepView(title: 'Wash', order: 1, total: 2, icon: GlowGlyph.drop, type: 'Cleanse'),
      onEdit: _galleryNoop,
      actions: StepActions(down: _galleryNoop, delete: _galleryNoop),
    ),
    'RoutineRow': RoutineRow(
      routine: const RoutineSummary(
        name: 'Routine',
        time: '7:30',
        schedule: 'Every day',
        enabled: true,
      ),
      onEdit: _galleryNoop,
      onReminder: _galleryIgnore,
      onMenu: _galleryNoop,
    ),
    'RoutineTimeRow': RoutineTimeRow(
      label: 'Morning',
      time: clock,
      enabled: true,
      onTime: _galleryIgnore,
      onEnabled: _galleryIgnore,
    ),
    'GlowAccordion': GlowAccordion(
      title: 'Details',
      expanded: true,
      onChanged: _galleryIgnore,
      child: caption,
    ),
    'ProductEventRow': ProductEventRow(
      event: ProductEventView(date, 'First use'),
      onTap: _galleryNoop,
    ),
    'GlowSheet': const GlowSheet(title: 'Title', actions: [button], child: caption),
    'DirtyExitSheet': const DirtyExitSheet(
      onSave: _galleryNoop,
      onDiscard: _galleryNoop,
      onStay: _galleryNoop,
    ),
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
      onConfirm: _galleryNoop,
      onCancel: _galleryNoop,
    ),
    'GlowSnackbar': const GlowSnackbar(text: 'Saved', action: action),
    'GlowBanner': const GlowBanner(kind: BannerKind.info, text: 'Saved', action: action),
    'Disclaimer': const Disclaimer(text: 'Information', placement: DisclaimerUse.report),
    'EmptyState': const EmptyState(headline: 'Start', body: 'Read', primary: action),
    'SafeReadError': const SafeReadError(failure: Failure.unavailable, onRetry: _galleryNoop),
    'DelayedPlaceholder': const DelayedPlaceholder(
      elapsed: Duration(seconds: 1),
      status: 'Loading',
      kind: PlaceholderKind.normal,
    ),
    'OperationProgress': const OperationProgress(
      label: 'Saving',
      completed: 1,
      total: 3,
      onCancel: _galleryNoop,
    ),
    'SafetyAction': const SafetyAction(onPressed: _galleryNoop),
    'RedFlagChecklist': RedFlagChecklist(
      selected: const {FlagId.eye},
      onToggle: _galleryIgnore,
      onNone: _galleryNoop,
      onDialer: _galleryNoop,
    ),
    'PauseBanner': const PauseBanner(
      pause: PauseView('Paused'),
      onEnd: _galleryNoop,
      onExtend: _galleryNoop,
    ),
    'DayArc': DayArc(
      nodes: nodes,
      localMinute: 610,
      onOpen: _galleryIgnore,
      onCluster: _galleryIgnore,
    ),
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
    'RoutineNodeButton': RoutineNodeButton(members: [nodes.first], onPressed: _galleryNoop),
    'DayLine': DayLine(nodes: nodes, localMinute: 610, onOpen: _galleryIgnore),
    'ScheduleSheet': ScheduleSheet(nodes: nodes, onOpen: _galleryIgnore),
    'RoutineHero': const RoutineHero(card: TodayCardView('Morning', '1 of 2'), primary: action),
    'StreakRow': const StreakRow(earned: 4, freezeAvailable: true, onHistory: _galleryNoop),
    'ProgressSegments': const ProgressSegments(
      states: [StepStatus.done, StepStatus.current],
      current: 1,
      label: 'Second step',
    ),
    'TimerRing': const TimerRing(
      state: TimerView(TimerPhase.idle, 60000),
      onStart: _galleryNoop,
      onPause: _galleryNoop,
      onAdd30: _galleryNoop,
      onReset: _galleryNoop,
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
      onSubmit: _galleryIgnore,
      showBiometric: true,
      onBiometric: _galleryNoop,
    ),
    'PassphraseField': PassphraseField(
      draft: SecretDraft(),
      onSubmit: _galleryIgnore,
      creating: true,
    ),
    'LockoutCountdown': const LockoutCountdown(
      remaining: Duration(seconds: 20),
      method: 'PIN',
      onAlternative: _galleryNoop,
    ),
    'RecoveryCodeGrid': RecoveryCodeGrid(
      groups: CodeGroups((_) => 'ABCD'),
      revealed: false,
      onToggleReveal: _galleryNoop,
    ),
    'RecoveryEntry': RecoveryEntry(
      mode: RecoveryMode.confirm,
      indices: const [2, 5],
      onSubmit: _galleryIgnore,
      onShowAgain: _galleryNoop,
    ),
    'PhotoStageScaffold': const PhotoStageScaffold(
      topBand: caption,
      bottomBand: button,
      child: caption,
    ),
    'PhotoTile': const PhotoTile(state: TileState.unreadable, onOpen: _galleryNoop),
    'QualityPill': const QualityPill(quality: PhotoQuality.okay, reason: 'Light'),
    'AngleSetSheet': AngleSetSheet(
      selected: const {Angle.front},
      onChanged: _galleryIgnore,
      onStart: _galleryNoop,
    ),
    'GuideOvalPainter': paint(
      const GuideOvalPainter(checks: checks, angle: Angle.front, ghostOpacity: 0.3),
    ),
    'CheckStrip': const CheckStrip(
      checks: checks,
      summary: 'Check pose',
      onDetails: _galleryNoop,
    ),
    'CameraHint': const CameraHint(state: ready),
    'GhostControl': GhostControl(
      visible: true,
      opacity: 0.3,
      onVisible: _galleryIgnore,
      onOpacity: _galleryIgnore,
    ),
    'CameraOptionsSheet': const CameraOptionsSheet(
      ghost: caption,
      onAngles: _galleryNoop,
      onImport: _galleryNoop,
    ),
    'Shutter': const Shutter(state: ready, onCapture: _galleryNoop),
    'QualityBreakdown': const QualityBreakdown(
      result: ReviewQuality(PhotoQuality.okay, Grade.good, Grade.okay, Grade.good, 'Pose'),
    ),
    'CaptureCompareBand': const CaptureCompareBand(
      eligible: true,
      onCapture: _galleryNoop,
      onCompare: _galleryNoop,
    ),
    'CompareDivider': CompareDivider(
      pair: _GalleryPair(lease),
      earlierFraction: 0.45,
      mode: CompareMode.split,
      direction: direction,
      onChanged: _galleryIgnore,
    ),
    'CompareControls': CompareControls(
      earlierFraction: 0.45,
      onChanged: _galleryIgnore,
      onMode: _galleryIgnore,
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
      onSelect: _galleryIgnore,
    ),
    'PhotoInfoSheet': PhotoInfoSheet(
      photo: PhotoSummary(date, Angle.front, PhotoQuality.good),
      events: const [],
      onEditNote: _galleryNoop,
    ),
    'ExportWarning': const ExportWarning(
      kind: ExportKind.single,
      onCancel: _galleryNoop,
      onSaveTo: _galleryNoop,
    ),
    'PeriodHeader': const PeriodHeader(
      period: PeriodView('This week'),
      onHistory: _galleryNoop,
      onPrevious: _galleryNoop,
    ),
    'ReportDisclosure': ReportDisclosure(
      section: ReportSection.details,
      period: date,
      expanded: true,
      onLock: _galleryNoop,
      onChanged: _galleryIgnore,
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
    'DailyActivity': DailyActivity(days: days, onEdit: _galleryIgnore),
    'TrendSummary': const TrendSummary(trend: TrendView(TrendKind.stable, '3.4', '3.5')),
    'WeeklyPhotosPanel': const WeeklyPhotosPanel(
      state: ReportPhotoState.locked(),
      onUnlock: _galleryNoop,
      onLock: _galleryNoop,
    ),
    'AdaptiveContent': AdaptiveContent(builder: (_, size) => Text(size.name)),
    'StepIconPicker': StepIconPicker(
      selected: GlowGlyph.drop,
      tone: Tone.dawn,
      onGlyph: _galleryIgnore,
      onTone: _galleryIgnore,
    ),
    'GlowSlider': GlowSlider(
      value: 20,
      min: 0,
      max: 100,
      label: 'Level',
      valueText: '20%',
      onChanged: _galleryIgnore,
    ),
    'ImportDetailsSheet': ImportDetailsSheet(
      position: 1,
      total: 2,
      date: date,
      onAngle: _galleryIgnore,
      onDate: _galleryIgnore,
    ),
    'PhotoNoteSheet': PhotoNoteSheet(controller: input, dirty: false, onDiscard: _galleryNoop),
    'ChartTable': ChartTable(data: table, caption: 'Weekly ratings'),
  };
}
