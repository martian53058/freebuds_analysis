# FreeBuds KernelSU packaging

Experimental, for OnePlus PJZ110, Android 17 (SDK 37), ARM64 only. The ZIP
installs one executable at
`/data/adb/modules/freebuds_hvs_headtracker/bin/freebuds-hid-bridge`.
Install through KernelSU Manager; granting the companion app superuser access
and starting a tracking session are separate, explicit actions. There is no
boot service, vendor overlay, SELinux policy change or automatic activation.
Stop the companion session before removing the module via KernelSU Manager.
No app or reference Sony module is bundled.

Install Android NDK 27.3.13750724 and run
`python kernelsu/package.py --ndk /path/to/ndk/27.3.13750724` from the
repository root. The ZIP lands in `dist/`; it requires the real
`kernelsu/native/bridge.c`, never a placeholder executable. A successful build
does not establish native sensor registration or working audio routing.

## Companion and acceptance

The experimental companion uses package `org.freebuds.research.ksu` and can
coexist with v0.4. On the test phone, pair the owner's FreeBuds Pro 3 normally
and choose it as the media route. Connect it in the companion. Explicitly
authorize this app in KernelSU only if you trust the locally built or
project-CI APK, then configure the actual axis permutation, signs and whether
the incoming quaternion must be inverted before enabling the native bridge.
There is no guessed calibration default. The bridge ends with the bounded
foreground HVS test; it does not persist between reboots or sessions.

Acceptance requires all of the following on the real FreeBuds audio route:
dynamic type-37 enumeration, positive audio-route association and actual
tracking mode, live calibrated reports, off/on/off listening evidence, and
clean stop/removal. The initial isolated USB/UHID enumeration was observed
on PJZ110 but verified none of the later steps. The upstream live stream was
about 29.6 Hz in one prior run; this bridge does not synthesize samples and
does not claim AOSP head-tracker rate compliance.
