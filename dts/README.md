# Stock DTS Sound on a GSI (build it yourself)

The stock system has a **DTS Audio Processing** app. A GSI does not. The DTS engine (`/vendor/lib64/soundfx/libdtsaudio.so`) and Alldocube's speaker tuning (`/vendor/etc/dts/`) stay on the tablet, so only the app is missing.

**The app belongs to DTS and Alldocube, so it is not in this repository.** The script builds a Magisk module from your own copy. Use it on your own tablet only, and do not share the built zip or the app.

## Status

- Tested on one tablet: stock vendor V3.0L.3, crDroid 12.12, Magisk 31.1. The app installs and is available after a restart.
- **Nobody has compared the sound with DTS on and off yet.** We do not promise that it sounds better.
- texhno04's XDA module once included DTS and later dropped it. We do not know why.

## 1. Get the app from your own tablet

**Easy way: before you install crDroid**, while the stock system runs and USB debugging is on:

```bash
./dts/build.sh --adb
```

The same script can use the stock firmware package (needs `7z` and `debugfs`, about 1.2 GB free):

```bash
./dts/build.sh U880_B14_V3.0L.3_20250820.7z
```

It also accepts an unpacked stock `system.img`, or the app file `com.dts.dtsaudioprocessing.apk`.

The script checks that the app is the tested version. For an app from another firmware, it stops. `ALLOW_OTHER_VERSION=1` builds it anyway, untested.

The 7z, `system.img` and app-file ways were tested. Each gave the same module as the one on our tablet. `--adb` was tested on crDroid with the module already installed, not on a stock tablet.

## 2. Install

1. Copy `dts/dist/iplay70-dts-v1.0.zip` to the tablet.
2. Magisk > **Modules** > **Install from storage**.
3. Do a **full reboot**, then open **DTS Audio Processing**.

## What the module changes

- It puts the app back in `/system/app` (through Magisk, the system partition is not changed).
- The app needs two hidden Android functions, `AudioEffect.setParameter` and `getParameter`. `service.sh` adds both to the global setting `hidden_api_blacklist_exemptions`. This allows them for **all** apps, not only for DTS.

To undo it, remove the module in Magisk and do a full reboot. `uninstall.sh` takes the exemption out again.
