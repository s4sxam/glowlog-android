# Local verification for an internal Android build. Run in PowerShell 7.
param([switch]$Offline, [switch]$SkipBuild)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$app = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$pubFlags = @(if ($Offline) { '--offline' })
Push-Location $app
try {
    Set-Location ../glowlog_components
    flutter pub get @pubFlags
    flutter test --no-pub -j 1 --reporter expanded
    Set-Location $app
    flutter pub get @pubFlags
    node tool/merge.mjs --check
    flutter gen-l10n
    dart run pigeon --input pigeons/core.dart
    dart run pigeon --input pigeons/reminders.dart
    node tool/redact_generated.mjs
    dart analyze
    flutter test --no-pub -j 1 --reporter expanded
    node tool/clinical_review.mjs --write
    node tool/inventory.mjs
    if (!$SkipBuild) {
        if (!$env:GLOWLOG_KEYSTORE -or !$env:GLOWLOG_STORE_PASSWORD) { throw 'Internal signing environment required.' }
        if (!(Test-Path -LiteralPath $env:GLOWLOG_KEYSTORE -PathType Leaf)) { throw 'Missing internal keystore.' }
        flutter build apk --release --no-pub --target-platform 'android-arm64,android-x64'
        Push-Location android
        try {
            .\gradlew.bat :app:testDebugUnitTest --max-workers=1
        } finally { Pop-Location }
        $apk='build/app/outputs/flutter-apk/app-release.apk'
        node tool/check_apk.mjs $apk
        apksigner verify --verbose --print-certs $apk
    }
} finally { Pop-Location }
