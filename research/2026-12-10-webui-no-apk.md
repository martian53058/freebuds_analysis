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

## Why tracking returned to fixed mode

An already-running session was observed without interacting with the UI.
Actual tracking was RELATIVE_WORLD at 20:55:36. At 20:55:42 actual mode
was DISABLED while the tracker remained available, so at least one
transient fallback preceded the later routing change. Native reporting
had also changed. At 20:55:48 the OS entered communication mode and
switched the same earbuds from the A2DP media route to Bluetooth SCO;
spatialization was then unavailable. The bridge subsequently reported
a pose timeout and the hardware session ended with 879 valid HVS poses
(27.2 Hz) and 435 submitted reports. This was not the five-minute expiry.
The 5-second polling cadence does not identify the initial transient
fallback's exact cause. A later capture-only run on the restored A2DP
media route got a start ACK but zero frames, showing that an upstream
failure can occur without the HID bridge. The earbud's reason for
stopping or withholding poses has not been established.

The recovery prototype only resumes the same A2DP route, and only during
the explicitly started bounded session. It leaves call routing and user
spatializer preferences untouched, retries a fresh HVS session a bounded
number of times when the feed stops, and adds counters for upstream and
bridge gaps. It does not stretch pose freshness, substitute samples,
override Android rendering behavior, or claim a native headset lifetime.

## Frozen WebUI child and native recenter

An actual fixed-mode report showed normal media mode, the same A2DP device,
head tracking requested and available, and the live HVS and bridge processes
parked in the kernel freezer in the same app cgroup as their parent. The
cgroup was frozen, and the native pose controller had no recent head events.
The device additionally logged three WORLD_RELATIVE-to-STATIC transitions
with last-head-pose age about 125–135 ms, past its own 120 ms cutoff.
This identifies a separate failure from Bluetooth call routing; it does not
establish the cause of every upstream Bluetooth/HVS gap.

The WebUI now queues an explicit request to a dormant KernelSU late-start
service, which rejects execution in an app cgroup and keeps the tracking
worker outside the WebUI app lifecycle without changing freezer policy.
It does not begin a headset session on boot. Before registering, the WebUI
backend waits for a short window of steady, consecutive real samples to
define neutral. Recenter is a separate explicit call to Android's native
Spatializer, guarded by the live FreeBuds media route and tracking state. It
does not fix an unvalidated earbud-axis mapping or prove perceived centering.

### v0.4.3-rc1 device update payload

The candidate combines the dormant-service scripts with the byte-identical Java and native binaries validated by CI 48553164232 (8543738). The later sequence-window tightening is intentionally not included in this candidate. Startup still waits for steady real poses and the WebUI exposes Android recenter. A repeated local build produced the same ZIP. Candidate SHA-256: f012fca9b49fe7c681a4fba89891f35b808d050171f7dfbebcadaa84f1e181db.

KernelSU accepted the USB-staged package on PJZ110; the on-device ZIP digest and staged worker, Java, bridge, and WebUI hashes matched. No reboot or activation was performed in this installation step.

After the approved reboot, the new boot completed and the active service,
control script, DEX, HID bridge and WebUI hashes matched the rc1 archive.
The boot hook exposed the private mode-0600 request endpoint with the
current boot ID. An explicit request through the same entry point used by
WebUI started the HVS worker outside the application cgroup with no freezer
wait. The active FreeBuds media route was verified. SPP connected and the
earbuds acknowledged start in an attempt, but no raw poses were received
in the bounded verification, including retries. The test session was
stopped; no live HID tracker or recenter action was verified. This separates
successful boot/worker isolation from the remaining upstream pose issue.

### v0.4.4-rc1: automatic resume for the enrolled media route

RC1 verified on the phone that the live HVS worker and bridge both ran
outside the app cgroup while spatial tracking was active. The native
controller nevertheless recorded a later fallback with its last head pose
about 6.3 seconds old, then resumed with fresh data. This confirms that
post-boot activation and upstream pose continuity remain distinct.

This candidate adds opt-in auto-resume pinned to the verified paired
FreeBuds A2DP address. It waits for the first unlock and the exact media
route, never forces Android settings, runs bounded sessions, backs off on
failure, and respects manual stop/off. The simulation verifies that it does
not start before unlock or on another device, and does start for the
bound route. The verified rc1 Java and native bytes are unchanged. It does
not correct unknown vendor stream interruptions or physical pose axes.
Candidate ZIP SHA-256:
89158c6f526b9ad4a86db1381db7f460148f8a468367543d60dc86edf72d90a4.

### Auto-resume boot validation and v0.4.5-rc1

After installing v0.4.4-rc1, opt-in enrollment was verified and the phone
rebooted. The watcher waited for first unlock, then started automatically
while the KernelSU Manager process remained absent. Initial attempts got
successful HVS acknowledgements and zero raw poses. A limited muted 5.1
test verified the exact A2DP route and the native actual mode stayed
RELATIVE_WORLD in every sample during the test. Tracking later dropped
again. The test did not prove that playback itself is a required firmware
precondition; it proved that auto-resume can deliver real poses without
opening the Manager. No regular playback was interrupted.

A manual recenter verification on the old package was rejected despite
an initial live mode observation. The recenter guard had used a nonstandard
Java getter. The new package checks Android's Spatializer.getHeadTrackingMode
first, retains all live route guards, and was checked on-device with the
corrected diagnostic (the tracker was unavailable then, so actual recenter
was intentionally skipped). Android first-delivered-pose and stillness
recentering are separate from the module's sampled startup neutral. The
updated WebUI tells the wearer to wait for Android to start tracking.

The normal manual path remains at five minutes. The automatic path now
keeps the same sensor on a healthy media connection rather than forcing a
five-minute restart, with a six-hour safety ceiling and existing route,
stop and genuine-pose timeouts. It also separates prior boot logs and uses
consecutive real samples for stable start. The Java/D8 build and local
packaging tests passed; the deterministic ZIP SHA-256 is
6ab3f2f46bc01a14437ac3dd0a80714b5ca2d34302e864c71fe739bcd62ab0de.
Real axis mapping and long-duration onboard stability have not yet been
verified. The v0.4.5-rc1 update was staged without a second restart.

After the approved second reboot, the active v0.4.5-rc1 hashes matched and
the watcher waited for first unlock. With no KernelSU Manager process
running, an automatic attempt reached native RELATIVE_WORLD on the verified
FreeBuds media route. An actual recenter request returned successfully; at
21:55:29 the native controller logged both Head and Screen recenter from
recenter, separately from its first-onPose reference. This is system-level
verification, not a physical directional or listening test.

Upstream loss remains: one attempt showed 107 raw poses, then no new raw
pose for 8,136 ms at shutdown. A later live attempt forwarded 465 of 482
raw poses, and both raw and bridge input had stopped for 8,078 ms at the
bridge timeout. This was not the old five-minute limit or WebUI freeze.
The longer session behavior could not be validated through five minutes
of uninterrupted real pose delivery in this test.

### v0.4.6-rc1: fast recovery before native device expiry

The backend now watches the raw pose gap and reopens the verified paired
RFCOMM session after roughly two seconds without raw poses. It reuses a
still-live HID child and converter reference; the new stream resets only
velocity/sequence history. It does not change A2DP routing, system
preferences, or substitute stale samples. At most two rapid recoveries are
allowed per short failed stream. The Java/D8 build, deterministic archive,
and local neutral/derivative regression check passed.

A temporary-device trial on the exact muted FreeBuds route received 698 raw
poses, detected the stall at 2,053 ms, and reopened its data socket while
retaining the native tracker. No new poses arrived before that short trial
ended. A separate longer trial observed RELATIVE_WORLD over the roughly
one-minute sample window, ending on command with 2,012 real poses, 1,951
reports and a maximum bridge interval of 78 ms. This demonstrates live
operation and early retry, not recovery on every stall or a firmware fix.
The verified candidate was staged without rebooting. SHA-256:
df77d14406f678f2bbf6de9e52981f8f3df479425ef999fe03b99b1ce5b3db90.

### v0.4.6-rc1: authorized cold-boot retest on OnePlus 13

- ADB verified a new boot, v0.4.6-rc1 and hashes of seven active module files. The boot service initialized while the KernelSU Manager was not running and waited for the first normal unlock. The same bound FreeBuds media route was detected after unlock.
- The first automated connection received `start_ack=0` but no real pose packets, including the two fast SPP reopen attempts. No sensor was fabricated.
- The next automatic attempt overlapped a muted diagnostic AudioTrack routed to those same FreeBuds. Android reported that the device supported and enabled head tracking, marked the tracker available and entered actual `RELATIVE_WORLD`. The manager was absent. The module initialized neutral, received 1,528 live samples at 30.1 Hz and emitted 1,500 reports, with 59 ms maximum raw and 72 ms maximum report gaps during the live run.
- Near the end of the diagnostic window, the raw stream stalled (2,003 ms). The in-session reopen kept the existing sensor on the first retry but did not restore real packets; Android subsequently marked the tracker unavailable. The snapshot continued to show `RELATIVE_WORLD` briefly, so the mode field alone is not a valid success criterion. The diagnostic process and temporary file were removed; no preferences or data were changed.
- Result: boot deployment, manager independence and native routing are verified. Reliable idle start, resumption after loss of headset packets and physical alignment remain unverified. The overlap with test playback does not establish that playback is required by the headset.

### v0.4.7-rc1: same-route retry and liveness

After the v0.4.6-rc1 cold-boot failure, the enrolled media route was still
selected and normal user playback had started, but the watcher remained in
`waiting_for_reconnect_after_no_poses`. A separate, manually started
300-second session received genuine frames while the same media was playing.
The observer verified the session provenance rather than crediting it to the
automatic watcher.

The watcher now uses bounded backoff and attempts the same enrolled media
route again without needing to disconnect, while honoring stop, opt-out,
unpin, module disable and route changes. A mocked Android watcher exercised
unchanged-route attempts at 0, 15, 40, 75 and 110 seconds. The backend
distinguishes absent raw frames, raw stalls, and native report stalls, and
logs aggregate counts/ages during streaming. No audio is played by the module,
no archived or synthetic pose is sent, and no user Android audio preference
is changed automatically. A registered tracker, fresh live input, and active
Android effect mode are treated as independent signals.

The no-APK candidate compiled against Android SDK 35 and passed the
same-route mocked retry and Java liveness tests; KernelSU staged it on the
OnePlus 13. Hardware cold-boot acceptance without playback remains open.
Package SHA-256: 3cde4e9d1337b8c735c07bf11eb5da66ec9ccda8aaa11c514a7543fa71f9c078.

#### v0.4.7 on the owner's OnePlus 13 after reboot

The boot service waited for normal unlock and matched the original enrolled
media route. It automatically retried instead of waiting forever for a
Bluetooth disconnect. During an idle snapshot shortly after intermittent
playback Android reported the route tracker supported, preference enabled,
sensor available, and actual mode disabled. A short 112-frame radio burst
(95 writes to the native bridge, not proof of Android consuming reports)
preceded an HVS stall. This distinguishes idle capability from active rendering
but does not establish reproducible continuous cold-start HVS without playback.

During normal playback, the automatic worker delivered genuine samples in
`RELATIVE_WORLD`. One attempt advanced to 2,267 raw samples and 2,232 bridge
writes, then stalled upstream. It reopened the SPP socket and delivered at
least 888 more raw samples and 874 bridge writes with that virtual sensor retained.
This is an observed recovery, not a guarantee of gap-free motion.

### v0.4.8-rc1: retain genuine sensor identity independently of HVS liveness

Automatic opted-in sessions verify the exact enrolled media route and the
already bonded FreeBuds identity before registering one sensor. They keep its
UHID descriptor available while Bluetooth is temporarily not supplying fresh
poses. This does not generate a pose, change the user's per-device setting,
force Android actual mode or start playback. The regular native feature
switch still controls delivery. Stop, profile removal, disable or route
change closes the parent pipe and removes the sensor. Manual sessions retain
the old watchdog and time limit. HVS retries use stop-aware capped backoff
and live transport state is displayed separately from Android mode.

Official Android SDK 35 / NDK r27d produced the no-APK package. Seven package
and shell checks passed on Windows with a POSIX shell. The ARM64 fake-UHID,
fake-clock harness ran on the OnePlus 13 and passed all eight scenarios
(including no fake input during idle). The candidate has been staged; native
idle selection and long-run playback on this build still require reboot
acceptance. SHA-256:
5ed112da4384e3d9e0e7d73a437a8ad57164695cd193619945acfddf7f4a627c.

### v0.4.9-rc1: native experience control panel and burst-safe neutral

- The change addresses a reproducible neutral-initialization bug: decoded
  frames with a shared RFCOMM receipt timestamp retain sequence continuity
  while contributing only one time point to the stillness window. No source
  timestamp, velocity or pose is fabricated. Signed axes and quaternion
  direction remain physically unverified unless the user measures them.
- The phone-sized WebUI separates OS association and preference, incoming pose,
  actual Android mode, and background startup. It includes an HVS-only reconnect,
  an exact current-device binding, native recenter, per-device settings toggles,
  a validated per-device pose profile with a 30-second trial, and optional
  bounded/redacted local reports. It refreshes only while visible. The
  explicit HVS reconnect closes the socket and opens a new one without
  disconnecting media or removing the managed HID sensor.
- The supplied Sony ULT module was used as a feature/interaction reference
  only. This does not use its Bluetooth HID/HOGP connection code, vendor
  allowlist, global audio policy, high-rate changes, or binaries. Instead,
  the native compatibility panel checks the real current route and 5.1
  capability without changing it.
- Acceptance: a compatible dialog scene should remain in the same perceived
  place when the wearer turns, be centered under an agreed forward reference,
  and not cross axes. Compare fixed versus dynamic with the phone held still,
  then separately check idle registration, actual audio-relative mode, physical
  right/left, pitch and roll, short stale fallback and recovery, background/
  screen-off, routing and reboot. Native mode cannot establish listening feel.
- Java DEX and official ARM64 builds succeeded. Seven package/shell tests,
  six neutral/frame tests and seven mocked WebUI scenarios passed. The
  candidate is staged without rebooting at user request. New-module boot,
  physical axis mapping, and the causal source of intermittent earbud silence
  remain unverified. There is no through-playback stability guarantee.
  Package SHA-256:
  6c81588252201e2b22947026c344e9e749b26e49050a5e2cab13736e22c6438f.

### v0.5.0-rc1: optional Sony-style audio compatibility controls

The owner's OnePlus 13 uses AIDL audio policy. The live 48 kHz spatializer
output profile matched its /odm/etc/audio/audio_module_config_primary.xml.
ColorOS has one spatializer whitelist in
/system_ext/etc/Multimedia_Daemon_List.xml. The original contains 223 name and
attribute pairs. The Sony example uses these same classes of adjustments but
its configuration belongs to a different ROM revision; no Sony or OEM XML
is included in this package.

The compatibility tab independently stages the following for the **next
boot**; all are opt-in and initially unset:

1. Extend only the existing spatializer output samplingRates attribute to
   include 88.2, 96, 176.4 and 192 kHz; keep existing 48 kHz and all formats,
   channels and flags.
2. In a separate explicit experiment, disable compressed audio offload via
   the boot-scoped audio.offload.disable property. This may affect battery
   life or player compatibility and does not force upmixing.
3. Add chosen installed packages to the ColorOS whitelist without replacing
   stock names or changing its other sections. An online list or known
   competing module blocks this override.

Payloads are generated from the phone's pre-mount ROM on exact pinned base
hash and fingerprint. A failed-boot marker prevents automatic reapplication
if a prior trial did not reach boot completed. Changes do not mount remotely
in the WebUI process, restart services, or write either OEM source file.

A read-only actual routing query on the owner's existing stock-configured
audio path reported PCM 24-bit 5.1 eligible at 44.1/48/88.2/96/176.4/192 kHz
while PCM 24-bit stereo was ineligible across all six. This API result is
not a guarantee about every player: content channels, rendering flags,
offload behavior and OEM policies are separate. More advertised rates and
whitelisting do not by themselves convert stereo music into 5.1.

Official SDK/NDK build, 13 package/generator/policy scenarios, and eight
WebUI model scenarios passed. Offline comparison with the device's original
files proved a one-attribute rate diff and a pair-only whitelist insertion.
Real mount, HAL playback, and player-specific changes are not verified until
individual options are chosen and tested after reboot. No overlay is enabled
by installation alone. Candidate SHA-256:
d831fa9d5620b354863ece920f8cce59eb462408cc900b4b674be0e8c0b40c18.

### v0.5.1-rc1: Android shell fix and default rates

The owner's v0.5.0 audio-rate switch failed while native tracking was working.
A live Android mksh trace showed the generator successfully produced XML,
but function name `hash` resolved to the shell builtin (`alias -t`), and the
empty digest made saving the stock baseline exit without an error code.
The helper now uses unambiguous, validated `file_sha256` and reports failures
in the compatibility context rather than asking about a headset route.

On a supported phone and unchanged, recognized spatializer profile, expanded
rates are the default after reboot. A user opt-out persists across boots;
conflict, changed/invalid source, and failed-boot guards remain. Compressed
hardware offload and the app whitelist are not enabled by this default.
The boot process still neither rewrites the ROM XML nor changes the live
configuration when a switch is flipped.

The WebUI replaces paired buttons with switches for rates, offload, automatic
connection, the native per-device tracking preference, and report retention.
It displays the saved preference independently of file mounting and reports
a configuration-setting error even when Bluetooth audio is healthy. Mobile
393px layout, eight WebUI scenarios and sixteen package/policy tests passed.
Android isolated tests confirmed setting and clearing the option, persisting
the opt-out, and generating the correctly scoped and labelled default overlay
without mounting it. The active v0.5.0 save command was also verified after a
narrow hotfix with the same audio configuration and boot.

Candidate SHA-256:
5277ab3db72bc98e85615014466fa761dc9444a17aaa8f09aa57470a003c6471.

### v0.5.2-rc1: visible app allowlist and host-triggered retry

The ColorOS Settings page's resume path refreshes the stored selection and
availability; merely entering that page did not call the mode setters in the
inspected build. Native selection, output routing, the host's HID reporting
request, observed writes into UHID and actual listening remain separate.
A read-only snapshot while investigating was on the speaker, not the enrolled
FreeBuds. In an earlier FreeBuds attempt the capture produced 1,157 real poses
before an upstream gap and a new SPP start returned ACK 1. These observations
do not reproduce a full pause/resume failure with playback on the same route.

If Android newly requests valid HID reports during the managed transport
recovery cooldown, retry the already enrolled and active route early, capped
to one early wake per 12 seconds. No spatial preferences are changed, no
audio is started, and no pose is repeated or synthesized. Timestamped HID
host-open/close, power/reporting state and UHID delivery counters now separate
source problems from the Android host. Host, runtime route and raw pose
validation remain unchanged and fresh physical-pose recovery still requires
device acceptance.

The dark WebUI now searches the original system allowlist, installed app
labels/package names and module additions locally. It records pristine source
membership at an overlay boot; stale mounted additions removed from the
desired list are not misrepresented as stock. It never exports other
whitelist sections or the application catalogue. Eight WebUI, eight
compatibility and nine native lifecycle test scenarios passed in isolation.

A displayed 96 kHz input and 192 kHz output can represent resampling across
different player/mixer/renderer stages. It is not additional source detail.
The earlier reading was corrected to 192, and this particular historical
routing pipeline was not captured. The format panel queries eligibility,
not current negotiated Bluetooth sampling rate.

**Integrated package smoke:** The official SDK and ARM64 NDK built the exact
candidate reproducibly. SHA-256:
89051e493420441de7b6a32180ef2c3db7bf3dc2aacfb99d14f3feb2d393d81f.
KernelSU staged v0.5.2 on the OnePlus 13; all 15 runtime entries matched the
archive. Read-only pending backend commands returned 210 system allowlist rows
and 570 package/label rows (343 with a label distinct from the identifier)
with no error. No package names were included in the evidence. Boot identity
and loaded audio configuration were unchanged. Code activation and a real
pause/resume listening test remain pending.
