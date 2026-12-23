# Going Back, and What to Do When Something Breaks

Each way back is marked:

- **Tested**: done on our tablet.
- **Reported**: owners on [XDA](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/) did it. We did not.
- **Not tested**: should work, but we have no proof.

## Undo one change

| Change | How to undo it | Status |
|---|---|---|
| A Magisk module | Magisk > **Modules** > remove it, then a full reboot | Tested with another module, not with these two |
| crDroid in DSU | Restart from the power menu: the tablet boots stock | Tested |
| Root | Flash the stock `init_boot.img` to `init_boot_a` in fastbootd with fastboot r34.0.4 | Flashing it works. Removing a working root this way was not tested |
| KeyMint fix | Restoring `persist` brings back the files only. What the tool wrote to RPMB stays | **No full way back** |
| crDroid | Flash the full stock firmware over EDL, see below | Reported (Windows) |
| Chinese ABL | Write back your own `abl_a.bin` over EDL | Not tested |
| Unlocked bootloader | Only on a fully stock tablet, see below | Tested from stock only, never after crDroid |

## Back to the stock system

This needs the full `U880_B14_V3.0L.3_20250820` firmware package. Your EDL backup is not enough, because it skips `super`.

The package contains Windows scripts. We read them and their XML files, but **we did not run them**. Owners on XDA recovered their tablets with this package over EDL on Windows.

| | What the package does |
|---|---|
| Erased | `userdata` (all your data) and `metadata` |
| Written by `Flash_slot_a_only.cmd` | The partition tables, `super` (the Android system) and the slot A firmware, including `abl_a`, `boot_a`, `init_boot_a` and `vbmeta_a` |
| Also written by `Flash_both_slots.cmd` | The same firmware in slot B |
| Not written | `persist` (calibration and factory keys) and `devinfo` (locked or unlocked) |

This means:

- The bootloader is **still unlocked** afterwards.
- The Chinese ABL in `abl_a` is **replaced by the Global one**.

Steps, with Windows:

1. Put the unpacked package in a folder whose path has no spaces. Install Qualcomm's USB driver.
2. Put the tablet in EDL mode ([Section 3](linux-guide.md#3-full-read-only-edl-backup-while-locked)). Windows must show "Qualcomm HS-USB QDLoader 9008" with a COM port.
3. Run the script and type the port, for example `COM5`. Do not unplug the cable.
4. Let the tablet start, and check that stock Android works **before** you think about locking.

On Linux, `bkerler/edl` has a `qfil` command for such packages. We did not test it with this package, so we give no command for it.

## Locking again

**Only on a fully stock tablet:** stock system, stock `vbmeta`, no root, and Android starts normally.

- What we tested: stock V3.0L.3 that had never had crDroid installed, with the **Chinese** ABL in `abl_a`. `fastboot flashing lock` erased the tablet, it started normally, and Widevine L1 came back.
- **The Global ABL seems to refuse both `flashing unlock` and `flashing lock`.** We saw this in its code and did not try the lock command. After a full stock flash you probably need to write the Chinese ABL again ([Section 4](linux-guide.md#4-flash-the-chinese-abl-abl_a-lun-4)) before you can lock.
- Locking erases all data.
- An unlocked stock tablet works too. If you are not sure that everything is stock, do not lock.

## When something breaks

| What you see | What to do |
|---|---|
| "Can't load Android system. Your data may be corrupt" | Choose **Try again**. After a soft reboot this was enough for us. After a badly patched `init_boot` it was not: we had to flash the stock `init_boot` **and** do a factory reset |
| It does not start after you installed a module | With USB debugging already allowed, run `adb wait-for-device shell magisk --remove-modules` and restart the tablet. This is Magisk's documented way. We have not tested it here |
| It does not start after root | Flash the stock `init_boot.img` to `init_boot_a` |
| It restarts by itself, often while you watch videos | Probably a Wi-Fi crash. See [Wi-Fi crashes](#wi-fi-crashes) |
| It gets hot and the battery drains on crDroid | Remove `com.android.phone` for user 0 ([Section 7](linux-guide.md#7-flash-crdroid-1212-gsi-fastbootd)), or install the module |
| It restarts in a loop after you removed apps | Did you remove `com.android.devicelockcontroller`? It must stay. If the tablet still runs, put it back **before** the next restart with `adb shell pm install-existing com.android.devicelockcontroller`. Once the loop has started, `pm install-existing` needs `system_server` (which keeps crashing), so it probably does not work. For the repair that worked for us (USB `adb` and root needed), see [what-we-faced.md section 4](what-we-faced.md#4-boot-loop-after-removing-comandroiddevicelockcontroller) |
| `Failed to find AVB_MAGIC` | Use fastboot from Platform Tools r34.0.4 |
| It only starts to fastboot after the ABL step | On XDA, this was solved by flashing the full stock V3.0L.3 package first and then repeating the ABL step |
| Black screen, or a loop every few seconds | Hold **Volume Up + Volume Down + Power** until the logo flashes and disappears, let go, and plug in the cable at once. In EDL, flash the full stock package |

**Do not flash many images one after another to "try something".** In the XDA thread, that is how a tablet with a boot loop became a hard brick. Stop, write down exactly what you did, and ask there.

**Before you post logs or screenshots:** remove the serial number, MAC addresses and account names. Never upload your EDL or `persist` backup, not even to someone who offers to help.

## Wi-Fi crashes

On some tablets the Wi-Fi firmware crashes. Our tablet never did, so most of this comes from owners in the [XDA thread](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/).

- **On crDroid without the module**, the whole tablet restarts.
- **On stock, or with our module v1.6**, Wi-Fi drops and comes back. One owner confirmed that the setting stops the restarts (post #210).
- **Nothing here stops the crash itself.** It is in the Wi-Fi firmware, which is closed.
- **Firmware V3.0L.4 will most likely not help.** We compared both packages: the Wi-Fi firmware is the same file (`WLAN.MSL.3.0-00642`), and the driver code is the same. Only the radio calibration file and two hotspot settings changed.

What you can try:

| Try this | Status |
|---|---|
| Turn off Wi-Fi 6 on the router and use WPA2 | Reported: the restarts stopped for one owner (post #114, 2.4 GHz) |
| Use 2.4 GHz instead of 5 GHz | Reported: helped one owner (post #187), not others |
| Turn off Wi-Fi power saving: `adb shell "su -c 'cmd wifi force-low-latency-mode enabled'"` | The command works on our tablet. Whether it stops the crash is **not tested**. It uses more battery, and a reboot turns it off |

Without our module, you can set the crash recovery yourself and then do a full reboot: `adb shell "su -c 'setprop persist.vendor.ssr.restart_level ALL_ENABLE'"`
