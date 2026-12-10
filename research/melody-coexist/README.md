# Melody in-app controls and Android head tracking: RFCOMM coexistence draft

## Preserve the original effects

The original 2.7.21 package remains responsible for the native Wireless Earphones experience. Its loader selects `com.oplus.melody` and its own processes (including foreground panels). That does **not** mean its visible effects stop at the app's main screen: it publishes battery and state into stock discovery, quick-panel, Control Center and My Devices paths, including through the My Devices SDK loaded by Melody. No evidence requires adding SystemUI, Settings, Android framework, or Bluetooth app scopes.

Regression inventory: three independent appearance selections (popup, Detail, quick panel); connection popup timing and deduplication per physical ACL connection; left/right/case battery and charge plus cross-process cache replay; system quick panel and My Devices card; reconnect/disconnect state; ANC mode, strength and restoration, EQ/presets, sound quality, low-latency, wear, find, fit, and the headset-owned multipoint list and its existing operations. Original config and logging/diagnostics remain in place. Host-only and unsupported experimental features in the legacy reports are not newly claimed. The original package's active catalog, not old release-note counts, is the reference for comparison.

## Transport boundary

1. Leave the existing legacy RFCOMM session and command executor as the sole radio owner. The added provider reuses only its existing active, bonded, selected FreeBuds Pro 3 session. Start/stop uses that executor, not a parallel Bluetooth connection or a new screen/UI flow. The retained original reader verifies the MBB CRC before the added pose callback. No existing control or state publication is replaced.
2. Add a versioned local pose-only relay. The provider verifies kernel peer UID 0; KernelSU verifies the UID of the actual system Melody package and the enrolled A2DP route. Fixed-size records, nonce, source sequence, monotonic freshness, bounded latest pose queue, expiry and per-connection STOP prevent stale poses or concurrent generic commands. There is no raw command RPC and no SELinux or signature change.
3. The experimental KernelSU mode retains the Android UHID sensor. It starts the relay only when the system preference is Head Tracking on the exact route. Fixed/OFF do not receive HVS. When explicitly configured for Melody ownership, provider failure waits without opening a competing KernelSU RFCOMM socket or silently returning to the older mode. The WebUI is not a replacement app under this mode.
4. `legacy/melody-2.7.21-owner-relay.patch` is against the author's exact maintained source, not a binary patch. The new legacy Java classes go into its existing same-name Java package; use the shared `kernelsu/websrc/PoseRelayProtocol.java` under its declared package. Keep unrelated DEX, resources, original diagnostics and manifest/permissions intact in the author's release. This branch has no live activation or installer migration step.

## What is verified

- The maintained legacy Java sources plus the narrow patch compiled through Android SDK and D8 in isolation. This is not a rebuild of every precompiled DEX or component in the original APK.
- KernelSU prototype compiled through Android SDK and D8. Existing 18 selection and 32 accessory checks passed. The shared wire passed 33 host checks; legacy owner fixtures checked no wrong-session start/stop, bounded frames and stale rejection. Shell syntax and legacy patch applicability passed.
- The rebooted handset shows genuine Android head tracking under the previous standalone release. The current stock Melody and companion app processes do not alone establish that the legacy LSPosed hooks are active or that the new relay works. No joint legacy-app test has been performed.
- The installed legacy APK bytes match the archive's unsigned 2.7.21 build. Android package manager records an existing signer, which did not match the available ordinary development key. The source draft was not used to overwrite, uninstall, or re-sign that package. An in-place candidate requires a correctly signed release compatible with the phone's existing package, and a successful two-ended local handshake under the phone's existing policy. If that path is unavailable, do not change Android's checks, permissions, userspace defaults or the existing package.

## Device acceptance

Confirm original app controls and every stock surface with original settings before switching. With a properly signed pair and no competing raw socket, repeat original behavior on cold/warm starts, connected/disconnected transitions and actual playback; confirm the same legacy session handles a real app read and approved control changes while Android continues receiving fresh HVS poses. Test returning to Fixed/Off, route change/call and closing the app. Preserve configuration and verify a reversible backout; do not claim parity from JVM or WebUI tests alone.
