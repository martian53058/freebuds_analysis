# FreeBuds KernelSU packaging

Experimental, for OnePlus PJZ110, Android 17 (SDK 37), ARM64 only. The ZIP
installs one executable at
`/data/adb/modules/freebuds_hvs_headtracker/bin/freebuds-hid-bridge`.
Install through KernelSU Manager; granting the companion app superuser access
and starting a tracking session are separate, explicit actions. There is no
boot service, vendor overlay, SELinux policy change or automatic activation.
Stop the companion session before removing the module via KernelSU Manager.
No app or reference Sony module is bundled.

Install Android NDK 28.2.13676358 and run
`python kernelsu/package.py --ndk /path/to/ndk/28.2.13676358` from the
repository root. The ZIP lands in `dist/`; it requires the real
`kernelsu/native/bridge.c`, never a placeholder executable. A successful build
does not establish native sensor registration or working audio routing.
