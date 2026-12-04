# Firmware source manifest

## Verified source identity

| Field | Value | Evidence |
|---|---|---|
| Product | HUAWEI FreeBuds Pro 3 | package target |
| SKU | BTFT0018 | version.txt |
| Firmware version | HarmonyOS 5.0.0.232 (F003H003C00) | version.txt |
| ZIP SHA-256 | d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520 | recomputed locally |
| updatepkg.bin SHA-256 | 4dadd55cec23bb4f02608daeee83d7c20040d741bca7725b65e378d58a2a9a77 | recomputed locally |

## Extracted component inventory

| ID | Payload size | SHA-256 | Status |
|---:|---:|---|---|
| 01 | 65,624 | 946a199607cf670b3aa872931cbc55c81e6b3f50520dae0b8d919e51d1144d51 | verified |
| 03 | 916,288 | 3d3fc4277f50de92d7c9945e583cd06d7d1fe3efb502cde02c72b52bc5b1a3b7 | verified |
| 04 | 1,266,272 | e61b97ac9da242ad060c7aad3e1f08c5202e0e68b46d44f81069b048bdc116c6 | verified |
| 05 | 1,307,384 | 7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9 | verified |
| 06 | 353,175 | 076ac121e22c5911bc213c9d80e81371d40cffd45705165eae6c67e470eb27af | verified |
| 07 | 778,240 | fded9550641fbdc427458d145be31d850c9e62e013ff995ab3fdea77c26cab77 | verified |
| 09 | 56,552 | 60e924447ce68a21fc3fbc74927fe1bdd4e03eb98bd788682427d8bdb8091fe3 | verified |
| 0A | 252,800 | f27e321dd3f8348d50f15ba78e350bb4e17434dd9da02457dbfa7fe11f4f6bbc | verified |

All eight standard component records match the package-table SHA-256 values.

## Component 05 native format and startup

Component 05 is a raw ARM Thumb image, not a native ELF. A synthetic ELF wrapper may be used for disassembly but must not be mistaken for the vendor payload format.

The startup routine pointer at payload offset 0x4 is 0x101CE131 (Thumb); the code begins at 0x101CE130. Startup copies:
- 0x10094650 → 0x00080188, length 0x52AB8;
- 0x100901E0 → 0x20001000, length 0x4470;
and clears 0x20005500..0x2000F818. These address spaces must remain distinct.

## Component 04 DSP evidence

Component 04 begins with:
- `HIF:` at offset 0;
- magic `CA FE D0 0D` at offset 8;
- version field 2 at offset 0xC;
- `B270` marker at offset 0x14.

Embedded strings include:
- `iMedia Audio 8.0 HiFi3z Histen Mini Version 2.1.3`;
- `iMedia Audio AHA CS HIFI4 3.0`;
- IPC functions such as `ipc_base_send_message_fifo`, `ipc_base_send_message_sync`, `ipc_base_register_handler`;
- numerous `Xtensa Compiler Version 12.0.5` source-build records.

This strongly indicates a separate HiFi/Xtensa audio-DSP image. A compatible Xtensa/HiFi decoder is still needed to validate its instruction set and determine whether it participates in head tracking.

## Component 07 filesystem

Component 07 is LittleFS v2.0, block size 4096, block count 190. Its root-directory/CTZ reconstruction produced 17 SBC prompt files. All 17 file hashes were reproduced and all 17 decoded successfully with FFmpeg 7.1.5. No firmware blobs or audio resources are committed.

## Distribution

The original firmware blob, extracted payloads and audio resources are kept local and are not committed to this public repository.
