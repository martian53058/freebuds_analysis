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
