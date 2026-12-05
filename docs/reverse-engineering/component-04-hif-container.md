# Component 04 — HIF container directory and Xtensa tooling status

## Firmware identity

Component 04 is the verified BTFT0018 component payload:
- size: 1,266,272 bytes;
- SHA-256: `e61b97ac9da242ad060c7aad3e1f08c5202e0e68b46d44f81069b048bdc116c6`.

The payload begins with:
- ASCII magic `HIF:` at offset 0;
- signature bytes `CA FE D0 0D` at offset 0x08;
- marker `B270` at offset 0x14.

The 32-bit value at offset 0x78 is 0x89E60 and the segment count at offset 0x7C is 0x48 (72). A 72-entry table begins at offset 0x80. Each 16-byte record is parsed as:
`uint16 id, uint16 type, uint32 offset_field, uint32 load_address_candidate, uint32 size_candidate`.

The table ends at 0x500 exactly.

## Segment directory summary

| Type | Count | Candidate load-address span | Sum of size fields |
|---|---:|---:|---:|
| 0x0100 | 59 | 0xE8080000–0xE80858E4 | 0x56E0 |
| 0x0101 | 2 | 0xE80583E0–0xE805AA90 | 0x26B0 |
| 0x0102 | 5 | 0xE8058000–0xE807DBD0 | 0x23520 |
| 0x0000 | 2 | 0xE808F800–0xE80FE9D0 | 0x6F1D0 |
| 0x0001 | 1 | 0xE80FE9D0–0xE81113D0 | 0x12A00 |
| 0x0002 | 3 | 0xE808C000–0xE8278F28 | 0x16A250 |

The offset field repeats for several records (0x500 appears 5 times; 0x2BB0, 0x8290 and 0x89E60 each appear twice). Therefore the offset field cannot safely be treated as an independent file offset for every record. It may represent grouped source data, overlays or another loader-specific convention. No segment extraction has been attempted.

## Strings and processor evidence

The image contains:
- `iMedia Audio 8.0 HiFi3z Histen Mini Version 2.1.3`;
- `iMedia Audio AHA CS HIFI4 3.0`;
- repeated `Xtensa Compiler Version 12.0.5` build strings.

This is evidence for Xtensa-based audio DSP content, but it does not establish that every segment uses the same Xtensa core configuration. In particular, the exact relation between the HiFi3z and HIFI4 labels and the 72 segment types is unresolved.

## Tooling survey

The analysis container has LLVM 17 with ARM/Thumb and other targets, but no Xtensa target, no `xtensa-elf-objdump`, no Ghidra installation and no QEMU Xtensa emulator. DNS/network access from the container is unavailable, so the candidate toolchain could not be downloaded or built in this session.

Candidate public tooling:
- GNU binutils 2.43.1 `xtensa-elf-objdump` built with the Zephyr sdk-ng NXP RT600 HiFi4 overlay (commit `f476930f661130f14e7e03250abf1d884da5e122`). This is a candidate for the HIFI4 portion only; it is not proven compatible with the HiFi3z core.
- Community Ghidra Xtensa SLEIGH languages include HiFi1 RT700 and HiFi3 Tiger Lake configurations. Neither is proven compatible with Huawei's HiFi3z configuration.

Do not apply a generic Xtensa/HiFi4 decoder to all component04 segments and promote its output as confirmed disassembly.

## Reproducibility

A read-only parser is available:
`tools/inspect_hif_image.py`.

It validates the header and enumerates all 72 raw segment records without extracting or executing them. Synthetic and real-component tests cover the parser. The proprietary component binary remains local and is not committed to the public repository.

## Next steps

1. Recover the HIF loader/segment semantics from the firmware code or a matching public format description.
2. Identify which segment types correspond to HiFi3z, HIFI4 code, data, BSS and overlays.
3. Obtain the exact Cadence Xtensa configuration for each core before disassembly.
4. Trace DSP IPC and determine whether any DSP message contains head orientation or ANCHT state.
5. Keep the component04 DSP path separate from component05 ARM task/AT command paths until direct IPC evidence links them.


## Exact Xtensa core identity and toolchain lead

The component's `.xtensa.info` metadata gives:
- `HW_CONFIGID0=0xc3b3dbfe`;
- `HW_CONFIGID1=0x214698fe`;
- `HW_VERSION=LX7.0.5`;
- `CORE_NAME=H_3Z_ides`;
- `Xtensa Compiler Version 12.0.5`.

This narrows the DSP core to the HiFi3z-family configuration named `H_3Z_ides`, rather than a generic HiFi4 target. A public HiSilicon project, [163020233/Hwatch](https://github.com/163020233/Hwatch), uses the same core name `H_3Z_ides` in its Xtensa build configuration, but uses toolchain release `RG-2017.5-linux`. That is a useful reference for the core family, not proof that its config files are binary-compatible with this firmware's `LX7.0.5` / compiler 12.0.5 configuration.

The NXP RT600 HiFi4 binutils overlay is not an appropriate default for this H_3Z_ides image. Community Ghidra Xtensa languages found so far include HiFi3 Tiger Lake and HiFi4 RT600 variants, not this exact core/config ID. The analysis environment currently has no Xtensa disassembler and cannot reach external download servers, so a matching vendor XtensaTools/config package is still required for trustworthy DSP disassembly.
