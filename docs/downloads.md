# Downloads

Every file this guide uses, and where to get it. Links were checked on 20.12.2026. This repository does not host firmware, bootloader files or other people's apps.

**After each download, compare the checksum** with [start-here.md](start-here.md#checksums-of-the-files-we-used).

## Files for the tablet

| File | Where | Notes |
|---|---|---|
| Stock firmware **V3.0L.3**: `U880_B14_V3.0L.3_20250820.7z` (about 2 GB) | Google Drive link in [XDA post #1](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/post-90234311) | Community upload, not from Alldocube. Get it **before** you start: you need it for the way back. |
| Chinese bootloader file: `U880_root.zip` (76.6 MB) | Attachment of [XDA post #1](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/post-90234311) | Needs a free XDA account. Contains `abl.elf` and the Windows tools. |
| **crDroid 12.12** (Android 16): `crDroid-12.12-GSI_treble_arm64-ab-GAPPS-20260922.img.xz` | [Doze-off release 2026-09-22](https://github.com/Doze-off/crdroid_gsi_treble/releases/tag/2026-09-22) | Take this release. The newest one on that page is Android 17, which we did not test. We used GAPPS, not VANILLA or MICROG. |
| **Magisk 31.1**: `Magisk-v31.1.apk` | [Magisk v31.1 release](https://github.com/topjohnwu/Magisk/releases/tag/v31.1) | Not `app-debug.apk`. |
| Module: `iplay70-stock-v1.6.zip` | [Our v1.6 release](https://github.com/avtak/iplay70-mini-ultra/releases/tag/v1.6) | Optional. |
| DTS sound | [dts/README.md](../dts/README.md) | Optional. You build it from your own copy of the app. |

**You do not need a Chinese system.** Only the small bootloader file comes from the Chinese model.

**Two packages exist for V3.0L.3.** We used the one from post #1. [Post #178](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/post-90655386) has another one, `U880_B14_V3.0L.3_20250820_v2.1.7z`. We did not use it, so our checksum may not match it.

## Tools for the computer

| Tool | Linux | Windows (not tested by us) |
|---|---|---|
| fastboot **r34.0.4** | [platform-tools_r34.0.4-linux.zip](https://dl.google.com/android/repository/platform-tools_r34.0.4-linux.zip) | [platform-tools_r34.0.4-windows.zip](https://dl.google.com/android/repository/platform-tools_r34.0.4-windows.zip) |
| EDL tool | [bkerler/edl](https://github.com/bkerler/edl), commit `1cda1a6` | QFIL and the Qualcomm USB driver, inside `U880_root.zip` |
| Everything else | [tools.md](tools.md) | [tools.md](tools.md) |

## If your tablet has firmware V3.0L.4

**We did not test V3.0L.4.** Read these posts in the XDA thread before you do anything:

- [Post #175](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/post-90651429): the V3.0L.4 firmware package.
- [Post #177](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/post-90655367): what changed. After the bootloader file is replaced, the tablet shows "Your device is corrupt", but fastboot still works.
- [Post #195](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/post-90780999): one owner reports unlocking and rooting V3.0L.4 on the stock system.

## Threads and projects to read

- [XDA: root and GSI guide for this tablet](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/) by texhno04. The Windows way, and the place to ask questions.
- [XDA: fixing the TEE on unlocked devices](https://xdaforums.com/t/fixing-tee-for-unlocked-devices-and-the-story-behind-play-integrity-being-broken-on-stock-rom.4773867/) by tongyuantongyu. The idea behind our [KeyMint fix](keymint-rkp.md).
- [u880-mainline](https://github.com/revolverXD/u880-mainline) by revolverXD. Arch Linux ARM on this tablet. Not our project, and not tested by us.
