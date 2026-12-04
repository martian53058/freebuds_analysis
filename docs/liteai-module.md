# LiteAIRotationPredict descriptor

## Location and pointer validation

- Name string: `LiteAIRotationPredict`, component-05 payload offset `0x621B1`.
- Name pointer stored in descriptor: runtime address `0x100F21B1`.
- Descriptor candidate: payload offset `0x93D48`.
- Component-05 load base: `0x10090000`.

The little-endian word at payload offset `0x93D48` is `0x100F21B1`, exactly pointing to the name string (Thumb bit is not relevant for this data pointer).

## Descriptor words

The first 0x40 bytes at descriptor offset `0x93D48` decode as:

| Field offset | Value | Interpretation |
|---:|---:|---|
| +0x00 | `0x100F21B1` | name pointer |
| +0x04 | `0x00000002` | unknown descriptor field |
| +0x08 | `0x00000100` | unknown descriptor field |
| +0x0C | `0x00000000` | reserved/zero |
| +0x10 | `0x00001E64` | unknown size/config field |
| +0x14 | `0x00000000` | reserved/zero |
| +0x18 | `0x000CA619` | callback-like Thumb pointer |
| +0x1C | `0x000CA5F9` | callback-like Thumb pointer |
| +0x20 | `0x000CA661` | callback-like Thumb pointer |
| +0x24 | `0x000CA5D5` | callback-like Thumb pointer |
| +0x28 | `0x000CA5E1` | callback-like Thumb pointer |
| +0x2C | `0x000CA5DD` | callback-like Thumb pointer |
| +0x30 | `0x000CA645` | callback-like Thumb pointer |

Adding the component base to the callback offsets yields a small routine cluster around runtime addresses `0x1015A5D4`–`0x1015A668`. The low bit of the stored callback values encodes Thumb state.

## Callback behavior observed

Disassembly of the callback cluster shows several functions calling a shared getter at runtime address `0x10146EAC` and reading fields from the returned object:

- one callback reads byte offset `0x10B` and writes it to a small result record;
- another reads byte offsets `0xB5`, `0xB6`, and `0xB7`;
- neighboring functions perform related getter/serialization operations.

This is consistent with a module descriptor exposing state/configuration fields. Exact property names and contracts are not yet known.

## Interpretation limits

- The descriptor name associates the record with a rotation-prediction module.
- It does **not** prove that the implementation is a neural network.
- The repeated `0xCB11F19C` records are SBC audio frames and must not be attributed to this module.
- Descriptor fields `0x2`, `0x100`, and `0x1E64` remain semantically unresolved.

## Next step

Trace the shared object returned by `0x10146EAC`, identify its allocation/initialization path, and map fields `0xB5`–`0xB7` and `0x10B` to producers and consumers. Then identify which callback starts/stops or configures the prediction module.
