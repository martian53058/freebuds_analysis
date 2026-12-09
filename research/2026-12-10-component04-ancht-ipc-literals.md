# Component04 ANCHT DSP and audio IPC literal references (2026-12-10)

Direct current GitHub input: firmware/components/component_04.bin. Installed actual Capstone 6.0.0a11 (separate from ARM Capstone 5), whose Xtensa backend supports generic instructions but not the complete custom H_3Z_ides LX7 extension. No re-extraction, source identity check or inventory matching.

## DSP-ANCHT-001
CONFIRMED_STATIC: string module_ancht at payload offset 0x6FE3C in HIF record 68, with candidate mapped runtime 0xE80F73AC (record base 0xE80EE790, stored offset 0x67220). A little-endian word at payload offset 0x34190 equals 0xE80F73AC. Record 67 candidate runtime for the word is 0xE80BB700. Nearby word at 0x3418C = 0xE80F7370 points at GUID string 99409940-0650-11e4-8ca3-0002a5d5c51b. Candidate neighboring routine begins at 0x34194 (0xE80BB704) with entry a1,0x20; tests a2 and a3 against zero. Generic Xtensa decode starting at 0x341C6 yields contiguous:
- 0xE80BB736: 21 F2 FF, l32r a2, . 0xE80BB700
- 0xE80BB739: 91 F0 FF, l32r a9, . 0xE80BB6FC
- 0xE80BB73C: 99 43, s32i.n a9,a3,0x10
Thus the name/GUID are referenced by code, with a candidate GUID pointer store at object field +0x10. The function's precise role and register data flow across unknown custom opcodes are INFERRED, not confirmed. Other isolated L32R hits in the JSON may be false positives from scanning non-instruction boundaries.

## DSP-IPC-002
CONFIRMED_STATIC: exact IPC strings and literal offsets:
| name | string payload offset | literal payload offset |
|---|---|---|
| ipc_base_send_message_fifo | 0x6C1F0 | 0x7684 |
| ipc_base_send_message_sync | 0x6C210 | 0x7668 |
| ipc_base_register_handler | 0x6C230 | 0x98E0 |
| ipc_base_send_message_async | 0x6C300 | 0x9B88 |
| audio_fx_ipc_send_fifo | 0x70070 | 0x3EA4C |
| audio_fx_ipc_send_fifo_without_free | 0x700C0 | 0x3EAC0 |

No proof yet connecting those IPC names to ARM set_ht_dl, pose emission, a DSP message opcode, mailbox address or an actual DSP execution. The module may be an audio effect rather than the source of IMU orientation. Avoid inferring the latter. Next trace the ANCHT object function table and audio effect IPC message registration with a custom-core-aware disassembler; actual device experiments must later confirm runtime behavior.

## Reproduction and dynamic checks
Install separate Python environment: pip install -r tools/requirements-xtensa.txt.
Run: python tools/inspect_dsp_ancht.py firmware/components/component_04.bin --out analysis/component04/ancht-ipc-literals.json
Run: python tools/test_dsp_ancht.py
Local Windows Python 3.10.11, Capstone 6.0.0a11: 2/2 dynamic tests passed (actual disassembly/literal map and truncated format). No hardware test.
