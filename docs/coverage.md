# Verification and coverage

**GlowLog Preview 1.0.0+1 · Windows host · 17 December 2026.** The submitted frontend runs in debug mode with synthetic, in-memory data. No backend was present or modified. [Route coverage](routes.md) maps the P1–P4 screens and gaps. [Run instructions](../README.md) reproduce the checks.

## Automated checks

| Check | Observed result |
| --- | --- |
| Localization and formatting | Merged the English sources, generated Flutter delegates, formatted app and package Dart sources and tests at 96 columns. |
| Static analysis | Flutter analysis of both projects completed with no issues. |
| Application | [74 passed](evidence/application.txt), including 33 render cases. |
| Component package | [22 passed](evidence/components.txt). The supplied package tests exercise the full original 100-entry catalog. Only the beta entry point is imported in the app. |
| Android host | See [build evidence](build.md) for the artifact and limits. |

The Flutter suites ran sequentially with Flutter 3.50.3 and Dart 3.14.3. The application suite has five groups.

- **Adaptive, 18** — Q1 safety placement and undo at 320×568, 360×800 and 412×915 in bold at 100% LTR and 200% RTL. A wider rail with expanded strings at 130%, disabled motion, keyboard insets, rating semantics, 48 dp rating targets with 8 dp gaps, selected contrast pairs in both themes, Q2 collisions, fixed track, long labels and Q3 streak arithmetic. The text pairs were checked against 4.5 to 1 and selected non-text pairs against 3 to 1.
- **Habits, 10** — Age boundaries, refusal, stale reminder, startup recovery, offline onboarding with reminder denial, retry to Today, completion, a rating, the report's visible and spoken 50% score, duplicate taps, undo, timer, edit and reorder. Covers selected AC-R1–R3, AC-A4, AC-M1–M2, AC-C1 and AC-X2 behavior.
- **Progress, 8** — AC-C2–C3 sample thresholds, worked week, missing versus zero, excluded steps, adjacent flags, Q4 escalation, chart tables and a failed product save followed by retry and undo.
- **Vault, 5** — AC-V2, AC-V6, Q5, Q6 and AC-P2 examples. A denied secure window blocks entry. Wrong attempts delay unlock. Relocking removes comparison controls. A manual shutter requires action. A setup URL alone cannot reveal a recovery code.
- **Renders, 33** — Native Flutter test-engine layouts with controlled clocks, viewport and safe areas. The tests check for layout exceptions and key Today actions. These are render captures with human inspection, without an approved pixel-diff baseline.

## Visual review

Reviewed contact sheets and full-size [Today](release/renders/today.png), [editor](release/renders/editor.png), [session](release/renders/session.png), [check-in](release/renders/checkin.png), [Reports](release/renders/reports.png), [More](release/renders/more.png) and [locked Vault](release/renders/locked.png). Also inspected onboarding, the narrow and long-name cases, dark theme and [tablet report](release/renders/tablet.png).

The revisions moved the clock inside the arc, separated routine completion from time, restored tab labels, improved the local icons, gave the timer controls a single row, and kept the safety action accessible at large text. Another pass fixed the hidden check-in deletion action, repeated time, broken step-count wrap, oversized empty-state art and fallback glyph in the weekly trend. Long lists scroll above navigation. The 320 dp layout with 200% text prioritizes safety and requires scrolling for the rest of Today.

## Real behavior and boundaries

Flutter handles the routes, branch history, forms, draft cancellation, elapsed-time countdown, calendar arithmetic, check-ins, calculations, safety ordering and layout. Android has Kotlin code for window security, keeping the display awake, an empty dialer and system settings. No real participant media is used in the evidence.

The debug store, permission outcomes, reminder test, Vault setup, recovery, grants, lockouts, photos, comparison inputs, transfers, destructive operations and simulated errors exist only for the preview. Diagnostics support an explicit clipboard copy. Device authentication, alarms, camera access, protected storage, file grants, live feedback and durable deletion need production services. No real notification, protected export, wipe, call or email was sent during testing.

## Checks still open

No physical Android phone or emulator was attached. Device lifecycle, task previews, TalkBack speech, Switch Access, actual permission prompts, dialer and settings return, reboot, time zones, background timers, offline fresh installation, low storage and encryption remain unverified. The current tests sample accessibility settings and interaction states. They cannot establish every cross-product combination, every control's geometry or the full assistive experience.

Q8 performance sampling, participant usability, release signing, merged release permissions, 16 KB checks, privacy testing and independent clinical, legal, security and market approvals remain open. The debug app is unsuitable for real data. See [platform checks](spikes.md), [decision record](decisions.md) and [privacy boundaries](threat_model.md).
