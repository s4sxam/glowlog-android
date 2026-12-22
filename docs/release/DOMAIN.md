# Daily history, reports, products and safety

This build is for internal evaluation with fictional data. The supplied English safety wording and trigger rules still require clinical review for the intended market. The review packet records the exact strings, placements and versioned trigger files used in this build. No medical approval is implied.

## Where to inspect each behavior

All source and test paths in this table are relative to `app/`. The consolidated [verification report](VERIFICATION.md) records actual runs and remaining device coverage.

| Criterion | Entry points | Test coverage |
|---|---|---|
| AC-R2, AC-R4, AC-M1 | `lib/insights.dart` calendar, `lib/today.dart` summary, `ReportDay` and `ReportWindow` in `lib/progress.dart` | `test/insights_test.dart` verifies old labels, excused vs paused states, a manual run on a paused date and an unplanned week. `test/progress_test.dart` checks 11 done of 13 eligible and a later edit. |
| AC-C2 and AC-C3 | `WeeklyCalculation`, weekly Progress, Details and History in `lib/progress.dart` | Both test files exercise unequal sample sizes, 4 + 7, 5 + 5, exact ±0.5, zero recorded counts, missing counts, conflicting directions and previous-week edits. |
| Weekly freeze | `LogInsights` in `lib/insights.dart` and the streak sheet in `lib/today.dart` | `test/insights_test.dart` covers a Monday offer for Sunday, changes to the week start, refusal, repeated submission, simulated write failure and no prior credit. |
| AC-S1 | `Log.suggest`, `Log.pause`, `Log.endPause`, `_PauseOptions` and `gentlePlan` | Both test files cover adjacent dates, a deleted signal, a gap, seven-day duration, excluded tagged work, preserving previous outcomes and a gentle run without score credit. |
| AC-S2 | `showSafety` and `_SafetySheet` in `lib/progress.dart`, shared `severityOf` in `../glowlog_components/lib/feedback.dart` | The insights suite enumerates all 128 flag subsets. The Progress widget suite checks escalation, deselection, 200% text and the unavailable-dialer response with a mock adapter. |
| Product events and reminders | `_ProductForm`, `_patchTest`, `LogInsights.recordProduct` and `LogInsights.requestPatch` | Start, failure/retry, undo, same-key replay, normalized replacement, 14-day and 15-day boundaries, permission denial, quiet hours and budget. The reminder module owns actual Android delivery. |
| AC-X1 and AC-X2 | Today date, Reports → History → Calendar or Reports → Details → Calendar | `test/insights_test.dart` includes 412 × 915 and 320 × 568 at 200%. TalkBack traversal and real Android system dialogs require device verification. |

## Decisions and limits

- Master v5 §§10, 33.1 and 37 govern the weekly calculations. The report uses the original local dates and planned step snapshots. Excused steps, extra sessions and future dates do not enter the denominator. A missed eligible step stays in it. With no eligible work, the report explains why consistency is unavailable. A weekly freeze preserves the previous streak without changing any completion.
- The trend compares adjacent seven-day periods. Each requires at least five ratings. Integer cross-products compare the unrounded means to the inclusive half-point threshold. Count comparisons independently need at least five recorded days per period. An entered zero counts, and a blank stays unknown. Opposing interpretations of rating and count changes are labeled mixed. The current week is provisional. Details displays rules v1 and revisions caused by edited input dates.
- Saved irritation today and yesterday enables the optional pause offer. UI/UX §11.5 defers automatic redness and breakout thresholds until suitable input and clinical criteria exist. A current concern can open the checklist without saving a rating. No flag or notification automatically starts a pause. An accepted pause excuses open tagged steps. The optional gentle session uses the first untagged cleanser, moisturizer and sunscreen when present, with supplied fallback names. It creates no routine alarms or streak credit.
- The product journal preserves the entered date. The lookback spans the chosen day through 14 civil days earlier, including both endpoints. A recorded start can request a separate reminder for tomorrow. Removing that event removes its reminder from the next scheduling projection. The reminder status is a request acknowledgment. Android permissions, the daily budget and device behavior can limit delivery.
- Report photos open the native locked weekly view. The journal does not store images, Vault identifiers or per-photo metadata. Cross-week Vault access requires an approved change in grant scope. Product verdicts, monthly reports and PDF export remain outside v1.0.

## Reproduce the checks

From `app/`, run these after final formatting.

```powershell
node tool/merge.mjs --check
node tool/clinical_review.mjs --write
flutter test --no-pub -j 1 test/insights_test.dart test/progress_test.dart
node tool/clinical_review.mjs --distribution
```

The catalog check compares the shipped English ARB with every feature fragment without rewriting it. Set `GLOW_RENDERS` to an evidence directory for synthetic calendar renders. The combined test command exercises Dart and Flutter only.

The internal inventory check passed on 22 December 2026 with 223 messages, including 203 app strings, 18 shared strings and two Android notification strings. The distribution command exited 1 because the matching independent D8 record is absent. The [review packet](CLINICAL_REVIEW.json) must be regenerated whenever its source strings or trigger files change.

After an independent reviewer has actually approved the packet, the release owner can record the verdict in `docs/release/D8_APPROVAL.json`. The check requires `decision` equal to `approved`, the exact `packetSha256`, English locale `en`, reviewer role `dermatologist` or `pharmacist`, a date in YYYY-MM-DD form, the market and a private review reference in `reviewReference`. The script checks consistency with the record. The release owner still needs to authenticate the review and enforce the gate before distribution. Security review is a separate gate.
