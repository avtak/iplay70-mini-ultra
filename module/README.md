# iplay70_stock (v1.6)

Magisk module that restores stock U880 behaviour on an Android 16 GSI (tested with crDroid 12.12 GApps and Magisk 31.1 on stock vendor `U880_B14_V3.0L.3_20250820`).

The installer checks `ro.product.vendor.device=iPlay_70_mini_Ultra` and `arm64`, then aborts on other devices.

## Public build note

In this public source and release zip, the lines in `zip/service.sh` that turned Wireless debugging (`adb_wifi_enabled`) on at every boot were removed for safety.

**v1.6** adds one thing to v1.5: the Wi-Fi crash recovery. Our own v1.6 (the same code plus the Wireless debugging line) was installed and checked on the tablet on 23.12.2026. The public v1.6 zip itself was checked on the computer only.

The public v1.5 zip was installed on the tablet on 20.12.2026 (crDroid 12.12, Magisk 31.1) and checked after a full reboot: installed files match the release zip, `com.android.phone` is off, both gesture nodes are on, the brightness curve, colour modes and haptics are active, and the KeyMint CSR check still succeeds.

## What it does

| Part | File | Purpose |
|---|---|---|
| CPU heat fix | `zip/service.sh` | Runs `pm uninstall --user 0 com.android.phone` during the first 5 minutes after boot (every 15 s) so it cannot spin at ~150 % CPU looking for a missing modem. |
| Wi-Fi crash recovery | `zip/service.sh` | Sets `persist.vendor.ssr.restart_level=ALL_ENABLE`. If the Wi-Fi firmware crashes, only Wi-Fi restarts, not the whole tablet. Stock sets this in its own `init.rc`, which a GSI replaces. It does **not** stop the crash itself. |
| Wi-Fi-only features | `zip/system/vendor/etc/permissions/iplay70-wifi-only.xml` | Declares all 13 `android.hardware.telephony*` features unavailable, matching stock U880. |
| Single-slot prop | `zip/system.prop` | `persist.radio.multisim.config=ssss` (vendor reports `dsds`, which makes GSIs show two empty SIM slots). |
| Hide SIM rows | `overlay-settings/res/values/config.xml` | Sets `config_show_sim_info=false` to hide SIM status / IMEI rows in About tablet. |
| Tablet layout | `zip/system.prop` | `ro.build.characteristics=tablet` (stock value; GSIs default to `device`). |
| Stock RKP props | `zip/system.prop` | `remote_provisioning.enable_rkpd=true` and `remote_provisioning.hostname=remoteprovisioning.googleapis.com` (missing on the GSI, required for Google RKP after the KeyMint `_Alt` fix). |
| Double-tap to wake | `zip/service.sh`, `overlay-android/`, `NVTCapacitiveTouchScreen.kl` | Maps Novatek touch key `744` to `WAKEUP`, sets `config_supportDoubleTapWake=true`, and mirrors `Settings > Display > Tap to wake` to the driver's `gesture_function` and `panel_gesture_function` sysfs nodes. |
| Auto-brightness curve | `overlay-android/res/values/config.xml` | Enables `config_automatic_brightness_available=true` and sets a dimmer indoor curve (linear mapping `(v-1)/254`, targets `0:3%`, `1:6%`, `5:9%`, `15:14%`, `40:22%`, `100:33%`, `250:50%`, `600:70%`, `1500:100%`; stock hit 100 % at 255 lux). |
| Doze brightness | `overlay-android/res/values/config.xml` | Sets `config_screenBrightnessDoze=17` (matches stock). |
| Touch haptics | `overlay-android/res/values/config.xml` | Raises LED-mode fallback pulses to `40 ms` (click) and `60 ms` (long press). Stock 20 ms / 30 ms pulses could not be felt. |
| Warm colour mode | `overlay-android/` and `overlay-settings/` | Adds Alldocube's QDCM render intent `260` (`880warm`) as **Warm (reading)** in Settings > Display > Colors. |
| Clean uninstall | `zip/uninstall.sh` | Resets gesture nodes to `0`, restores `com.android.phone` for user 0 on the next boot, and removes `/data/adb/iplay70_stock.{nodes,log}`. |

Log output on the tablet: `/data/adb/iplay70_stock.log`.

## Comparison with texhno04's tweak module v1.16

Credits to **texhno04** ([XDA thread 4754469](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/)) for the original GSI tweak module and research. This module was built from stock `U880_B14_V3.0L.3_20250820` values after comparing v1.16 against stock:

| v1.16 part | Status in `iplay70_stock` v1.6 |
|---|---|
| Remove `com.android.phone` at boot | Kept (needed for heat fix). |
| `persist.radio.multisim.config=ssss`, unavailable telephony features, `config_show_sim_info=false` | Kept (matches stock Wi-Fi-only layout). |
| `config_voice/sms/mobile_data_capable=false` | Kept (matches stock). |
| Double-tap to wake (sysfs nodes, key `744`, framework flag) | Kept (needed on GSI). |
| `ro.radio.noril=yes` | Dropped (already `yes` on the GSI for `apq`). |
| `persist.sys.phh.low_gamma_brightness=true` | Dropped (controlled in Treble Settings). |
| `debug.sf.latch_unsignaled=1` | Dropped (Treble setting overrides it). |
| Subsystem restart (`ALL_ENABLE`) | Kept since v1.6. We first left it out and wrote that stock does not set it. That was wrong: stock sets it in `/system/etc/init/hw/init.rc`. |
| v1.16 auto-brightness overlay (priority 699) | Replaced with priority 900 linear curve tuned for dim indoor use and daylight. |
| `config_screenBrightnessDoze=17` | Kept (matches stock). |

## Build from source

Requirements on Linux: Android SDK `build-tools` (`aapt2`, `zipalign`, `apksigner`), an `android.jar` platform JAR, `zip`, `sha256sum`, and `keytool` (to generate your own signing key).

1. Generate a PKCS#12 keystore (never commit it):

```bash
keytool -genkeypair -storetype PKCS12 -keystore module/overlay-key.p12 \
  -storepass android -keypass android -alias overlay -keyalg RSA -keysize 2048 \
  -validity 10000 -dname "CN=iplay70 overlay"
```

2. Build the zip:

```bash
./module/build.sh
```

Environment overrides supported by `build.sh`: `ANDROID_SDK_ROOT`, `BUILD_TOOLS`, `ANDROID_JAR`, `KEYSTORE`, `KEYSTORE_PASS`, `OUT_DIR`. By default, `build.sh` links against `platforms/android-36/android.jar` (matching the tested v1.5 build), falling back to the newest installed `android.jar` only if `android-36` is absent.

Output: `module/dist/iplay70-stock-v1.6.zip` and `module/dist/iplay70-stock-v1.6.zip.sha256`.

## Install

1. Download `iplay70-stock-v1.6.zip` from GitHub Releases (or build it above) and verify its SHA-256.
2. Open Magisk > **Modules** > **Install from storage** and select the zip.
3. Do a **full reboot** (never a soft reboot on this tablet).

Note: if you install over a different module that also enables auto-brightness or removes `com.android.phone`, remove the old module first to avoid conflicts.

## Licence

GNU General Public License v3.0 (`../LICENSE`).
