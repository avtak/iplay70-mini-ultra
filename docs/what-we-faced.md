# What We Faced (and What We Got Wrong)

These are the real problems we hit between 19.11.2026 and 20.12.2026 on one **Alldocube iPlay 70 mini Ultra (U880)** running stock vendor `U880_B14_V3.0L.3_20250820`, crDroid 12.12 GSI, and Magisk 31.1. Each entry explains what happened, why, what fixed it, and what we got wrong.

## 1. `fastboot` 37 and `AVB_MAGIC`

- **What happened:** Flashing `vbmeta` with Fedora's packaged `fastboot` 37.0.0 failed with `Failed to find AVB_MAGIC at offset: 0`.
- **Why:** Not investigated. The older version worked with the same file.
- **What fixed it:** Google **Platform Tools r34.0.4** (`fastboot` 34.0.4). Both `vbmeta` and `vbmeta_system` flashed cleanly on the first try. See [tools.md](tools.md).

## 2. Failed Magisk patch from `adb shell` (factory reset)

- **What happened:** After flashing our first Magisk-patched `init_boot.img`, crDroid refused to boot and showed `Can't load Android system. Your data may be corrupt`. Flashing stock `init_boot.img` back and choosing **Try again** still looped. We had to run a **factory data reset**, losing setup and apps.
- **Why:** We ran Magisk 31.1's `boot_patch.sh` directly from `adb shell` without `BOOTMODE`. That produced an image without `PREINITDEVICE=metadata` (it used `sda2` and `KEEPVERITY=false`).
- **What fixed it:** Patching stock `init_boot.img` inside the **Magisk 31.1 app** on the tablet. The app produced `PREINITDEVICE=metadata` and `KEEPVERITY=true`. It booted in 33 seconds with no data loss.
- **What we got wrong:** We assumed running `boot_patch.sh` from a shell did the same thing as patching inside the Magisk app. It does not.

## 3. Heat and drain from `com.android.phone`

- **What happened:** On a GSI, the tablet ran very hot and drained quickly. Measured on Evolution X DSU: `com.android.phone` sat at 153 % CPU, CPU hit 77 °C, and the battery hit 45 °C at 15 %.
- **Why:** The U880 is Wi-Fi-only (`ro.boot.baseband=apq`). It has no cellular modem. The GSI still starts `com.android.phone`, which loops looking for one.
- **What fixed it:** Removing `com.android.phone` for user 0 (`adb shell pm uninstall --user 0 com.android.phone`). CPU temperature dropped to 60 °C within 20 seconds. `iplay70_stock` now repeats this check during the first 5 minutes after every boot.

## 4. Boot loop after removing `com.android.devicelockcontroller`

- **What happened:** On the first restart after a debloat session, the tablet looped on the boot animation.
- **Why:** During debloating, we had removed `com.android.devicelockcontroller` for user 0. On boot, `DeviceLockService` throws when `android.app.action.DEVICE_LOCK_CONTROLLER_SERVICE` is missing, and `system_server` crashes.
- **What fixed it:** We rescued it over USB `adb` with root (`/debug_ramdisk/su`), ran `stop`, converted `/data/system/users/0/package-restrictions.xml` (and `.reservecopy`) with `abx2xml`, removed the `inst="false" stopped="true" nl="true"` attributes for that package, converted back with `xml2abx`, replaced both files via `cp` and `mv` (direct overwrite fails because of `fs-verity`), restored `system:system`, `chmod 660`, and `restorecon`, then rebooted. (If the tablet is still running before the next restart, put the app back with `pm install-existing`; see [going-back.md](going-back.md#when-something-breaks).)
- **What we got wrong:** We removed a system package during debloating and did not test a restart right after. We blamed our new Magisk module at first before reading the crash log.

## 5. Soft reboots and the rescue screen

- **What happened:** Two soft reboots (triggered from Vector 2.2) were attempted. After the second one, the tablet ended in Android's rescue screen offering a factory data reset.
- **Why:** We did not find the exact cause. An `init` child process aborted in `Service::RunService`.
- **What fixed it:** Choosing **Try again** (data survived) and always using a **full reboot** afterwards. Full reboots booted cleanly with all modules active.

## 6. Auto-brightness stuck at minimum (one-shot mode)

- **What happened:** After enabling auto-brightness with our overlay, the screen stayed dim near ~11 %.
- **Why:** The light sensor (`JSA1130`) worked fine (live readings ranged from 1 to 160 lux). The cause was crDroid's **one-shot auto brightness** setting. It sampled only once at screen-on while the sensor read 0 lux, then stopped updating.
- **What fixed it:** Turning **one-shot auto brightness** off.

## 7. Auto-brightness curve measured wrong (v1.2 to v1.4)

- **What happened:** Stock hit 100 % brightness at 255 lux (bright indoor light). Modules v1.2 to v1.4 tried to make indoor brightness dimmer, yet still gave ~35.5 % at 3.5 lux (about 3 to 4 times too bright).
- **Why:** On 20.11.2026 we fitted a power curve (`v^2.24`) using values read while a recent manual slider change was still bending Android's curve (`mUserLux` was not `-1`). Android only drops a temporary slider change after the screen has been off for 5 minutes. The tablet's real backlight mapping is **linear**: `(v-1)/254`.
- **What fixed it:** Module v1.5 rebuilt the curve on the linear formula (`0:3 %`, `1:6 %`, `5:9 %`, `15:14 %`, `40:22 %`, `100:33 %`, `250:50 %`, `600:70 %`, `1500:100 %`). Checked after reboot with `mUserLux=-1`: 3.9 lux gave 8.0 % (raw backlight 657 of 8191).
- **What we got wrong:** We measured the display curve without checking that `mUserLux` was `-1.0` first.

## 8. KeyMint attestation fix we first judged impossible

- **What happened:** On crDroid, plain TEE keys worked, but every attested key failed with `-49` (`SECURE_HW_COMMUNICATION_FAILED`) and `cmd remote_provisioning csr default` failed with `-18` (`generate_csr_v2`). The X app refused to run and Battery Guru logged `TEE is broken`.
- **Why:** Two things were missing. First, the GSI omitted the stock `remote_provisioning.*` properties. Second, when the bootloader is unlocked, Qualcomm QTEE reads a separate `*_Alt` folder inside `/mnt/vendor/persist/data/`. The factory device IDs were missing there.
- **What we got wrong (twice):**
  1. First, adding only the RKP properties (`iplay70_stock` v1.4) did not fix it, and our round-2 analysis concluded no fix was possible without relocking.
  2. When [XDA thread 4773867](https://xdaforums.com/t/fixing-tee-for-unlocked-devices-and-the-story-behind-play-integrity-being-broken-on-stock-rom.4773867/) described running `KmInstallKeybox ... rkp`, we ran `strings` on the tablet's `/vendor/bin/KmInstallKeybox`. No `"rkp"` string appeared, so we gave a wrong **"do not try it"** verdict. The compiler had inlined the `"rkp"` check as immediate bytes (`movz w11, #0x6b72` = `"rk"` at `0x100f8`, then `"p"`). Disassembly proved `rkp` mode existed all along. A missing string does not prove a missing option.
- **What fixed it:** One root run of stock `/vendor/bin/KmInstallKeybox dummy dummy true rkp` (see [keymint-rkp.md](keymint-rkp.md)). On this Wi-Fi-only tablet, QMI timed out cleanly, the tool read the 6 stock properties, created `*_Alt` with the 11 SFS files, and left the locked factory folder untouched. After a full reboot, `csr` returned exit `0` (2057 bytes), Google RKP keys were assigned, 7 attested keygens succeeded (1 early-boot `-49`), X signed in and survived restarts, and Battery Guru showed no TEE error.

## 9. The Wi-Fi crash setting we left out

- **What happened:** An owner on XDA installed crDroid 12.12 with our module v1.5, and the tablet still restarted when Wi-Fi crashed.
- **Why:** Stock sets `persist.vendor.ssr.restart_level=ALL_ENABLE` in `/system/etc/init/hw/init.rc`. A GSI brings its own `init.rc`, so the setting is lost.
- **What fixed it:** Setting it again, as texhno04's module already did. The owner confirmed that the restarts stopped. Module v1.6 includes it. Wi-Fi still drops for a moment, as on stock.
- **What we got wrong:** We compared our module with the stock `build.prop` files only, not with the init files. We then wrote that stock does not set it.

## After a month of daily use (19.11.2026 to 20.12.2026)

### Good

- **Stable daily driver:** no random reboots seen on crDroid 12.12. We used stock only for about a day, so we cannot judge it.
- **Battery and charging:** standby drain measured at 1 to 2 % per night (2 % in 14 h, 1 % in 9 h); ~8 to 9 %/h in light screen-on use; ~18 %/h in a game; fuel gauge reads ~7648 to 7651 mAh full vs 7613 mAh design; USB PD PPS charges at ~19 W (8.6 V x 2.25 A).
- **Connectivity:** Wi-Fi 6 on 5 GHz stayed strong (-50 to -57 dBm, 0 % ping loss in checks); Galaxy Buds2 Pro stayed in sync in a short test on Evolution X DSU.
- **Display and ergonomics:** 144 Hz, double-tap to wake, **Warm (reading)** colour mode (intent 260), felt 40/60 ms touch haptics, and fixed v1.5 indoor auto-brightness.
- **Apps:** Hardware-backed KeyMint RKP works while unlocked; X signs in and persists across restarts.

### Bad

- **Widevine stays L3 while unlocked:** SD streaming only.
- **Google Play stays uncertified while unlocked:** apps needing Play certification or PairIP checks (for example Cosmo / CodeSignal) do not work. Play Integrity level was not measured.
- **No hardware HDR:** BOE 500-nit SDR LCD panel (Android 16 tone-maps HDR video in software during playback, but apps skip HDR streams).
- **No Miracast.**
- **No palm or edge rejection setting:** handled only inside the Novatek NT36523N touch firmware.
- **No automatic updates:** GSI updates are manual; Android 17 (crDroid 13) is not tested here.
- **Soft reboots break boot:** always perform a full reboot.
- **No tested way back from crDroid to locked stock:** see [going-back.md](going-back.md).
- **Unfinished checks:** DTS audio has not been compared on vs off; every boot leaves one harmless `init` tombstone (`cannot setexeccon`).
