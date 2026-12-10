# Native HVS event source and Android spatializer bridge

## HVS-ANDROID-025: Component03 gate+3 upstream dispatch

CONFIRMED_STATIC, Component03 runtime addresses unless specified; all input
layers remain in firmware/components/. Upstream event is now distinguished
from an external SPP request. No physical interpretation of the value yet.

- Outer dispatch 0xB4510 takes a numeric event and payload; when its mode
  helper 0xB70F4 is not 1, event 0x10E takes 0xB453A -> 0xB4300. The table
  at 0xB432C has a Thumb pointer 0xB43CD for 0x10E.
- At 0xB43CC - 0xB43DE, payload byte0 becomes r1, halfword +2 becomes r3
  (length), and payload+4 becomes r2. RAM pointer at 0x1F0E4 is loaded into
  r0. Tail-call 0xB19A8. This requires a non-null state object.
- 0xB19A8 loops 14 eight-byte rows at runtime 0xB2CA0 (payload 0x748E0).
  Subtype 0x0F row at payload 0x74930 points to Thumb 0xB1745. BLX at
  0xB19D4 passes data and length. 0xB1744 with nonnull data branches into
  0xBB8C0.
- 0xBB8C0 parses a sequence of inner records with uint16 LE ID at +0,
  uint16 LE length at +2 and payload at +4. Length checks at 0xBB8D6 -
  0xBB8E4 precede dispatch. TBH 0xBB916, table 0xBB91A, index 0 gives
  0xBB96A. This case copies byte+4 to RAM 0x1DD91 and 0x1DD90 via 0x9EB60
  and 0x9EB84, calls 0xBE914, then emits event 0x212 and advances by the
  checked record length. 0xBE914 emits cross-core 0x841A. Component05
  consumes this as already described in HVS-ANDROID-022.
- Other writes to the same Component03 byte include 0x95324 (set 0 when
  helper 0x9EA28 returns 3) and 0x95F2A/0x95F30 (set 1 under initialization
  record conditions). Do not mistake these local writes for the 0x841A
  notification itself.

This establishes a nested internal event route:
outer event 0x10E -> subtype 0xF -> inner record ID 0 -> 0x841A -> gate +3.
It does not prove 0x10E's physical origin, meaning of values 1/2/3 or the
gate1 callback's event source. In particular the route is not a proposed
external Android control packet. Further evidence requires tracing 0x10E
producer or live device observations under normal wearing/playback state.

Reproduction (Capstone 5.0.6):
```sh
python -m tools.trace_hvs_gate_event --asm-dir disassembly/hvs_gate/component_03 > analysis/component03/hvs-gate-event.json
python -m unittest discover -s tests -p test_hvs_gate_event.py -v
```

## HVS-ANDROID-026: actual Android integration path

AOSP Android 13+ defines a head-tracking HID sensor interface independent of
Huawei's 2B59 WXYZ stream. The AOSP SpatializerHelper searches dynamic
TYPE_HEAD_TRACKER sensors and associates them with the current audio route
via UUID, with a standalone-sensor fallback. Manufacturers must configure
dynamic sensor HAL/HIDRAW support. Public app Spatializer API provides
availability, enabled state and head-tracker availability, not arbitrary
sensor injection.

Primary references:
- https://source.android.com/docs/core/interaction/sensors/head-tracker-hid-protocol
- https://android.googlesource.com/platform/frameworks/base/+/3d65588f188048ab28c254c0c7276b913670ba38/services/core/java/com/android/server/audio/SpatializerHelper.java
- https://android.googlesource.com/platform/hardware/libhardware/+/master/modules/sensors/dynamic_sensor/README.md
- https://developer.android.com/reference/android/media/Spatializer

Two possible rendering architectures remain:
1. Native earbud rendering: if 2B58/2B59 trial plus actual audio behavior
   establishes head-locked sound processing in earbuds, no Android system
   sensor bridge may be required. Controller FC0B path is not yet proof.
2. Phone-side rendering: if actual pose stream works but earbud audio is
   not head-tracked, the legitimate paired HVS packets must feed an Android
   compatible sensor/renderer. If the OEM enables AOSP dynamic HID sensors,
   a local head-tracking sensor adapter is a candidate; actual support,
   registration, report features and SELinux permissions must be confirmed.
   Do not change system policy or impersonate another peer; if unavailable,
   use a supported OEM integration or app-local original renderer. App-local
   rendering works only for audio handled by that app and is not equivalent
   to entire-system head tracking.

Offline mathematical adapter: tools/hvs_android_headtracker.py. It converts
calibrated WXYZ quaternions into reference-to-head rotation vectors and
sample-to-sample angular velocities using explicit quaternion direction and a
signed axis permutation. The AOSP example data payload is 13 bytes (without
report ID): 3 int16 rotation elements scaled ±pi, 3 int16 angular velocities
scaled ±32 rad/s, and an 8-bit reference-reset counter. First sample has no
velocity/report; timestamps must be source-sample timestamps. Never use
RFCOMM burst arrival time as sample cadence without validation. No default
axis mapping, no virtual device creation, no transmission. The code
is an offline converter, not an Android driver. Synthetic tests cover
direction, rate, sign invariance, reflection, reset and invalid inputs.

## HVS-ANDROID-027: Android v0.3 build and bounded owner trial

GitHub commit d400864d4dbeea1d58a641bcb68517807837d17c contains full app
source, tests and documented fixed HVS candidates. Actions run
48473367592 completed both Java protocol and Android Gradle debug build and
unit tests successfully. Artifact 16367710321 is available from:
https://github.com/martian53058/freebuds_analysis/actions/runs/48473367592/artifacts/16367710321

No device was accessed and no command was actually sent during development.
The APK requires the owner's explicit on-device consent per trial. One
trial per connection, no retry flood, attempt stop at 30 seconds, or on
foreground exit. A failed link/process cannot guarantee stop. Only direct
CRC-valid HVS events are logged; no synthetic motion. A delayed ACK is
ambiguous. The app reports system Spatializer state without changing it.

Full Python functionality regression after these additions: 31 modules,
99 test cases, all passing; not hardware validation. Run log stored at
analysis/component03/hvs-gate-bridge-regression.log. Remaining final
acceptance: actual 2B58 enable, 2B59 real motion, 2B58 stop, calibrated
coordinates/cadence, audio behavior, reconnect/state behavior, native
rendering/integration on owner's actual phone.
