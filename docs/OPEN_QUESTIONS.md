# Open questions and investigation plan

## P0 — source/package reconstruction
- [ ] Obtain exact original update_accessory_fw.zip.
- [ ] Recompute SHA-256 and compare with historical manifest.
- [ ] Parse package table: component index/name, offsets, compressed/uncompressed sizes, hashes/checksums, compression and load addresses.
- [ ] Extract component 05 reproducibly and hash it.
- [ ] Confirm redistribution rights before publishing firmware blobs.

## P1 — task creation and data flow
- [ ] Find all xrefs to sensors_data_task.
- [ ] Find all xrefs to rotation_perdict_task (spelling preserved).
- [ ] Trace xrefs to task registration/creation: function pointer, stack, priority, period, parameters.
- [ ] Determine whether names are active task names or unused strings.
- [ ] Identify sensor producers, buffers, synchronization, timestamps and units.
- [ ] Recover callers/callees around 0x53950, 0x53B4C, 0x53F14 and 0x549F8.

## P2 — quaternion predictor
- [ ] Reconstruct exact math at payload offset 0x53B4C.
- [ ] Determine sample timestamps and spacing.
- [ ] Check quaternion sign continuity (q and -q).
- [ ] Recover prediction horizon, target timestamp, clamps and fallback.
- [ ] Trace predicted quaternion to output/transport.
- [ ] Test recovered algorithm on synthetic quaternion sequences.

## P3 — coordinate frames and AHRS
- [ ] Resolve address space of 0x14EB28.
- [ ] Identify left/right coordinate transforms and axis/sign conventions.
- [ ] Recover gyro/accelerometer scales, calibration, bias and filtering.
- [ ] Resolve memory map for 0x2C9420, 0x2C94E0, 0x2C9560, 0x2A5484 and 0x2A0348.
- [ ] Trace static detection, reference alignment, reset/relocalization and discontinuity handling.

## P4 — MTS UART and AT^TSENSOR
- [ ] Locate MTS service task creation and UART driver open/configuration.
- [ ] Determine whether MTS shares component-09 FSB Debug UART.
- [ ] Trace MTS upload-task producers/consumers and framing.
- [ ] Determine whether 0x55AA is a frame header or unrelated constant.
- [ ] Reconfirm AT^TSENSOR handler and both read branches.
- [ ] Identify physical pads, ground, I/O voltage and tolerance from reliable evidence and measurement.
- [ ] Only then test read-only commands and log raw TX/RX bytes.
- [ ] Establish units/scaling using controlled orientations/rotations.

## P5 — phone-side control
- [ ] Identify Bluetooth service/characteristic or custom message path for head-tracking control.
- [ ] Trace command registration, parser, dispatch, feature flags and acknowledgements.
- [ ] Determine whether enablement is persistent, session-based, capability negotiation, or multi-message state.
- [ ] Correlate phone UI with earbud state using authorized captures.
- [ ] Keep app-side observations separate from firmware facts.

## P6 — end-to-end model
- [ ] Draw verified flow: IMU → calibration/frame transform → AHRS → timestamped history → predictor → transport/reporting → phone consumer.
- [ ] Mark every edge with evidence IDs and confidence.
- [ ] Produce reproducible report with firmware hashes and disassembly references.

## Risks
- Firmware revisions can move offsets.
- Thumb pointers may have bit 0 set.
- Strings can be unused.
- Quaternion component extrapolation may be sign-discontinuous or numerically unstable.
- Debug UART settings do not prove MTS route.
- Electrical misidentification can damage the earbud or adapter.
