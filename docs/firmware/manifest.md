# Firmware source manifest

## Verified source identity

| Field | Value | Evidence |
|---|---|---|
| Product | HUAWEI FreeBuds Pro 3 | package target |
| SKU | BTFT0018 | version.txt |
| Firmware version | HarmonyOS 5.0.0.232 (F003H003C00) | version.txt |
| ZIP SHA-256 | d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520 | recomputed locally; matches historical manifest |
| Component 05 payload size | 1,307,384 bytes | package-table extraction |
| Component 05 SHA-256 | 7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9 | package-table match |
| Component 07 SHA-256 | fded9550641fbdc427458d145be31d850c9e62e013ff995ab3fdea77c26cab77 | package-table match |

## Extracted component inventory

| ID | Payload size | SHA-256 | Status |
|---:|---:|---|---|
| 03 | 916,288 | 3d3fc4277f50de92d7c9945e583cd06d7d1fe3efb502cde02c72b52bc5b1a3b7 | verified |
| 04 | 1,266,272 | e61b97ac9da242ad060c7aad3e1f08c5202e0e68b46d44f81069b048bdc116c6 | verified |
| 05 | 1,307,384 | 7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9 | verified |
| 06 | 353,175 | 076ac121e22c5911bc213c9d80e81371d40cffd45705165eae6c67e470eb27af | verified |
| 07 | 778,240 | fded9550641fbdc427458d145be31d850c9e62e013ff995ab3fdea77c26cab77 | verified |
| 09 | 56,552 | 60e924447ce68a21fc3fbc74927fe1bdd4e03eb98bd788682427d8bdb8091fe3 | verified |
| 0A | 252,800 | f27e321dd3f8348d50f15ba78e350bb4e17434dd9da02457dbfa7fe11f4f6bbc | verified |
| 01 | — | — | not yet extracted |

All seven listed payload hashes match the SHA-256 fields in the package component table. Component 01 remains the only unprocessed table entry.

## Compression format for 03/04/05

- Marker: `hwcompress10@`
- raw LZMA1 blocks
- properties byte `0x5D` → lc=3, lp=0, pb=2
- dictionary size: 0x2000
- 4-byte big-endian compressed-block length preceding each block
- nominal output block size: 65,536 bytes
- final block emits the remaining declared output length
- 514-byte trailing area is not part of the decompressed executable payload

## Address mapping

Component 05 ELF32 little-endian .text is mapped at 0x10090000 and has size 0x13F2F8. Component 09 vector table indicates base 0x80000. Preserve payload offsets, runtime addresses, Thumb function pointers and RAM/global addresses as separate spaces.

## Component 07 filesystem

The system `file` utility identifies component 07 as LittleFS v2.0, block size 4096, block count 190 (778,240 bytes total). Reconstruct logical files through filesystem metadata/CTZ chains; do not treat physical block order as file order.

## Distribution

The original firmware blob, extracted payloads and audio resources are kept local and are not committed to this public repository.
