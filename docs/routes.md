# GlowLog route coverage

This is a source review against `FRONTEND_ARCHITECTURE.md` §9 for the Android v1.0 beta, P1–P4. It does not certify device behavior, accessibility or security. **Only debug builds run the journeys below.** The router sends profile and release builds to the unavailable state at `/launch`.

**UI** means Flutter implements the interaction with the current in-memory model. **Preview** means a synthetic capability supplies the result. **Partial** identifies a remaining gap in an implemented flow. **Absent** identifies a missing interaction. All model changes are session-local. The source column names files in [app/lib](../app/lib). [main.dart](../app/lib/main.dart) owns routing, [model.dart](../app/lib/model.dart) holds shared state and [common.dart](../app/lib/common.dart) hosts shared sheets and messages.

## Launch and onboarding

| §9 route or state | Source | Coverage |
| --- | --- | --- |
| Splash, `/launch`, updating data, recovery | main.dart, gallery.dart | **Partial** — Brand gate, migration, storage failure, retry and diagnostics link. Migration and errors are fixtures. A limited diagnostics sheet shows the build and failure code without opening a branch. No database bootstrap. |
| Cold, warm, restored and notification entry | main.dart | **Partial** — Age and setup guards, branch stacks, lock on background, clock refresh and stale session redirection. No persisted restoration or Android intent coordinator. |
| O1 `/onboarding/welcome`, privacy, O1b `/age-confirm`, O1c `/under18` | habits.dart, progress.dart | **UI** — Year validation, privacy sheet, ambiguous-year confirmation, closed state, correction and exit. |
| O2 `/skin`, O3 `/times` | habits.dart | **UI** — Profile and concerns, starter preview, template choice, time pickers and routine toggles. |
| O4 `/reminders`, O5 `/ready` | habits.dart, habits_reminders.dart | **Preview** — Rationale, refusal, approximate or exact timing, summary, edit and setup commit. No OS permission round trip, durable checkpoint or delivery queue. |
| `/debug/gallery` | gallery.dart, gallery_components.dart | **Partial** — Searchable component samples, journey fixtures and display controls. Sample controls can be inert. The catalog does not enumerate every state or a dedicated Q8 journey. |

## Today, sessions and check-in

| §9 route or state | Source | Coverage |
| --- | --- | --- |
| `/today` S1–S4 | today.dart | **UI** — First routine, continue, finished day, unscheduled day, manual picker and empty-plan link. |
| S5a, S5b, S6 | today.dart, progress.dart | **UI** — Passed reminder, welcome back, skip reasons, pause and adjacent-day suggestion. Reminder status comes from the preview model. |
| Schedule, clusters, review, streak and freeze | today.dart, model.dart | **UI** — Day Arc, Day Line or schedule sheet, step outcomes, freeze offer, decline and history. |
| Reminder notice and Photo Day | today.dart, vault.dart | **Partial** — Timing status, failed test before freeze, first-photo or Photo Day link to the Vault gate. No live delivery health or per-occurrence dismissal ledger. |
| `/session/:occurrenceId` | main.dart, habits_session.dart | **UI** — Validate occurrence and supplied generation, start or resume, skip reason, irritation link, leave, review, undo, finish, streak and one daily rating prompt. |
| Timer and interruption | habits_session.dart | **Partial** — Elapsed-time countdown, add time, pause, reset, restart and keep-awake request. No persisted boot identity, process-death recovery or background alarm. |
| Quick rating, details and past edits | common.dart, progress.dart | **UI** — Rating and undo, nullable count, irritation, note, save failure, deletion and historical revisions from weekly activity. |

## Routines, products and safety

| §9 route or state | Source | Coverage |
| --- | --- | --- |
| `/routine`, `/routine/:id` | habits_editor.dart | **UI** — Empty list, reminders, duplicate, archive and undo, weekday and time choices, snooze, reorder, review changes and dirty exit. |
| `/routine/:id/step/:stepId`, `/routine/templates` | habits_editor.dart, habits.dart | **UI** — Draft fields, type, active tag, icon, duration and days. Three starter templates, apply and replacement review. |
| `/routine/products`, `/routine/products/new` | progress.dart | **UI** — Product history, dated start, stop and replacement entries, notes and patch-test sheet. **Preview** — Reminder availability and budget feedback only. |
| Irritation, urgent and emergency states | progress.dart, common.dart | **UI** — Local checklist and highest-priority banner, explicit empty-dialer handoff and fallback text. Market and clinical approvals remain open. |
| Pause offer, barrier routine, last day and manual pause | progress.dart, today.dart, model.dart | **UI** — Affected or untagged steps, gentle routine, excused steps, end confirmation, extension and 7/14/28-day or open-ended manual pause. No native reminder rescheduling. |

## Vault and Fair Photo

All credential and photo flows here use disposable fixtures. The app requests a secure window and uses revocable session access. No real credentials, camera frames, protected files or OS file grants back these flows.

| §9 route or state | Source | Coverage |
| --- | --- | --- |
| `/vault` gate and intro | vault.dart | **Preview** — Intro, capture or import, privacy limits, lock, delayed retry, storage error, timeline and privacy cover. |
| `/vault/setup/lock`, write and confirm | vault.dart | **Preview** — PIN or passphrase, reveal and record code, two-group challenge, stop and retry. Write and confirm are internal stages. Direct `/vault/setup/write` and `/vault/setup/confirm` links cannot resume setup. No durable interrupted-commit verification. |
| Forgotten credential, recovery, biometrics | vault.dart | **Preview** — Unlock help, return to Today, recovery challenge and new credential. **Absent** — Strong biometric enrollment, native unlock and persisted lockout counters. |
| Timeline, set start and angle changes | vault_media.dart | **Preview** — Grouped grid, angle filters, more items, product markers, selection, capture set and incomplete-set continuation. |
| `/vault/camera/:angle`, checks and options | vault_media.dart | **Preview** — Guide, ghost controls, simulated quality, permission, storage and unavailable states. No live camera or model. |
| Review and set completion | vault_media.dart | **Preview** — Previous shot, quality breakdown, note, retake, keep, retry, saved tiles and eligible comparison. |
| `/vault/photo/:photoId`, details and notes | vault_media.dart | **Preview** — Original view, same-angle neighbors, zoom, read error, quality, events, note draft and deletion. |
| `/vault/compare?a=&b=` | vault_media.dart | **Preview** — Validated same-angle pair, date change, same-area confirmation, quality warning, divider, presets, zoom, pan and originals. Route parameters alone grant no access. |
| `/vault/import` | vault_media.dart | **Preview** — Batch of 1–20 sample items, date and angle, item progress, failure, retry and quality check. No OS picker, decoding or external original removal. |
| `/vault/export/:photoId`, single and multi-delete | vault_media.dart | **Preview** — Warning, confirmation, result and fixture deletion. No document write or protected-file cleanup. |

## Reports, More and notifications

| §9 route or state | Source | Coverage |
| --- | --- | --- |
| `/reports`, `/reports/weekly/:periodStart`, `/reports/history` | progress.dart | **Partial** — Weekly periods, invalid dates, current or empty week, consistency, trend and insufficient samples. History rows show range, consistency, trend, rule version and recorded weekly edit counts. Historical rules are fixed at v1 in this preview. |
| Progress, details and method | progress.dart | **UI** — Daily edits, chart and table views, skip reasons, statistics, calculation method and revisions. |
| Locked weekly photos | vault.dart, vault_media.dart | **Preview** — Separate unlock, period-specific pair, comparison and relock on period change. |
| `/more`, `/more/skin`, `/more/privacy` | progress.dart | **UI** — Grouped settings, attention states, profile, safety flag, manual pause, protection and limitations. |
| `/more/vault`, `/more/recovery` | vault.dart | **Preview** — Fresh proof, change credential, regenerate code, idle timeout, lock now, protection status and backup disclosure. Biometrics unavailable. |
| `/more/reminders`, `/more/reminder-status` | habits_reminders.dart | **Preview** — Routine links, Photo Day, combined weekly reminder, follow-up, budget, quiet hours, week start, channel and permission choices, test countdown, failures and help. |
| OS notifications and actions | main.dart, habits_reminders.dart | **Absent** — No Kotlin scheduler, notification posting, action receivers or real test delivery. Only internal session links exercise generation checks. |
| `/more/appearance`, `/more/language` | progress.dart | **UI** — System theme, motion, haptics, timer auto-start, text-size and language settings handoffs. English only. |
| `/more/data`, photos-only and all-data wipe | progress.dart, vault.dart | **Preview** — Scope, external-copy warning, authorization, typed confirmation and reset. No durable wipe journal. |
| `/more/diagnostics`, `/more/about` | progress.dart | **Partial** — Selectable diagnostic categories, preview, clipboard copy, version, method, review status and licenses. File export and feedback email are unavailable. |

[MainActivity.kt](../app/android/app/src/main/kotlin/dev/quietlight/glowlog/MainActivity.kt) implements the Android secure-window flag, keep-awake control, empty dialer and system settings handoffs. Device verification is separate from this source review.

P5 product experiments, backup and restore, monthly reports, extra exports, Shelf, badges, Learn and additional preferences are outside beta navigation. P6–P7 reserved surfaces are also excluded.
