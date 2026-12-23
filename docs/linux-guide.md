# Linux-Only Guide: Unlock, GSI, Root, Relock, and Rescue (U880)

This guide covers only the steps that actually worked from **Fedora Linux** (no Windows, no QFIL) on one Global **Alldocube iPlay 70 mini Ultra (U880)**.

> **Scope and warnings**
> - Tested only on stock firmware **`U880_B14_V3.0L.3_20250820`** (Android 14, slot `_a`). **Not tested on `V3.0L.4` or newer.**
> - **Never lock the bootloader** while a GSI, modified `vbmeta`, or Magisk root is installed.
> - **Never use soft reboot** on this tablet (it triggered the Android rescue screen). Always use a full reboot.
> - **Do not share your `persist` or EDL backup.** It contains device-specific calibration and hardware data.

New here? Read [start-here.md](start-here.md) first, and [going-back.md](going-back.md) before you unlock.

## Required files (not hosted here)

**Links for every file: [downloads.md](downloads.md).**

Download firmware and ABL files from [XDA thread 4754469](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/). These are community uploads, not official Alldocube downloads. Compare them with [our checksums](start-here.md#checksums-of-the-files-we-used).

- Stock firmware `U880_B14_V3.0L.3_20250820` (source of `prog_firehose_ddr.elf`, `init_boot.img`, `vbmeta.img`, `vbmeta_system.img`, and rescue images)
- `U880_root.zip` (contains the Chinese model's `abl.elf`; its `rawprogram_unlock.xml` writes only `abl.elf` to `abl_a`, LUN 4)
- crDroid 12.12 GApps GSI (`Doze-off/crdroid_gsi_treble` releases on GitHub)
- Magisk 31.1 APK (`topjohnwu/Magisk` releases on GitHub)
- `iplay70-stock-v1.6.zip` (this repository's GitHub Releases page)
- Google Android SDK **Platform Tools r34.0.4 for Linux** (`dl.google.com`)

## 1. Before you start (stock checks)

1. Enable Developer options and USB debugging, then inspect the firmware before updating anything:
   ```bash
   adb shell getprop ro.build.display.id
   adb shell getprop ro.boot.slot_suffix
   adb shell getprop ro.boot.flash.locked
   ```
   Expected on the tested build: `U880_B14_V3.0L.3_20250820`, `_a`, `1`.
   If your build is `U880_B14_V3.0L.4_20260314` or newer, stop and check the latest posts in [XDA thread 4754469](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/).
2. Turn off **Automatic system updates** in Developer options. Optionally disable Alldocube's updater:
   ```bash
   adb shell pm disable-user --user 0 com.cube.update
   ```
   (Undo: `adb shell pm enable com.cube.update`.)
3. Use stock for a while inside your return window. Stream video on 5 GHz Wi-Fi for at least an hour to verify the hardware does not reboot randomly on stock.

## 2. Linux tools and udev rule

Install `adb`, `fastboot`, `xz`, `gzip`, `python3`, and set up `bkerler/edl` in a Python virtual environment (tested at commit `1cda1a6`). Full package table: [tools.md](tools.md).

```bash
git clone https://github.com/bkerler/edl.git
python3 -m venv edl-venv
./edl-venv/bin/pip install -r edl/requirements.txt
./edl-venv/bin/pip install -e edl
```

Create `/etc/udev/rules.d/51-qcom-edl.rules` so ModemManager ignores Qualcomm EDL (`05c6:9008`) and your user can access it:

```udev
SUBSYSTEM=="usb", ATTR{idVendor}=="05c6", ATTR{idProduct}=="9008", TAG+="uaccess", ENV{ID_MM_DEVICE_IGNORE}="1"
```

Reload udev rules:

```bash
sudo udevadm control --reload-rules
sudo udevadm trigger
```

Unpack Google **Platform Tools r34.0.4** somewhere convenient (referred to below as `FASTBOOT_R34=./platform-tools-r34/fastboot`). Fedora's packaged `fastboot` 37.0.0 failed when flashing `vbmeta` with `Failed to find AVB_MAGIC at offset: 0`.

## 3. Full read-only EDL backup (while locked)

Enter EDL mode using either method:

- Over adb: `adb reboot edl`
- Hardware buttons: power off, hold **Volume Up + Volume Down + Power**, release when the logo flashes briefly, and plug in USB immediately (screen stays black with backlight on).

Verify the partition table and back up every partition except `super` and `userdata` (~12.5 GB, 116 partitions plus LUN 0 `rawdump.bin` on the tested tablet). Replace `prog_firehose_ddr.elf` with the loader extracted from the stock `V3.0L.3` archive:

```bash
./edl-venv/bin/edl printgpt --memory=ufs --loader=prog_firehose_ddr.elf > printgpt.txt
mkdir -p ./edl-dump/partitions
./edl-venv/bin/edl rl ./edl-dump/partitions \
  --skip=super,userdata \
  --memory=ufs \
  --loader=prog_firehose_ddr.elf
```

Save checksums and exit EDL:

```bash
(cd ./edl-dump/partitions && find . -type f | sort | xargs sha256sum > ../SHA256SUMS)
./edl-venv/bin/edl reset --loader=prog_firehose_ddr.elf
```

Verify your dumped `abl_a.bin`, `init_boot_a.bin`, and `vbmeta_a.bin` match the stock firmware files. Store `./edl-dump/` offline and **never share it** (`persist`, `devinfo`, and factory partitions belong only to your unit).

> **Important:** Because this backup skips `super` (and `userdata`), **it cannot restore the stock Android system by itself.** You also need the full stock `U880_B14_V3.0L.3_20250820` firmware package from [XDA thread 4754469](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/).

## 4. Flash the Chinese ABL (`abl_a`, LUN 4)

The Global ABL rejects `fastboot flashing unlock`. The tested method writes the Chinese model's `abl.elf` from `U880_root.zip` (from [XDA thread 4754469](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/)) to `abl_a` on LUN 4. Confirm your active slot is `_a` first.

1. In Android, open **Settings > System > Developer options** and turn on **OEM unlocking**.
2. Boot to EDL (`adb reboot edl`).
3. Write `abl.elf`, read it back, verify SHA-256 matches, then reset:

```bash
sha256sum abl.elf
./edl-venv/bin/edl w abl_a abl.elf --memory=ufs --lun=4 --loader=prog_firehose_ddr.elf
./edl-venv/bin/edl r abl_a abl_a_readback.bin --memory=ufs --lun=4 --loader=prog_firehose_ddr.elf
sha256sum abl_a_readback.bin
./edl-venv/bin/edl reset --loader=prog_firehose_ddr.elf
```

On `V3.0L.3`, the tablet still boots stock normally and locked after this step.

## 5. Unlock the bootloader (wipes all data)

```bash
adb reboot bootloader
fastboot devices
fastboot flashing unlock
```

Select the unlock option on the tablet with the volume keys and confirm with Power. The tablet erases userdata and boots to stock setup. Widevine drops from L1 to L3 while unlocked.

## 6. Optional: test a GSI without flashing (DSU)

After basic setup and USB debugging, you can boot a GSI once using Android's Dynamic System Updates (DSU) without touching `system_a`:

```bash
xz -dc crDroid-12.12-GSI.img.xz | gzip -1 > crDroid-12.12-GSI.img.gz
SYSTEM_SIZE=$(xz -l --robot crDroid-12.12-GSI.img.xz | awk '$1=="totals"{print $5}')
adb push crDroid-12.12-GSI.img.gz /sdcard/Download/
adb shell setprop persist.sys.fflag.override.settings_dynamic_system true
adb shell am start-activity \
  -n com.android.dynsystem/.VerificationActivity \
  -a android.os.image.action.START_INSTALL \
  -d file:///storage/emulated/0/Download/crDroid-12.12-GSI.img.gz \
  --el KEY_USERDATA_SIZE 4294967296 \
  --el KEY_SYSTEM_SIZE "$SYSTEM_SIZE"
```

Expand the **"Dynamic system is ready"** notification and tap **Restart** (the normal power-menu Restart boots stock instead).

## 7. Flash crDroid 12.12 GSI (`fastbootd`)

Extract `vbmeta.img` and `vbmeta_system.img` from the `V3.0L.3` stock firmware and decompress the crDroid `.img.xz` image (`unxz -k <file>.img.xz`).

Use **Platform Tools r34.0.4** for these commands:

```bash
adb reboot fastboot
"$FASTBOOT_R34" --disable-verity --disable-verification flash vbmeta vbmeta.img
"$FASTBOOT_R34" --disable-verity --disable-verification flash vbmeta_system vbmeta_system.img
"$FASTBOOT_R34" erase system
"$FASTBOOT_R34" flash system crDroid-12.12-GSI.img
"$FASTBOOT_R34" -w
"$FASTBOOT_R34" reboot
```

- On the tested tablet, crDroid 12.12 fit in `system_a` without deleting `product_a`. Only if `fastboot` reports "Not enough space", check `current-slot` and run `delete-logical-partition product_a` (or `product_b` for slot `_b`) before flashing `system`.
- First boot completed in under 1 minute on the tested tablet.
- **Immediate heat fix (before installing root/module):** on a GSI, `com.android.phone` spins at ~150 % CPU looking for a missing modem and heats the tablet quickly. Disable it for user 0 right away:
  ```bash
  adb shell pm uninstall --user 0 com.android.phone
  ```

## 8. Root with Magisk 31.1 (`init_boot_a`) and install `iplay70_stock`

1. Extract stock `init_boot.img` from `V3.0L.3` and push it to `/sdcard/Download/`.
2. Install the **Magisk 31.1** APK on the tablet.
3. Open Magisk > **Install** > **Select and Patch a File**, pick `init_boot.img`, and pull the generated `magisk_patched-*.img` back to Linux.
   - **Important:** patch inside the Magisk app on the tablet. Running Magisk's `boot_patch.sh` manually from `adb shell` omitted `PREINITDEVICE=metadata` and caused `Can't load Android system. Your data may be corrupt` (requiring a factory reset). The app-patched image used `PREINITDEVICE=metadata` and `KEEPVERITY=true` and booted cleanly.
4. Flash the patched image in `fastbootd` (keep stock `init_boot.img` safe as the way back):
   ```bash
   adb reboot fastboot
   "$FASTBOOT_R34" flash init_boot_a magisk_patched-31100.img
   "$FASTBOOT_R34" reboot
   ```
5. Install `iplay70-stock-v1.6.zip` in Magisk > **Modules** > **Install from storage**, then perform a **full reboot**.
   - Grant **Shell** in Magisk > Superuser yourself only if you need root over `adb shell`.
   - Details on every fix in the module: [module/README.md](../module/README.md).
6. **Hardware KeyMint attestation:** if apps such as X fail to sign in or Battery Guru reports `TEE is broken`, read [docs/keymint-rkp.md](keymint-rkp.md).

### Debloating warning

If you uninstall unused apps for user 0, **never remove `com.android.devicelockcontroller`**. Doing so causes `DeviceLockService` to crash `system_server` in a boot loop on the next restart.

## 9. Relock and rescue

### Relocking (tested only from stock `V3.0L.3`, before crDroid)

- **Never run `fastboot flashing lock` with a GSI, modified `vbmeta`, or Magisk root installed.**
- Relocking was tested **only from stock `V3.0L.3` before crDroid was flashed**: every partition except the Chinese `abl_a` was still stock (the system was still stock, not returned from crDroid):
  ```bash
  adb reboot bootloader
  fastboot flashing lock
  ```
  The tablet wiped userdata, booted green and locked (`ro.boot.flash.locked=1`, `verifiedbootstate=green`), and **Widevine L1 returned**.
- **Returning from crDroid to stock and then relocking was not tested.**
- Optional (untested): to return completely to factory state, write back your original Global `abl_a.bin` over EDL:
  ```bash
  ./edl-venv/bin/edl w abl_a ./edl-dump/partitions/lun4/abl_a.bin --memory=ufs --lun=4 --loader=prog_firehose_ddr.elf
  ./edl-venv/bin/edl reset --loader=prog_firehose_ddr.elf
  ```
  Writing back the original `abl_a.bin` over EDL was **not tested**.

### Rescue over EDL

EDL runs from the chip's boot ROM even when Android cannot boot and even with a locked bootloader.

- **What was actually tested on Linux:** only the full read-only EDL backup (`edl rl --skip=super,userdata`) and **one** EDL write (the Chinese `abl.elf` to `abl_a` on LUN 4, with readback verification).
- **Not tested on Linux:** writing back the original Global `abl_a.bin`, `init_boot_a.bin`, or `vbmeta_a.bin` over EDL, and flashing the full stock firmware (`super` and other partitions) over Linux EDL.
- **Full stock system restore:** the EDL backup skips `super`, so it cannot restore the stock Android system by itself. Keep the full stock `V3.0L.3` firmware package from [XDA thread 4754469](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/). See [going-back.md](going-back.md#back-to-the-stock-system) for what that package writes.
