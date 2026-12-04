# Open questions and investigation plan

## P0 — LittleFS resource reconstruction
- [ ] Use a read-only LittleFS v2 parser to mount component 07 in a disposable copy.
- [ ] Recover the logical directory tree and file sizes.
- [ ] Reconstruct each .sbc file using metadata/CTZ block chains, not physical flash order.
- [ ] Decode each reconstructed audio file with FFmpeg and correlate it with its path.
- [ ] Do not write or format the firmware image.

## P1 — task creation and data flow
- [ ] Find all xrefs to sensors_data_task and rotation_perdict_task.
- [ ] Trace task registration/creation: entry function pointer, stack, priority, period, parameters.
- [ ] Determine whether names are active task names or unused strings.
- [ ] Identify sensor producers, buffers, synchronization, timestamps and units.
- [ ] Trace sensor producer → AHRS → four-sample history → predictor → transport consumer.

## P2 — quaternion predictor
- [ ] Reconstruct exact math at payload offset 0x53B4C.
- [ ] Determine timestamp units, sample spacing and prediction horizon.
- [ ] Check quaternion sign continuity (q and -q).
- [ ] Recover clamps, invalid-history fallback and near-zero norm behavior.
- [ ] Trace predicted quaternion to Bluetooth/reporting output.
- [ ] Test recovered algorithm on synthetic quaternion sequences.

## P3 — coordinate frames and AHRS
- [ ] Resolve address space of 0x14EB28.
- [ ] Identify left/right transforms and axis/sign conventions.
- [ ] Recover gyro/accelerometer scales, calibration, bias and filtering.
- [ ] Resolve memory map for historical data addresses.
- [ ] Resolve exact semantics/callers of 0x549F8.

## P4 — MTS UART and AT^TSENSOR
- [ ] Locate MTS service task creation and UART driver open/configuration.
- [ ] Determine whether MTS shares component-09 FSB Debug UART (device 4, 115200, /sss).
- [ ] Trace MTS upload-task producers/consumers and packet framing.
- [ ] Reconfirm AT^TSENSOR helper object mapping.
- [ ] Identify physical pads, ground, I/O voltage and tolerance from reliable board evidence and measurement.
- [ ] Only then test read-only commands and log raw TX/RX bytes.
- [ ] Establish integer scaling and axis mapping with controlled orientations.

## P5 — phone-side control
- [ ] Identify Bluetooth service/characteristic or custom message path for head-tracking control.
- [ ] Trace command registration, parser, dispatch, feature flags and acknowledgements.
- [ ] Determine whether enablement is persistent, session-based, capability negotiation, or multi-message state.
- [ ] Correlate phone UI with earbud state using authorized captures.
- [ ] Keep app-side observations separate from firmware facts.

## P6 — package completeness
- [ ] Extract and identify component 01; compare its hash with the package table.
- [ ] Confirm whether package signatures/metadata contain additional load addresses or component dependencies.

## Risks
- Firmware revisions can move offsets.
- Thumb pointers may have bit 0 set.
- Strings can be unused.
- Quaternion component extrapolation may be sign-discontinuous or numerically unstable.
- Debug UART settings do not prove MTS route.
- Electrical misidentification can damage the earbud or adapter.
- LittleFS physical block order is not logical file order.
