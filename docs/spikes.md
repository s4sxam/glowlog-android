# Platform feasibility · 22 December 2026

See [verification](release/VERIFICATION.md) for the exact internal build, OS and test scope. See the [v1.0.1 test record](release/1.0.1.md) for the latest checks. A partially verified row stays open.

| Spike | Current evidence | Decision and open work |
|---|---|---|
| S1 · encrypted stores and 16 KB | SQLCipher 4.11.0 for Android, Drift 2.36.0 and sqlite3 3.9.3. [Journal tests](release/journal.txt) cover read-only engine messages, reopen, wrong-key protection, rollback and v1→v2 migration. [APK check](release/apk.json) covers both ABIs. | See the device record for launch. Validate the independently keyed Vault catalog on supported secure hardware and power-loss, corruption and low-space recovery for both stores. |
| S2 · scheduling | [Eight JVM policy checks](release/android-tests.json), Flutter reminder projection and manual-run routing tests pass. See [alarm matrix](release/ALARMS.md). | Require unlock and reopen after reboot. Pre-unlock reliability and the physical OEM matrix are open. |
| S3 · camera | CameraX 1.5.3, in-memory capture and encrypted media code are integrated. SDK build and host lifecycle checks passed. | Keep native memory-only capture. Verify actual capture, cache and signature scans, recents, callbacks, interruption and external storage on hardware. |
| S4 · authentication | JVM tests for credential envelopes, tamper rejection, delay policy and session revocation. | Class 3 enrollment/invalidation needs hardware. Require a supported device key, fail closed on unavailable storage and keep PIN recovery independent of biometrics. |
| S5 · offline face guidance | Manual interface and explicit shutter action. No bundled detector evaluation. | Retain the §38 manual fallback. No claim of automatic distance, lighting or centering validation. |
| S6 · backup | Deferred to v1.1. | No backup or restore route. Validate the reviewed streaming format, provider behavior and rollback before that version. |

The hardware and independent-review gates remain open.
