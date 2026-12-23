# GlowLog Android test updates

## Upgrade from 1.0.1

Version 1.0.1 has no automatic checker. The first update must be installed over the existing app using the signed 1.0.2 test APK from [GitHub Releases](https://github.com/s4sxam/glowlog-android/releases). Keep the existing installation. Uninstalling it removes the local journal and Vault. If Android reports a signature mismatch, stop and check which build is installed.

This is a test channel for adults using fictional records and synthetic photos. Clinical, security and physical device reviews remain open.

## How it works

- **Check automatically** is on by default. After onboarding, the app checks when Today is open in the foreground, with no active routine, safety prompt, modal or failed save in the way. It checks again on a later foreground visit or while idle. Successful checks are cached for four hours in the running app. Failed checks back off for 15 minutes. A cold launch starts a new session.
- **More → About → Check for updates** requests an immediate check. This also works when automatic checks are off. A network failure leaves the app usable offline.
- **Later** defers the same offer for 24 hours. A higher release can still be offered. No installer runs when an update is dismissed.
- **Update** requests Android's per-app install permission when needed. The app verifies the download and asks Android to confirm the replacement. A cancellation, failed check or interrupted download leaves the existing app installed. The updater removes its own temporary files. Files downloaded earlier by a browser remain under the device owner's control.

The public release list is requested over HTTPS from GitHub. GitHub receives connection metadata such as the IP address. The app sends no journal data, photos, credentials or installed version in this request. Downloads use the repository's GitHub Releases URL and its release asset storage. The APK must match the published SHA-256 digest, file size, application ID, installed signing certificate and tag version. The version code must increase.

## Prepare the next test release

1. Increase both version fields in `app/pubspec.yaml`. For example, after `1.0.2+3` the next patch could be `1.0.3+4`.
2. Build the ARM64 and x86-64 universal APK using the **same external test keystore** as the installed build. The CI verification job generates a temporary key that cannot upgrade existing installs. Follow the [signing and verification guide](RUNBOOK.md). Keep all credentials outside Git.
3. Create a draft GitHub Release in `s4sxam/glowlog-android` with a tag matching the Android version name, for example `v1.0.3`. Attach exactly one APK, for example `GlowLog-1.0.3-Android-Test.apk`. Use a simple filename and a file of at most 200 MiB. Check the release asset digest and publish as a test pre-release.
4. Confirm the release is visible in the public Releases list. The updater checks the 20 most recent entries and selects the highest eligible numeric version, including published test pre-releases. Drafts, bare Git tags, Actions artifacts and Packages-only uploads do not trigger it.
5. Verify the offer on a test device running an earlier updater-enabled build. Check Later, cancellation, update confirmation, journal reopen, reminder reconciliation and Vault access with synthetic records. Keep earlier tags and assets for traceability.
