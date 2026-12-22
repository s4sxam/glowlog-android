# GlowLog 1.0.0 · historical verification

This record covers the previous internal build. See [v1.0.1 verification](1.0.1.md) for the redesigned Android app.

## Artifact

| Field | Result |
|---|---|
| Package | dev.quietlight.glowlog · 1.0.0 · version code 1 · Android release |
| Filename | GlowLog-1.0.0-internal.apk |
| Size | 56,710,839 bytes (54.08 MiB) |
| SHA-256 | `351c8b9790dc8ee26381ebac73d9079128f8e35edac4e48f6c334393d57ad2bd` |
| Installation target | API 26 or later, ARM64 or x86-64, target and compile SDK 36 |
| Signing | [apksigner verification](signature.txt) passed with one internal RSA 3072-bit signer, APK Signature Scheme v2. Signing material is external and excluded from source. |
| Binary policy | [APK audit](apk.json) and [merged manifest](release-manifest.txt) passed. No INTERNET or broad media access. Backup disabled. Non-debuggable. The audit found Flutter notices and a license entry. |
| Native alignment | Ten uncompressed libraries, five per ABI. Each ELF LOAD segment aligns to at least 16,384 bytes. Native ZIP offsets and `zipalign -c -P 16 4` passed. |
| Outputs | APK and Android App Bundle built. Only the APK and source archive are delivered. No upload or distribution. |

The first assembled package had CameraX and SQLCipher libraries for an extra 32-bit ABI without Flutter. The checker rejected it. The Gradle configuration now includes only the two supported targets, and the checker explicitly requires both. An earlier signed test APK failed to reach onboarding. Its hash and result do not apply to the artifact above.

## Host checks

| Check | Evidence |
|---|---|
| Dart analysis | [No issues](finalAnalyze.txt). The diagnostic classifier imports the stable Drift isolate interface. |
| App tests | [105 passed](appTest.txt) including the read-only channel regression, migration and store recovery, widget journeys, timers, product events, weekly data completeness, safety flag combinations and visual fixtures. |
| Shared components | [22 passed](components.txt) covering interactions and the shared component catalog. |
| Encrypted journal | [8 passed](journal.txt), counted in the app total. The expected SQLCipher HMAC errors occur during deliberate wrong-key rejection. Reopening with the original synthetic key succeeded. |
| Native JVM | [21 passed, 0 skipped](android-tests.json) in Gradle. Eight alarm policy, eight Vault crypto, three media retirement and two session timing checks. These are host JVM tests. |
| String inventory | English catalog matched its fragments. 1,022 keys across the app and components. [Clinical packet](CLINICAL_REVIEW.json) inventories 223 messages. The [distribution check](distribution.txt) failed as intended without the independent market-specific D8 record. |
| UI coverage | [35 synthetic renders](UI_UX_QUALITY.md) include 320 × 568 at 200%, dark and RTL stress cases and a 960 × 800 tablet. See the [acceptance matrix](TRACEABILITY.md). |
| Generated bindings | Pigeon 31.1.0 run for both schemas. After redaction, all four generated clients matched their original hashes. The CoreLease string representation stays redacted. |

### Exact execution

Use the [runbook](RUNBOOK.md) for reproducible commands and the internal signing environment. This host used Flutter 3.50.3, Dart 3.14.3, JDK 17.0.21, AGP 9.3.1, Gradle 9.5.0, Kotlin 2.4.20, Build Tools 36.0.0, CMake 3.22.1, NDK 28.2.13676358 and Node 24.24.0. Heavy commands ran sequentially. The Gradle job used one worker, in-process Kotlin, serial GC and two JVM processors.

Ran `flutter pub get --offline`, `dart analyze`, and the journal tests before integration. Ran `flutter gen-l10n`, Pigeon regeneration, redaction, targeted Dart formatting, tests in both package roots with `flutter test --no-pub -j 1 --reporter expanded`, inventory and clinical scripts. Gradle lists only the debug JVM unit-test variant here. The transferred `:app:testReleaseUnitTest` command was replaced by `:app:testDebugUnitTest`. The final Gradle build used the Flutter Gradle plugin with the following command from app/android after setting the generated local SDK and version properties.

```powershell
.\gradlew.bat :app:assembleRelease :app:bundleRelease :app:testDebugUnitTest '-Ptarget-platform=android-arm64,android-x64' '-Ptarget=lib/main.dart' -Ptree-shake-icons=true --max-workers=1
```

The final Gradle invocation succeeded in 5m 1s using cached tasks where inputs matched. Legacy Android DSL and Kotlin integration warnings remain for a future toolchain migration. Flutter also warned about the optional Cupertino font during icon pruning. No app or shared source directly refers to CupertinoIcons. This target uses the included Material font and local artwork.

### Startup defect and fix

A host fixture with a mutable byte array had passed. The installed release instead showed the recovery route. Flutter 3.50.3 wraps platform replies as unmodifiable ByteData. The generated codec passes through a view of that buffer. The original code tried to erase this read-only view in a finally block, so even an otherwise successful open could throw. JournalDatabase.open now takes ownership of a mutable copy, discards the channel reference and wipes the owned buffers. Managed runtimes cannot guarantee complete memory erasure. The regression test uses a read-only Pigeon reply and the real encrypted store to save and reopen a routine. Local diagnostics use fixed stages and error categories, with no SQL or file paths.

## Android 15 emulator · installed release

The test device was an isolated Google APIs Android 15 x86-64 AVD with a 16 KB system image, revision 5, emulator 37.3.10, WHPX and software graphics. The final run used a 540 × 960 display at 240 dpi. Android reported API 35, `getconf PAGE_SIZE` returned 16384 and airplane mode was enabled before installation. Wi-Fi was disabled. No private media or participant records were used.

| Exercise | Observation |
|---|---|
| In-place update | The package manager accepted the corrected release over the earlier internally signed build. The installed application opened the onboarding form. The separate test APK shares the internal signer. |
| Instrumentation | The first corrected run reached storage verification but failed its visible-route check. Android showed a System UI nonresponse dialog above the app. After choosing Wait, the welcome page was visible. Repeating `am instrument -w -e mode fresh dev.quietlight.glowlog.smoke/.ReleaseSmoke` produced `pageBytes=16384`, `result=PASS` and instrumentation code −1. |
| Clean install | Removed only the synthetic emulator installation and its harness, installed both final artifacts offline and saw a [passing fresh run](clean-install.txt). Another Android System UI stall required selecting Wait. The test stayed active and returned PASS once the system dialog cleared. |
| Checks performed | The test asserted a non-debuggable package with backup disabled and no Internet permission, FLAG_SECURE on the Activity, a Keystore alias, an encrypted journal header, a nonempty delivery database and a visible welcome label. It does not inspect private media or demonstrate every encrypted object is correct. |
| Normal launch and system back | The Android accessibility tree exposed GlowLog, step 1 of 5, the empty birth-year input and disabled Continue. The privacy action displayed the Vault limitations and Android Back closed the sheet. |
| Age boundary and restart | A synthetic underage fixture reached the adults-only exit. Closing the app, force-stopping the process and launching it again returned to a blank, disabled welcome form. No underage session was admitted. |
| Font size | Android's 2.0 font scale was applied. A vertical scroll exposed the field, helper and disclaimer while Continue stayed reachable. The emulator was restored to 1.0. |
| Timing | Two normal cold starts reported Activity Manager TotalTime values of 9,947 ms and 14,433 ms on this memory-constrained emulator. These are slow, exploratory launch measurements. They do not measure first usable Today or establish a p95. Frame skips, a memory-lock warning from SQLCipher and Android System UI stalls were observed. |

The routine, rating, product, safety and report results in the host suite are widget and domain checks. No post-onboarding Android session, hardware Vault workflow, OS alarm delivery or real-media journey is claimed.

## Remaining release gates

Independent clinical, security and privacy reviews remain open. Use fabricated data only. Keep the manual Fair Photo fallback. Do not claim automated quality checks. No physical phone was attached. Real camera quality and absence of plaintext after interruption, hardware-backed biometric enrollment and invalidation, protected export and import providers, power-loss and low-space behavior, pre-unlock reboot, OEM alerts, TalkBack, real participant timing and longitudinal validation require separate evidence. The release performance budgets need at least 30 representative samples. No lab or field reliability claim follows from this host run. See [platform spikes](../spikes.md), [alarms](ALARMS.md), [Vault](VAULT.md) and [domain behavior](DOMAIN.md).
