# Research checkpoint — 2026-12-04: ANCHT module and HT downlink candidates

## New observation

Component 05 contains a cluster of audio-feature names that appears related to the HT command and may represent an ANC/HT (ANCHT) subsystem. The exact expansion of ANCHT and the precise role of each callback are not yet proven.

## Raw strings and registration-table references

| String | String payload offset | Pointer-reference/table payload offset | Other table fields |
|---|---:|---:|---|
| `audio_fx_ancht_cs` | 0x6554F | 0x5B360 | callback-like pointer 0x10125510; field 0x5 |
| `audio_fx_ancht_scene_rec` | 0x65536 | 0x5B384 | callback-like pointer 0x1012554C; field 0x1 |
| `audio_fx_ancht_hal` | 0x65C8F | 0x5BF70 | callback-like pointer 0x10125798; field 0x0B |
| `ancht_set_param` | 0x6277C | 0x93FF0 | following table word 0; handler-like pointer 0x101A0BFD |
| `set_ht_dl` | 0x661E2 | 0x959A0 | following table word 0; handler-like pointer 0x101BBE85 |

The strings are confirmed by raw component-05 bytes. The pointer/reference words are confirmed by little-endian table inspection. The callback/handler labels are provisional until the target code and callers are traced.

## Relation to AT^HT

The previously recorded `AT^HT` command entry:
- command string: payload offset 0x63A0D;
- table entry: payload offset 0x95130;
- type field: 2;
- handler Thumb pointer: 0x101AAB6D (instruction address 0x101AAB6C).

The `AT^HT` handler calls parser/helper 0x101CE718, branches on 0/1, builds a three-byte state record on the value-1 path, and calls helpers 0x101C03C8 / 0x101C042C. The new ANCHT strings and the `ancht_set_param` function-table entry make a relationship between the command and an ANCHT audio subsystem plausible, but no direct call edge from AT^HT to these module functions has yet been demonstrated.

## Interpretation

- `set_ht_dl` is a strong naming lead for an HT downlink/configuration operation.
- It is not yet proven to be a Bluetooth send function. It may set an audio DSP downlink parameter, configure an internal route, or update a feature state.
- `audio_fx_ancht_cs`, `audio_fx_ancht_scene_rec`, and `audio_fx_ancht_hal` indicate an ANCHT-related audio-feature registration cluster. The exact meaning of ANCHT remains a hypothesis.
- `ancht_set_param` is likely a parameter-setting entry in an audio command/function table, but the precise caller and payload contract remain unknown.

## Next reverse-engineering actions

1. Disassemble and annotate code at 0x101A0BFC, 0x101BBE84, 0x10125510, 0x1012554C and 0x10125798.
2. Find all xrefs to the table entries at payload offsets 0x93FF0 and 0x959A0.
3. Trace whether AT^HT handler 0x101AAB6C calls an ANCHT function directly or modifies state consumed by ANCHT.
4. Recover the argument structure for `ancht_set_param` and the data format for `set_ht_dl`.
5. Determine whether `set_ht_dl` ultimately calls IPC/DSP, Bluetooth transport, or both.
6. Keep the distinction between DSP downlink, Bluetooth downlink, and phone-facing orientation output explicit.

## Evidence limits

No AT^HT command has been sent to hardware. No Bluetooth packet has been captured. No MTS UART pinout has been established. The ANCHT naming cluster is static firmware evidence only.
