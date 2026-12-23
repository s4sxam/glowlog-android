# Privacy boundaries for the preview

## Android update channel from 1.0.2

The release build now requests Internet access for GitHub update metadata and explicit APK downloads. See the [update guide](release/UPDATES.md) for trust checks, network disclosure and installation consent. Review of the clinical content and the security model remains pending.

## Original frontend prototype

Treat the entire debug process as readable by anyone with local debugging access. The preview stores synthetic application state in RAM, including test credential input. It supplies neither encryption nor enforceable authentication. Never enter actual credentials or health details.

| Concern | Frontend behavior | Remaining evidence |
| --- | --- | --- |
| Task switch or stale screen | Android requests FLAG_SECURE before Flutter startup. Backgrounding revokes access. The UI drops protected content and semantics when locked. | Verify on each supported OS and OEM, with malicious overlays, recents, screen capture, queued decodes, system dialogs and multiple windows. |
| Direct route or late result | Router guards and in-memory media leases gate detail and comparison. Reports use a separate temporary grant. | Native authorization for every read, export, recovery and destructive operation, independent of Dart routes. |
| Data loss or disclosure | No live camera, photo picker, file export, cloud, analytics or durable credential store. Backup is disabled in the manifest. | Audit native caches, memory disposal, wipe recovery, key invalidation, permissions, IME behavior and untrusted imported files. |
| Ordinary notes and diagnostic output | Ordinary notes are outside the Vault. Diagnostics show a preview before an explicit clipboard copy. A user-initiated dialer opens empty. | Review the final allowlist and all logs. Android clipboard and external destinations fall outside the Vault boundary. |
| Build configuration | The original frontend prototype restricted network access to development builds. | Inspect the merged release manifest, packaged dependencies, signing, alignment and absence of preview routes and test data. |

Security and clinical reviewers have not approved this preview. The product and distribution gates remain open.
