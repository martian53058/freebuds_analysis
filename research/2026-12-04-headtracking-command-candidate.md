# Research checkpoint — 2026-12-04: LittleFS recovery, startup mapping and AT^HT discovery

## Why this checkpoint exists

The user requested that every meaningful research observation, including incomplete work, be synchronized to the public GitHub repository immediately. This checkpoint preserves the current raw observations and the corrections to earlier provisional address/format interpretations.

## Local source artifacts

- Original archive: `update_accessory_fw.zip`
- ZIP SHA-256: `d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520`
- updatepkg.bin SHA-256: `4dadd55cec23bb4f02608daeee83d7c20040d741bca7725b65e378d58a2a9a77`
- All eight standard package records (01,03,04,05,06,07,09,0A) extracted and hash-matched to the package table.

## Component 07 — LittleFS

The image is 778,240 bytes, LittleFS v2.0, 4096-byte blocks, 190 blocks. The read-only root metadata/CTZ parser was rerun from the original component image. It recovered 17 root-level SBC files. All names, sizes and SHA-256 values matched the previous local extraction manifest. FFmpeg 7.1.5 decoded all 17 files successfully (17/17). This is host-side decoder validation, not earbud runtime evidence. The parser is currently scoped to the recovered root-level files; do not claim generic nested-directory support.

## Component 05 — native format correction

The vendor payload is a raw ARM Thumb image, not an ELF. The file `component_05.elf` is a synthetic ELF wrapper used only to pass raw bytes to LLVM's ARM disassembler. Raw bytes at offset 0 are `0x00000000`; the Thumb startup pointer at offset 4 is `0x101CE131`, with code beginning at `0x101CE130`. This is not enough to call it a standard Cortex-M vector table.

### Startup copy/fill literals

The startup code uses:
- code copy: source `0x10094650`, destination `0x00080188`, length `0x52AB8`;
- initialized-data copy: source `0x100901E0`, destination `0x20001000`, length `0x4470`;
- fill `0x20000000..0x20001000` with `0xDEADBEEF`;
- clear `0x20005500..0x2000F818`.

The code-copy interval ends at `0x100E7108`. The predictor and sensor functions are within that interval. Copy-derived execution addresses (not live-PC verified):
- payload `0x53950` → `0x000CF488`;
- `0x53B4C` → `0x000CF684`;
- `0x53F14` → `0x000CFA4C`;
- `0x4EAA8` → `0x000CA5E0`;
- `0x53D7C` → `0x000CF8B4`;
- `0x549F8` → `0x000D0530`.

The earlier `0x20054xxx` mapping was incorrect because it treated the BSS-clear start as the code-copy destination. The corrected mapping is now in PROJECT_STATUS and the evidence ledger.

### Initialized data and task strings

The data mapping is `0x20001000 + (payload_offset - 0x1E0)`. It maps:
- `sensors_data_task` offset `0x1D03` → RAM `0x20002B23`;
- `rotation_perdict_task` offset `0x1DF3` → RAM `0x20002C13`;
- `mts_upload_data_task` offset `0x1E5D` → RAM `0x20002C7D`;
- `mts_uart_service_task` offset `0x1E8C` → RAM `0x20002CAC`;
- `mts_uart_service` offset `0x1EA2` → RAM `0x20002CC2`.

Pointer words referencing these names exist in the initialized-data region at offsets `0x30A8`, `0x32AC`, `0x31B0`, `0x335C`, `0x3204`, `0x3394`, `0x3228`, and `0x33AC`. Adjacent values include small numeric fields and larger values such as 0x600/0x640/0x800. The tables could be task/resource descriptors, but their layout and consumer are not proven yet.

## New external-command candidate: AT^HT

The `AUDIO_AT_CMDS` group descriptor is at payload offset `0x66B20` and points to a command table at `0x9519C`.

The entry at payload offset `0x95130` contains:
- command name pointer `0x100F3A0D` → string `AT^HT` at payload offset `0x63A0D`;
- type field `2`;
- handler Thumb pointer `0x101AAB6D`, instruction address `0x101AAB6C`.

The handler's first-pass disassembly:
- checks the input pointer;
- calls parser/helper `0x101CE718`;
- branches based on return value 0 or 1;
- on the value-1 path builds bytes `[1,0,0]` and calls `0x101C03C8`;
- on the value-0 path calls `0x101C042C`;
- error and success strings point to `\r\nERROR\r\n` and `\r\nOK\r\n`.

This is a strong candidate for an external head-tracking control path because of the command name and audio command group, but the actual semantics are not yet established. Do not publish a working command syntax or test guessed arguments on hardware.

## Component 04 — DSP evidence

Raw header:
- `HIF:` at offset 0;
- `CA FE D0 0D` at offset 8;
- version field 2 at offset 0xC;
- `B270` marker at offset 0x14.

Strings include `iMedia Audio 8.0 HiFi3z Histen Mini Version 2.1.3`, `iMedia Audio AHA CS HIFI4 3.0`, IPC send/register functions, and many `Xtensa Compiler Version 12.0.5` build records. This strongly suggests a separate HiFi/Xtensa audio DSP image. Its exact ISA and role in head tracking remain unresolved. The temporary ARM ELF wrappers must not be used as proof of its architecture.

## Immediate next tasks

1. Fully trace `AT^HT` parser and state/property helpers to determine exact parameters and semantics.
2. Find the consumer of the task-name pointer tables and prove task creation.
3. Trace the predicted quaternion into the actual transport and phone consumer.
4. Recover the component-04 DSP ISA and IPC data path using an appropriate Xtensa/HiFi toolchain.
5. Build simulation only to the level supported by recovered exact math and packet formats.

## Safety and validation boundaries

No firmware was modified or flashed. No hardware command was sent. No UART wiring is recommended until physical pads, ground, voltage and MTS binding are proven. Original firmware and extracted proprietary resources remain local and are not uploaded to the public repository.
