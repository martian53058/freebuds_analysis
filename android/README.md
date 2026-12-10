# FreeBuds Pro 3 native HVS trial (v0.3)

Dedicated, foreground-only Android experimental client for the owner's paired
FreeBuds Pro 3. Source evidence: research/2026-12-10-hvs-session-crosscore-and-restore.md.
Not a verified system-wide spatial audio solution. No firmware changes, no
automatic activation, no extra device commands, no address or identity spoofing.

## Build
GitHub Actions workflow Android research client builds debug APK via Gradle 8.9
and runs Android and standalone JVM unit tests. Alternatively with JDK 17 and
Android SDK 35 installed, run `gradle --no-daemon :app:testDebugUnitTest :app:assembleDebug`
from android/. A successful build is not real device verification.

## One paired real-device trial
1. Pair in Android settings, wear both earbuds, use a low-volume audio track.
   Open the app, grant Nearby devices permission and choose FreeBuds Pro 3.
2. Connect via standard SPP. Before enabling, optionally wait a few seconds;
   note any pre-existing unsolicited HVS frames.
3. Tap the HVS start button and explicitly accept the experiment; the app sends
   only `5A0006002B580101014209`. This is a statically derived candidate.
4. Stay still briefly, then slowly turn left/right, pitch up/down. Observe ACK,
   advancing sequence, quaternion norm and relative rotation. Keep the phone
   fixed. No synthetic samples are injected or displayed.
5. Stop manually or wait for 30-second automatic stop attempt
   (`5A0006002B580101005228`). Leaving foreground also attempts stop before close.
   After stop, observe whether the stream ceases. Late ACKs share the same
   format, so a stop ACK alone is not definitive. Loss of link or process death
   cannot guarantee stop. Reconnect and inspect if necessary; disconnect and
   reset using official product controls if abnormal behaviour occurs.
6. Query Android system spatializer capability under the actual audio route.
   This is diagnostic only; the app does not inject a sensor or enable the
   OEM system effect. Compare real audio behaviour while moving your head.
7. Copy the local text result; review before sharing. Log stores only the fixed
   HVS TX attempts and CRC-valid direct HVS RX frames, bounded in memory.
   Do not publish personal captures. No server uploads.

No 2BA7, 2B5A, HCI vendor commands or AT commands are sent. Only one trial per
connection, no retry flood. A positive 2B58 ACK is handler acceptance, not
motion evidence. Advancing 2B59 sequence and changing quaternion are necessary
but not sufficient for full spatial rendering. Coordinate mapping and native
audio path require further evidence.
