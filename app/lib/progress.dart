part of 'main.dart';

// Weekly reports, product changes, Safety Net and More. No platform or
// photo access is acquired while building an ordinary settings/report page.
Widget progressPage(BuildContext c, GoRouterState s) {
  final path = s.matchedLocation;
  return switch (path) {
    '/reports' => const _WeeklyReport(),
    '/reports/history' => const _ReportHistory(),
    '/routine/products' => const _ProductLog(),
    '/routine/products/new' => const _ProductForm(),
    '/more' => const _MoreHub(),
    '/more/skin' => const _Profile(),
    '/more/privacy' => const _Privacy(),
    '/more/appearance' => const _Appearance(),
    '/more/language' => const _Language(),
    '/more/data' => const _Deletion(),
    '/more/about' => const _AboutGlowLog(),
    '/more/diagnostics' => const _Diagnostics(),
    _ => _WeeklyReport(input: s.pathParameters['periodStart'] ?? ''),
  };
}

Widget _pTitle(BuildContext c, String label, [TypeRole role = TypeRole.title]) =>
    Semantics(header: true, child: Text(label, style: c.type[role]));

Widget _pNote(BuildContext c, String label) =>
    Text(label, style: c.type.tabular(TypeRole.bodySmall).copyWith(color: c.ink.text2));

Widget _pStack(List<Widget> children, [double gap = GlowSpace.s12]) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: gap,
  children: children,
);

Widget _pButton(
  String label,
  VoidCallback? tap, {
  ButtonVariant style = ButtonVariant.primary,
  GlowGlyph? icon,
}) => GlowButton(variant: style, label: label, icon: icon, onPressed: tap);

Widget _pLink(
  BuildContext c,
  String title,
  VoidCallback tap, {
  String? detail,
  IconData? icon,
  String? status,
  bool expanded = false,
  bool toggle = false,
}) {
  final row = Row(
    children: [
      if (icon != null) ...[
        Icon(icon, color: c.ink.accent),
        const SizedBox(width: GlowSpace.s16),
      ],
      Expanded(
        child: _pStack([
          Text(title, style: c.type[TypeRole.titleSmall]),
          if (detail != null) _pNote(c, detail),
          if (status != null)
            Text(status, style: c.type[TypeRole.label].copyWith(color: c.ink.text2)),
        ], GlowSpace.s4),
      ),
      const SizedBox(width: GlowSpace.s8),
      Icon(
        toggle
            ? (expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded)
            : Icons.chevron_right_rounded,
        color: c.ink.text2,
      ),
    ],
  );
  return Semantics(
    button: true,
    expanded: toggle ? expanded : null,
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: tap,
        borderRadius: BorderRadius.circular(GlowRadius.m),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: GlowSize.field),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: GlowSpace.s8),
            child: row,
          ),
        ),
      ),
    ),
  );
}

Widget _pList(BuildContext c, List<Widget> rows) => _pStack([
  for (final (i, w) in rows.indexed) ...[
    if (i > 0)
      Padding(
        padding: const EdgeInsetsDirectional.only(start: GlowSpace.s16),
        child: Divider(color: c.ink.outline, height: 1, thickness: 1),
      ),
    w,
  ],
], GlowSpace.s4);

Widget _pPage(
  BuildContext c,
  String title,
  List<Widget> children, {
  bool back = true,
  Widget? action,
  VoidCallback? onBack,
  Widget? footer,
  double gap = GlowSpace.s16,
}) {
  final pad = MediaQuery.sizeOf(c).width >= GlowWindow.medium ? GlowSpace.s24 : GlowSpace.s16;
  return Scaffold(
    body: SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: GlowWindow.mediumPane),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsetsDirectional.fromSTEB(
                    pad,
                    GlowSpace.s8,
                    pad,
                    GlowSpace.s32,
                  ),
                  child: _pStack([
                    Row(
                      children: [
                        if (back) ...[
                          IconButton(
                            tooltip: c.l.common_back,
                            onPressed: onBack ?? () => Navigator.maybePop(c),
                            icon: const Icon(Icons.arrow_back_rounded),
                          ),
                          const SizedBox(width: GlowSpace.s8),
                        ],
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: GlowSpace.s8),
                            child: _pTitle(c, title, TypeRole.headline),
                          ),
                        ),
                        if (action != null) ...[const SizedBox(width: GlowSize.gap), action],
                      ],
                    ),
                    ...children,
                  ], gap),
                ),
              ),
              if (footer != null)
                Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    pad,
                    GlowSpace.s8,
                    pad,
                    GlowSpace.s16,
                  ),
                  child: footer,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

String _pDay(BuildContext c, DateTime date) => DateFormat.MMMd(c.l.localeName).format(date);

void _pSetting(BuildContext c, VoidCallback update) {
  if (!c.readLog.save(update)) toast(c, c.l.pref_setting_error);
}

class _MoreHub extends StatelessWidget {
  const _MoreHub();
  @override
  Widget build(BuildContext c) {
    final l = c.l, g = c.log, s = ComponentStrings.of(c);
    Widget link(String label, String path, IconData icon, [String? status]) =>
        _pLink(c, label, () => c.push(path), icon: icon, status: status);
    Widget group(String title, List<Widget> rows) => _pStack([
      Semantics(
        header: true,
        child: Text(title, style: c.type[TypeRole.titleSmall].copyWith(color: c.ink.text2)),
      ),
      _pList(c, rows),
    ], GlowSpace.s4);
    return _pPage(c, l.common_more, [
      link(l.pref_skin, '/more/skin', Icons.shield_outlined, g.paused ? l.today_paused : null),
      group(s.vault, [
        link(
          l.pref_vault,
          '/more/vault',
          Icons.lock_outline_rounded,
          vaultConfigured ? null : l.pref_vault_empty,
        ),
        link(l.pref_recovery, '/more/recovery', Icons.key_rounded),
        link(l.pref_privacy, '/more/privacy', Icons.privacy_tip_outlined),
      ]),
      group(l.pref_reminders, [
        link(l.pref_reminder_settings, '/more/reminders', Icons.notifications_none_rounded),
        link(
          l.today_reminder_status,
          '/more/reminder-status',
          Icons.schedule_rounded,
          g.testFailed || g.permission == 'denied' || g.permission == 'approximate'
              ? l.pref_needs_help
              : null,
        ),
      ]),
      group(l.pref_display, [
        link(l.pref_appearance, '/more/appearance', Icons.contrast_rounded),
        link(l.pref_language, '/more/language', Icons.language_rounded, l.pref_english),
      ]),
      group(l.pref_data_group, [
        link(l.pref_diagnostics, '/more/diagnostics', Icons.monitor_heart_outlined),
        link(l.pref_data, '/more/data', Icons.delete_outline_rounded),
        link(l.pref_about, '/more/about', Icons.info_outline_rounded),
      ]),
      if (kDebugMode)
        group(l.common_demo, [
          link(l.g_debug, '/debug/gallery', Icons.grid_view_rounded),
          _pNote(c, l.brand_preview_notice),
        ]),
    ], back: false);
  }
}

class _Profile extends StatelessWidget {
  const _Profile();
  @override
  Widget build(BuildContext c) {
    final l = c.l, g = c.log;
    return _pPage(c, l.pref_skin, [
      _pNote(c, l.pref_skin_notice),
      skinChips(
        c,
        g.skin,
        g.concerns,
        (s, q) => _pSetting(c, () {
          g.skin = s;
          g.concerns = q.toSet();
        }),
      ),
      const Divider(height: 1),
      GlowSwitch(
        label: l.pref_pregnant,
        value: g.pregnant,
        onChanged: (v) => _pSetting(c, () => g.pregnant = v),
      ),
      _pNote(c, l.pref_pregnant_detail),
      _pLink(
        c,
        g.paused ? l.today_paused : l.saf_pause_action,
        () => g.paused ? showPause(c) : _manualPause(c),
        icon: Icons.eco_outlined,
      ),
      const Divider(height: 1),
      _pTitle(c, l.pref_skin_help),
      Text(l.pref_skin_body, style: c.type[TypeRole.body]),
      SafetyAction(onPressed: () => showSafety(c)),
      Disclaimer(
        text: ComponentStrings.of(c).safetyDisclaimer,
        placement: DisclaimerUse.safety,
      ),
    ]);
  }
}

List<Widget> _privacySections(BuildContext c) {
  final l = c.l;
  return [
    if (kDebugMode) GlowBanner(kind: BannerKind.info, text: l.pref_preview_privacy),
    for (final pair in [
      (l.pref_protect, l.pref_protect_body),
      (l.pref_limits, l.pref_limits_body),
      (l.upd_title, l.upd_privacy),
      (l.pref_tradeoffs, l.pref_tradeoffs_body),
    ])
      _pStack([
        _pTitle(c, pair.$1, TypeRole.titleSmall),
        Text(pair.$2, style: c.type[TypeRole.body]),
      ], GlowSpace.s4),
    Disclaimer(text: ComponentStrings.of(c).safetyDisclaimer, placement: DisclaimerUse.welcome),
  ];
}

Future<void> showPrivacy(BuildContext c) => sheet<void>(
  c,
  (b) => GlowSheet(
    title: b.l.pref_privacy,
    child: _pStack([Text(b.l.pref_intro_privacy), ..._privacySections(b)], GlowSpace.s16),
    actions: const [],
  ),
);

class _Privacy extends StatelessWidget {
  const _Privacy();
  @override
  Widget build(BuildContext c) =>
      _pPage(c, c.l.pref_privacy, _privacySections(c), gap: GlowSpace.s24);
}

Future<void> _pLaunch(BuildContext c, HostAction action, String fallback) async {
  if (!await external(action) && c.mounted) toast(c, fallback);
}

class _Appearance extends StatelessWidget {
  const _Appearance();
  @override
  Widget build(BuildContext c) {
    final g = c.log, l = c.l;
    final noMotion = g.systemReduced;
    final choices = [l.pref_motion_follow, l.pref_motion_reduce, l.pref_motion_full];
    return _pPage(c, l.pref_appearance, [
      Row(
        children: [
          Expanded(child: _pTitle(c, l.pref_theme, TypeRole.titleSmall)),
          ExcludeSemantics(
            child: Row(
              spacing: 6,
              children: [
                for (final color in [c.ink.accent, c.ink.dawnStrong, c.ink.duskStrong])
                  DecoratedBox(
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    child: const SizedBox.square(dimension: 18),
                  ),
              ],
            ),
          ),
        ],
      ),
      GlowSegments<ThemeMode>(
        items: [
          Choice(ThemeMode.system, l.pref_system),
          Choice(ThemeMode.light, l.pref_light),
          Choice(ThemeMode.dark, l.pref_dark),
        ],
        value: g.appearanceTheme,
        onChanged: (v) {
          if (v != g.appearanceTheme) _pSetting(c, () => g.appearanceTheme = v);
        },
      ),
      const Divider(height: 1),
      _pTitle(c, l.pref_motion, TypeRole.titleSmall),
      GlowSegments<int>(
        items: [
          for (final (i, name) in choices.indexed)
            Choice(i, name, enabled: i != 2 || !noMotion),
        ],
        value: noMotion && g.motionMode == 2 ? 1 : g.motionMode,
        onChanged: (v) => _pSetting(c, () => g.motionMode = v),
      ),
      if (noMotion) _pNote(c, l.pref_motion_os),
      GlowSwitch(
        label: l.pref_haptics,
        value: g.haptics,
        onChanged: (v) => _pSetting(c, () => g.haptics = v),
      ),
      const Divider(height: 1),
      _pLink(
        c,
        l.pref_size,
        () => _pLaunch(c, HostAction.textSize, l.pref_size_unavailable),
        icon: Icons.format_size_rounded,
        detail: l.pref_size_body,
      ),
      const Divider(height: 1),
      GlowSwitch(
        label: l.pref_timers,
        value: g.autoStart,
        onChanged: (v) => _pSetting(c, () => g.autoStart = v),
      ),
    ]);
  }
}

class _Language extends StatelessWidget {
  const _Language();
  @override
  Widget build(BuildContext c) => _pPage(c, c.l.pref_language, [
    GlowRow(title: c.l.pref_english, detail: c.l.pref_language_beta, leading: GlowGlyph.check),
    _pButton(
      c.l.pref_language_os,
      () => _pLaunch(c, HostAction.language, c.l.pref_language_unavailable),
    ),
  ]);
}

class _Deletion extends StatelessWidget {
  const _Deletion();
  void _wipe(BuildContext c, bool all) {
    final nav = Navigator.of(c, rootNavigator: true), g = c.readLog;
    vaultLock();
    nav.push(
      PageRouteBuilder<void>(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (ctx, _, _) => VaultWipe(
          all: all,
          onWiped: () {
            if (!ctx.mounted || !c.mounted || ModalRoute.of(ctx)?.isCurrent != true) return;
            nav.pop();
            if (all) {
              _reportSessions[g] = null;
              g.reset();
              c.go('/onboarding/welcome');
            } else {
              g.refresh();
              toast(c, c.l.pref_wipe_result);
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l, s = ComponentStrings.of(c);
    return _pPage(c, l.pref_data, [
      _pNote(c, l.pref_wipe_need),
      _pList(c, [
        _pLink(
          c,
          s.wipePhotos,
          () => _wipe(c, false),
          icon: Icons.photo_library_outlined,
          detail: l.pref_wipe_photos,
        ),
        _pLink(
          c,
          s.wipeAll,
          () => _wipe(c, true),
          icon: Icons.delete_outline_rounded,
          detail: l.pref_wipe_all,
        ),
      ]),
    ]);
  }
}

class _Diagnostics extends StatefulWidget {
  const _Diagnostics();
  @override
  State<_Diagnostics> createState() => _DiagnosticsState();
}

class _DiagnosticsState extends State<_Diagnostics> {
  final selected = {0, 1};
  bool timing = false, copying = false;
  Future<void> _copy(String preview) async {
    if (copying) return;
    setState(() => copying = true);
    try {
      await Clipboard.setData(ClipboardData(text: preview));
      if (mounted) toast(context, context.l.pref_diag_copied);
    } on PlatformException {
      if (mounted) toast(context, context.l.common_unavailable);
    } on MissingPluginException {
      if (mounted) toast(context, context.l.common_unavailable);
    } finally {
      if (mounted) setState(() => copying = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l, g = c.log;
    final mode = switch (g.permission) {
      'denied' => l.pref_diag_denied,
      'approximate' => l.pref_diag_approximate,
      'exact' => l.pref_diag_exact,
      _ => l.pref_diag_disabled,
    };
    final actual = Reminders.status(g);
    final categories = [
      (l.pref_diag_basics, _deviceLabel(g, l)),
      (l.pref_diag_permissions, l.pref_diag_permission_line(mode)),
      (
        l.pref_diag_alarms,
        actual == null
            ? l.pref_diag_alarm_line
            : l.rm_attempt_summary(
                actual.onTime,
                actual.late,
                actual.missed,
                actual.blocked,
                actual.unknown,
              ),
      ),
      (l.pref_diag_totals, l.pref_diag_totals_line(g.plans.length, g.checks.length)),
      (l.pref_diag_errors, g.testFailed ? 'TEST_POST_FAILED' : l.pref_diag_none),
    ];
    final preview = [
      for (final (i, entry) in categories.indexed)
        if (selected.contains(i)) entry.$2,
    ].join('\n');
    return _pPage(c, l.pref_diagnostics, [
      Text(l.pref_diag_intro, style: c.type[TypeRole.body]),
      for (final (i, entry) in categories.indexed)
        GlowCheckbox(
          label: entry.$1,
          checked: selected.contains(i),
          onChanged: (on) => setState(() {
            if (on) {
              selected.add(i);
            } else {
              selected.remove(i);
            }
          }),
        ),
      _pTitle(c, l.pref_diag_preview),
      GlowCard(
        kind: CardKind.inset,
        child: SelectableText(
          preview.isEmpty ? l.pref_diag_no_selection : preview,
          style: c.type.tabular(TypeRole.bodySmall).copyWith(fontFamily: 'monospace'),
        ),
      ),
      _pNote(c, l.pref_diag_no_personal),
      _pButton(l.pref_diag_copy, copying || preview.isEmpty ? null : () => _copy(preview)),
      _pNote(c, l.pref_diag_export),
      GlowAccordion(
        title: l.pref_diag_method,
        expanded: timing,
        onChanged: (on) => setState(() => timing = on),
        child: Padding(
          padding: const EdgeInsets.all(GlowSpace.s12),
          child: Text(l.pref_diag_method_body, style: c.type[TypeRole.body]),
        ),
      ),
    ], gap: GlowSpace.s8);
  }
}

Widget _reportMethod(BuildContext c) => _pStack([
  _pTitle(c, c.l.g_how),
  _pNote(c, c.l.rep_rules),
  Text(c.l.rep_calculation, style: c.type[TypeRole.body]),
  Text(c.l.rep_method_trend, style: c.type[TypeRole.body]),
  Text(c.l.rep_method_counts, style: c.type[TypeRole.body]),
]);

class _AboutGlowLog extends StatelessWidget {
  const _AboutGlowLog();
  @override
  Widget build(BuildContext c) {
    final l = c.l;
    final installed = c.log.installedVersion;
    final version = installed == null
        ? l.pref_version
        : l.upd_label(installed.name, installed.code);
    return _pPage(c, l.pref_about, [
      Row(
        children: [
          const BrandMark(use: MarkUse.splash, extent: GlowSize.brandLarge),
          const SizedBox(width: GlowSpace.s16),
          Expanded(
            child: _pStack([_pTitle(c, l.brand_name), _pNote(c, version)], GlowSpace.s4),
          ),
        ],
      ),
      const _UpdatePanel(),
      _pTitle(c, l.pref_clinical, TypeRole.titleSmall),
      Text(l.pref_clinical_pending, style: c.type[TypeRole.body]),
      _pNote(c, l.journal_test),
      Disclaimer(text: ComponentStrings.of(c).safetyDisclaimer, placement: DisclaimerUse.about),
      const Divider(height: 1),
      _pTitle(c, l.pref_local, TypeRole.titleSmall),
      Text(l.pref_local_body, style: c.type[TypeRole.body]),
      _pList(c, [
        _pLink(
          c,
          l.g_how,
          () => sheet<void>(
            c,
            (b) => GlowSheet(title: l.rep_rules, child: _reportMethod(b), actions: const []),
          ),
          icon: Icons.calculate_outlined,
        ),
        _pLink(
          c,
          l.pref_licenses,
          () => showLicensePage(
            context: c,
            applicationName: l.brand_name,
            applicationVersion: version,
          ),
          icon: Icons.description_outlined,
        ),
        _pLink(
          c,
          l.pref_feedback,
          () => toast(c, l.pref_feedback_missing),
          icon: Icons.mail_outline_rounded,
          detail: l.pref_feedback_missing,
        ),
      ]),
    ]);
  }
}

// Safety opens with no animation or storage dependency, even during a failed save.
final _safetyOpen = Expando<bool>();
Future<void> showSafety(BuildContext c) async {
  final g = c.readLog;
  if (_safetyOpen[g] == true) return;
  _safetyOpen[g] = true;
  final previous = FocusManager.instance.primaryFocus;
  FocusManager.instance.primaryFocus?.unfocus();
  try {
    await showModalBottomSheet<void>(
      context: c,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      sheetAnimationStyle: AnimationStyle.noAnimation,
      builder: (b) => const _SafetySheet(),
    );
  } finally {
    _safetyOpen[g] = false;
    if (previous?.context?.mounted == true && previous!.canRequestFocus)
      previous.requestFocus();
  }
}

class _SafetySheet extends StatefulWidget {
  const _SafetySheet();
  @override
  State<_SafetySheet> createState() => _SafetySheetState();
}

class _SafetySheetState extends State<_SafetySheet> {
  final flags = <FlagId>{};
  final list = ScrollController();
  bool offer = false, dialed = false, opening = false;
  @override
  void dispose() {
    list.dispose();
    super.dispose();
  }

  void toggle(FlagId flag) {
    final was = severityOf(flags);
    setState(() {
      if (!flags.add(flag)) flags.remove(flag);
      if (severityOf(flags) != was) dialed = false;
    });
    if (severityOf(flags) != was && list.hasClients) list.jumpTo(0);
  }

  Future<void> dial() async {
    if (opening || severityOf(flags) != AlertTier.emergency) return;
    setState(() {
      opening = true;
      dialed = false;
    });
    try {
      final launched = await external(HostAction.dial);
      if (mounted && severityOf(flags) == AlertTier.emergency && !launched) {
        setState(() => dialed = true);
      }
    } finally {
      if (mounted) setState(() => opening = false);
    }
  }

  @override
  Widget build(BuildContext c) {
    if (offer) return const _PauseOptions();
    final l = c.l, s = ComponentStrings.of(c), ink = c.ink;
    final tier = severityOf(flags);
    final emergency = tier == AlertTier.emergency, alert = tier != AlertTier.none;
    final labels = [
      s.safetyBreathing,
      s.safetySwelling,
      s.safetyFaint,
      l.saf_severe,
      s.safetyEye,
      s.safetyRash,
      s.safetyFever,
    ];
    final large = MediaQuery.textScalerOf(c).scale(16) > 20;
    final heading = emergency
        ? l.saf_emergency
        : alert
        ? l.saf_urgent
        : l.saf_title;
    return FractionallySizedBox(
      heightFactor: large ? 1 : GlowSize.sheetFraction,
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (c, b) {
            final header = ColoredBox(
              color: alert ? ink.emergency : ink.surface,
              child: Padding(
                padding: const EdgeInsets.all(GlowSpace.s12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (alert) ...[
                      Icon(Icons.warning_amber_rounded, color: ink.onEmergency),
                      const SizedBox(width: GlowSpace.s8),
                    ],
                    Expanded(
                      child: Semantics(
                        header: true,
                        liveRegion: alert,
                        key: ValueKey(tier),
                        child: Text(
                          heading,
                          style: c.type[TypeRole.title].copyWith(
                            color: alert ? ink.onEmergency : ink.text,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: GlowSpace.s8),
                    IconButton(
                      tooltip: l.common_close,
                      onPressed: () => Navigator.pop(c),
                      icon: Icon(
                        Icons.close_rounded,
                        color: alert ? ink.onEmergency : ink.text,
                      ),
                    ),
                  ],
                ),
              ),
            );
            return ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(GlowRadius.l)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: b.maxHeight * .50),
                    child: SingleChildScrollView(key: ValueKey(tier), child: header),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: list,
                      padding: const EdgeInsets.all(GlowSpace.s16),
                      child: _pStack([
                        if (emergency) ...[
                          Text(l.saf_call_local, style: c.type[TypeRole.titleSmall]),
                          _pButton(s.safetyDialer, opening ? null : dial),
                          if (dialed)
                            Semantics(
                              liveRegion: true,
                              child: Text(s.safetyPhone, style: c.type[TypeRole.body]),
                            ),
                        ] else if (alert)
                          Text(l.saf_stop_product, style: c.type[TypeRole.body]),
                        _pTitle(c, l.saf_question, TypeRole.titleSmall),
                        for (final flag in FlagId.values)
                          GlowCheckbox(
                            label: labels[flag.index],
                            checked: flags.contains(flag),
                            onChanged: (_) => toggle(flag),
                          ),
                        _pButton(
                          s.safetyNone,
                          alert ? null : () => setState(() => offer = true),
                          style: ButtonVariant.secondary,
                        ),
                        Disclaimer(text: s.safetyDisclaimer, placement: DisclaimerUse.safety),
                      ], GlowSpace.s8),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

Future<void> showPause(BuildContext c) =>
    c.readLog.paused ? sheet<void>(c, (_) => const _PauseOptions()) : showSafety(c);
Future<void> _manualPause(BuildContext c) =>
    sheet<void>(c, (_) => const _PauseOptions(manual: true));

class _PauseOptions extends StatefulWidget {
  const _PauseOptions({this.manual = false});
  final bool manual;
  @override
  State<_PauseOptions> createState() => _PauseOptionsState();
}

class _PauseOptionsState extends State<_PauseOptions> {
  bool failed = false, completed = false;
  int duration = 7;
  Future<void> update(VoidCallback fn) async {
    if (completed) return;
    final g = context.readLog, l = context.l;
    setState(() => completed = true);
    final ok = g.save(fn) && await g.committed();
    if (!mounted) return;
    if (!ok) {
      setState(() {
        completed = false;
        failed = true;
      });
      return;
    }
    final msg = !g.paused
        ? l.saf_end_success
        : g.pauseEnd == null
        ? l.today_paused
        : l.today_pause_until(_pDay(context, dayOffset(g.pauseEnd!, -1)));
    toast(context, msg);
    if (ModalRoute.of(context)?.isCurrent == true) Navigator.pop(context);
  }

  Future<void> end() async {
    final l = context.l, g = context.readLog;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (b) => GlowDialog(
        title: l.saf_end_title,
        impact: l.saf_end_body,
        confirm: ActionSpec(l.saf_end_choice, () => Navigator.pop(b, true)),
        cancel: ActionSpec(l.saf_end_cancel, () => Navigator.pop(b, false)),
      ),
    );
    if (mounted && accepted == true && g.paused) update(g.endPause);
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l, g = c.log, s = ComponentStrings.of(c);
    final last = g.paused && g.pauseEnd == dayOffset(g.today, 1);
    final manual = widget.manual && !g.paused;
    final until = g.paused ? g.pauseEnd : dayOffset(g.today, duration);
    final date = until == null ? '' : _pDay(c, dayOffset(until, -1));
    // An already-started occurrence may still use an archived or older
    // revision. Include its open steps as well as future definitions.
    final affected = {
      for (final p in g.plans)
        for (final step in p.steps)
          if (step.strong) l.saf_pause_affected(p.name, step.title, step.tag),
      for (final occurrence in g.occurrences)
        for (final step in occurrence.steps)
          if (step.strong && (step.open || step.reason == 'pause'))
            l.saf_pause_affected(occurrence.plan.name, step.title, step.tag),
    };
    final gentle = gentlePlan(g, l);
    return GlowSheet(
      title: last
          ? l.saf_last_day
          : g.paused
          ? l.today_paused
          : manual
          ? l.saf_pause_action
          : l.saf_pause_title,
      child: _pStack([
        if (manual) ...[
          _pTitle(c, l.saf_pause_manual, TypeRole.titleSmall),
          RadioGroup<int>(
            groupValue: duration,
            onChanged: (v) {
              if (v != null) setState(() => duration = v);
            },
            child: _pStack([
              for (final days in [7, 14, 28, 0])
                GlowRadio<int>(item: Choice(days, days == 0 ? l.saf_open : l.saf_days(days))),
            ], GlowSpace.s8),
          ),
        ],
        if (g.paused) ...[
          const SizedBox(
            height: 96,
            child: FittedBox(child: GlowIllustration(art: Art.pausedLeaf)),
          ),
          if (!last && until != null)
            _pTitle(c, l.today_pause_until(date), TypeRole.titleSmall),
        ] else if (!manual)
          Text(l.saf_pause_period(date), style: c.type[TypeRole.body]),
        if (affected.isEmpty) Text(l.saf_pause_untagged, style: c.type[TypeRole.body]),
        for (final item in affected) Text(item, style: c.type[TypeRole.body]),
        const Divider(height: 1),
        _pTitle(c, g.paused ? l.today_gentle : l.saf_gentle, TypeRole.titleSmall),
        for (final step in gentle.steps)
          Row(
            children: [
              GlowIcon(glyph: step.icon, tone: Tone.sage),
              const SizedBox(width: GlowSpace.s12),
              Expanded(child: Text(step.title, style: c.type[TypeRole.body])),
            ],
          ),
        if (!manual && !g.paused) _pNote(c, l.saf_ask),
        if (g.paused) _pNote(c, l.saf_gentle_note),
        Disclaimer(text: s.safetyDisclaimer, placement: DisclaimerUse.safety),
        if (failed) GlowBanner(kind: BannerKind.error, text: l.saf_pause_error),
      ]),
      actions: [
        if (completed)
          _pButton(l.common_saving, null)
        else if (g.paused) ...[
          _pButton(last ? l.saf_last_action : s.safetyEnd, end),
          if (last)
            _pButton(
              s.safetyExtend,
              () => update(() => g.pauseEnd = dayOffset(g.pauseEnd!, 7)),
              style: ButtonVariant.secondary,
            ),
        ] else ...[
          _pButton(
            manual ? l.saf_pause_action : l.saf_pause_cta,
            () => update(() => g.pause(duration == 0 ? null : duration)),
          ),
          _pButton(l.common_not_now, () {
            if (!manual && g.suggest) g.change(() => g.pauseDismissed = g.today);
            Navigator.pop(c);
          }, style: ButtonVariant.text),
        ],
      ],
    );
  }
}

// Product names and notes stay within the app. Routing never carries their values.
enum ProductKind { started, stopped, replaced }

class ProductEvent {
  const ProductEvent({
    required this.id,
    required this.date,
    required this.kind,
    required this.name,
    this.replacement = '',
    this.note = '',
    this.reminderDay,
    this.reminderMinute,
  });
  final String id;
  final DateTime date;
  final ProductKind kind;
  final String name, replacement, note;
  final DateTime? reminderDay;
  final int? reminderMinute;

  ProductEvent withReminder(DateTime day, int minute) => ProductEvent(
    id: id,
    date: date,
    kind: kind,
    name: name,
    replacement: replacement,
    note: note,
    reminderDay: day,
    reminderMinute: minute,
  );
  String title(BuildContext c) => switch (kind) {
    ProductKind.started => c.l.prod_event_start(name),
    ProductKind.stopped => c.l.prod_event_stop(name),
    ProductKind.replaced => c.l.prod_event_replace(name, replacement),
  };
}

class _ProductLog extends StatelessWidget {
  const _ProductLog();
  @override
  Widget build(BuildContext c) {
    final l = c.l, g = c.log;
    final entries = g.productTimeline;
    return _pPage(
      c,
      l.prod_log,
      [
        if (entries.isEmpty) EmptyState(headline: l.prod_none, body: l.prod_empty_body),
        for (final (i, e) in entries.indexed) ...[
          if (i == 0 ||
              e.date.month != entries[i - 1].date.month ||
              e.date.year != entries[i - 1].date.year)
            _pTitle(c, DateFormat.yMMMM(l.localeName).format(e.date), TypeRole.titleSmall),
          ProductEventRow(
            event: ProductEventView(e.date, e.title(c), note: e.note.isEmpty ? null : e.note),
          ),
        ],
      ],
      footer: _pButton(l.prod_add, () => c.push('/routine/products/new'), icon: GlowGlyph.plus),
    );
  }
}

class _ProductForm extends StatefulWidget {
  const _ProductForm();
  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  final name = TextEditingController(),
      replacement = TextEditingController(),
      note = TextEditingController();
  final first = FocusNode(), second = FocusNode(), last = FocusNode();
  ProductKind kind = ProductKind.started;
  late DateTime day;
  bool submitted = false, failed = false, saved = false, asking = false, saving = false;
  // Reuse the key on retry, including a delayed acknowledgement of the first write.
  late final eventId = newProductKey();
  @override
  void initState() {
    super.initState();
    day = context.readLog.today;
    for (final field in [name, replacement, note]) {
      field.addListener(_refresh);
    }
  }

  @override
  void dispose() {
    for (final field in [name, replacement, note]) {
      field.dispose();
    }
    for (final f in [first, second, last]) {
      f.dispose();
    }
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  bool get dirty =>
      kind != ProductKind.started ||
      day != context.readLog.today ||
      name.text.isNotEmpty ||
      replacement.text.isNotEmpty ||
      note.text.isNotEmpty;
  Future<void> _exit() async {
    if (saved || asking || saving) return;
    if (!dirty) {
      Navigator.pop(context);
      return;
    }
    asking = true;
    final result = await sheet<int>(
      context,
      (b) => DirtyExitSheet(
        onSave: () => Navigator.pop(b, 1),
        onDiscard: () => Navigator.pop(b, 2),
        onStay: () => Navigator.pop(b, 0),
      ),
      dismissible: false,
    );
    asking = false;
    if (!mounted) return;
    if (result == 1) {
      await _save();
    } else if (result == 2) {
      Navigator.pop(context);
    }
  }

  Future<void> _save() async {
    if (saved || asking || saving) return;
    final g = context.readLog, l = context.l;
    setState(() => submitted = true);
    if (name.text.trim().isEmpty) {
      first.requestFocus();
      return;
    }
    if (kind == ProductKind.replaced &&
        (replacement.text.trim().isEmpty || sameProduct(name.text, replacement.text))) {
      second.requestFocus();
      return;
    }
    if (day.isAfter(g.today)) return;
    final event = ProductEvent(
      id: eventId,
      date: day,
      kind: kind,
      name: name.text.trim(),
      replacement: kind == ProductKind.replaced ? replacement.text.trim() : '',
      note: note.text.trim(),
    );
    setState(() => saving = true);
    final ok = await g.recordProduct(event);
    if (!mounted) return;
    if (!ok) {
      setState(() {
        saving = false;
        failed = true;
      });
      return;
    }
    // The follow-up sheet can stay open indefinitely. Stop the progress
    // indicator as soon as the journal commit is acknowledged.
    setState(() {
      saved = true;
      saving = false;
    });
    FocusManager.instance.primaryFocus?.unfocus();
    if (event.kind == ProductKind.started) await _patchTest(context, event.id);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final error = l.prod_undo_failed;
    toast(
      context,
      l.prod_saved,
      undo: () async {
        if (!await g.undoProduct(event.id) && messenger.mounted) {
          messenger.showSnackBar(SnackBar(content: Text(error)));
        }
      },
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext c) {
    final g = c.log, l = c.l;
    final previous = g.mostRecentStart(day);
    int daysAgo(DateTime d) => DateTime.utc(
      day.year,
      day.month,
      day.day,
    ).difference(DateTime.utc(d.year, d.month, d.day)).inDays;
    return PopScope<Object?>(
      canPop: !dirty && !saving,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _exit();
      },
      child: AbsorbPointer(
        absorbing: saved || saving,
        child: _pPage(c, l.prod_add, [
          GlowSegments<ProductKind>(
            items: [
              Choice(ProductKind.started, l.prod_started),
              Choice(ProductKind.stopped, l.prod_stopped),
              Choice(ProductKind.replaced, l.prod_replaced),
            ],
            value: kind,
            onChanged: (v) => setState(() => kind = v),
          ),
          GlowField(
            label: kind == ProductKind.replaced ? l.prod_old : l.prod_name,
            controller: name,
            focusNode: first,
            limit: 60,
            error: submitted && name.text.trim().isEmpty ? l.prod_required : null,
          ),
          if (kind == ProductKind.replaced)
            GlowField(
              label: l.prod_replacement,
              controller: replacement,
              focusNode: second,
              limit: 60,
              error: !submitted
                  ? null
                  : replacement.text.trim().isEmpty
                  ? l.prod_required
                  : sameProduct(name.text, replacement.text)
                  ? l.prod_same
                  : null,
            ),
          PickerRow<DateTime>(
            kind: PickerKind.date,
            label: l.prod_date,
            value: day,
            lastDate: g.today,
            display: DateFormat.yMMMMd(l.localeName).format(day),
            onPicked: (d) => setState(() => day = dateOnly(d)),
          ),
          if (day.isAfter(g.today)) _pNote(c, l.prod_validate_date),
          if (previous != null && kind != ProductKind.stopped)
            GlowBanner(
              kind: BannerKind.info,
              text: day == g.today
                  ? l.prod_tip(previous.name, daysAgo(previous.date))
                  : l.prod_tip_past(previous.name, _pDay(c, previous.date)),
            ),
          GlowField(
            label: l.prod_optional_note,
            controller: note,
            focusNode: last,
            limit: 140,
            multiline: true,
          ),
          if (failed) GlowBanner(kind: BannerKind.error, text: l.common_save_error),
          GlowButton(
            variant: ButtonVariant.primary,
            label: failed ? l.common_retry : l.common_save,
            loading: saving,
            onPressed: saved ? null : _save,
          ),
        ], onBack: _exit),
      ),
    );
  }
}

Future<void> _patchTest(BuildContext c, String id) {
  final tomorrow = dayOffset(c.readLog.today, 1);
  int minute = c.readLog.minute;
  bool busy = false;
  PatchAdmission? result;
  return sheet<void>(c, (b) {
    return StatefulBuilder(
      builder: (b, set) {
        final g = b.log, l = b.l;
        final reason = switch (result) {
          null => null,
          PatchAdmission.allowed => l.saf_patch_saved,
          PatchAdmission.denied => l.saf_patch_off,
          PatchAdmission.full => l.saf_patch_limit,
          PatchAdmission.disabled => l.saf_patch_budget,
          PatchAdmission.invalid => l.saf_patch_preview,
          PatchAdmission.quiet => l.saf_patch_quiet,
        };
        final done = result == PatchAdmission.allowed;
        Future<void> queue() async {
          if (busy || done) return;
          set(() => busy = true);
          final response = await g.requestPatch(id, tomorrow, minute);
          if (b.mounted)
            set(() {
              result = response;
              busy = false;
            });
        }

        return GlowSheet(
          title: l.saf_patch_title,
          child: _pStack([
            for (final line in [
              l.saf_patch_step1,
              l.saf_patch_step2,
              l.saf_patch_step3,
              l.saf_patch_caveat,
              l.saf_patch_tip,
              l.saf_patch_rx,
            ])
              Text(line, style: b.type[TypeRole.body]),
            if (!busy && !done)
              _hbClock(
                b,
                l.hb_time,
                minute,
                (v) => set(() {
                  minute = v;
                  result = null;
                }),
              ),
          ]),
          actions: [
            if (reason != null)
              Semantics(
                liveRegion: true,
                child: GlowBanner(kind: BannerKind.info, text: reason),
              ),
            if (!done &&
                (result == null ||
                    result == PatchAdmission.invalid ||
                    result == PatchAdmission.quiet))
              _pButton(busy ? l.common_saving : l.saf_patch_remind, busy ? null : queue),
            _pButton(
              result != null ? l.common_done : l.saf_patch_skip,
              busy ? null : () => Navigator.pop(b),
              style: ButtonVariant.text,
            ),
          ],
        );
      },
    );
  });
}

// Rule v1. A civil day is indexed by its recorded date. Aggregation uses the
// occurrence copies, never current routine definitions or elapsed 24-hour days.
class ReportDay {
  ReportDay(Log log, this.date)
    : future = date.isAfter(log.today),
      rating = date.isAfter(log.today) ? null : log.checks[date]?.rating,
      count = date.isAfter(log.today) ? null : log.checks[date]?.count,
      runs = date.isAfter(log.today)
          ? const []
          : [
              for (final o in log.history[date] ?? const <Occurrence>[])
                if (!o.manual) o.plan.copy(),
            ];
  final DateTime date;
  final bool future;
  final int? rating, count;
  final List<Plan> runs;
  Iterable<CareStep> get steps => runs.expand((r) => r.steps);
  int get eligible => steps.where((s) => s.outcome != Outcome.excused).length;
  int get done => steps.where((s) => s.outcome == Outcome.done).length;
  int? completedIn(String planId) {
    final eligible = runs
        .where((r) => !r.custom && r.id == planId)
        .expand((p) => p.steps)
        .where((s) => s.outcome != Outcome.excused);
    return eligible.isEmpty ? null : eligible.where((s) => s.outcome == Outcome.done).length;
  }
}

class ReportWindow {
  ReportWindow(Log g, this.start)
    : week = List.unmodifiable([for (int i = 0; i < 7; i++) ReportDay(g, dayOffset(start, i))]);
  final DateTime start;
  final List<ReportDay> week;
  late final List<ReportDay> visible = List.unmodifiable(week.where((d) => !d.future));
  Iterable<CareStep> get steps => visible.expand((d) => d.steps);
  late final int eligible = steps.where((s) => s.outcome != Outcome.excused).length;
  late final int done = steps.where((s) => s.outcome == Outcome.done).length;
  late final int excused = steps.length - eligible;
  late final int pausedSteps = steps
      .where((s) => s.outcome == Outcome.excused && s.reason == 'pause')
      .length;
  double? get consistency => eligible == 0 ? null : done / eligible;
  late final List<int> ratings = List.unmodifiable(
    visible.map((d) => d.rating).whereType<int>(),
  );
  late final List<int> counts = List.unmodifiable(visible.map((d) => d.count).whereType<int>());
  bool get empty => steps.isEmpty && ratings.isEmpty && counts.isEmpty;

  // Sum only measured entries. An unplanned series has no total.
  int? _seriesTotal(String id) {
    final measured = visible.map((d) => d.completedIn(id)).whereType<int>().toList();
    return measured.isEmpty ? null : _sumSamples(measured);
  }

  late final int? morningTotal = _seriesTotal('morning');
  late final int? eveningTotal = _seriesTotal('night');
}

int _sumSamples(List<int> values) => values.fold(0, (a, b) => a + b);
double _sampleMean(List<int> values) => _sumSamples(values) / values.length;
DateTime _firstReport(Log g) {
  var earliest = g.today;
  for (final collection in [g.history.keys, g.checks.keys, g.revisions.keys]) {
    for (final day in collection) {
      if (day.isBefore(earliest)) earliest = day;
    }
  }
  return weekOf(earliest, g.weekStart);
}

class WeeklyCalculation {
  WeeklyCalculation(Log g, DateTime start, {DateTime? firstPeriod})
    : current = ReportWindow(g, start),
      previous = ReportWindow(g, dayOffset(start, -7)),
      hasPrevious = start.isAfter(firstPeriod ?? _firstReport(g)),
      changes = Map.unmodifiable({
        for (int i = -7; i < 7; i++)
          if (g.revisions[dayOffset(start, i)] case final int revision when revision > 0)
            dayOffset(start, i): revision,
      });
  static const ruleVersion = 1;
  final Map<DateTime, int> changes;
  final ReportWindow current, previous;
  final bool hasPrevious;
  bool get compareCounts =>
      hasPrevious && current.counts.length >= 5 && previous.counts.length >= 5;
  TrendKind get trend {
    if (!hasPrevious) return TrendKind.firstPeriod;
    final a = previous.ratings, b = current.ratings;
    if (a.length < 5 || b.length < 5) return TrendKind.insufficient;
    // Exact rational comparison prevents borderline values from rounding into a direction.
    final delta = (_sumSamples(b) * a.length - _sumSamples(a) * b.length) * 2;
    if (delta.abs() < a.length * b.length) return TrendKind.stable;
    if (compareCounts) {
      final x = previous.counts, y = current.counts;
      final counts = _sumSamples(y) * x.length - _sumSamples(x) * y.length;
      if (delta * counts > 0) return TrendKind.mixed;
    }
    return delta > 0 ? TrendKind.higher : TrendKind.lower;
  }
}

String _pRange(BuildContext c, DateTime start, {bool history = false}) {
  final end = dayOffset(start, 6);
  final sameYear = start.year == end.year;
  final locale = c.l.localeName;
  final first = sameYear ? DateFormat.MMMd(locale) : DateFormat.yMMMd(locale);
  final last = history || !sameYear || end.year != c.readLog.today.year
      ? DateFormat.yMMMd(locale)
      : DateFormat.MMMd(locale);
  return c.l.rep_range(first.format(start), last.format(end));
}

String _pPercent(BuildContext c, double? value) => value == null
    ? c.l.rep_history_na
    : NumberFormat.percentPattern(c.l.localeName).format(value);
String _pTrend(BuildContext c, TrendKind kind) {
  final s = ComponentStrings.of(c);
  return switch (kind) {
    TrendKind.higher => s.higher,
    TrendKind.lower => s.lower,
    TrendKind.stable => s.same,
    TrendKind.mixed => s.mixed,
    TrendKind.insufficient => s.insufficient,
    TrendKind.firstPeriod => s.firstPeriod,
  };
}

class _ReportHistory extends StatelessWidget {
  const _ReportHistory();
  @override
  Widget build(BuildContext c) {
    final g = c.log, l = c.l;
    final dates = {
      for (final d in [g.today, ...g.history.keys, ...g.checks.keys, ...g.revisions.keys])
        if (!d.isAfter(g.today)) weekOf(d, g.weekStart),
    }.toList()..sort((a, b) => b.compareTo(a));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: GlowWindow.mediumPane),
            child: ListView.separated(
              key: const PageStorageKey('report-history'),
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 32),
              itemCount: dates.length + 1,
              separatorBuilder: (b, i) => const Divider(height: 1),
              itemBuilder: (b, i) {
                if (i == 0)
                  return _pStack([
                    Row(
                      children: [
                        IconButton(
                          tooltip: l.common_back,
                          onPressed: () => Navigator.maybePop(c),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        const SizedBox(width: GlowSpace.s8),
                        Expanded(
                          child: _pTitle(c, ComponentStrings.of(c).history, TypeRole.headline),
                        ),
                      ],
                    ),
                    _pLink(
                      c,
                      l.calendar_title,
                      () => showLogCalendar(c, g.today),
                      detail: l.calendar_hint,
                      icon: Icons.calendar_today_outlined,
                    ),
                    if (dates.length == 1) _pNote(c, l.rep_no_history),
                  ]);
                final date = dates[i - 1];
                final result = WeeklyCalculation(g, date, firstPeriod: dates.last);
                final changes = _sumSamples(result.changes.values.toList());
                final summary = l.rep_history_entry(
                  _pPercent(c, result.current.consistency),
                  _pTrend(c, result.trend),
                );
                return _pLink(b, _pRange(b, date, history: true), () {
                  vaultLock();
                  b.replace('/reports/weekly/${date.toIso8601String().split('T').first}');
                }, detail: changes > 0 ? l.rep_history_updated(changes, summary) : summary);
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _ReportSession {
  final details = <DateTime>{};
}

final _reportSessions = Expando<_ReportSession>();

class _WeeklyReport extends StatefulWidget {
  const _WeeklyReport({this.input});
  final String? input;
  @override
  State<_WeeklyReport> createState() => _WeeklyReportState();
}

class _WeeklyReportState extends State<_WeeklyReport> {
  final scroll = ScrollController();
  DateTime? selected;
  bool invalid = false;
  @override
  void initState() {
    super.initState();
    _readPeriod();
  }

  @override
  void didUpdateWidget(_WeeklyReport old) {
    super.didUpdateWidget(old);
    if (old.input != widget.input) _readPeriod();
  }

  void _readPeriod() {
    selected = null;
    invalid = false;
    if (widget.input == null) return;
    final d = DateTime.tryParse(widget.input!);
    if (d == null ||
        d.toIso8601String().split('T').first != widget.input ||
        d.isAfter(context.readLog.today)) {
      invalid = true;
    } else {
      selected = d;
    }
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void _move(DateTime d) {
    vaultLock();
    setState(() => selected = d);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l, s = ComponentStrings.of(c), g = c.log;
    if (invalid) {
      return _pPage(c, s.reports, [
        Text(l.rep_unavailable),
        _pButton(l.rep_today, () => c.go('/today')),
      ]);
    }
    final period = selected;
    final start = weekOf(
      period == null || period.isAfter(g.today) ? g.today : period,
      g.weekStart,
    );
    final active = start == weekOf(g.today, g.weekStart);
    final report = WeeklyCalculation(g, start);
    final prev = dayOffset(start, -7), next = dayOffset(start, 7);
    final width = MediaQuery.sizeOf(c).width;
    final expanded = width >= GlowWindow.expanded;
    final margin = width >= GlowWindow.medium ? GlowSpace.s24 : GlowSpace.s16;
    void history() {
      vaultLock();
      c.push('/reports/history');
    }

    final compactHeader = MediaQuery.textScalerOf(c).scale(16) > 20 || width < 360;
    final header = Row(
      children: [
        if (widget.input != null) ...[
          IconButton(
            tooltip: l.common_back,
            onPressed: () => Navigator.maybePop(c),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: GlowSpace.s8),
        ],
        Expanded(child: _pTitle(c, s.reports, TypeRole.headline)),
        const SizedBox(width: GlowSize.gap),
        if (compactHeader)
          IconButton(
            tooltip: s.history,
            onPressed: history,
            icon: const Icon(Icons.history_rounded),
          )
        else
          TextButton.icon(
            onPressed: history,
            icon: const Icon(Icons.history_rounded),
            label: Text(s.history),
          ),
      ],
    );
    final range = PeriodHeader(
      period: PeriodView(
        _pRange(c, start),
        current: active,
        previousLabel: l.rep_previous(_pRange(c, prev)),
        nextLabel: l.rep_next(_pRange(c, next)),
      ),
      onPrevious: report.hasPrevious ? () => _move(prev) : null,
      onNext: active ? null : () => _move(next),
    );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: expanded ? 1080 : GlowWindow.mediumPane),
            child: SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.only(top: GlowSpace.s8, bottom: GlowSpace.s24),
              child: _pStack([
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: margin),
                  child: _pStack([header, range], GlowSpace.s4),
                ),
                _WeeklyProgress(
                  report: report,
                  margin: margin,
                  expanded: expanded,
                  session: _reportSessions[g] ??= _ReportSession(),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

String _pMean(BuildContext c, List<int> samples) =>
    NumberFormat('0.0', c.l.localeName).format(_sampleMean(samples));

Widget _trendView(BuildContext c, WeeklyCalculation r) {
  final l = c.l, t = r.trend, a = r.previous.ratings, b = r.current.ratings;
  final arrow = switch (t) {
    TrendKind.higher => Icons.arrow_upward_rounded,
    TrendKind.lower => Icons.arrow_downward_rounded,
    TrendKind.stable => Icons.arrow_forward_rounded,
    TrendKind.mixed => Icons.swap_vert_rounded,
    _ => null,
  };
  return _pStack([
    Row(
      children: [
        if (arrow != null) ...[
          Icon(arrow, color: c.ink.accent, size: 20),
          const SizedBox(width: GlowSpace.s8),
        ],
        Expanded(child: Text(_pTrend(c, t), style: c.type[TypeRole.titleSmall])),
      ],
    ),
    if (t == TrendKind.insufficient)
      _pNote(c, l.rep_trend_need(a.length, b.length))
    else if (t != TrendKind.firstPeriod) ...[
      _pNote(c, l.rep_averages(_pMean(c, a), _pMean(c, b))),
      _pNote(c, l.rep_rating_count(a.length, b.length)),
    ],
    if (t == TrendKind.mixed) _pNote(c, l.rep_mixed),
    if (t == TrendKind.lower) ...[
      _pNote(c, l.rep_trend_down),
      SafetyAction(onPressed: () => showSafety(c)),
    ],
    Disclaimer(text: ComponentStrings.of(c).safetyDisclaimer, placement: DisclaimerUse.report),
  ], GlowSpace.s4);
}

class _ConsistencyHero extends StatelessWidget {
  const _ConsistencyHero(this.report, this.firstView);
  final WeeklyCalculation report;
  final bool firstView;

  @override
  Widget build(BuildContext c) {
    final w = report.current, l = c.l, s = ComponentStrings.of(c);
    final allPaused = w.excused > 0 && w.pausedSteps == w.excused;
    final ratio = w.consistency;
    final noData = w.excused == 0
        ? s.noPlan
        : allPaused
        ? l.rep_no_work
        : s.noEligible;
    Widget total(bool morning, int done) => DecoratedBox(
      decoration: BoxDecoration(
        color: morning ? c.ink.dawnContainer : c.ink.duskContainer,
        borderRadius: BorderRadius.circular(GlowRadius.m),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Wrap(
          spacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Icon(
              morning ? Icons.wb_sunny_outlined : Icons.nightlight_outlined,
              size: 16,
              color: morning ? c.ink.dawnStrong : c.ink.duskStrong,
            ),
            Text(
              '${morning ? s.morning : l.rep_evening} · ${NumberFormat.decimalPattern(l.localeName).format(done)}',
              style: c.type
                  .tabular(TypeRole.label)
                  .copyWith(color: morning ? c.ink.onDawn : c.ink.onDusk),
            ),
          ],
        ),
      ),
    );
    return GlowCard(
      kind: CardKind.hero,
      child: ConsistencyRing(
        period: w.start,
        title: l.rep_completion,
        firstView: firstView,
        done: w.done,
        eligible: w.eligible,
        excused: w.excused,
        unavailableReason: noData,
        semantics: ratio == null
            ? null
            : [
                s.consistency,
                l.rep_consistency_label(_pPercent(c, ratio), w.done, w.eligible),
                if (w.excused > 0) s.excused(w.excused),
              ].join(', '),
        detail: l.rep_eligible(w.done, w.eligible),
        summary: _pStack([
          if (w.morningTotal != null || w.eveningTotal != null)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (w.morningTotal case final n?) total(true, n),
                if (w.eveningTotal case final n?) total(false, n),
              ],
            ),
          if (allPaused) _pNote(c, w.eligible == 0 ? l.rep_all_excused : l.rep_some_excused),
          if (w.empty) ...[
            _pNote(c, report.hasPrevious ? l.rep_empty : l.rep_building),
            _pButton(l.rep_today, () => c.go('/today'), style: ButtonVariant.tonal),
          ],
        ], GlowSpace.s8),
      ),
    );
  }
}

class _WeeklyProgress extends StatefulWidget {
  const _WeeklyProgress({
    required this.report,
    required this.session,
    required this.expanded,
    required this.margin,
  });
  final WeeklyCalculation report;
  final _ReportSession session;
  final bool expanded;
  final double margin;
  @override
  State<_WeeklyProgress> createState() => _WeeklyProgressState();
}

class _WeeklyProgressState extends State<_WeeklyProgress> {
  DateTime? selection;
  ActivitySeries series = ActivitySeries.both;
  bool firstView = true;

  @override
  void didUpdateWidget(_WeeklyProgress old) {
    super.didUpdateWidget(old);
    final w = widget.report.current;
    if (w.start != old.report.current.start) selection = null;
    firstView = false;
  }

  String _status(BuildContext c, ReportDay d) {
    final l = c.l;
    if (d.future) return l.rep_future;
    if (d.steps.isEmpty) return l.rep_unscheduled;
    if (d.eligible == 0)
      return d.steps.every((step) => step.reason == 'pause')
          ? l.today_none_steps
          : l.rep_not_counted;
    if (d.done == d.eligible) return l.common_done;
    if (d.done > 0) return l.today_partial;
    if (d.steps.any((s) => s.outcome == Outcome.skipped)) return l.today_skipped;
    return d.steps.any((s) => s.open) ? l.today_not_done : l.today_missed;
  }

  DayItem _day(BuildContext c, ReportDay d) {
    final l = c.l, s = ComponentStrings.of(c);
    final mark = d.future
        ? Icons.remove_rounded
        : d.steps.isEmpty
        ? Icons.more_horiz_rounded
        : d.eligible == 0
        ? Icons.pause_rounded
        : d.done == d.eligible
        ? Icons.check_rounded
        : d.done > 0
        ? Icons.contrast_rounded
        : Icons.radio_button_unchecked_rounded;
    final full = DateFormat.yMMMMEEEEd(l.localeName).format(d.date);
    return DayItem(
      d.date,
      DateFormat.E(l.localeName).format(d.date),
      d.future
          ? '$full, ${l.rep_future}'
          : l.rep_day_semantics(
              full,
              _status(c, d),
              d.rating == null ? s.missing : l.rep_rated,
            ),
      enabled: !d.future,
      statusIcon: mark,
      hasRating: d.future ? null : d.rating != null,
    );
  }

  void _change(int index) {
    final day = widget.report.current.week[index];
    if (!day.future) setState(() => selection = day.date);
  }

  Future<void> _open(ReportDay day) async {
    if (day.future || day.date.isAfter(context.readLog.today)) return;
    vaultLock();
    setState(() => selection = day.date);
    final edit = await sheet<bool>(context, (c) {
      final l = c.l, s = ComponentStrings.of(c);
      final recorded = c.readLog.checks.containsKey(day.date);
      return GlowSheet(
        title: DateFormat.yMMMMEEEEd(l.localeName).format(day.date),
        child: _pStack([
          GlowRow(
            title: l.rep_completion,
            detail: day.eligible == 0
                ? _status(c, day)
                : l.rep_eligible(day.done, day.eligible),
          ),
          for (final run in [
            (s.morning, day.completedIn('morning')),
            (l.rep_evening, day.completedIn('night')),
          ])
            GlowRow(title: run.$1, detail: run.$2?.toString() ?? l.rep_activity_unplanned),
          const Divider(height: 1),
          GlowRow(
            title: l.g_rating,
            detail: day.rating == null ? s.missing : '${day.rating}/5',
          ),
          GlowRow(title: l.g_breakouts, detail: day.count?.toString() ?? s.unknown),
        ], GlowSpace.s4),
        actions: [
          _pButton(
            recorded ? l.calendar_edited : l.calendar_checkin,
            () => Navigator.pop(c, true),
          ),
        ],
      );
    });
    if (edit == true && mounted) await editCheckin(context, day.date);
  }

  @override
  Widget build(BuildContext c) {
    final r = widget.report, w = r.current, l = c.l, s = ComponentStrings.of(c);
    final selected = w.visible.where((d) => d.date == selection).firstOrNull ?? w.visible.last;
    final dayIndex = w.week.indexOf(selected);
    final days = w.week;
    final format = NumberFormat.decimalPattern(l.localeName);
    String date(ReportDay d) => _pDay(c, d.date);
    String number(ReportDay d, int? n, String fallback) => d.future
        ? l.rep_future
        : n == null
        ? fallback
        : format.format(n);
    String am(ReportDay d) => number(d, d.completedIn('morning'), l.rep_activity_unplanned);
    String pm(ReportDay d) => number(d, d.completedIn('night'), l.rep_activity_unplanned);
    String rating(ReportDay d) => number(d, d.rating, s.missing);
    String count(ReportDay d) => number(d, d.count, s.unknown);
    ChartSelection focus(String title, String Function(ReportDay) value) => ChartSelection(
      week: w.start,
      title: title,
      ticks: [for (final d in days) DateFormat.E(l.localeName).format(d.date).substring(0, 1)],
      visible: w.visible.length,
      index: dayIndex,
      labels: [for (final d in days) '${date(d)} · ${value(d)}'],
      onChanged: _change,
      onDetails: () => _open(selected),
      firstView: firstView,
    );

    void showData(TableData data, String caption) {
      vaultLock();
      sheet<void>(
        c,
        (b) => GlowSheet(
          title: _pRange(b, w.start),
          child: ChartTable(data: data, caption: caption),
          actions: const [],
        ),
      );
    }

    final hasActivity = w.morningTotal != null || w.eveningTotal != null;
    final activity = ChartCard(
      title: l.rep_activity,
      summary: hasActivity ? l.rep_legend : '',
      viewDataLabel: l.rep_show_data,
      onViewData: (table) => showData(table, l.rep_activity),
      controls: !hasActivity
          ? null
          : ActivityFilter(
              value: series,
              both: l.rep_both,
              morning: s.morning,
              evening: l.rep_evening,
              onChanged: (v) => setState(() => series = v),
            ),
      plot: !hasActivity
          ? _pNote(c, l.rep_no_series)
          : ActivityBars(
              selection: focus(
                l.rep_activity,
                (d) => [
                  if (series != ActivitySeries.evening) '${s.morning} ${am(d)}',
                  if (series != ActivitySeries.morning) '${l.rep_evening} ${pm(d)}',
                ].join(' · '),
              ),
              series: series,
              days: [
                for (final d in days)
                  ActivityPoint(date(d), d.completedIn('morning'), d.completedIn('night')),
              ],
            ),
      table: TableData(
        [l.rep_date, s.morning, l.rep_evening],
        [
          for (final d in days) [date(d), am(d), pm(d)],
        ],
      ),
    );
    final ratings = ChartCard(
      title: l.rep_checkins,
      summary: w.ratings.isEmpty ? '' : l.rep_ratings_summary(w.ratings.length),
      viewDataLabel: l.rep_show_data,
      onViewData: (table) => showData(table, l.rep_checkins),
      plot: w.ratings.isEmpty
          ? _pStack([
              _pNote(c, l.rep_none),
              _pButton(
                '${date(selected)} · ${c.readLog.checks.containsKey(selected.date) ? l.calendar_edited : l.calendar_checkin}',
                () {
                  vaultLock();
                  editCheckin(c, selected.date);
                },
                style: ButtonVariant.tonal,
              ),
            ])
          : RatingLine(
              selection: focus(
                l.g_rating,
                (d) => d.rating == null ? rating(d) : '${l.g_rating} ${rating(d)}/5',
              ),
              points: [for (final d in days) PlotPoint(date(d), d.rating)],
              seriesLabel: '',
            ),
      table: TableData(
        [l.rep_date, l.g_rating],
        [
          for (final d in days) [date(d), rating(d)],
        ],
      ),
      footer: _trendView(c, r),
    );
    final a = r.previous.counts, b = w.counts;
    final counts = ChartCard(
      title: l.g_breakouts,
      summary: b.isEmpty ? '' : l.rep_count_summary,
      viewDataLabel: l.rep_show_data,
      onViewData: (table) => showData(table, l.g_breakouts),
      plot: b.isEmpty
          ? _pNote(c, l.rep_no_counts)
          : BreakoutBars(
              selection: focus(l.g_breakouts, (d) => '${l.g_breakouts} · ${count(d)}'),
              counts: [for (final d in days) PlotPoint(date(d), d.count)],
              coverage: '',
            ),
      table: TableData(
        [l.rep_date, l.g_breakouts],
        [
          for (final d in days) [date(d), count(d)],
        ],
      ),
      footer: _pStack([
        _pNote(
          c,
          r.hasPrevious
              ? l.rep_counts_both(a.length, b.length)
              : l.rep_count_coverage(b.length),
        ),
        if (r.compareCounts)
          _pNote(
            c,
            _sumSamples(a) == 0
                ? l.rep_count_baseline(_pMean(c, b))
                : l.rep_count_comparison(_pMean(c, a), _pMean(c, b)),
          ),
      ], GlowSpace.s4),
    );

    final overview = _ConsistencyHero(r, firstView);
    final strip = DailyActivity(
      selected: selected.date,
      days: [for (final d in days) _day(c, d)],
      onEdit: (day) => _open(days.firstWhere((d) => d.date == day)),
    );
    final details = widget.session.details;
    final disclosure = ReportTitles(
      label: (_) => l.rep_details,
      child: AnimatedSize(
        duration: c.motion.duration(180),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: ReportDisclosure(
          section: ReportSection.details,
          period: w.start,
          expanded: details.contains(w.start),
          onLock: vaultLock,
          onChanged: (v) => setState(() {
            if (v) {
              details.add(w.start);
            } else {
              details.remove(w.start);
            }
          }),
          builder: (b) => Padding(
            padding: const EdgeInsets.only(top: GlowSpace.s16),
            child: _pStack([_reportDetails(b, r), _reportMethod(b)]),
          ),
        ),
      ),
    );
    // Keep the period-scoped authenticated panel outside all crossfades.
    final photos = GlowCard(
      kind: CardKind.standard,
      child: VaultWeek(key: ValueKey(w.start), start: w.start),
    );
    Widget padded(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: widget.margin),
      child: child,
    );
    if (widget.expanded) {
      return padded(
        _pStack([
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _pStack([overview, strip, activity], GlowSpace.s16)),
              const SizedBox(width: GlowSpace.s16),
              Expanded(child: _pStack([ratings, counts], GlowSpace.s16)),
            ],
          ),
          disclosure,
          photos,
        ], GlowSpace.s16),
      );
    }
    return _pStack([
      padded(overview),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: strip),
      padded(_pStack([activity, ratings, counts, disclosure, photos], GlowSpace.s16)),
    ], GlowSpace.s12);
  }
}

Widget _reportDetails(BuildContext c, WeeklyCalculation report) {
  final l = c.l, g = c.log;
  final w = report.current;
  final skipped = <String, Map<String, int>>{}, excused = <String, Map<String, int>>{};
  for (final s in w.steps) {
    if (s.outcome != Outcome.skipped && s.outcome != Outcome.excused) continue;
    final map = s.outcome == Outcome.excused ? excused : skipped;
    final reasons = map.putIfAbsent(s.title, () => {});
    final reason = _stepReason(l, s);
    reasons[reason] = (reasons[reason] ?? 0) + 1;
  }
  final firstSeen = {for (final row in skipped.keys.indexed) row.$2: row.$1};
  final top = skipped.entries.toList()
    ..sort((a, b) {
      final order = _sumSamples(b.value.values.toList())
          .compareTo(_sumSamples(a.value.values.toList()));
      return order != 0 ? order : firstSeen[a.key]!.compareTo(firstSeen[b.key]!);
    });
  Widget step(MapEntry<String, Map<String, int>> entry) => GlowRow(
    title: entry.key,
    detail: [for (final a in entry.value.entries) l.rep_reason_count(a.key, a.value)]
        .join(' · '),
  );
  final end = w.visible.lastOrNull?.date ?? g.today;
  final sun = w.visible
      .where((day) => day.steps.any((s) => s.type == 'Sunscreen' && s.outcome == Outcome.done))
      .length;
  final freezes = w.visible.where((day) => g.freezes.contains(day.date)).length;
  final streak = g.streakSummary(end);
  final revised = report.changes.keys;
  return _pStack([
    _pTitle(c, l.rep_skipped),
    if (top.isEmpty) _pNote(c, l.rep_no_skips),
    for (final row in top.take(3)) step(row),
    if (excused.isNotEmpty) ...[
      _pTitle(c, l.rep_excused),
      _pNote(c, l.rep_not_counted),
      for (final row in excused.entries) step(row),
    ],
    _pTitle(c, l.rep_stats),
    // The weekly photo-day count belongs inside the authenticated photo stage.
    for (final stat in [
      (l.rep_streak, l.rep_activity_days(streak.current)),
      (l.rep_best, l.rep_activity_days(streak.best)),
      (l.rep_freezes, NumberFormat.decimalPattern(l.localeName).format(freezes)),
      (l.rep_sunscreen, l.rep_activity_days(sun)),
    ])
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: GlowSize.gap,
        children: [
          Text(stat.$1, style: c.type[TypeRole.body]),
          Text(stat.$2, style: c.type.tabular(TypeRole.titleSmall)),
        ],
      ),
    _pLink(
      c,
      l.calendar_title,
      () => showLogCalendar(c, end),
      detail: l.calendar_hint,
      icon: Icons.calendar_today_outlined,
    ),
    if (revised.isNotEmpty) ...[
      _pTitle(c, l.rep_revisions),
      for (final d in revised)
        _pNote(c, l.rep_revision(DateFormat.yMMMd(l.localeName).format(d))),
    ],
    const Divider(height: 1),
  ]);
}
