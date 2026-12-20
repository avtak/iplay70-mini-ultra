# Hardware KeyMint Attestation Fix (RKP Mode)

> **Read before running**
> - Tested on **one tablet only**: Alldocube iPlay 70 mini Ultra (U880), stock vendor **`U880_B14_V3.0L.3_20250820`**, crDroid 12.12 GSI (Android 16), Magisk 31.1, unlocked bootloader. **Not tested on `V3.0L.4` or newer.**
> - **Writes to Qualcomm RPMB may not be reversible.** Restoring a `persist` backup restores only the `persist` filesystem files, not RPMB state. The tool's own messages indicate device ID provisioning may be one-time.
> - **Back up `persist` before running the command, and never share that backup.** It holds device-specific data.
> - Credit for this method belongs to **tongyuantongyu** and [XDA thread 4773867](https://xdaforums.com/t/fixing-tee-for-unlocked-devices-and-the-story-behind-play-integrity-being-broken-on-stock-rom.4773867/).

No leaked keybox, no foreign binary, and no spoofing module are used. The command runs the tablet's own stock `/vendor/bin/KmInstallKeybox` tool so Google's Remote Key Provisioning (RKP) server can issue real hardware-backed keys.

## Symptom

While unlocked on crDroid 12.12:

- Plain Keystore keys work, but any **attested** key fails with `-49` (`SECURE_HW_COMMUNICATION_FAILED`).
- `cmd remote_provisioning csr default` fails with `-18` (`generate_csr_v2`).
- Apps such as **X** refuse to sign in, and **Battery Guru** logs `TEE is broken`.

## Cause

1. **Missing RKP properties on the GSI:** Stock `product/etc/build.prop` sets `remote_provisioning.enable_rkpd=true` and `remote_provisioning.hostname=remoteprovisioning.googleapis.com`. The GSI omits them. The `iplay70_stock` module sets both.
2. **Missing `_Alt` secure storage folder while unlocked:** When the bootloader is unlocked, Qualcomm QTEE reads a separate `*_Alt` SFS directory inside `/mnt/vendor/persist/data/` instead of the locked factory directory. The factory device IDs were missing in `*_Alt`, causing `generate_csr_v2` to return `-18` and attested `generate_key` to return `-49`.

## Pre-checks (read-only)

Run these over `adb shell` (with root where needed) before touching anything:

```bash
adb shell getprop ro.product.vendor.device
adb shell getprop remote_provisioning.enable_rkpd
adb shell getprop remote_provisioning.hostname
adb shell "su -c 'ls -l /vendor/bin/KmInstallKeybox /vendor/lib64/libqtikeymaster4.so /vendor/lib64/libqtikeymint.so'"
adb shell 'getprop | grep -E "^\[ro\.product\.(brand|device|name|manufacturer|model)\]|^\[ro\.serialno\]"'
```

> **Warning:** the last `getprop` command prints `ro.serialno` (your tablet's serial number). **Never post or share that output.**

Confirm:

- `ro.product.vendor.device` is `iPlay_70_mini_Ultra`.
- Both `remote_provisioning.*` properties match stock (install `iplay70_stock` v1.5 and reboot if not).
- The `ro.product.*` values match the stock firmware values (read from `U880_B14_V3.0L.3_20250820` `odm.img`, `product.img`, and `system_ext.img`; not overwritten by a GSI spoofing prop):
  - `ro.product.brand`: `ALLDOCUBE`
  - `ro.product.device`: `iPlay_70_mini_Ultra`
  - `ro.product.name`: `iPlay_70_mini_Ultra`
  - `ro.product.manufacturer`: `ALLDOCUBE`
  - `ro.product.model`: `iPlay 70 mini Ultra`
- `/vendor/bin/KmInstallKeybox` exists (without root, `ls -l` on these `/vendor` files fails with `Permission denied`). On the tested `V3.0L.3` unit, SHA-256 started with `46251e9b` and ended with `83bff2`, size 94264 bytes.

Note: do **not** trust `strings` to check whether your `KmInstallKeybox` supports `rkp` mode. On `V3.0L.3`, the compiler inlined the `"rkp"` check as immediate integer bytes, so `strings` missed it.

## Back up `persist` first (never share it)

Dump `/dev/block/by-name/persist` (32 MB) to your computer and compare SHA-256 before running the tool:

```bash
adb shell "su -c 'dd if=/dev/block/by-name/persist of=/data/local/tmp/persist_before_km.img bs=1M && sha256sum /data/local/tmp/persist_before_km.img'"
adb pull /data/local/tmp/persist_before_km.img ./persist_before_km.img
sha256sum ./persist_before_km.img
adb shell "su -c 'rm -f /data/local/tmp/persist_before_km.img'"
```

Keep `persist_before_km.img` offline with your EDL backup. **Never upload or share it.** Remember: restoring it puts back the `persist` filesystem only, not any RPMB state.

## The fix command

Run as root on the tablet:

```bash
adb shell "su -c 'LD_LIBRARY_PATH=/vendor/lib64:/vendor/lib64/hw /vendor/bin/KmInstallKeybox dummy dummy true rkp'"
```

What each argument does:

- `dummy` (arg 1, keybox file): skipped in `rkp` mode. No XML keybox file is opened or needed.
- `dummy` (arg 2, device ID): skipped in `rkp` mode.
- `true` (arg 3, provision device IDs): instructs the tool to store the device IDs in the active QTEE SFS folder (`_Alt` while unlocked).
- `rkp` (arg 4, mode): skips keybox installation and runs device ID provisioning for Remote Key Provisioning only.

What happened on the tested Wi-Fi-only tablet:

- QMI lookup timed out cleanly (expected, because there is no modem or IMEI).
- The tool read the 6 stock Android properties (`brand`, `device`, `name`, `manufacturer`, `model`, `serialno`).
- Output ended with `TEE done`, `InstallKeybox is done!`, and exit code `0`.
- Inside `/mnt/vendor/persist/data/`, a new `*_Alt` folder appeared with the same 11 SFS files, index file, and `.bak` pairs as the locked factory folder. The locked factory folder's timestamps stayed untouched.

Perform a **full reboot** afterwards (never a soft reboot).

## Post-reboot verification

Run these checks after the tablet finishes booting:

```bash
adb shell "cmd remote_provisioning csr default > /data/local/tmp/csr.out 2>/dev/null; echo exit=\$?; wc -c < /data/local/tmp/csr.out; rm -f /data/local/tmp/csr.out"
adb shell "su -c '/vendor/bin/rkp_factory_extraction_tool --self_test=true; echo exit=\$?'"
adb shell "su -c 'cat /proc/bootconfig | grep verifiedbootstate'"
adb shell "logcat -d | grep -iE 'RkpdRegistrationBinder|Key successfully assigned'"
adb shell "dumpsys android.security.maintenance"
```

Observed results on the tested tablet after reboot:

| Check | Result |
|---|---|
| `cmd remote_provisioning csr default` | Exit `0`, `2057` bytes (previously `-18`) |
| `rkp_factory_extraction_tool --self_test=true` | Exit `0` |
| `logcat` | `Key successfully assigned to client` |
| `dumpsys android.security.maintenance` | Attested EC P-256 keygens succeeded (`7` succeeded, `1` early-boot `-49` fallback before `rkpd` fetched keys; before the fix, all `21` failed) |
| `/proc/bootconfig` | Still `orange` (bootloader remains unlocked) |
| Factory locked SFS folder | Untouched |
| Official X app | Signs in and continues working after restarts |
| Battery Guru | Launches with no `TEE is broken` error |

Occasional `-28` (`abort_operation`) messages in `logcat` are harmless.

## What this does NOT fix

- **Widevine stays L3** while unlocked (`WVCdm` logs `BootCertificateChain` error 4). Widevine L1 returned only when relocked on stock `V3.0L.3` (tested before crDroid was flashed; returning from crDroid to stock and then relocking was **not tested**).
- **Google Play certification still fails** while unlocked. Play Integrity level was not measured (expected: basic at most; Device and Strong stay out of reach while unlocked). Apps that require Play certification or PairIP license checks (for example Cosmo / CodeSignal) remain blocked.
  - Play Store may show **"Lock bootloader to fix issue"**. **Never lock the bootloader with a GSI or root installed.**
- **Not verified:** whether the `*_Alt` folder survives relocking to stock and unlocking again later.
- **Not tested:** firmware `U880_B14_V3.0L.4_20260314` or newer.
