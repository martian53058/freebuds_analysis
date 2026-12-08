# Event 4 output gate resolved; integrated PC HVS model

Date 2026-12-09. Input firmware/components/component_05.bin, SHA-256 7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9, repository commit 9d58aa11e4758a6ae669dfa2951c0be0c13d6a9b. Previous HVS checkpoint CI 48118910998 succeeded.

## Corrected event4 reachability

The previous checkpoint was correct about the gate itself and event 2 passing zero, but incomplete about inbound branches into 0x1018AC8C. Raw branch analysis newly establishes an event 4 back-edge. After event 4's three-word input loop at 0x1018AD9C, 0x1018ADA0 branches back to 0x1018AD40. Once all groups are processed, 0x1018AD4A calls descriptor +0x2C, whose source 0x100E3944 reads RAM 0x002C93DC. It compares the return value to cached RAM 0x002B42BC, and if changed, invokes additional helpers before updating the cache at 0x1018AD6E. Both branches converge at 0x1018AD70 (bytes 01 24, MOVS r4,#1); 0x1018AD72 (bytes 8B E7) branches to 0x1018AC8C. That block moves r4 to r0 at 0x1018AC8E and invokes descriptor +0x24 at 0x1018AC94. The default callback bytes 43 1E 58 42 58 41 70 47 implement output 1 iff input==1. Thus event 2 updates sensor input without taking this prediction branch, whereas event 4 reaches it with argument 1. No descriptor replacement is required to explain the static path. This resolves the prior apparent gate discrepancy; actual event delivery and HVS task38 state conditions are still not hardware-tested.

Further direct veneer mapping confirms queue-send source 0x100A0368 from 0x101CE768 and receive source 0x100A033C from 0x101CE638, plus lower HVS message helpers 0x101CE2C8 -> 0x10096640 and 0x101CE310 -> 0x100965F8. Their physical destination remains open. See analysis/component05/event4-output-gate.json for raw bytes.

## PC reference chain

The new tools/simulate_hvs_stream.py accepts chronological caller-supplied quaternion samples, sample timestamps, prediction targets and four opaque field-1 bytes. It uses the existing mathematical predictor, normalizes results, encodes the 26-byte internal HVS body, and decodes its bytes back to candidate float components. Sliding four-sample windows yield a sequence of output records. This is a runnable reference pipeline for algorithm and internal serialization; it does not implement raw-IMU AHRS, firmware scheduling, bit-exact VFP, real-time hardware Bluetooth, or a verified component order/horizon. Any caller-specified times are model inputs, not firmware timing facts.

Run the bundled fixture: `python tools/simulate_hvs_stream.py examples/hvs_model_input.json`. Tests check all sliding windows, nontrivial rotation, normalization, float32 round-trip, invalid timestamps, invalid metadata, and exact gate bytes/branch target. Full CI remains separate from hardware acceptance.
