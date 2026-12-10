# WebUI-only integration

The supplied Sony module uses Manager WebUI -> local root DEX -> the real Sony
HID Host device. Its configuration overlays do not implement an SPP pose bridge.
Do not copy the Sony JAR, audio policy overlays, policy grants, or interop list.

This revision adds original local WebUI controls, a standalone Bluetooth
public-API attempt that uses only the currently routed and bonded FreeBuds Pro 3,
and a stop-bounded HVS pipeline reusing the audited decoder. The connection
probe does not send an HVS command. No elevated package impersonation, vendor
file replacement, or UI spoofing. No boot service or required companion APK.

The actual ColorOS Bluetooth attribution behavior and native audio route
selection must be validated on PJZ110. Creation of a type-37 sensor is not
evidence of selection or of movement-driven audio. The installed v0.1 module
is not modified by changing this branch.

## PJZ110 verification

The root process initially had no Bluetooth service manager. Initializing the
normal Bluetooth framework service wrapper in this process fixed it; no caller
UID, permission, or policy changes were made. The no-APK backend opened SPP
on the active, bonded FreeBuds Pro 3. Its 30-second capture-only trial yielded
886 valid HVS frames at 29.6 Hz, with start ACK 0 and a stop ACK candidate 0.
It did not send reports to Android in capture-only mode. Source: CI commit
`e86b3e5`, [module artifact build](https://github.com/martian53058/freebuds_analysis/actions/runs/48541693043).

A bounded local probe associated with the active route reported type 37 even
with Bluetooth HID bus metadata; with spatial audio at level 1, head tracker
availability remained false and actual mode remained disabled. No test
poses were supplied. This narrows the issue to route selection but does not
prove which vendor condition blocks it. The reference module adds ULT WEAR
to a Sony-specific Bluetooth interop section; we did not copy that change.

KernelSU verified installation of WebUI module 0.2 to its pending update
slot. No reboot yet; the manager WebUI was not verified after activation.
No companion APK is required by the new build; the separate older APK was
left untouched.

After the separately approved reboot, the new boot completed, the installed 0.2 module was enabled, and KernelSU Manager rendered the FreeBuds WebUI. The page displayed `spp_connected=true` from its connection check. System spatial audio was enabled; actual head tracking remained disabled. No companion APK was used for the connection check.
