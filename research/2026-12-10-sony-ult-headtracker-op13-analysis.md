# Reverse engineering: sony_ult_headtracker_op13.zip

Date: 2026-12-10  
Input: user-supplied `sony_ult_headtracker_op13.zip`  
ZIP SHA-256: `08584dcaa67798583d644649a68e227cdadecabae08cde4cca33128e4b69f228`  
DEX/JAR SHA-256: `25c1a34ccb84613187f2a34daac363fe69b22543a84d89ff91dc8109bfa8ea6c`

## Executive finding

The Sony ULT WEAR package is **not** a quaternion-to-HID bridge and does not create a virtual HID device. It is a privileged Bluetooth HID Host connection manager and diagnostic package for a headset that already implements Android's head-tracker HID protocol. The headset itself supplies the HID descriptor and input reports; Android's Dynamic Sensor HAL reads them from `/dev/hidraw*`.

That distinction matters for FreeBuds Pro 3. The repository's firmware-derived 80-byte SHID EAR descriptor is a mouse/consumer-control descriptor (reports 2 and 3), not a Sensors-page head tracker. Connecting that existing HID profile alone cannot turn the Pro 3's SPP HVS quaternion stream into a system head-tracker sensor.

The useful parts to adapt are the minimal Sensor HAL-to-hidraw SELinux access and the on-device diagnostics—not the Sony-specific Bluetooth allowlist or audio configuration patches.

## Evidence from the package

### 1. Boot service and backend

- `service.sh` starts `app_process` as root with `lib/headtracker.jar`, main class `com.op13.sonyheadtracker.RootMain`, command `daemon`, and a private state directory.
- The backend exposes a local JSON-line socket named `op13_sony_headtracker_v030`.
- Its commands include `status`, `connect`, `configure`, and `clear_logs`.
- It does not parse FreeBuds SPP 2B59 data, calculate quaternions, construct an AOSP HID report, or create a UHID device.

### 2. Hidden Bluetooth HID Host connection

DEX inspection identifies these behaviors:

- `RootMain.bootstrap()` applies process-local hidden-API exemptions for Bluetooth, ActivityThread, AttributionSource, BluetoothServiceManager, and Spatializer classes.
- It creates a root-aware Bluetooth adapter through the hidden `BluetoothAdapter.createAdapter(AttributionSource)` path when available, with BluetoothManager/default-adapter fallbacks.
- `RootMain.ensureProxy()` requests Bluetooth profile ID 4 via `BluetoothAdapter.getProfileProxy` (the HID Host profile).
- `DeviceSelector.isUlt()` selects bonded devices whose uppercase name contains `ULT WEAR`.
- `TransportResolver` examines the bonded device's advertised UUIDs: classic HID `00001124-0000-1000-8000-00805f9b34fb`, HOGP `00001812-0000-1000-8000-00805f9b34fb`, and Sony vendor UUID `109b862f-50e3-45cc-8ea1-ac62de4846d1`.
- `RootMain$ReflectionHost` reflectively calls HID Host methods `getConnectionState`, `getConnectionPolicy`, `setConnectionPolicy`, `setPreferredTransport`, and `connect`.
- `ConnectionController` checks the current state, sets the requested transport/policy where needed, then queues a HID Host connection request. It does not send a head-tracker pose command.

### 3. Sensor and Spatializer diagnostics

The backend status path:

- Enumerates `/dev/hidraw[0-9]+`.
- Runs `dumpsys sensorservice` and parses `android.sensor.head_tracker(37)` entries.
- Queries `AudioManager.getSpatializer()`, `isAvailable()`, `isEnabled()`, and `isHeadTrackerAvailable()`.
- Reflectively queries actual and desired head-tracking modes.
- Captures Bluetooth/HID native failure diagnostics.

This is how the module distinguishes “HID Host connection request accepted” from “Android actually registered a TYPE_HEAD_TRACKER sensor” and “Spatializer reports a head tracker available.”

### 4. SELinux and system configuration

The package's `sepolicy.rule` grants `hal_sensors_default` access to `/dev` and `hidraw_device:chr_file`, including read/write/ioctl permissions. This matches the AOSP Dynamic Sensor HAL architecture, which opens raw HID devices and obtains their descriptors/features/input reports.

The remaining Sony-specific modifications are separate from head-pose transport:

- `prepare-interop` merges the exact name `ULT WEAR` into an OPPO Bluetooth HID-connect allowlist section. Do not copy this name or rule to FreeBuds without ROM-specific evidence.
- `prepare-audio` adds 88.2/96/176.4/192 kHz rates to the OP13 spatializer mixPort.
- `system.prop` disables audio offload.
- `spatial-list` edits the OPPO multimedia spatializer application whitelist.
- The package is pinned to a specific OnePlus/PJZ110 build fingerprint.

These are OP13/ROM-specific audio and Bluetooth policy changes. They are not required to describe or decode a head-tracker HID report and are deliberately not copied into the FreeBuds module.

## Consequences for FreeBuds Pro 3

1. The real Pro 3 SHID EAR HID descriptor is already documented at `analysis/component03/shid-ear-hid-report-descriptor.json`. It reports mouse buttons/X/Y/wheel and Consumer controls, not Sensor Usage Page 0x20.
2. The Pro 3 HVS path is a separate paired SPP/RFCOMM stream: the app already receives real CRC-valid 2B59 sequence/quaternion frames after the 2B58 start trial.
3. Therefore, the plausible system integration route is to translate those real HVS poses into an Android AOSP head-tracker HID device, rather than merely asking Bluetooth HID Host to connect the Pro 3's existing mouse/consumer HID service.
4. The KernelSU module now creates a standalone virtual UHID device with the AOSP 1.0 descriptor, a real APK-to-root socket, and a calibrated WXYZ-to-report encoder. It exposes the device only after the incoming real stream demonstrates at least 50 Hz; the last owner-reported Pro 3 stream was about 29.6 Hz, so it correctly remains hidden at that rate.
5. The Sensor HAL needs `CONFIG_HIDRAW=y`, dynamic_sensor_hal enabled in the ROM's sensor HAL configuration, and SELinux permission to access `hidraw_device`. The module now carries a narrowly scoped `hal_sensors_default` hidraw rule and a read-only on-device diagnostic command. It cannot enable a missing vendor Dynamic Sensor HAL from an ordinary module.
6. AOSP supports a zero Persistent Unique ID as a standalone head tracker; this does not impersonate the FreeBuds Bluetooth MAC. The platform may manually associate a standalone tracker with an audio device, subject to ROM policy and Spatializer support.

## Validation boundary

Static DEX inspection and shell/config review were performed on the supplied ZIP. No Sony ULT device was connected during this analysis. No FreeBuds HID Host connection was attempted, no new undocumented headset command was sent, and no system audio configuration was modified.

## AOSP implementation references

- Head-tracker HID protocol: https://source.android.com/docs/core/interaction/sensors/head-tracker-hid-protocol
- Dynamic Sensor HAL requirements: https://android.googlesource.com/platform/hardware/libhardware/+/master/modules/sensors/dynamic_sensor/README.md
- AOSP hidraw device bus enumeration: https://android.googlesource.com/platform/hardware/libhardware/+/master/modules/sensors/dynamic_sensor/HidRawDevice.cpp
- AOSP HID head-tracker parser: https://android.googlesource.com/platform/hardware/libhardware/+/master/modules/sensors/dynamic_sensor/HidRawSensor.cpp
