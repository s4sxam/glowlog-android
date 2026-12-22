#!/usr/bin/env bash
# Run from app/ on Linux after flutter pub get. Never use a real signing key here.
set -euo pipefail

key_dir=$(mktemp -d)
export GLOWLOG_KEYSTORE="$key_dir/internal.p12"
trap 'rm -f -- "$GLOWLOG_KEYSTORE"; rmdir -- "$key_dir"' EXIT
GLOWLOG_STORE_PASSWORD=$(openssl rand -hex 24)
export GLOWLOG_STORE_PASSWORD

keytool -genkeypair -storetype PKCS12 -keystore "$GLOWLOG_KEYSTORE" \
  -storepass:env GLOWLOG_STORE_PASSWORD -alias internal -keyalg RSA \
  -keysize 3072 -validity 30 -dname "CN=GlowLog CI Test"
flutter build apk --release --no-pub --target-platform=android-arm64,android-x64

apk=build/app/outputs/flutter-apk/app-release.apk
node tool/check_apk.mjs "$apk"
apksigner verify --verbose "$apk"
