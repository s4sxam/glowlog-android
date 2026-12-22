# GlowLog interface review

The [gallery](renders) contains 37 Flutter test renders with fictional records. The original [interaction transcript](appTest.txt) covers v1.0.0. For the redesigned screens, see [v1.0.1 verification](1.0.1.md).

## Routes and state coverage

| Journey | Render evidence | Interaction evidence and limits |
|---|---|---|
| First open and reminders | [Welcome](renders/welcome.png), [settings](renders/reminders.png), [status](renders/status.png) | Year boundary and underage exit, denied reminders, retry and Today in habits_test. The welcome screen now explains the synthetic-only review boundary. Android permission results require a system dialog. |
| Today and rating | [Today](renders/today.png), [dark](renders/dark.png), [empty](renders/empty.png), [done](renders/alldone.png), [check-in](renders/checkin.png) | Today keeps the separate routine progress bar and self-rating buttons. The test checks hit targets for Continue, the safety shortcut and a rating. A widget flow finishes three steps, rates the day and sees 3 of 6 tasks in Reports. |
| Editing and timers | [Plans](renders/routine.png), [edit](renders/editor.png), [step](renders/step.png), [session](renders/session.png) | Reorder, discard, version preservation, failed skip retry, explicit switch between running timers and a manual-run reminder target. The timer uses distinct Start, extend, reset, Done and Skip controls. Screen wake and background notification timing need hardware checks. |
| History and reports | [Weekly](renders/reports.png), [tablet](renders/tablet.png), [calendar](renders/calendar.png), [history](renders/history.png) | Compact and standard date selection recover older titles, a recorded zero and the correct product event. The 960 × 800 layout puts the score and trend next to details with rail navigation. The fixture reports 14/18 completion and withholds a trend with 6 + 2 ratings. |
| Product log and safety | [Products](renders/products.png), [pause](renders/pause.png), [checklist](renders/safety.png) | Duplicate product events, undo, immediate escalation, flag deselection and failure to open the dialer. Synthetic tests do not establish clinical validity. |
| Settings and Vault | [More](renders/more.png), [privacy](renders/privacy.png), [diagnostics](renders/diagnostics.png), [intro](renders/intro.png), [locked fixture](renders/locked.png) | Debug Vault fixtures exercise presentation and navigation boundaries only. Native secrets and camera frames are excluded. Check protected Android screens in person. |

## Inspection notes

The welcome, Today and guided session renders preserve the supplied green and white hierarchy, the time arc, the progress indicator and the primary action position. The compact [200% RTL stress case](renders/large.png) stacks the mark and date, wraps the pause message and keeps the safety shortcut visible. At this size the remaining Today content requires scrolling. The [large calendar](renders/calendar-large.png) frame was taken after scrolling to the previous-day control, with the top of the picker label above the viewport. The date, recorded zero and Edit action remain legible. The compact test asserts the prior day’s content and absence of framework errors.

These are selected visual inspections and test renders. No pixel-diff baseline was fabricated. The [shared suite](components.txt) checks controls, focus, stale picker results and navigation safeguards. Physical TalkBack traversal, actual IME and gesture insets, the full rotation matrix, contrast in every native state, 200% scaling across all routes and human timing studies remain open. The host and Vault windows use FLAG_SECURE. Keep that safeguard in place when verifying a release.
