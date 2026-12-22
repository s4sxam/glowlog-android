# Android build evidence

The supplied archive contained no backend or Android project. This is the debug APK of the new Flutter host, built with `flutter build apk --debug --no-pub` after package setup. [Build output](evidence/android-build.txt) and [test coverage](coverage.md) accompany the source.

| Item | Observed |
| --- | --- |
| Label and application ID | GlowLog Preview · `dev.quietlight.glowlog` |
| Build | 1.0.0, version code 1, debug signed |
| Tools | Flutter 3.50.3, Dart 3.14.3, Java 17, AGP 9.3.1, Gradle 9.5.0, Android Build Tools 36.0.0 |
| Platform | minimum 26, compile and target 36 |
| ABIs | arm64-v8a, armeabi-v7a and x86_64 |
| APK | `GlowLog-preview.apk` · 162,157,125 bytes |
| SHA-256 | `92ee4320893e063cb5d6a392b973a67cb0545597f9e36389f91a4d084e667773` |
| Signature | `apksigner verify --verbose` passed, one signer, v2 scheme |
| Contents | Dart kernel present. `MainActivity` and `dev.quietlight.glowlog/host` were present in classes3.dex. |
| Debug permissions | Flutter development INTERNET and the package-local dynamic receiver permission. Backup disabled. |
| Alignment | `zipalign -c -P 16 4` returned 0. NDK llvm-readelf showed 0x10000 alignment on each LOAD segment of the three Flutter libraries and arm64 validation layer in the stripped native build output. |

Gradle's download of AAPT2 timed out during the first attempt. The matching Google Maven package 9.3.1-15703166 was downloaded separately and checked against the repository checksum. A workspace-only Gradle override pointed at the extracted compiler. The source uses normal Gradle dependency resolution. A clean installation needs network access to fetch dependencies. No machine-specific SDK path, signing key or compiler override is included in the ZIP.

The checks above are static checks of the debug artifact. ADB listed no connected device. The APK has not been installed or run on Android here. Release AAB signing, alignment, manifest policy, 16 KB device execution and physical-device acceptance remain open.

## Source and copy inventory

The Android resources and Flutter painters are tracked in [asset-sources.sha256](evidence/asset-sources.sha256). The font manifest lists Material Icons. Body text uses the system family. See the [third-party notices](evidence/third-party-notices.txt) extracted from the build.

The [English review inventory](evidence/english-keys.csv) covers 765 app keys and 221 component keys. It records the UTF-8 message hash and pending status. 206 entries carry the clinical review marker. File references use a text search for directly accessed keys and are a starting point for review. Inherited, indirect and native placements, rule hashes, triggering states and final review decisions need verification. No key is marked approved. To regenerate both inventories run `node tool/inventory.mjs` from `app` after merging the copy.
