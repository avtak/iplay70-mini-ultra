# Tools Needed

Package names below were checked on **Fedora Linux** (`rpm -q`). Windows tools are listed from [XDA thread 4754469](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/) and were **not tested by us**.

## Linux (tested on Fedora)

### Required for backup, unlock, GSI, and root

| Tool | Fedora package / source | Why it is needed |
|---|---|---|
| `adb` | `android-tools` ([Platform Tools](https://developer.android.com/tools/releases/platform-tools)) | Read properties, push files, enter EDL/bootloader/fastbootd, run checks. |
| `fastboot` r34.0.4 | Direct zip: [platform-tools_r34.0.4-linux.zip](https://dl.google.com/android/repository/platform-tools_r34.0.4-linux.zip) | Required for `vbmeta`. Fedora's `android-tools` 37.x fails with `Failed to find AVB_MAGIC at offset: 0`. |
| `bkerler/edl` + Python | `python3` (includes `venv`) and `git-core`, plus [bkerler/edl](https://github.com/bkerler/edl) (tested at commit `1cda1a6`) | Read-only EDL backup and flashing `abl_a`. Needs the udev rule in [linux-guide.md](linux-guide.md#2-linux-tools-and-udev-rule). |
| `7z` | `7zip` ([7-zip.org](https://www.7-zip.org/)) | Unpack the stock `.7z` firmware package (`prog_firehose_ddr.elf`, `init_boot.img`, `vbmeta*.img`). |
| `xz` | `xz` | Decompress `.img.xz` GSI downloads (`unxz -k` or `xz -dc`). |

Install the Fedora packages:

```bash
sudo dnf install android-tools python3 git-core 7zip xz
```

Note: `gzip` is also used if you test a GSI via DSU ([Section 6](linux-guide.md#6-optional-test-a-gsi-without-flashing-dsu)).

### Only for building modules (`module/build.sh` and `dts/build.sh`)

| Tool | Package / source | Why it is needed |
|---|---|---|
| Android SDK `build-tools` | `aapt2`, `zipalign`, `apksigner` via `sdkmanager` (tested `37.0.0`) ([Command-line Tools](https://developer.android.com/studio#command-line-tools-only), [sdkmanager docs](https://developer.android.com/tools/sdkmanager)) | Compile, align, and sign the two overlay APKs in `module/build.sh`. |
| Android platform `android-36` | `platforms/android-36/android.jar` via `sdkmanager` | Default target jar linked by `module/build.sh`. |
| `keytool` | `java-headless` (provided on Fedora by `java-25-openjdk-headless`) | Generate your own PKCS#12 signing key for the overlay APKs. |
| `zip` | `zip` | Package the Magisk module zip. |
| `debugfs` | `e2fsprogs` | Only for `dts/build.sh` when reading the stock app out of `system.img` or the `.7z` firmware archive. |

Install the Fedora build helper packages:

```bash
sudo dnf install java-headless zip e2fsprogs
```

## Windows (NOT tested by us)

> **Not tested by us.** Everything in this repository was done on Fedora Linux. The Windows tools below come from [XDA thread 4754469](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/).

| Tool | Source | Why owners use it on Windows |
|---|---|---|
| Google Platform Tools (`adb`, `fastboot`) | [Platform Tools](https://developer.android.com/tools/releases/platform-tools) (or [r34.0.4](https://dl.google.com/android/repository/platform-tools_r34.0.4-windows.zip) if newer `fastboot` hits `AVB_MAGIC`) | Unlock bootloader, flash GSI, flash `init_boot`. |
| Google USB Driver | [Google USB Driver](https://developer.android.com/studio/run/win-usb) | Fastboot and adb driver on Windows. |
| Qualcomm USB Driver | Bundled in `U880_root.zip` ([XDA thread 4754469](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/)) | Makes the tablet appear as `Qualcomm HS-USB QDLoader 9008 (COMx)` in EDL mode. |
| QFIL (QPST 2.7.496) | Bundled in `U880_root.zip` ([XDA thread 4754469](https://xdaforums.com/t/guide-root-gsi-alldocube-iplay-70-mini-ultra-sd7-gen3-global.4754469/)) | Separate EDL program used by the XDA guide for the ABL step and manual flashing. The firmware `.cmd` scripts do not use QFIL; they use `QSaharaServer.exe` and `fh_loader.exe`, which are inside the firmware package. |
| 7-Zip | [7-zip.org](https://www.7-zip.org/) | Unpack the stock `.7z` firmware package. |

Note: on Windows, unpack the firmware and ABL packages into folder paths with **no spaces**.

## Optional: `scrcpy`

- **Source:** Fedora package `scrcpy`, upstream [Genymobile/scrcpy](https://github.com/Genymobile/scrcpy) (tested on Fedora over USB).
- **What it does:** Shows and controls the tablet screen on your computer.
- **Limit:** It works **only while Android is running with USB debugging allowed**. It does **not** work in fastboot, fastbootd, recovery, or EDL mode.
