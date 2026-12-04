# Firmware source manifest

## Historical source identity

| Field | Value | Confidence |
|---|---|---|
| Product | HUAWEI FreeBuds Pro 3 | Historical project context |
| SKU | BTFT0018 | UNVERIFIED |
| Reported firmware version | 5.0.0.232 | UNVERIFIED |
| Archive | update_accessory_fw.zip | Historical note |
| Reported ZIP SHA-256 | d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520 | UNVERIFIED; recompute |
| Component-05 payload size | 1,307,384 bytes | UNVERIFIED |
| Architecture | ARM Thumb-2 | UNVERIFIED |

## Relevant component inventory

| Component | Historical role | Limitation |
|---|---|---|
| 05 | Candidate IMU/AHRS, rotation prediction and AT command handler | Revalidate package metadata and binary |
| 09 | Startup/FSB debug UART initialization | Reported index 0, 115200 baud; not proof of MTS binding |

## Reproducible extraction checklist
1. Preserve the source archive unchanged.
2. Compute SHA-256 before extraction.
3. Parse package table deterministically.
4. Record component names/indexes, package offsets, compressed/uncompressed sizes, hashes, checksums, compression and load addresses.
5. Extract each component separately and hash it.
6. Compare archive hash with historical value. If different, create a new firmware revision and revalidate offsets.

## Address mapping warning
The historical load base 0x10090000 is associated with component-05 AT command code. Verify it from package metadata and image mapping before converting offsets. Do not assume simple base-plus-offset mapping for segmented or relocated images.

## Distribution
The original firmware blob is not committed. This is a public repository; publish derived metadata and analysis only unless redistribution rights are confirmed.
