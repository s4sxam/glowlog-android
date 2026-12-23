<p align="center">
  <img src="app/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_round.png" width="84" alt="GlowLog leaf and horizon">
</p>

<h1 align="center">GlowLog for Android</h1>

<p align="center">
  <a href="https://github.com/s4sxam/glowlog-android/actions/workflows/android-ci.yml"><img src="https://github.com/s4sxam/glowlog-android/actions/workflows/android-ci.yml/badge.svg?branch=main" alt="Android CI status"></a>
</p>

<p align="center">
  An offline skincare journal for morning and evening routines, daily check-ins and weekly reports.<br>
  Your journal and photos stay on your device.
</p>

<p align="center">
  <strong>Android 8.0+</strong> · Flutter &amp; Kotlin · ARM64 &amp; x86-64 · <a href="docs/release/UPDATES.md">v1.0.2 test updates</a>
</p>

<p align="center">
  <img src="docs/release/renders/today.png" width="30%" alt="Today showing a morning routine in progress and the local time arc">
  &nbsp;
  <img src="docs/release/renders/reports.png" width="30%" alt="Weekly completion, selected day and morning and evening activity">
  &nbsp;
  <img src="docs/release/renders/dark.png" width="30%" alt="Today in dark mode">
</p>

<p align="center">
  <a href="docs/release/renders">View all screen previews</a> · Flutter test renders with fictional entries
</p>

## What GlowLog does

- **Today** puts the next routine, its remaining steps and the day's schedule together. Resume a session, pause a routine or record a quick check-in.
- **Reports** shows completion against eligible steps. Select a day to inspect activity, ratings and breakouts, or open a data table. Missing observations stay distinct from recorded zeros.
- **Vault** keeps photos behind a separate lock. Tap the information icon to see which code or recovery groups a prompt expects. The explanation keeps the entry masked.
- **Appearance** offers System default, Light and Dark at first launch. You can change the saved choice in **More → Appearance and accessibility**.
- **App updates** checks the public GitHub release feed from Today. **More → About** offers a manual check and a switch for automatic checks. The journal works offline. GitHub receives ordinary network metadata, including your IP address. The updater sends no journal entries, credentials or photos.

## Explore the preview

Start with the [routine in progress](docs/release/renders/today.png), then [see a completed day](docs/release/renders/alldone.png) and [review the week](docs/release/renders/reports.png). You can also compare [dark mode](docs/release/renders/reports-dark.png) and the [tablet layout](docs/release/renders/tablet.png).

This preview is for adult testers using fictional records. Independent clinical, privacy and device reviews are still pending. The [update guide](docs/release/UPDATES.md) explains the one-time upgrade from 1.0.1 and how future signed updates work.

If GlowLog is useful to you, **star the repository** to bookmark it. To [report a bug](https://github.com/s4sxam/glowlog-android/issues), include your Android version and steps to reproduce it with fictional data. Leave personal journal entries, photos, credentials and private logs out of public issues.

## Run locally

Use Flutter 3.50.3 with Dart 3.14.3, JDK 17, Android SDK 36 and Node.js 24. Connect an ARM64 Android test phone or start an x86-64 emulator. The [build guide](docs/release/RUNBOOK.md) lists the Android SDK components and signing setup.

```sh
git clone https://github.com/s4sxam/glowlog-android.git
cd glowlog-android/glowlog_components
flutter pub get
cd ../app
flutter pub get
node tool/merge.mjs --check
flutter run
```

Keep `app/` and `glowlog_components/` side by side. The app imports the shared package through a relative path.

## Verify a checkout

[Android CI](https://github.com/s4sxam/glowlog-android/actions/workflows/android-ci.yml) runs on pushes to `main`, new tags and pull requests targeting `main`. To start a manual check, open **Actions → Android CI → Run workflow**.

The workflow checks both Flutter packages, builds and audits a two-architecture APK, then runs the Android unit tests. Each run creates a disposable signing key. The key and APK stay on the runner. For a reusable test build, see [local signing](#build-a-signed-test-apk).

From the repository root, run the Flutter checks in both packages.

```sh
cd glowlog_components
flutter analyze
flutter test -j 1
cd ../app
flutter analyze
flutter test -j 1
```

For Android unit tests, run `./gradlew :app:testDebugUnitTest --max-workers=1` from `app/android/`. On Windows, use `.\gradlew.bat`.

The [v1.0.1 test record](docs/release/1.0.1.md) covers 157 Flutter tests, 21 Android unit tests and an Android 15 emulator smoke test. It also lists the hardware checks still open.

## Build a signed test APK

Follow the [internal signing steps](docs/release/RUNBOOK.md#internal-release) to configure an external test keystore. From `app/`, run the following commands.

```sh
flutter build apk --release --no-pub --target-platform=android-arm64,android-x64
node tool/check_apk.mjs build/app/outputs/flutter-apk/app-release.apk
```

The signed APK is written to `app/build/app/outputs/flutter-apk/app-release.apk`. Keep signing keys and passwords outside Git. Android requires the same signer for an in-place update. Use a fresh test device for a different signing identity. **Uninstalling GlowLog removes its local journal and Vault.**

## Project guide

| Path | Contents |
| --- | --- |
| [app/lib](app/lib) | Flutter screens, navigation, journal persistence and reports |
| [app/android](app/android) | Android launcher, reminders, camera, secure storage and Vault |
| [glowlog_components](glowlog_components) | Theme, motion, charts, accessible controls and shared tests |
| [app/tool](app/tool) | Build verification, resource generation and device smoke tests |

[Changelog](CHANGELOG.md) · [Reminder behavior](docs/release/ALARMS.md) · [Vault safeguards](docs/release/VAULT.md) · [Third-party notices](docs/evidence/third-party-notices.txt)
