# Change log

## 1.0.2+3 · Test updates, Vault help and first-launch theme

- Added a foreground check for new GitHub release APKs and a manual check in More → About. Android asks before replacing the installed app. The updater requires a matching signature and a higher build number.
- Added inline Vault help and numbered recovery groups. Guidance stays inside the protected screen.
- Added a one-time System default, Light or Dark chooser. Existing explicit Light and Dark choices carry over.
- Updated privacy disclosures for GitHub checks and downloads. The journal, reminders and Vault remain usable offline.

## 1.0.1+2 · Android redesign

- Replaced the launcher and splash artwork with the leaf and horizon mark. The first ready screen reveals it once.
- Reordered Today around the next routine, schedule and quick check-in. The clock shares a fixed local-day scale in both layouts.
- Added selectable report days, weekly completion, activity and check-in charts, and accessible tables. Missing observations stay separate from recorded zeros.
- Added saved System, Light and Dark modes and transitions that respect reduced motion.
- Verified the internal test build on Android 15. See [test coverage and limits](docs/release/1.0.1.md).

## 1.0.0+1 · Integrated Android internal build · 22 December 2026

- Continued the encrypted journal, native Vault and Android scheduler from the saved checkpoint. Preserved the original feature code and shared package.
- Fixed opening the encrypted journal with a read-only Flutter platform response. The worker receives a mutable copy. Added a real SQLCipher reopen regression using the Pigeon codec and a test for redacted startup diagnostics.
- Corrected Kotlin SQL argument typing and directory syncing in the Vault. Added bounded cleanup for retired encrypted media, protection against expired or obsolete callbacks, and filtering for the camera-only guide.
- Preserved the requested skip outcome on retry. Improved timer switching, extension and expiry handling, stale undo behavior, prompt deduplication and routing back to manual runs.
- Restricted the release to the two complete 64-bit ABIs and made package verification require both. Added an independent instrumentation harness and local verification script.
- See [release verification](docs/release/VERIFICATION.md) for observed results and remaining release gates. The original version code is retained for this private checkpoint.

## 1.0.0+1 · Android frontend preview

- Created an Android Flutter host alongside the supplied component package. Added local vector icons, launch artwork, system themes, English resources, motion controls and a five-branch router.
- Connected onboarding, Today, routine editing, guided timers, ratings, pause and safety flows, weekly reports, products and preferences to an in-memory model. Added synthetic reminder and Vault journeys with explicit failure states.
- Refined the Day Arc labels, progress hierarchy, short-screen safety access, compact session controls, check-in layout, switches, weekday spacing, onboarding art and empty states after reviewing phone renders.
- Added a debug gallery, component tests, journey checks, adaptive regression tests and a repeatable widget-render harness.
- Added a small Kotlin bridge for window protection, keep-awake, device settings and the empty dialer. **Backend changes were zero.** No backend, server, database, scheduler, credentials, cloud integration or billing dependency was installed.
