part of 'main.dart';

bool _hbAllowed(Log g) => g.permission == 'approximate' || g.permission == 'exact';
String _hbTimingNote(BuildContext c, Log g) => g.permission == 'exact'
    ? c.l.rm_exact
    : g.permission == 'approximate'
    ? c.l.today_reminders_late
    : c.l.today_reminders_off;
Future<bool?> _hbNotification(BuildContext c) async {
  final g = c.readLog;
  if (kDebugMode && !Reminders.attachedTo(g)) {
    // A widget fixture has no Android Activity and never requests permission.
    return sheet<bool>(
      c,
      (b) => GlowSheet(
        title: b.l.rm_request,
        child: _hbText(b, b.l.rm_choose),
        actions: [
          _hbButton(b.l.rm_allow, () => Navigator.pop(b, true)),
          _hbButton(b.l.rm_deny, () => Navigator.pop(b, false), ButtonVariant.secondary),
        ],
      ),
    );
  }
  final result = await Reminders.perform(g, ReminderOperation.request);
  if (result == null) {
    if (c.mounted) toast(c, c.l.rm_unavailable);
    return false;
  }
  return result.notifications && result.channel;
}

Future<void> _hbSystem(BuildContext c, ReminderOperation action) async {
  final result = await Reminders.perform(c.readLog, action);
  if (c.mounted && result == null) toast(c, c.l.rm_open_error);
}

Future<String?> _hbTiming(BuildContext c) async {
  final g = c.readLog;
  if (Reminders.status(g)?.exact == true) return 'exact';
  final choice = await sheet<String>(
    c,
    (b) => GlowSheet(
      title: b.l.rm_time,
      child: _hbStack([
        Text(b.l.onb_rem_exact_body),
        Text(b.l.rm_approx_warning),
        _hbText(b, b.l.rm_choose),
      ]),
      actions: [
        _hbButton(b.l.rm_approx, () => Navigator.pop(b, 'approximate')),
        _hbButton(b.l.rm_alarm, () => Navigator.pop(b, 'settings'), ButtonVariant.secondary),
      ],
    ),
  );
  if (choice != 'settings' || !c.mounted) return choice;
  return _hbExact(c);
}

Future<String> _hbExact(BuildContext c) async {
  final g = c.readLog;
  await _hbSystem(c, ReminderOperation.openExact);
  return Reminders.status(g)?.exact == true ? 'exact' : 'approximate';
}

Future<void> _hbPermission(BuildContext c) async {
  final g = c.readLog;
  if (!_hbAllowed(g)) {
    final allow = await _hbNotification(c);
    if (!c.mounted || allow == null) return;
    g.change(
      () => g.permission = !allow
          ? 'denied'
          : Reminders.status(g)?.exact == true
          ? 'exact'
          : 'approximate',
    );
    if (!allow) {
      toast(c, c.l.today_reminders_off);
      return;
    }
  }
  final timing = await _hbTiming(c);
  if (c.mounted && timing != null) g.change(() => g.permission = timing);
}

Future<int?> _hbPickDay(BuildContext c, String title, int value) => sheet<int>(
  c,
  (b) => GlowSheet(
    title: title,
    actions: const [],
    child: _hbRadio<int>(
      [for (int i = 1; i <= 7; i++) Choice(i, _hbWeekday(i))],
      value,
      (i) => Navigator.pop(b, i),
    ),
  ),
);

class _Reminders extends StatelessWidget {
  const _Reminders();
  @override
  Widget build(BuildContext c) {
    final g = c.log, l = c.l;
    final actual = Reminders.status(g);
    void change(VoidCallback act) {
      if (!g.save(act)) toast(c, l.common_save_error);
    }

    Widget day(String title, int initial, ValueChanged<int> callback) => GlowRow(
      title: title,
      detail: _hbWeekday(initial),
      onTap: () async {
        final result = await _hbPickDay(c, title, initial);
        if (c.mounted && result != null) change(() => callback(result));
      },
    );
    void quiet(bool start, int value) {
      if (value == (start ? g.quietEnd : g.quietStart)) {
        toast(c, l.rm_invalid_quiet);
        return;
      }
      change(() {
        if (start) {
          g.quietStart = value;
        } else {
          g.quietEnd = value;
        }
      });
    }

    return _hbPage(
      c,
      title: l.hb_status,
      children: [
        _hbText(c, l.rm_simulation),
        if (Reminders.attachedTo(g) && (actual == null || actual.repair || actual.pending))
          GlowBanner(kind: BannerKind.warning, text: l.rm_repair),
        if (g.permission == 'approximate') _hbText(c, l.rm_approx_warning),
        GlowRow(
          leading: GlowGlyph.info,
          title: l.today_reminder_status,
          detail: _hbTimingNote(c, g),
          onTap: () => c.push('/more/reminder-status'),
        ),
        if (g.permission != 'exact')
          _hbButton(
            g.permission == 'denied'
                ? l.rm_open_system
                : _hbAllowed(g)
                ? l.rm_timing
                : l.onb_rem_allow,
            () => g.permission == 'denied'
                ? _hbSystem(c, ReminderOperation.openNotifications)
                : _hbPermission(c),
            ButtonVariant.tonal,
          ),
        _hbHeading(c, ComponentStrings.of(c).routine, TypeRole.title),
        if (g.plans.isEmpty) _hbText(c, l.rm_disabled),
        for (final p in g.plans)
          GlowRow(
            title: p.name,
            detail: [
              clockText(c, p.minute),
              _hbSchedule(c, p.days),
              p.remind ? _hbTimingNote(c, g) : l.common_off,
              if (p.remind) '${l.hb_snooze} ${l.hb_minutes(p.snooze)}',
            ].join(' · '),
            onTap: () => c.push('/routine/${p.id}'),
          ),
        const Divider(),
        _hbHeading(c, l.rm_photo, TypeRole.title),
        GlowSwitch(
          label: l.rm_photo,
          value: g.photoReminder,
          onChanged: (v) => change(() => g.photoReminder = v),
        ),
        if (g.photoReminder || g.weekly) ...[
          day(l.rm_photo_day, g.photoDay, (i) => g.photoDay = i),
          _hbClock(c, l.hb_time, g.photoMinute, (m) => change(() => g.photoMinute = m)),
        ],
        GlowSwitch(
          label: l.rm_post,
          value: g.weekly,
          onChanged: (v) => change(() => g.weekly = v),
        ),
        if (g.photoReminder && g.weekly) _hbText(c, l.rm_combined),
        const Divider(),
        _hbHeading(c, l.rm_nudge, TypeRole.title),
        GlowSwitch(
          label: l.rm_follow,
          value: g.followUp,
          onChanged: (v) => change(() => g.followUp = v),
        ),
        _hbText(c, l.rm_follow_hint),
        GlowCard(
          kind: CardKind.inset,
          child: _hbStack([
            GlowStepper(
              label: l.rm_budget,
              value: g.budget,
              min: 0,
              max: 5,
              onChanged: (n) => change(() => g.budget = n),
            ),
            _hbText(c, l.rm_budget_hint(g.budget, actual?.spent ?? 0)),
            _hbText(c, g.budget == 0 ? l.rm_budget_zero : l.rm_budget_detail),
          ]),
        ),
        GlowSwitch(
          label: l.rm_quiet,
          value: g.quietHours,
          onChanged: (v) => change(() => g.quietHours = v),
        ),
        _hbText(c, l.rm_quiet_hint),
        if (g.quietHours) ...[
          _hbClock(c, l.rm_start, g.quietStart, (m) => quiet(true, m)),
          _hbClock(c, l.rm_end, g.quietEnd, (m) => quiet(false, m)),
        ],
        const Divider(),
        day(l.rm_week, g.weekStart, (i) => g.weekStart = i),
        _hbText(c, l.rm_week_hint),
      ],
    );
  }
}

class _Health extends StatefulWidget {
  const _Health();
  @override
  State<_Health> createState() => _HealthState();
}

class _HealthState extends State<_Health> {
  bool expanded = false;
  late Log g;
  late int checked;
  int seconds = 0;
  Timer? display;
  bool requesting = false, unavailable = false;
  @override
  void initState() {
    super.initState();
    g = context.readLog;
    checked = g.minute;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && Reminders.attachedTo(g)) _update(ReminderOperation.status);
    });
  }

  @override
  void dispose() {
    display?.cancel();
    super.dispose();
  }

  Future<void> _update(ReminderOperation operation) async {
    if (requesting) return;
    if (operation == ReminderOperation.sendTest) setState(() => requesting = true);
    final result = await Reminders.perform(g, operation);
    if (!mounted) return;
    display?.cancel();
    setState(() {
      requesting = false;
      unavailable = result == null;
      checked = g.minute;
      seconds = result?.testSeconds ?? 0;
    });
    // This ticks the visible label only. The OS owns the test, including
    // when this screen is closed. A zero count never means it was posted.
    if (seconds == 0 || result?.test != ReminderTest.pending) return;
    final initial = seconds;
    display = Timer.periodic(const Duration(seconds: 1), (tick) {
      if (!mounted || tick.tick >= initial) {
        tick.cancel();
        if (mounted) {
          setState(() => seconds = 0);
          _update(ReminderOperation.status);
        }
      } else {
        setState(() => seconds = initial - tick.tick);
      }
    });
  }

  @override
  Widget build(BuildContext c) {
    final l = c.l;
    c.log;
    final actual = Reminders.status(g);
    final allowed = actual?.notifications ?? _hbAllowed(g);
    final channel = actual?.channel ?? allowed;
    final waiting = actual?.test == ReminderTest.pending;
    final testMessage = switch (actual?.test) {
      ReminderTest.failed => l.rm_test_fail,
      ReminderTest.onTime => l.rm_test_attempt,
      ReminderTest.late => l.rm_late,
      ReminderTest.uncertain => l.rm_unconfirmed,
      ReminderTest.pending when seconds <= 0 => l.rm_unconfirmed,
      _ => null,
    };
    Widget status(String title, String detail, {bool? good, VoidCallback? action}) => Material(
      key: ValueKey(title),
      color: Colors.transparent,
      child: InkWell(
        onTap: action,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            spacing: 12,
            children: [
              ExcludeSemantics(
                child: AnimatedSwitcher(
                  duration: c.motion.fast,
                  child: Icon(
                    good == null
                        ? Icons.info_outline_rounded
                        : good
                        ? Icons.check_circle_outline_rounded
                        : Icons.warning_amber_rounded,
                    key: ValueKey(good),
                    color: good == false ? c.ink.warning : c.ink.accent,
                  ),
                ),
              ),
              Expanded(
                child: _hbStack([
                  _hbHeading(c, title),
                  _hbText(c, detail, color: good == false ? c.ink.warning : c.ink.text2),
                ], gap: 4),
              ),
              if (action != null) const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
    return _hbPage(
      c,
      title: l.today_reminder_status,
      children: [
        Text(l.rm_notice),
        if (unavailable || actual?.repair == true || actual?.pending == true)
          GlowBanner(
            kind: BannerKind.warning,
            text: unavailable ? l.rm_unavailable : l.rm_repair,
          ),
        status(
          l.rm_notifications,
          allowed
              ? l.rm_allowed
              : g.permission == 'denied'
              ? l.rm_blocked
              : l.common_off,
          good: allowed,
          action: () => g.permission == 'off'
              ? _hbPermission(c)
              : _hbSystem(c, ReminderOperation.openNotifications),
        ),
        status(
          l.rm_channel,
          channel ? l.common_on : l.rm_channel_help,
          good: channel,
          action: () => _hbSystem(c, ReminderOperation.openChannel),
        ),
        status(
          l.rm_time,
          !allowed || !channel || g.permission == 'off'
              ? l.common_off
              : g.permission == 'exact'
              ? l.rm_exact
              : l.rm_inexact,
          good: g.permission == 'exact',
          action: g.permission == 'exact' ? null : () => _hbPermission(c),
        ),
        if (g.permission == 'approximate')
          GlowBanner(
            kind: BannerKind.warning,
            text: l.rm_approx_warning,
            action: ActionSpec(l.rm_timing, () => _hbPermission(c)),
          ),
        status(
          l.rm_saver,
          actual == null
              ? l.rm_unavailable
              : actual.restricted
              ? l.rm_restricted
              : actual.saver
              ? l.common_on
              : l.common_off,
          good: actual == null ? null : !(actual.restricted || actual.saver),
          action: () => _hbSystem(c, ReminderOperation.openBattery),
        ),
        status(l.rm_dnd, l.rm_silence),
        status(l.rm_last, l.rm_today(clockText(c, checked))),
        if (actual != null)
          status(
            l.rm_attempt_counts,
            l.rm_attempt_summary(
              actual.onTime,
              actual.late,
              actual.missed,
              actual.blocked,
              actual.unknown,
            ),
          ),
        if (testMessage != null)
          GlowBanner(
            kind: g.testFailed ? BannerKind.warning : BannerKind.info,
            text: testMessage,
          ),
        _hbButton(
          requesting
              ? l.rm_checking
              : waiting && seconds > 0
              ? l.rm_test_pending(seconds)
              : waiting
              ? l.rm_check_again
              : g.testFailed
              ? l.rm_test_retry
              : l.rm_send,
          requesting || waiting && seconds > 0
              ? null
              : () => _update(waiting ? ReminderOperation.status : ReminderOperation.sendTest),
        ),
        _hbText(c, l.rm_test_note),
        GlowAccordion(
          title: l.rm_help,
          expanded: expanded,
          onChanged: (v) => setState(() => expanded = v),
          child: _hbStack([
            _hbText(c, l.rm_problems, role: TypeRole.body),
            for (final pair in [
              ('Xiaomi', l.rm_mi),
              ('Oppo', l.rm_oppo),
              ('Vivo', l.rm_vivo),
              ('Samsung', l.rm_samsung),
              ('OnePlus', l.rm_oppo),
              ('Huawei', l.rm_huawei),
              (l.rm_other, l.rm_problems),
            ])
              GlowRow(title: pair.$1, detail: pair.$2),
            _hbButton(l.rm_open_system, () async {
              if (!await external(HostAction.notifications) && c.mounted)
                toast(c, l.rm_open_error);
            }, ButtonVariant.secondary),
          ]),
        ),
      ],
    );
  }
}
