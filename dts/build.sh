#!/usr/bin/env bash
# Builds the iplay70_dts Magisk zip from YOUR OWN copy of the stock DTS app.
# The app belongs to DTS and Alldocube. This repository does not contain it. Do not share the built zip.
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: dts/build.sh SOURCE
  --adb                  copy the app from a connected tablet that still runs the stock system
  FIRMWARE.7z            take it from the stock firmware package (needs 7z and debugfs, about 1.2 GB free)
  system.img             take it from the unpacked stock system image (needs debugfs)
  com.dts...apk          use an app file you already copied

Environment:
  OUT_DIR                where the zip goes (default: dts/dist)
  ALLOW_OTHER_VERSION=1  accept an app that differs from the tested one (firmware V3.0L.3)
USAGE
}

die() { echo "Error: $*" >&2; exit 1; }
need() { command -v "$1" >/dev/null 2>&1 || die "'$1' is not installed."; }

PKG=com.dts.dtsaudioprocessing
APP_PATH="/system/app/$PKG/$PKG.apk"
# The app in stock firmware U880_B14_V3.0L.3_20250820, the only version tested.
TESTED_SHA256=a52aec018a473de485ae6229ad6daa65f8e459efa4bab5e56080f74abe7d2f0f

[ $# -eq 1 ] || { usage >&2; exit 2; }
case "$1" in -h|--help) usage; exit 0 ;; esac
need zip
need sha256sum

HERE="$(cd "$(dirname "$0")" && pwd)"
OUT_DIR="${OUT_DIR:-$HERE/dist}"
mkdir -p "$OUT_DIR"
OUT_DIR="$(cd "$OUT_DIR" && pwd)"
# Work next to the output, not in /tmp: system.img is 1.1 GB and /tmp is often in RAM.
WORK="$(mktemp -d "$OUT_DIR/.work.XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
APK="$WORK/app.apk"

from_image() {
  need debugfs
  # Runs inside WORK with relative names, because debugfs cannot handle spaces in paths.
  (cd "$WORK" && ln -s "$1" input.img && debugfs -R "dump $APP_PATH app.apk" input.img >/dev/null 2>&1) || true
  [ -s "$APK" ] || die "no DTS app found in this image. Use the raw stock system.img (convert a sparse one with simg2img first)."
}

case "$1" in
  --adb)
    need adb
    DEV="$(adb shell getprop ro.product.vendor.device | tr -d '\r')" || die "no tablet found over adb."
    [ "$DEV" = iPlay_70_mini_Ultra ] || die "the connected device is '$DEV', not an iPlay 70 mini Ultra."
    adb pull "$APP_PATH" "$APK" >/dev/null || die "could not copy $APP_PATH. Is the tablet still on the stock system?"
    ;;
  -*) usage >&2; exit 2 ;;
  *)
    [ -f "$1" ] || die "file not found: $1"
    SRC="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
    case "$SRC" in
      *.apk) cp "$SRC" "$APK" ;;
      *.img) from_image "$SRC" ;;
      *.7z)
        need 7z
        echo "Unpacking system.img from the firmware package. This can take a few minutes."
        7z e -y -bso0 -bsp0 -r -o"$WORK" "$SRC" system.img || die "could not unpack the firmware package."
        [ -s "$WORK/system.img" ] || die "no system.img in this package."
        from_image "$WORK/system.img"
        ;;
      *) usage >&2; exit 2 ;;
    esac
    ;;
esac

SHA="$(sha256sum "$APK" | cut -d' ' -f1)"
if [ "$SHA" != "$TESTED_SHA256" ]; then
  echo "This app differs from the tested one." >&2
  echo "  yours:  $SHA" >&2
  echo "  tested: $TESTED_SHA256 (firmware V3.0L.3)" >&2
  [ "${ALLOW_OTHER_VERSION:-0}" = 1 ] || die "stopped. To build anyway, untested, set ALLOW_OTHER_VERSION=1."
fi

STAGE="$WORK/zip"
cp -r "$HERE/zip" "$STAGE"
mkdir -p "$STAGE/system/app/$PKG"
install -m 644 "$APK" "$STAGE/system/app/$PKG/$PKG.apk"

V="$(grep '^version=' "$HERE/zip/module.prop" | cut -d= -f2)"
Z="$OUT_DIR/iplay70-dts-v$V.zip"
rm -f "$Z"
(cd "$STAGE" && zip -qr "$Z" META-INF module.prop service.sh uninstall.sh customize.sh system)
echo "Built: $Z"
echo "For your own tablet only. It contains the DTS app, so do not upload or share it."
