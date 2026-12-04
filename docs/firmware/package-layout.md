# updatepkg.bin package-layout investigation

Last checked: 2026-12-04. This document supersedes the initial incomplete package-layout hypothesis. The earlier sequential-slice/hash-mismatch analysis was a false lead caused by treating the package's block-compressed component containers as flat component payloads.

## Verified source identity

| Item | Value |
|---|---|
| ZIP member | data/accessory/firmware/para_data/firmware/btft0018/updatepkg.bin |
| ZIP SHA-256 | d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520 |
| ZIP size | 3,243,813 bytes |
| updatepkg.bin size | 3,639,735 bytes |
| updatepkg.bin SHA-256 | 4dadd55cec23bb4f02608daeee83d7c20040d741bca7725b65e378d58a2a9a77 |
| Firmware | HarmonyOS 5.0.0.232 (F003H003C00) |
| SKU | BTFT0018 |
| Embedded package date/time | 2024-11-22 12:16:14 |

The ZIP SHA-256 exactly matches the historical source hash. The ZIP date file says Sat Dec 7 15:53:39 CST 2024; it is a separate metadata field from the embedded package timestamp.

## Correct component extraction status

Components 03, 04 and 05 are block-compressed and have been decompressed using the firmware's hwcompress10@ wrapper and raw LZMA1 blocks. Components 06, 07, 09 and 0A are raw payloads. The resulting seven payload hashes match the SHA-256 digest fields in the package table.

| ID | Extracted size | SHA-256 | Status |
|---:|---:|---|---|
| 03 | 916,288 | 3d3fc4277f50de92d7c9945e583cd06d7d1fe3efb502cde02c72b52bc5b1a3b7 | verified |
| 04 | 1,266,272 | e61b97ac9da242ad060c7aad3e1f08c5202e0e68b46d44f81069b048bdc116c6 | verified |
| 05 | 1,307,384 | 7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9 | verified |
| 06 | 353,175 | 076ac121e22c5911bc213c9d80e81371d40cffd45705165eae6c67e470eb27af | verified |
| 07 | 778,240 | fded9550641fbdc427458d145be31d850c9e62e013ff995ab3fdea77c26cab77 | verified |
| 09 | 56,552 | 60e924447ce68a21fc3fbc74927fe1bdd4e03eb98bd788682427d8bdb8091fe3 | verified |
| 0A | 252,800 | f27e321dd3f8348d50f15ba78e350bb4e17434dd9da02457dbfa7fe11f4f6bbc | verified |

Component 01 remains unextracted. The initial direct-slice hash mismatches were not evidence of a corrupt package: the package's component payloads are wrapped/compressed and must be decoded before digest comparison.

## hwcompress10@ wrapper

Observed on components 03, 04 and 05:

- Magic string: hwcompress10@
- Codec: raw LZMA1 blocks.
- LZMA properties byte: 0x5D (lc=3, lp=0, pb=2).
- Dictionary size: 0x2000.
- Block framing: 4-byte big-endian compressed-block length before each compressed block.
- Nominal output block size: 65,536 bytes.
- The final block emits the remaining declared output length.
- A 514-byte trailing area is not part of the decompressed executable payload.

For component 05, the extracted payload is exactly 1,307,384 bytes and its SHA-256 matches the component-table digest. Do not confuse the package-table stored/container length with the decompressed payload length.

## Component 8 descriptor and metadata

The descriptor at file offset 0x234 has component ID 8, field16 0x0046, and model string MXD2670x04. Its remaining fields are not fully interpreted.

## Loader strings

The package loader contains a block-aware decompression and verification string cluster, including hwcompress, component full-decompress handlers, block-size checks, compressed-length parsing, checksum validation, output-size limits, and a DisplayHeader structure with blockSize, backupBlockNum, newBinSize and oldBinSize.

These strings are consistent with the recovered block framing and LZMA parameters. The LZMAPARA reference alone was not used as proof of the codec; raw LZMA1 decoding and package-table hash matches establish it.

## Reproduction and tooling boundary

tools/inspect_updatepkg.py is a metadata inspector only. It reports raw package records and candidate offsets; it is not the component extractor and its initial flat-slice hypothesis must not be used to extract components.

The authoritative extraction result is the component manifest above. A dedicated block-LZMA extractor with hash-verification tests should be added before treating extraction as fully reproducible by a new checkout.

## Next work

1. Add a standalone block-LZMA extraction tool with deterministic package-table parsing.
2. Add regression tests for all seven component hashes and sizes.
3. Extract component 01 and compare its hash.
4. Continue component-07 LittleFS reconstruction and component-05 head-tracking call-graph analysis.
