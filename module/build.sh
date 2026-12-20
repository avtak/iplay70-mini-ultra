#!/usr/bin/env bash
# Builds the two RRO overlay APKs and packages the iplay70_stock Magisk zip.
set -euo pipefail

M="$(cd "$(dirname "$0")" && pwd)"
ANDROID_SDK_ROOT="${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}"

if [ -z "${BUILD_TOOLS:-}" ]; then
  BUILD_TOOLS="$(find "$ANDROID_SDK_ROOT/build-tools" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort -V | tail -n 1 || true)"
fi
if [ -z "${ANDROID_JAR:-}" ]; then
  if [ -f "$ANDROID_SDK_ROOT/platforms/android-36/android.jar" ]; then
    ANDROID_JAR="$ANDROID_SDK_ROOT/platforms/android-36/android.jar"
  else
    ANDROID_JAR="$(find "$ANDROID_SDK_ROOT/platforms" -mindepth 2 -maxdepth 2 -name android.jar 2>/dev/null | sort -V | tail -n 1 || true)"
  fi
fi

if [ -z "$BUILD_TOOLS" ] || [ ! -x "$BUILD_TOOLS/aapt2" ]; then
  echo "Error: Android build-tools not found. Set ANDROID_SDK_ROOT or BUILD_TOOLS." >&2
  exit 1
fi
if [ -z "$ANDROID_JAR" ] || [ ! -f "$ANDROID_JAR" ]; then
  echo "Error: android.jar not found. Set ANDROID_SDK_ROOT or ANDROID_JAR." >&2
  exit 1
fi

KEYSTORE="${KEYSTORE:-$M/overlay-key.p12}"
KEYSTORE_PASS="${KEYSTORE_PASS:-android}"
if [ ! -f "$KEYSTORE" ]; then
  cat >&2 <<'EOF'
Error: signing keystore not found.
Set KEYSTORE=/path/to/overlay-key.p12 (and KEYSTORE_PASS if needed), or generate one:
  keytool -genkeypair -storetype PKCS12 -keystore overlay-key.p12 \
    -storepass android -keypass android -alias overlay -keyalg RSA -keysize 2048 \
    -validity 10000 -dname "CN=iplay70 overlay"
EOF
  exit 1
fi

OUT_DIR="${OUT_DIR:-$M/dist}"
mkdir -p "$OUT_DIR" "$M/zip/system/product/overlay"

echo "Using BUILD_TOOLS: $BUILD_TOOLS"
echo "Using ANDROID_JAR: $ANDROID_JAR"

O="$(mktemp -d)"
trap 'rm -rf "$O"' EXIT

for x in android settings; do
  (
    cd "$M/overlay-$x"
    "$BUILD_TOOLS/aapt2" compile --dir res -o "$O/$x.zip"
    "$BUILD_TOOLS/aapt2" link -I "$ANDROID_JAR" --manifest AndroidManifest.xml -o "$O/$x-u.apk" "$O/$x.zip"
  )
  "$BUILD_TOOLS/zipalign" -f 4 "$O/$x-u.apk" "$O/$x-a.apk"
  "$BUILD_TOOLS/apksigner" sign --v4-signing-enabled false \
    --ks "$KEYSTORE" --ks-pass "pass:$KEYSTORE_PASS" \
    --out "$M/zip/system/product/overlay/IPlay70Stock-$x.apk" \
    "$O/$x-a.apk"
done

V="$(grep '^version=' "$M/zip/module.prop" | cut -d= -f2)"
Z="$OUT_DIR/iplay70-stock-v$V.zip"
rm -f "$Z" "$Z.sha256"
(
  cd "$M/zip"
  zip -qr "$Z" META-INF module.prop system.prop service.sh uninstall.sh customize.sh system
)
(
  cd "$OUT_DIR"
  sha256sum "iplay70-stock-v$V.zip" > "iplay70-stock-v$V.zip.sha256"
)

echo "Built: $Z"
cat "$Z.sha256"
