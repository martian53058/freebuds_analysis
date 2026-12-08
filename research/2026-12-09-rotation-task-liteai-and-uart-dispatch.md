# Component 05: indexed rotation task, LiteAI callback chain, and UART queue dispatch

Date: 2026-12-09. Evidence: CONFIRMED_STATIC unless otherwise labeled. Input: `firmware/components/component_05.bin`, 1307384 bytes, SHA-256 `7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9`, pinned at `c30f04c217dbbe06cff7bf32911df3e5eff61e79`. The existing source layer and callsite artifacts were reused, not re-extracted. Independent in-session JavaScript byte parsing and SHA-256 checked the uploaded image and compressed image; 1,164 instruction rows in nine existing disassembly windows matched raw image bytes. Machine-readable offsets and byte anchors: [rotation-task-path.json](../analysis/component05/rotation-task-path.json).

## 1. All four target task entries resolved

| Index | Task | Create callsite (source VA) | Thumb pointer | Instruction VA |
|---:|---|---|---|---|
| 15 | sensors_data_task | 0x10187c68 | 0x101885c5 | 0x101885c4 |
| 37 | rotation_perdict_task | 0x1018a9f8 | 0x1018aba9 | 0x1018aba8 |
| 44 | mts_upload_data_task | 0x1017d14a | 0x1017cf45 | 0x1017cf44 |
| 47 | mts_uart_service_task | 0x1017d29c | 0x1017d1bd | 0x1017d1bc |

The existing task-create scan reports 12 direct and 23 veneer callsites, 35 indexed slots of 48. The four entries above have independent byte checks. Veneer 0x101CECD8 targets indexed creation wrapper 0x100A0248. The older 0x53950/0x53B4C offsets are algorithm routines, not RTOS entries.

## 2. Rotation task binds the actual LiteAI descriptor

The task-37 creator at 0x1018AA14 loads source literals 0x101CF074 and 0x101CF078, compares the addresses, dereferences the first, and writes the pointer at 0x1018AA22 into RAM 0x002B42B4 (literal pool 0x1018AA90). The word at 0x101CF074 is 0x10123D48; the descriptor name pointer 0x100F21B1 names LiteAIRotationPredict. This is a static initialization path, not a runtime observation. Callback pointers lie in the verified startup copy destination. Inverse map: source = 0x10094650 + ((pointer & ~1) - 0x80188).

| Descriptor field | Copied Thumb pointer | Source VA |
|---|---|---|
| +0x18 | 0xca619 | 0x100deae0 |
| +0x1c | 0xca5f9 | 0x100deac0 |
| +0x20 | 0xca661 | 0x100deb28 |
| +0x24 | 0xca5d5 | 0x100dea9c |
| +0x28 | 0xca5e1 | 0x100deaa8 |
| +0x2c | 0xca5dd | 0x100deaa4 |
| +0x30 | 0xca645 | 0x100deb0c |

The previous mapping into 0x1015Axxx is withdrawn; adding the image base to copied-code pointers was incorrect.

## 3. Sensor event and algorithm link

- Task 37 waits with r0=37 at 0x1018ABC6. For envelope tag 0, the event ID is byte [record+0x52]. IDs 2 and 4 take separate branches. Event 2 copies a 28-byte record, reads the timestamp candidate at record+0x48 and previous value from RAM 0x002B42C4, divides the signed element count at payload+0x10 by 3 and computes unsigned elapsed/count. Each triple of signed int16 at +0x14/+0x16/+0x18 (stride 6) is sign extended into three words. Descriptor +0x20 is called at 0x1018AD00 with r0=0, r1=three words, r2=12, r3=interval.
- Event 4 handles three 32-bit elements per group, with r0=1, r1=three words, r2=12, r3=0 at 0x1018AD9C. Neither type is assigned a physical sensor identity without additional producer evidence.
- Descriptor +0x20 at 0x100DEB28 accepts types 0 and 1. RAM selector 0x002A3E54 chooses the signed coordinate transform (-y,z,-x) when equal to 1, otherwise (y,-z,-x); arithmetic is 32-bit. It calls ingest source VA 0x100E3950 at 0x100DEB68. The ingest routine's type-0 path stores three floats and increments a count; type 1 requires prior type-0 samples and other conditions and calls filter 0x100E3F14 at 0x100E3AA8 and history helper 0x100E435C at 0x100E3AB0.
- 0x100E3B1C contains float 1000000.0 (0x49742400). After twenty accepted intervals, the function computes mean/1000000*0.5 and writes RAM 0x002A5480. INFERRED: microsecond input timing. This does not specify the final prediction horizon or clock domain.
- Conditional output path 0x1018AC94 calls descriptor +0x24, whose source 0x100DEA9C returns 1 only for argument 1. The type-2 envelope branch shown has r4=0, so do not imply it actually publishes a result. If the gate is nonzero, 0x1018ACA4 calls +0x28 at source 0x100DEAA8, which calls predictor 0x100E3B4C and tail-branches to 0x100E3D7C using buffer+16. The following checked copy call at 0x1018ACB8 specifies 16 bytes into RAM 0x002B4280. This is an instruction-level conditional branch, not proof of execution or an external stream. Type-4 branch also calls +0x2C at 0x1018AD4A. Investigate the other envelope tags (8, 0xB) and consumers of the output buffer before claiming a live publication path.

## 4. Correct queue ownership

Task 15 (0x101885C4) waits on index 15, not 47. Both table selectors 0x002B4210 and 0x002B3EAC converge at indirect dispatch 0x101886A4. Prior attribution of the second indirect call to 0x101886D8 is withdrawn. Initializer 0x1018A7E8 (actual registration BL 0x1018A800) passes source record 0x100F6A70 (name pointer 0x100F05D0, one command row at 0x100F8B94); veneer 0x101CEB20 points to copied Thumb pointer 0x8A9B1 → source 0x1009EE78. This registers 12-byte records at RAM 0x20006144, count 0x200062C4. The previous source 0x100A7F00 is withdrawn. AT^TSENSOR appears in the registered row. This does not establish the physical AT ingress.

Task 47 at 0x1017D1BC waits on index 47 (call 0x1017D1E0), uses queue tags 0xBE/0xBF, record pointer at sp+0x24 and uint16 length at sp+0x28. Both paths pass payload+9 and length-9 (uint16); 0xBE selects 0x10177614. 0xBF reads byte at record+0xA and branches on 1/3/4 to 0x101771B0/0x10177300/0x10178194, respectively, with r2=2. These are internal queue handlers. Physical packet framing, routing, baud and voltage remain UNKNOWN. Task 44 waits with numeric timeout 0x2710 and dispatches tag <=8; there is no verified pose output from this task yet.

## 5. Validation and next gates

- Byte anchors include task creation instructions, descriptor words, input and conditional output call sites, UART event loop, registration record and float timing literal. Run `python tools/verify_rotation_task_path.py` on the repository layer. The verifier validates provenance and byte claims; it does not emulate firmware.
- No hardware test, external enable/disable, or Bluetooth pose packet capture occurred. Component 03 and Component 04 raw layers are still not available in the repository as of this input commit. Do not restart Component 05 analysis. Next: trace task 37 envelope tags 8/B and buffer consumers, generic command registration consumers, then stage hash-verified 03/04 before cross-component tracing. Hardware verification remains a distinct acceptance gate.
