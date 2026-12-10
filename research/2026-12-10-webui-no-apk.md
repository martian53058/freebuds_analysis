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

## Backend-only HID routing investigation

All phone operations in this investigation used ADB and backend code. The active
FreeBuds A2DP entry had spatial audio on and no recognized or enabled head
tracker. The system confirmed it could spatialize 48 kHz PCM 5.1. A provisional
mapping was used only for message-flow tests, not acoustic calibration.

The installed bridge registered as type 37, but the audio service kept
`setHeadSensor:-1`; in the eager-start trial, HVS ACKs arrived but no poses
arrived before bridge teardown. A separate capture-only run received 841 frames
at 28.1 Hz. The lazy-start build (4fed9cf) waited for real convertible HVS data:
14 valid frames, three reports submitted to the bridge, and registration as
type 37. The audio service still selected no sensor. The short registration
overlapped the driver's asynchronous discovery and a subsequent build extends
the registration watchdog without emitting stale or synthetic poses.

The read-only root process returned zero visible type-37 sensors via Java while
SensorService can enumerate them; this client result is not a reliable UUID
comparison for the system-server consumer. AOSP HID feature layout and UUID
endianness were independently reviewed. No permissions or audio settings were
changed, and no screen automation was used.

In the follow-up test (488ab38), a bounded silent 48 kHz 5.1 AudioTrack was
confirmed on the exact FreeBuds A2DP route while spatialization was enabled.
The no-APK backend received 241 genuine HVS frames (29.6 Hz) and submitted
235 formatted reports to the UHID bridge. SensorService enumerated type 37,
but Spatializer still reported the tracker unavailable and actual mode
disabled. The native bridge did not log host enablement or delivery of a pose
to a system subscriber. It removed the virtual sensor on timeout.

The actual OEM system code was independently checked read-only: it matches
dynamic head trackers to the current route by identity-derived UUID, then
checks the stored per-device tracking preference; there is no 50 Hz check in
that selection path. The tested FreeBuds route's device record showed
spatial audio enabled but no recognized head tracker. No system service,
configuration, UI, or permission gate was modified. The diagnostic build
was tested temporarily and was not installed over WebUI 0.2.

## Native spatializer acceptance with the live pose fix

On the same PJZ110, read-only Bluetooth identity diagnostics confirmed the
identity matched the paired address. A targeted normal disconnect/reconnect
restored the same A2DP route. During the matched 5.1 diagnostic the public
platform Spatializer reported that the route now had a head tracker, but its
per-device preference was disabled. The authorized fix called only Android's
`Spatializer.setHeadTrackerEnabled` on that exact already-recognized route.
The setting persisted; no device inventory files or UI state were patched.

The remaining fault was an unflushed ART process pipe: 14-byte pose writes
accumulated without reaching the native child. After per-frame flushing
(52cb5d1), SensorService enumerated the local type-37 device, Spatializer
reported it available and selected `HEAD_TRACKING_MODE_RELATIVE_WORLD` as
the **actual** mode, and the native child logged its first live pose delivered.
The backend received 821 real poses (27.9 Hz), submitted 808 valid reports
to the bridge, and observed an acknowledged start and stop candidate. The
test used a muted real 48 kHz 5.1 track on the verified FreeBuds A2DP route
and a provisional axis mapping. It verifies native integration, not physical
axis calibration, subjective listening quality, or protocol rate compliance.
The module is manually initiated, with a bounded 30-second session.

## Installed v0.3 boot verification

The signed-off reboot completed on the OnePlus 13. ADB confirmed a changed
boot ID and `sys.boot_completed=1`. KernelSU's active module reported
`version=0.3.0-webui`, with neither a disable nor a remove marker, and the
installed WebUI backend `status` command ran successfully. Spatial audio was
active but head tracking was unavailable at idle, as expected before starting
the manual bridge session. This reboot check did not repeat the live audio
acceptance test above or validate the physical axis mapping.

The later post-reboot live check used the installed v0.3 backend, with no
screen automation and with a provisional axis mapping. The audio service
reported spatialization enabled at idle, and the tracker unavailable before
starting the bridge. During the manual session SensorService enumerated the
tracker, and repeated samples showed actual `RELATIVE_WORLD`, with one
brief `DISABLED` sample despite tracker availability. The bridge confirmed
host reporting and first live pose delivery; it captured 821 genuine frames
(27.4 Hz), forwarding 806 reports. This checks the system backend, not the
ColorOS switch's visual or interaction state or the physical axis mapping.

## One-click session on the OnePlus 13

The one-click release accepts no axis arguments, uses the clearly labeled
provisional profile, and allows a five-minute session with manual stop.
The verified CI payload was tested without screen automation. The same
first-media-device query and head-tracker capability call as ColorOS
Settings returned false before starting and true for the exact FreeBuds
A2DP route at 6, 18, and 38 seconds. At each sample the system reported
actual `RELATIVE_WORLD`. The session received 1,159 genuine frames (29.6 Hz),
forwarded 1,139 reports, and stopped on command; after asynchronous cleanup
the live tracker was unavailable again. Physical axes, subjective listening,
and actual touch UI appearance were not verified. KernelSU accepted and
staged the tested v0.4 ZIP; active files were still from the previous version
before reboot.


## v0.3.1 WebUI route-control hardening

The user-provided WebUI v0.2 ZIP was compared with the latest repository
branch. The v0.2 archive predates the recorded v0.3 native integration
acceptance. The later v0.3 device tests already demonstrated dynamic type-37
enumeration, correct A2DP route association, per-device Spatializer enablement,
actual RELATIVE_WORLD mode, and first live pose delivery at the observed
27–29 Hz source rate.

The v0.3.1 update keeps the verified architecture and makes the previously
manual route-control sequence available from the no-APK WebUI:

- Resolve BluetoothDevice.getIdentityAddress() for the Persistent Unique ID
  used by the UHID bridge. The tested PJZ110 reported identity address equal
  to the paired/route address; using the identity API makes the protocol
  requirement explicit and avoids relying on that coincidence.
- Add a read-only route diagnostic that prints the active A2DP address,
  identity address, expected BT identity UUID, per-route hasHeadTracker and
  isHeadTrackerEnabled flags, Spatializer availability, and actual/desired
  head-tracking modes.
- Add an explicit enable action. It calls
  Spatializer.setHeadTrackerEnabled(true, AudioDeviceAttributes) only when
  Android already reports that the current route has a head tracker. It does
  not patch audio settings databases or bypass permission checks.
- Dispatch identity/route/enable diagnostics outside the HVS session lock so
  the user can run route checks and enable the per-device preference while the
  30-second HVS-to-UHID session is still active.
- Keep the per-frame process-pipe flush that was required for 14-byte reports
  to reach the native UHID child.

CI on v0.3.1 compiles the no-APK DEX, validates shell and WebUI JavaScript
syntax, checks the ARM64 ABI, and packages the KernelSU ZIP. This v0.3.1
build has not yet had a separate real-device acceptance run. The previous
v0.3 build's real-device results remain the baseline evidence; axis calibration
and subjective listening quality are still unverified.

## Installed v0.4 after reboot

A changed boot ID and completed boot were confirmed. The active v0.4 WebUI,
script, DEX, and ARM64 bridge matched the tested CI payload byte for byte.
The exact FreeBuds A2DP route was present. In the first no-argument attempt
SPP connected and start was acknowledged but there were no live poses. A
second attempt received 51 frames (30.2 Hz) and then timed out. A targeted
normal Bluetooth reconnect restored the same route; the next attempt
received 111 frames (29.5 Hz), forwarded 101 reports, and then timed out as
well. No sustained Android tracking mode was verified in these attempts.
The initial live acceptance above remains valid; it does not establish
reliable startup after reboot. No screen automation was used.


## v0.4.1 startup recovery after post-reboot timeouts

The v0.4 five-minute run had one successful live acceptance before reboot, but
post-reboot attempts were intermittent: one attempt received 51 HVS frames
(30.2 Hz) and timed out; after a targeted normal Bluetooth reconnect, another
received 111 frames (29.5 Hz), forwarded 101 reports, and then timed out.
The source/bridge logs did not yet identify whether the pause was in the SPP
stream or the native child.

The v0.4.1 recovery update is deliberately bounded and does not synthesize
motion:

- Increase the native UHID no-pose watchdog from 8 s to 30 s. No stale pose is
  repeated while waiting.
- If the native child exits specifically with idle-timeout code 5, keep the
  HVS reader alive and recreate the UHID child when a later valid converted
  pose arrives. Other UHID exit codes remain fatal rather than being hidden.
- Timestamp each parsed HVS event separately at receipt, while the converter
  continues to reject burst/coalesced samples that cannot support a defensible
  angular-velocity estimate.
- Extend the session summary with advancing/missing/duplicate/reordered/
  invalid-norm counters and the number of native bridge starts.
- Expose the already implemented normal Bluetooth disconnect/reconnect
  recovery method in the WebUI. It is explicit because it may interrupt audio;
  the reconnect path now waits for the connected state after an accepted
  reconnect request.

The v0.4.1 build also retains the route identity UUID, per-device Spatializer
query/enable controls, 5-minute one-click session, and per-frame pipe flush.
CI validates DEX compilation, native ARM64 compilation, shell and JS syntax,
package layout, and source wiring tests. This recovery revision has not yet
been re-run on the phone; the v0.4 success and post-reboot failures above are
the current device evidence.


## v0.4.1 CI package result

Commit 9d03f578f6ff6b3b6ef06d4bb61bd8adf0eb100f passed the KernelSU module
workflow: no-APK DEX compilation, shell syntax, WebUI JavaScript syntax,
package source tests, deterministic ZIP validation, ARM64 ELF validation,
and artifact upload. Actions run 48551839562 produced artifact
16409025299 (SHA-256
67cb8b3a019d5b89de0888cf72c895a9aa26914c3ab8b4895a3d848d6b709463).
This is a CI-verified v0.4.1 package; the idle-gap/reconnect recovery changes
still require a fresh PJZ110 live run.
