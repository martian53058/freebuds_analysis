# Component 05 — head-tracking findings

**Evidence status:** component-05 bytes have now been extracted from the exact firmware and their SHA-256 matches the package table. The static findings below are reproducible against this firmware revision. Task execution and end-to-end runtime behavior remain unproven.

## Verified image identity

- Firmware: HUAWEI FreeBuds Pro 3, BTFT0018, HarmonyOS 5.0.0.232 (F003H003C00).
- Component ID: 05.
- Extracted size: 1,307,384 bytes.
- SHA-256: 7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9.
- Format: ARM ELF32 little-endian, Thumb code.
- .text load/runtime base: 0x10090000.
- .text size: 0x13F2F8.

## Candidate task and module strings (CONFIRMED_STATIC)

| String | Component-05 payload offset | Interpretation limit |
|---|---:|---|
| sensors_data_task | 0x1D03 | String exists; task creation still needs xref/call-chain proof |
| rotation_perdict_task | 0x1DF3 | Firmware spelling preserved; task creation still needs proof |
| mts_upload_data_task | 0x1E5D | Task-name string; active scheduling not yet proven |
| mts_uart_service_task | 0x1E8C | Task-name string; active scheduling not yet proven |
| mts_uart_service | 0x1EA2 | Service-name string |
| LiteAIRotationPredict | 0x621B1 | Descriptor name; does not prove a neural-network implementation |

## LiteAIRotationPredict descriptor

- Descriptor candidate: payload offset 0x93D48.
- First word: 0x100F21B1, pointing to the name string at runtime address 0x100F21B1.
- Callback-like Thumb pointers are stored at descriptor offsets +0x18 through +0x30.
- Callback cluster maps near runtime 0x1015A5D4–0x1015A668.
- Descriptor details are documented in liteai-module.md.

The descriptor associates this record with a rotation-prediction module, but does not prove that the implementation is a neural network.

## Predictor routine at payload offset 0x53B4C

Static disassembly shows:
1. Four historical samples are read.
2. Four values per sample are processed.
3. Each component is extrapolated with a linear least-squares calculation.
4. The resulting four-component vector is normalized.

Quaternion interpretation is strongly supported by the adjacent quaternion multiply, norm/normalization and interpolation helper cluster around payload offsets 0x5435C–0x5472C.

Still unresolved:
- exact timestamp units and sample spacing;
- whether the regression uses sample indices or real timestamps;
- prediction horizon and target timestamp;
- quaternion sign continuity (q and -q);
- invalid/stale-history fallback and near-zero norm handling;
- frame convention and multiplication order;
- which consumer receives the predicted orientation.

## Other relevant routines

| Payload offset | Current interpretation | Confidence / remaining work |
|---:|---|---|
| 0x53950 | attitude update path | static lead; recover complete caller/callee context |
| 0x53B4C | four-sample least-squares predictor | CONFIRMED_STATIC arithmetic; quaternion semantics strongly supported |
| 0x53F14 | sensor filtering path with history/threshold logic | CONFIRMED_STATIC; physical units unresolved |
| 0x549F8 | reference/static/relocalization candidate | INFERRED; exact state semantics and callers remain open |
| 0x14EB28 | coordinate/side transform candidate | address space still unresolved |

## Historical data-region leads

| Address | Historical interpretation | Status |
|---:|---|---|
| 0x2C9420 | attitude history buffer | UNVERIFIED; address space unknown |
| 0x2C94E0 | predicted attitude buffer | UNVERIFIED; address space unknown |
| 0x2C9560 | bias region | UNVERIFIED; address space unknown |
| 0x2A5484 | prediction target parameter | UNVERIFIED; address space unknown |
| 0x2A0348 | time coordinate | UNVERIFIED; address space unknown |

Do not use these as absolute RAM addresses until memory mapping and relocation are recovered.

## Next analysis

1. Find xrefs to each task string and trace to task-create/registration wrappers.
2. Recover entry function, stack size, priority, parameters and schedule/period.
3. Trace sensor acquisition producer → filter/AHRS → timestamped history → predictor.
4. Recover predictor timebase, horizon, sign handling and fallback behavior.
5. Trace predictor output to the MTS/Bluetooth/phone consumer.
6. Keep phone-side control evidence separate from earbud firmware facts.
