# Implementation decisions

The master specification §37 and §§30–36 govern conflicts. Scope follows §§38–40. The numbered UI contracts take priority over illustrative screens. The implementation uses the §9 screen map and the supplied beta library. Its original source remains in the input archive.

## Platform and scope

- D1, D2, D3 and D10 remain provisional. This build uses GlowLog, the local application ID `dev.quietlight.glowlog`, English, system fonts, API 26 minimum and Flutter's SDK target. No launch market or universal emergency number was assumed. The Android dialer opens empty on an explicit action. Clinical, legal, brand and localization reviews remain outstanding.
- D4 uses Flutter and a small Kotlin host. Riverpod owns the lifetime of the preview log. A shared notifier refreshes screens. GoRouter retains five branch navigators. The local, synchronous preview does not require transport, schema, account or authentication design.
- D5 keeps ordinary routines, logs and notes outside the Vault. The Android host requests a secure window across the entire app, including startup and transitions, to avoid an exposed frame while the Vault state changes. That choice also prevents ordinary device screenshots. The images in this project came from isolated Flutter tests.
- D6, D7, D9 and D11 remain beta-scoped. No billing, ads, analytics, cloud service or P5 launch initialization was added. Distribution, store requirements and device eligibility need owner review. No account, app-wide lock or lost-credential reset link is present.
- D8 and UX security decisions stay open. Copy carries review markers. Safety prompts and education use the kit as the reference. Nothing in this build constitutes clinical or security approval. Real images, credentials and participant data must stay out of this preview.

## Design and accessibility

The Day Arc uses time for the path and a separate step indicator for completion. Crowded targets group and long labels fall back to a Day Line. A compact route to the schedule preserves room for safety actions. The standard layout uses a single dominant action and flat supporting rows. The tab bar gives way to a rail on wider screens. System motion reduction takes priority over the in-app preference. Vault transitions avoid crossfading protected content.

English formatters cover dates, times and numbers. Expanded English in the debug app exercises a subset of messages. Native RTL strings, full translation review and text measurement in the final market fonts are pending. Diagnostic and launch strings use safe error categories. Gallery-only labels are development controls.

## Smallest missing integration contracts

| Boundary | Needed before enabling production |
| --- | --- |
| Launch and local data | Return readiness, migration or recovery state. Load and commit onboarding progress, versioned routines, occurrences, edits, prompts, settings and history atomically. Return stable revisions and distinguish failed writes. |
| Kotlin delivery | Read actual permissions and channel states, reconcile an occurrence and generation against a local alarm, validate incoming actions, and return delivery health and timer deadlines after reboot. |
| Vault | Supply native setup, unlock and fresh proof, recovery, durable lockout, key invalidation, expiry, revocation and authorized deletion with restart-safe status. No plaintext secret should enter persistent Flutter state. |
| Photos | Provide a revocable capture and read session, manual frame, offline checks, protected thumbnails, metadata handling, selected-file grants and authorized export and deletion receipts. |
| Reports and settings | Load recorded rule versions and summaries from committed days. Scope report photo grants to the selected period. Persist approved settings and allow only reviewed diagnostic fields. |

The original kit supplied none of these services. Their interface requirements are recorded here so that a future host can implement them without adding a second backend to the frontend project.
