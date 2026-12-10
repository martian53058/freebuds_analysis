# FreeBuds KernelSU packaging

Experimental, for OnePlus PJZ110, Android 17 (SDK 37), ARM64 only. The ZIP
installs one executable at
`/data/adb/modules/freebuds_hvs_headtracker/bin/freebuds-hid-bridge`.
Install through KernelSU Manager and open the module WebUI. No companion app is required. There is no
boot service, vendor overlay, SELinux policy change or automatic activation.
Stop the tracking session before removing the module via KernelSU Manager.
No app or reference Sony module is bundled.

Install Android NDK 27.3.13750724 and run
`python kernelsu/package.py --ndk /path/to/ndk/27.3.13750724 --web-dex /path/to/classes.dex` from the
repository root. The ZIP lands in `dist/`; it requires the real
`kernelsu/native/bridge.c`, never a placeholder executable. A successful build
does not establish native sensor registration or working audio routing.

## Use and acceptance

With a bonded FreeBuds Pro 3 as the A2DP media route, choose Start head
tracking. The preset uses the previously tested 1,2,3 direct profile; it is
a provisional coordinate mapping, not a verified wearing calibration. The
session stops on request, connection loss, or after at most five minutes.
The Android per-device preference is not silently overridden. Status and
read-only route checks work while tracking. Advanced diagnostics retain a
30-second custom mapping and capture-only mode.

Native verification checks SensorService type 37, the matching audio route,
actual tracking mode, and real poses arriving at the native subscriber.
Physical axis orientation and off/on/off listening require separate tests.
The bridge does not synthesize poses, apply a 50 Hz start gate, or claim
head translation tracking.
