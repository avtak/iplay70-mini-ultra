# Start Here: From a Stock Tablet to crDroid, Step by Step

Read this page and [going-back.md](going-back.md) to the end before you run the first command.

## Is this for you?

Do it if you accept all of these:

- **You can lose the tablet.** One owner in the [XDA thread](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/) hard-bricked theirs after flashing a GSI and then flashing stock images one by one with fastboot.
- **All data is erased**, at least once when you unlock and again when you install crDroid.
- **You lose** Widevine L1 (HD streaming), Google Play certification, Miracast, and system updates from Alldocube.
- **Returning the tablet to the shop, or using the warranty, can become harder.** Test the stock tablet first.
- **The device is less secure.** With an unlocked bootloader, someone who holds the tablet can flash changed software. Root makes this worse. Do not keep your only copy of anything on it.
- **There is no one-click way back** that we tested. See [going-back.md](going-back.md).

Do **not** use this guide on:

- another model, even a similar one (the Alldocube Ultra Pad needs different files, and these can brick it)
- firmware **V3.0L.4** or newer, unless you first read the newest posts in the XDA thread. Nothing here was tested on it.

## What you need

- The **Global** iPlay 70 mini Ultra (U880) on firmware `U880_B14_V3.0L.3_20250820`
- A Linux computer with about 40 GB free, and a USB data cable
- More than 60 % battery
- The files listed in [downloads.md](downloads.md) and the tools in [tools.md](tools.md)

Also helpful before you start: [what-we-faced.md](what-we-faced.md) (problems we hit and what we got wrong) and [AGENTS.md](../AGENTS.md) (rules if you use an AI agent to help).

## The order

| Step | What happens | Erases data? | Where |
|---|---|---|---|
| 1 | Use the stock tablet for some days. Turn off system updates | No | [Section 1](linux-guide.md#1-before-you-start-stock-checks) |
| 2 | Download **everything**, including the full stock firmware, and compare the checksums below | No | [downloads.md](downloads.md) |
| 3 | Copy the DTS app now if you want it later. It is easiest on stock | No | [dts/README.md](../dts/README.md) |
| 4 | Back up over EDL. Copy the backup to a second disk | No | [Section 3](linux-guide.md#3-full-read-only-edl-backup-while-locked) |
| 5 | Write the Chinese bootloader file (ABL) | No | [Section 4](linux-guide.md#4-flash-the-chinese-abl-abl_a-lun-4) |
| 6 | Unlock | **Yes** | [Section 5](linux-guide.md#5-unlock-the-bootloader-wipes-all-data) |
| 7 | Try crDroid in DSU without installing it | No | [Section 6](linux-guide.md#6-optional-test-a-gsi-without-flashing-dsu) |
| 8 | Install crDroid. **From here the stock system is gone** | **Yes** | [Section 7](linux-guide.md#7-flash-crdroid-1212-gsi-fastbootd) |
| 9 | Root with Magisk, then install the module | No | [Section 8](linux-guide.md#8-root-with-magisk-311-init_boot_a-and-install-iplay70_stock) |
| 10 | Optional: KeyMint fix, for apps such as X. **Part of it may be permanent** | No | [keymint-rkp.md](keymint-rkp.md) |
| 11 | Optional: DTS sound | No | [dts/README.md](../dts/README.md) |

Stop after step 7 if something does not work for you in DSU. Up to there the stock system is still installed.

## Checksums of the files we used

These prove that you have the same files as the tested tablet. They do **not** prove that Alldocube made them: the firmware and ABL are community uploads. Our `abl`, `init_boot` and `vbmeta` from the tablet matched the V3.0L.3 package.

| File | SHA-256 |
|---|---|
| `U880_B14_V3.0L.3_20250820.7z` (firmware package) | `d6bc416ca48929320a9ecb1f9d467d5db2b6514840b92deffa32722aa60ed9a7` |
| `prog_firehose_ddr.elf` (from that package) | `00261acf2b2fc3e2548e2a89a3ae00bdfd9e90422c560cbafbf72e20e8e42bdf` |
| `init_boot.img` (from that package) | `cab6c4b8d540d4b79eda06544f8cd3dc707cb01fe409f9803ef99170c9268a98` |
| `vbmeta.img` (from that package) | `43e13072225e63e9fd1bb4a7cd6fc1d215f811d72b512b9c3c8dbca309073cf1` |
| `vbmeta_system.img` (from that package) | `181c924809f36523bf9ef823e7fb0745bbbe4fd87b07d9dcbcf776ec465ffeb9` |
| `U880_root.zip` | `380db22b63107fec22525ee7650b630e15b63dc9d5417195856f9c99f43120bd` |
| `abl.elf` (from `U880_root.zip`, the Chinese ABL) | `9e7f416e255ade22d21df2118a69cca37a85f8af53f342dfb0e507efabd597b3` |
| `crDroid-12.12-GSI_treble_arm64-ab-GAPPS-20260922.img.xz` | `a47b6e8396967513cec2618336fa865912319e4d9dac22ca647ee6431661e20d` |
| `Magisk-v31.1.apk` | `89cefac0a318afa39fb3880c45c87b036c05bc1ebf02a7a715b7f8d7c26ac6e7` |

## Five rules that prevent most disasters

1. **Never lock the bootloader** while crDroid, changed `vbmeta` files or root are installed. Ignore Google Play if it says "Lock bootloader to fix issue".
2. **Never flash the stock firmware with fastboot.** It needs EDL and its XML files. The XDA guide's author says the same.
3. **Never use a soft reboot.** Always restart fully.
4. **Never write to a partition this guide does not name.**
5. **If Android shows "Can't load Android system", choose "Try again" first.** "Factory data reset" erases everything.

## Known limits in daily use

- **Updates are manual.** The GSI has no updater. We have not tested updating crDroid in place. Expect a new Android version to need a wipe.
- **Android 17 (crDroid 13) is not tested** here.
- **Bluetooth:** crDroid does not include Qualcomm's stock Bluetooth stack with its aptX apps. Galaxy Buds2 Pro stayed in sync in a short test of another GSI.
- **Wi-Fi drops:** on some tablets the Wi-Fi firmware crashes, for example when you fast-forward a video. Without the module this restarts the whole tablet. With it, Wi-Fi only drops for a moment. See [going-back.md](going-back.md#wi-fi-crashes). We did not see this on our tablet.
- **Apps that demand a certified device** stay blocked, even after the KeyMint fix.
