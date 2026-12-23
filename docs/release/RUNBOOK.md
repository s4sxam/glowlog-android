# Rebuild GlowLog for internal QA

Keep `app/` and `glowlog_components/` together at the repository root. Use synthetic records on a clean test target. See [v1.0.2 update requirements](UPDATES.md), [v1.0.1 verification](1.0.1.md), [screen previews](renders) and the [original acceptance mapping](TRACEABILITY.md).

## Toolchain

Use Flutter 3.50.3 stable with Dart 3.14.3, JDK 17, Android platform 36, Build Tools 36.0.0, platform-tools, CMake 3.22.1, NDK 28.2.13676358 and Node.js 24. The wrapper selects Gradle 9.5.0 with AGP 9.3.1 and Kotlin 2.4.20. Keep the two pub lockfiles and the wrapper. Put Java, Flutter, Node, platform-tools and Build Tools on PATH. Set JAVA_HOME and ANDROID_HOME. A clean machine needs network access for build dependencies. The application uses local data only.

## Internal release

Use an external test keystore, alias `internal`. Set GLOWLOG_KEYSTORE to the absolute path and GLOWLOG_STORE_PASSWORD to the shared key and store password in the build process. For a fresh identity, set these variables first, choose an unused external path and run the following PowerShell command. Never reuse a production key for these tests.

```powershell
keytool -genkeypair -storetype PKCS12 -keystore $env:GLOWLOG_KEYSTORE -storepass:env GLOWLOG_STORE_PASSWORD -alias internal -keyalg RSA -keysize 3072 -validity 3650 -dname "CN=GlowLog Internal Test"
```

From `app` in PowerShell 7.4 or later, run `./tool/verify.ps1`. The script checks both Flutter packages, regenerates the paired Pigeon clients with redaction, checks the catalog, runs the analyzer and Flutter suites, refreshes the clinical and asset inventories, then builds, runs JVM tests and audits the APK. Use `-Offline` for cached Pub packages only. Use `-SkipBuild` for Dart and component checks without signing. Set GLOW_RENDERS to an empty external directory to retain the synthetic widget renders.

For an incremental build after tests, run these commands from the app folder. The APK pairs both 64-bit Flutter engines with their AOT code. Keep the Gradle ABI list, target selection and artifact audit in sync.

```powershell
flutter pub get
flutter build apk --release --no-pub '--target-platform=android-arm64,android-x64'
Push-Location android
.\gradlew.bat :app:testDebugUnitTest --max-workers=1
Pop-Location
$apk = 'build/app/outputs/flutter-apk/app-release.apk'
node tool/check_apk.mjs $apk
apksigner verify --verbose --print-certs $apk
node tool/clinical_review.mjs --distribution
```

The final command must fail until the matching independent clinical approval is present. Keep the APK private. The JVM task uses the debug variant because Gradle exposes only that unit-test task in this project. The release application uses production adapters and a separate internal test signature. A different signer cannot update the existing installation. Use a fresh emulator for a new identity. Removing an installation destroys local data.

## Installed release checks

Run the heavy jobs sequentially on a 4 GB host. Stop the build daemon before booting Android. Build the separate instrumentation APK with the same internal identity. Never ship that APK. The test checks the production Activity and app-private storage in the target process. The command below assumes a fresh API 35 x86_64 test AVD on port 5572. Use the actual test emulator serial in other environments.

```powershell
./tool/device/build.ps1
Push-Location android
.\gradlew.bat --stop
Pop-Location
adb devices -l
$device = 'emulator-5572'
adb -s $device shell getconf PAGE_SIZE
adb -s $device shell cmd connectivity airplane-mode enable
adb -s $device install $apk
adb -s $device install build/device/smoke.apk
adb -s $device shell am instrument -w dev.quietlight.glowlog.smoke/.ReleaseSmoke
```

Require an explicit PASS and verify page size on the running target. After a synthetic onboarding journey, rerun with `-e mode return` before the instrumentation component to look for Today. The test reads the header and alias presence only. It outputs no journal contents. Follow [alarm exercises](ALARMS.md) and [Vault checks](VAULT.md) on physical devices separately. Leave window protection enabled during testing.
