# Alldocube iPlay 70 mini Ultra (U880): Linux Guide, KeyMint Fix, and Magisk Module

Notes, a Linux-only guide, a hardware KeyMint RKP fix, and the `iplay70_stock` v1.6 Magisk module for the **Global Wi-Fi-only Alldocube iPlay 70 mini Ultra (U880)** (Qualcomm SM7675 / Snapdragon 7+ Gen 3, kernel 6.1.138, 12 GB RAM, 256 GB UFS).

> **Warning:** **Never lock the bootloader while a GSI, modified `vbmeta`, or Magisk root is installed.** The tablet will refuse to boot. Only relock on 100 % stock firmware.

## Tested scope

Everything here was tested on **one tablet only**, running:

- Stock vendor firmware: **`U880_B14_V3.0L.3_20250820`** (Android 14, security patch 2025-08-05, active slot `_a`)
- System: **crDroid 12.12 GApps GSI** (Android 16, `Doze-off/crdroid_gsi_treble`)
- Root: **Magisk 31.1** (`init_boot_a`)
- Host OS: **Fedora Linux** (no Windows used)

**Not tested on firmware `U880_B14_V3.0L.4_20260314` or newer.** Newer firmware added extra checks on `abl_a`. Stop and read the newest posts in [XDA thread 4754469](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/) before doing anything if your build is newer than `V3.0L.3`.

## Who this is for

This repository is for Linux users who want to:

- Back up the Global U880 over EDL without Windows
- Unlock the bootloader and run crDroid 12.12 (Android 16 GSI) with Magisk root
- Fix stock hardware behaviour (heat, Wi-Fi-only flags, double-tap to wake, auto-brightness, colour mode, haptics)
- Restore hardware KeyMint attestation with real Google RKP keys while unlocked

This repository is **not** for you if you need Widevine L1 (HD Netflix / Prime Video), a Google Play certified device, or an officially maintained custom ROM.

## What works

- Full read-only EDL partition backup from Linux (`bkerler/edl`); skips `super` and `userdata`, so the full stock firmware package is also needed to restore stock
- Flashing the Chinese model's ABL (`abl_a`, LUN 4) from Linux and unlocking with `fastboot flashing unlock`
- Testing GSIs without flashing via Android DSU
- Relocking on stock `V3.0L.3` **before crDroid was flashed** (only `abl_a` was Chinese, system and all other partitions were still stock); Widevine L1 returned after that relock. Returning from crDroid to stock and then relocking was **not tested**
- crDroid 12.12 GApps GSI (Android 16) with Magisk 31.1 on `init_boot_a`
- 144 Hz display, Wi-Fi 6 on 5 GHz, all tested sensors (accelerometer/gyro QMI8658, magnetometer IST8306, light JSA1130), USB PD PPS charging (~19 W), standby drain (~1 to 2 % per night)
- `iplay70_stock` v1.6 fixes: CPU heat from `com.android.phone`, tablet reboots after a Wi-Fi crash, Wi-Fi-only flags, double-tap to wake, dimmer indoor auto-brightness curve, **Warm (reading)** colour mode (intent 260), 40/60 ms touch haptics, tablet layout, stock RKP properties
- Hardware KeyMint attestation while unlocked via the tablet's own stock `/vendor/bin/KmInstallKeybox ... rkp` tool and real Google RKP keys (apps such as X sign in and survive restarts; Battery Guru shows no TEE error)

## What does not work

- **Widevine stays L3 while unlocked.** Streaming apps play in SD only. Widevine L1 returned when relocked on stock `V3.0L.3` (tested before crDroid was flashed; returning from crDroid to stock and then relocking was **not tested**).
- **Google Play certification fails while unlocked.** Play Integrity level was not measured (expected: basic at most; Device and Strong stay out of reach while unlocked). Some Play Store apps will refuse to install or run. Use the web version or a certified device for those apps.
- **No hardware HDR.** The BOE 144 Hz LCD is a 500-nit SDR panel with no HDR modes in its calibration file. Android 16 tone-maps HDR video in software during playback, but apps skip HDR streams because the display reports no HDR capabilities.
- **No Miracast.**
- **No palm or edge rejection setting.** The Novatek NT36523N driver exposes no palm/edge toggle (handled only inside touch firmware).
- **No DTS app included.** It belongs to DTS and Alldocube. [dts/](dts/README.md) has a script that builds the module from your own tablet's copy.
- **No native Linux distribution daily-driver guide.** Only Android GSI work is covered here.

## Main risks

- **Never lock the bootloader with a GSI, modified `vbmeta`, or Magisk root.** It will fail to boot.
- **Never use soft reboot** (for example inside LSPosed/Vector or similar tools). On this tablet, soft reboots triggered Android's rescue screen ("factory data reset" offered). Always perform a **full reboot**.
- **Never remove `com.android.devicelockcontroller`** during debloating. Removing it causes `system_server` to crash in a boot loop on the next restart.
- **KeyMint RKP repair writes to Qualcomm secure storage (RPMB).** RPMB writes may not be reversible. Back up `persist` first and never share that backup. See [docs/keymint-rkp.md](docs/keymint-rkp.md).
- **EDL writes can brick the tablet.** Write only to the exact partition and LUN intended, verify checksums, and keep both your read-only EDL backup and the full stock firmware package offline (the EDL backup skips `super`).
- **Firmware and ABL files come from community uploads**, not from Alldocube. This repo does not host them.

## Contents

- **[docs/start-here.md](docs/start-here.md)**: read this first. Who should not do this, step order, checksums, and limits.
- **[docs/going-back.md](docs/going-back.md)**: how to undo each step, return to stock, lock again, and handle problems.
- **[docs/downloads.md](docs/downloads.md)**: every file you need, where to get it, and which version to take.
- [docs/tools.md](docs/tools.md): Linux tools (tested on Fedora), Windows tools (not tested by us), and optional `scrcpy`.
- [docs/what-we-faced.md](docs/what-we-faced.md): every problem we hit, what we got wrong, and honest notes after a month of daily use.
- [docs/linux-guide.md](docs/linux-guide.md): Linux-only steps for stock checks, EDL backup, ABL flash, unlock, DSU, crDroid 12.12 GSI, Magisk 31.1, relock, and rescue.
- [docs/keymint-rkp.md](docs/keymint-rkp.md): hardware KeyMint RKP fix (cause, pre-checks, `persist` backup, command, checks, and limits).
- [module/README.md](module/README.md): `iplay70_stock` v1.6 Magisk module source, comparison with `texhno04`'s v1.16 module, and build steps.
- [dts/README.md](dts/README.md): build the stock DTS sound module from your own copy of the app.
- [AGENTS.md](AGENTS.md): short rules for AI agents helping with this tablet (`CLAUDE.md` loads it).
- **Release zip:** see the GitHub Releases page for `iplay70-stock-v1.6.zip` and its SHA-256 checksum. (The public zip does not turn Wireless debugging on at boot. v1.6 was checked on the tablet with one extra line, see [module/README.md](module/README.md).)

## Credits

- **texhno04**: original U880 unlock/root/GSI guide and tweak module v1.16 ([XDA thread 4754469](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/))
- **Doze-off**: crDroid 12.12 GSI ([Doze-off/crdroid_gsi_treble](https://github.com/Doze-off/crdroid_gsi_treble))
- **tongyuantongyu**: Qualcomm unlocked-TEE / `KmInstallKeybox ... rkp` method ([XDA thread 4773867](https://xdaforums.com/t/fixing-tee-for-unlocked-devices-and-the-story-behind-play-integrity-being-broken-on-stock-rom.4773867/))
- **bkerler/edl**: Linux EDL tool ([bkerler/edl](https://github.com/bkerler/edl))
- **topjohnwu/Magisk**: root and module framework ([topjohnwu/Magisk](https://github.com/topjohnwu/Magisk))

## AI disclosure

AI assistants helped research, disassemble/check local tooling behaviour, write documentation, and package this repository. Every procedure marked as tested was run and observed by the author on one tablet. Anything we did not run (such as firmware `V3.0L.4` and the way back from crDroid to stock) is marked as not tested.

## Licence

GNU General Public License v3.0. See [LICENSE](LICENSE).
