# GlowLog v1.0 acceptance record

Master v5 §§24 and 34. Implementation evidence and device evidence are separate.

## Integrated internal build

Use this table together with [verification](VERIFICATION.md) and the [current screen review](UI_UX_QUALITY.md). See the [app tests](appTest.txt), [22 shared tests](components.txt) and [21 JVM tests](android-tests.json). The eight [journal checks](journal.txt) are a subset of the app suite. The physical device and review dependencies in the matrix still apply.

| IDs | Additional evidence for this build |
|---|---|
| S1, AC-R2, AC-V5, AC-X2 | JournalDatabase.open copies a read-only Pigeon reply before passing key bytes to Drift. The regression in journal_test.dart uses the generated codec, writes an encrypted routine, closes the file and recovers the routine through a second open. Diagnostics omit raw exception text. |
| AC-M1, AC-M2, AC-A5 | `lib/habits_session.dart`, `lib/reminders.dart`, `test/session_recovery_test.dart`. Five new checks cover preserving a failed skip, expiry without completion, extension limits, confirmation before switching timers, and an occurrence-specific reminder route that rejects a later step. |
| AC-D1 | `VaultRetirement.kt` and three `VaultRetirementTest` JVM cases check retired objects, sidecars, unknown directories, absent authority and preservation of active data. Device interruption during key retirement remains open. |
| AC-V6, AC-V7 | `VaultSession.kt` and two `VaultSessionTest` JVM cases cover idle expiration even if the handler is late, extension before the deadline, page replacement and revocation. Camera races and real biometric enrollment remain open. |
| AC-L1, AC-L2 | `tool/check_apk.mjs` rejected an earlier build with incomplete 32-bit libraries. [Final binary inspection](apk.json) confirms two complete ABIs, ten aligned ELF libraries, ZIP alignment, allowed permissions, no Internet, and notices. See also [signature](signature.txt) and [binary manifest dump](release-manifest.txt). |
| AC-X1, AC-X2 | The widget suite covers compact screens, large text, denial, retry, and offline setup. The separately signed test harness in `tool/device` checks the release Activity and storage. See the verification report for actual execution. |

| ID | Required behavior | Master §§ | Evidence |
|---|---|---|---|
| AC-R1 |  Given a template chosen at onboarding, when onboarding ends, then Morning and Night routines exist with ≥ 3 steps each and alarms are scheduled at the chosen times. | 8, 31, 33.1 | habits.dart → _hbPlans / finish and reminders.dart → reminderPlan. habits_test.dart and reminder_projection_test.dart exercise setup. OS scheduling needs an installed target. |
| AC-R2 |  Given a routine is edited, then a new RoutineVersion exists and yesterday's log still shows yesterday's step names. | 8, 31, 33.1 | habits_editor.dart, model.dart → replan and journal.dart → routine_version. journal_test.dart exercises old version retention and uniqueness. |
| AC-R3 |  Drag-reordered steps keep their order after the app is killed and reopened. | 8, 31, 33.1 | habits_test.dart exercises accessible movement. journal_test.dart reopens reversed steps. Verify touch drag and force-kill on hardware. |
| AC-M1 |  Skipping a step for "irritation" leaves the Consistency Score unchanged (excluded from the denominator). | 8, 31 | habits_session.dart → _commit sets excused. habits_test.dart and journal_test.dart cover denominator changes. |
| AC-M2 |  A timed step keeps the screen awake while counting, and posts a notification at timer end if the app is backgrounded. | 8, 31 | TimerStateData, MainActivity.kt and AlarmEngine.kt. habits_test.dart and reminder_projection_test.dart cover monotonic state and projection. Wake flag and background end need device observation. |
| AC-A1 |  After a reboot, the generic alarm is rescheduled from the minimal Direct Boot index even before device unlock when supported; after unlock reconcile from App DB. Explicit force-stop is a documented limitation. | 14.5, 31 | AlarmReceiver.kt, AlarmJournal.kt. Device-protected projection implemented. Locked reboot unverified. Unlock and reopen is the current support boundary. |
| AC-A2 |  With exact-alarm permission denied, the fallback note is visible and inexact reminders are still scheduled. | 14.5, 31 | habits_reminders.dart, AlarmAndroid.kt. Permission routes and fallback implemented. Check exact-alarm revoke and actual posting on a device. |
| AC-A3 |  After a timezone or DST change, alarms fire at the same local clock time. | 14.5, 31 | AlarmPolicy.kt. JVM policy tests passed for clock, gap and overlap. Cross-zone travel on an installed build remains open. |
| AC-A4 |  App-initiated nudges never exceed 3 per day by default; routine alarms are not counted. | 14.5, 31 | AlarmEngine.kt and AlarmPolicy.kt. JVM policy tests passed for the default three-nudge cap. OEM delivery and process-death counters need observation. |
| AC-V1 |  The first photo triggers lock setup, then recovery-code confirmation; the user cannot continue until they confirm. | 9, 32 | VaultActivity.kt and VaultStore.kt. Native setup and recovery confirmation. Widget tests of the old preview do not establish native acceptance. |
| AC-V2 |  After 5 wrong PINs, a 30 s lockout applies and survives app kill and reboot. | 9, 32 | VaultStore.kt and VaultCrypto.kt. JVM delay tests passed. Persistent timing after reboot and clock changes needs device verification. |
| AC-V3 |  A scan of app storage for JPEG signatures finds none. | 9, 32 | CameraSession.kt, PhotoWorkflow.kt and VaultCatalog.kt. Internal media pipeline uses memory and encrypted records. Crash, cache and device storage scans remain open. |
| AC-V4 |  The recovery code unlocks the Vault and forces a new PIN. | 9, 32 | VaultActivity.kt → recovery. Key rewrap implemented. Exercise wrong and valid recovery paths against device Keystore. |
| AC-V5 |  With the Vault locked, alarms fire and Routine Mode opens. | 9, 32 | CoreBootstrap.kt uses an independent, non-user-authenticated key. Verify receiver and Routine Mode with the native Vault locked. |
| AC-P1 |  The ghost overlay shows the previous same-angle photo at about 30% opacity, and is absent for the first photo of an angle. | 9, 32 | CameraSession.kt and PhotoWorkflow.kt. Same-angle manual ghost. Verify consent, placement, opacity and front camera mirroring on hardware. |
| AC-P2 |  The shutter is enabled only when distance, centering, and lighting checks pass, or after "Capture anyway" (the photo is flagged "not ideal for comparison"). | 9, 32 | Manual guidance under Master §38 S5. Live detector and distance/centering admission remain open. The manual flow cannot establish automated quality. |
| AC-P3 |  No saved photo contains EXIF location data. | 9, 32 | PhotoWorkflow.kt and PhotoTransfer.kt re-encode originals. GPS-bearing import/export inspection and provider fault tests remain open. |
| AC-C1 |  A daily rating takes ≤ 2 taps and ≤ 5 s, and is prompted at most once per day. | 10, 33.1 | common.dart → QuickCheck and habits_session.dart → prompted. habits_test.dart covers the action. Five-second usability target needs participants. |
| AC-C2 |  Skin Trend shows "Not enough data yet" until both comparison windows meet the Section 10 completeness rule. | 10, 33.1 | progress.dart and insights.dart. progress_test.dart and insights_test.dart exercise missing windows. |
| AC-S1 |  Two consecutive "irritated" check-ins trigger the pause offer; accepting hides all active-tagged steps for 7 days and shows the barrier routine. | 8.4, 37 E1 | model.dart → suggest, pause, _applyPause. insights.dart supplies an optional gentle run. Clinical review remains mandatory. |
| AC-S2 |  Ticking any item in the "Any of these?" checklist shows the red-flag banner. | 8.4, 37 E1 | progress.dart → _SafetySheet and severityOf. progress_test.dart covers flag response. Independent clinical copy review pending. |
| AC-X1 |  Every screen is usable at 200% font scale with no clipped text, and TalkBack reads every control. | 19, 30, 34 | adaptive_test.dart and render_test.dart include large text and RTL fixtures. Physical TalkBack, keyboard, rotation and every-screen verification remain open. |
| AC-L1 |  CI fails if the merged release manifest contains `INTERNET`. | 34 | tool/check_apk.mjs inspects the binary merged manifest. The build check rejects INTERNET and unknown permissions. |
| AC-L2 |  CI fails if any native library is not 16 KB-aligned. | 34 | tool/check_apk.mjs checks each ELF PT_LOAD, ZIP offsets and zipalign -c -P 16 4. Runtime validation is separate. |
| AC-V6 |  process backgrounded during capture/decode → no sensitive frame appears on return without unlock; no plaintext caches after crash. | 9, 32 | MainActivity.kt and VaultActivity.kt protect windows. Race capture, background, interruption and screen recording on an Android target before release. |
| AC-V7 |  wrong recovery code, tampered object and changed biometric enrollment do not corrupt old data; PIN fallback works where configured. | 9, 32 | VaultCryptoTest.kt passed authenticated ciphertext tamper checks. Recovery failures, Class 3 enrollment and invalidation remain hardware gates. |
| AC-A5 |  duplicate callback and stale generation never post duplicate reminders; force-stop limitation shown. | 14.5, 31 | AlarmEngine.kt. JVM checks passed for stale and already claimed jobs. Force-stop behavior and real broadcast duplication need device coverage. |
| AC-A6 |  locked-boot test and first-unlock reconciliation pass or limitation is explicitly adopted before beta. | 14.5, 31 | Explicit fallback adopted in reminder health. Locked boot, before/after first unlock and reconciliation remain hardware checks. |
| AC-R4 |  all-excused and unscheduled periods return N/A; missed steps are included, and history survives edits. | 8, 31, 33.1 | model.dart → tick and dayResult. journal_test.dart and insights_test.dart cover missed days, manual runs and neutral periods. |
| AC-C3 |  weekly trend with 5+5 observations appears; 4+7 returns insufficient; missing breakout counts are not zero. | 10, 33.1 | insights_test.dart exercises adjacent weekly windows, counts and missing values. See DOMAIN.md. |
| AC-B1 |  restore roundtrip on different device, incorrect password and interrupted restore leave existing data intact. | 32, 35 | Explicitly deferred to v1.1, per Master §§35 and 38. No portable archive or restore route. |
| AC-D1 |  wipe photos only removes photo files and derived metadata; routine history intact; external export warning shown. | 32 | VaultActivity.kt and PhotoTransfer.kt implement photo-only clearing and export warning. Check filesystem and surviving log after power loss. |
| AC-X2 |  all critical flows work offline and with permissions denied, with meaningful fallbacks. | 19, 30, 34 | habits_test.dart covers denied onboarding and offline UI. Flight mode, channel revocation, picker refusal, low memory and complete hardware matrix remain open. |

## Master §23

1. Clear problem and promise: Sections 1, 5 — The Today page joins a small routine and optional self-report. No personal outcomes claimed.
2. Focused MVP with a hard cut line: Section 7 — v1.0 internal P1–P4 target. Backup, monthly reporting, PDFs, verdicts and auto-alignment are excluded.
3. Differentiated hero features: Section 6 — Weekly comparisons and fair-photo guidance are implemented with the manual detector boundary. Differentiation needs participant validation.
4. Feasibility specified, prototype pending: Sections 9.3, 15 — See ../spikes.md. Device and reviewer gates remain open.
5. Safety design specified, review pending: Safety Net, curated rules, honest scoring: Sections 8.4, 10, 13.2 — See CLINICAL_REVIEW.json. D8 approval absent. Internal synthetic use only.
6. Security design specified, independent review pending: Section 9 — See VAULT.md. No independent security review has been supplied.
7. Legal/age/store risks addressed: Section 18 — Age gate covered by habits_test.dart. Market, legal and store review remain open.
8. Metrics and test plan specified; tests not executed: Sections 4 and 19 — See VERIFICATION.md and ALARMS.md. Real delivery and retention targets remain unmeasured.
9. Coding-agent instructions provided: Section 22 — The source contains a runbook and acceptance matrix with independent gates.
10. Internally consistent: v4 editorial audit completed; independent implementation review still required — See decisions below. Independent implementation review remains open.
11. Platform claims: selected official guidance rechecked; all release-specific policy gates require fresh confirmation — APK checks cover this artifact only. Store submission policies need release-time review.
12. Executable validation: script, concierge test, hypothesis register (3, 25) — No interview, concierge or market-validation results supplied.
13. Testable: acceptance criteria per feature (24) — All 33 identifiers are above, including AC-B1 as a later release.
14. Money, distribution, and defensibility addressed honestly (17.1, 26, 27) — No billing SDK. Pricing, recruitment and distribution assumptions are untested.
15. Open decisions named with defaults and deadlines (28) — D1 English only, D3 API 26, D5 no app lock, D9 one custom routine. D1 market, D8 reviewers and D11 personal-use decision remain open.
16. **Validated with real people: Phase 0 + beta (only you can complete this)** — No participant validation, dogfood or beta cohort was available. Keep distribution blocked.

## Reconciliation decisions

* Master §37 and §33.1 control eligibility and self-report. Irritation is immediate. No waiting period, diagnostic statements or product verdicts. Use adjacent seven-day windows, at least five ratings each and the inclusive half-point threshold. Missing counts stay unknown.
* §31 counts post attempts. The seven-day native projection needs replenishment on reopen. Reboot before first unlock is outside the supported guarantee until tested. No claim of guaranteed alerts.
* §32 keeps native Vault data out of the journal. Product markers travel only into the native viewing flow. Report viewing stays week-scoped. Manual guidance follows §38 S5 while bundled detector review is outstanding.
* The app uses the same packaged SQLCipher implementation for two independent files. Dart opens the Android AAR's exported API through sqlite3 v3 and Drift. This prevents an incompatible second libsqlcipher.so from overwriting the Vault JNI library. Desktop tests use the sqlite3 package's SQLCipher build.
* §40 keeps English, one custom routine, no billing and no global lock. Independent clinical, security and privacy review are still required. §23 business and validation items are explicitly unverified.
* Review the detailed test results in VERIFICATION.md alongside this mapping. A reference to a test names its coverage and does not establish a hardware pass.
