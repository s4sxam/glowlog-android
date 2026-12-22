part of 'main.dart';

enum HostAction { secure, dial, language, settings, textSize, notifications, awake, sleep }

Future<bool> external(HostAction action) async {
  if (kDebugMode && _vSnapshots.isNotEmpty) return false;
  try {
    return await const MethodChannel('dev.quietlight.glowlog/host')
            .invokeMethod<bool>(action.name) ??
        false;
  } on PlatformException {
    return false;
  } on MissingPluginException {
    return false;
  }
}

String clockText(BuildContext c, int minute) => MaterialLocalizations.of(c).formatTimeOfDay(
  TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
  alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(c),
);
void toast(BuildContext c, String message, {VoidCallback? undo}) {
  final messenger = ScaffoldMessenger.maybeOf(c);
  if (messenger == null) return;
  messenger.removeCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      elevation: 0,
      persist: undo != null && MediaQuery.accessibleNavigationOf(c),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(GlowRadius.m)),
      backgroundColor: c.ink.text,
      content: Text(message, style: c.type[TypeRole.bodySmall].copyWith(color: c.ink.bg)),
      duration: Duration(seconds: undo == null ? 4 : 6),
      behavior: SnackBarBehavior.floating,
      action: undo == null
          ? null
          : SnackBarAction(label: c.l.common_undo, textColor: c.ink.bg, onPressed: undo),
    ),
  );
}

Future<bool> confirm(
  BuildContext c,
  String title,
  String body,
  String action, {
  bool destructive = false,
}) async =>
    await showDialog<bool>(
      context: c,
      animationStyle: c.motion.reduce ? AnimationStyle.noAnimation : null,
      useRootNavigator: true,
      builder: (c) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(c.l.common_cancel)),
          GlowButton(
            variant: destructive ? ButtonVariant.finalDestructive : ButtonVariant.primary,
            label: action,
            onPressed: () => Navigator.pop(c, true),
          ),
        ],
      ),
    ) ??
    false;

Future<T?> sheet<T>(BuildContext c, WidgetBuilder builder, {bool dismissible = true}) async {
  final previous = FocusManager.instance.primaryFocus;
  final value = await showModalBottomSheet<T>(
    context: c,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    enableDrag: dismissible,
    isDismissible: dismissible,
    sheetAnimationStyle: AnimationStyle(
      duration: c.motion.sheetEnter,
      reverseDuration: c.motion.sheetExit,
    ),
    builder: (c) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(c).bottom),
      child: Builder(builder: builder),
    ),
  );
  if (previous?.context?.mounted == true && previous!.canRequestFocus) previous.requestFocus();
  return value;
}

void openSession(BuildContext c, Occurrence o) {
  final g = c.readLog;
  if (g.find(o.id) != o) {
    toast(c, c.l.today_stale);
    return;
  }
  if (!o.started && !o.closed) g.change(() => o.started = true);
  c.push('/session/${o.id}');
}

class QuickCheck extends StatefulWidget {
  const QuickCheck({super.key, this.day, this.onDefer});
  final DateTime? day;
  final VoidCallback? onDefer;
  @override
  State<QuickCheck> createState() => _QuickCheckState();
}

class _QuickCheckState extends State<QuickCheck> {
  bool failed = false;
  @override
  Widget build(BuildContext c) {
    final g = c.log, l = c.l, d = widget.day ?? g.today;
    final before = g.checks[d];
    // An entry may contain a count (including zero), note, or irritation
    // without a rating. Keep Edit available for those records too.
    if (widget.onDefer == null && before != null && before.rating == null) {
      return Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            before.count == null ? l.rate_success : l.today_count(before.count!),
            style: c.type[TypeRole.titleSmall],
          ),
          GlowButton(
            variant: ButtonVariant.text,
            label: l.common_edit,
            onPressed: () => editCheckin(c, d),
          ),
        ],
      );
    }
    return QuickRating(
      value: before?.rating,
      placement: widget.onDefer == null ? RatingPlacement.today : RatingPlacement.finish,
      error: failed ? l.rate_cancel_error : null,
      onEdit: () => editCheckin(c, d),
      onDefer: widget.onDefer,
      onRate: (rating) {
        if (g.checks[d] != before || before?.rating == rating) return;
        final next = (before?.copy() ?? Checkin())..rating = rating;
        final ok = g.save(() => g.record(d, next));
        setState(() => failed = !ok);
        if (!ok) return;
        if (g.haptics) HapticFeedback.selectionClick();
        toast(
          c,
          l.rate_success,
          undo: () {
            if (g.checks[d] == next) {
              g.change(() => g.record(d, before));
            } else if (c.mounted) {
              toast(c, l.rate_undo_error);
            }
          },
        );
      },
    );
  }
}

Future<void> editCheckin(BuildContext c, DateTime day) async {
  final g = c.readLog, d = dateOnly(day);
  if (d.isAfter(g.today)) return;
  final before = g.checks[d];
  final next = before?.copy() ?? Checkin();
  bool dirty = false, failed = false;
  final notes = TextEditingController(text: next.note);
  final focus = FocusNode();
  final result = await sheet<bool>(
    c,
    (b) => StatefulBuilder(
      builder: (b, set) {
        final l = b.l, s = ComponentStrings.of(b);
        void change(VoidCallback fn) => set(() {
          dirty = true;
          fn();
        });
        void commit(bool remove) {
          if (g.checks[d] != before ||
              !g.save(() {
                next.note = notes.text;
                g.record(d, remove ? null : next);
              })) {
            set(() => failed = true);
            return;
          }
          Navigator.pop(b, remove);
        }

        final isToday = d == g.today;
        return GlowSheet(
          title: l.rate_details,
          dirtyGuard: () async =>
              !(dirty || notes.text != next.note) ||
              await confirm(
                b,
                l.rate_discard,
                l.rate_discard_body,
                l.rate_discard_action,
                destructive: true,
              ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(
                DateFormat.yMMMMEEEEd().format(d),
                style: b.type[TypeRole.bodySmall].copyWith(color: b.ink.text2),
              ),
              Text(
                isToday ? l.today_rating_prompt : l.rate_edit_past,
                style: b.type[TypeRole.titleSmall],
              ),
              RatingControl(
                value: next.rating,
                words: [s.veryRough, s.rough, s.okay, s.good, s.veryGood],
                onChanged: (n) => change(() => next.rating = n),
              ),
              const Divider(height: 1),
              Row(
                children: [
                  Expanded(child: Text(l.rate_count, style: b.type[TypeRole.titleSmall])),
                  if (next.count != null)
                    Flexible(
                      child: GlowButton(
                        variant: ButtonVariant.text,
                        label: l.rate_unknown,
                        onPressed: () => change(() => next.count = null),
                      ),
                    ),
                ],
              ),
              BreakoutStepper(
                count: next.count,
                onCount: (n) => change(() => next.count = n),
                onBegin: () {},
              ),
              const Divider(height: 1),
              GlowSwitch(
                label: isToday
                    ? l.today_irritated
                    : l.rate_irritated_past(DateFormat.MMMd().format(d)),
                value: next.irritated,
                onChanged: (v) {
                  change(() => next.irritated = v);
                  if (isToday && v) showSafety(b);
                },
              ),
              if (!isToday || next.irritated)
                GlowButton(
                  variant: ButtonVariant.text,
                  label: l.rate_irritated_now,
                  onPressed: () => showSafety(b),
                ),
              GlowField(
                label: l.common_note,
                controller: notes,
                focusNode: focus,
                helper: l.rate_notes_helper,
                limit: 280,
                multiline: true,
              ),
              if (before != null)
                GlowButton(
                  variant: ButtonVariant.text,
                  label: l.common_delete,
                  onPressed: () async {
                    if (await confirm(
                          b,
                          l.rate_delete,
                          l.rate_delete_impact,
                          l.common_delete,
                          destructive: true,
                        ) &&
                        b.mounted)
                      commit(true);
                  },
                ),
              if (failed) GlowBanner(kind: BannerKind.error, text: l.rate_cancel_error),
            ],
          ),
          actions: [
            GlowButton(
              variant: ButtonVariant.primary,
              label: l.common_save,
              onPressed: () => commit(false),
            ),
          ],
        );
      },
    ),
    dismissible: false,
  );
  if (result != null && c.mounted) {
    toast(
      c,
      result ? c.l.rate_deleted : c.l.rate_success,
      undo: () {
        if (g.checks[d] == (result ? null : next)) g.change(() => g.record(d, before));
      },
    );
  }
  // Sheet owns the fields until the reverse transition has ended.
  await Future<void>.delayed(const Duration(milliseconds: 300));
  notes.dispose();
  focus.dispose();
}
