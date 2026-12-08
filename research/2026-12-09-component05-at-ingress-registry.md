# Component 05 AT ingress: manufacture_task, shared registry and selector AA/AB/AC

Date: 2026-12-09. Source `firmware/components/component_05.bin` pinned at `5a342a10b313fb080afc4f2be3859ade841fe54d`, SHA-256 `7ef3570687d44f8e756c4f79888a9cdc250a44b4482fb0d934d501c9739005b9`. Previous checkpoint CI run 48117457735 succeeded. Findings CONFIRMED_STATIC for instruction/data relationships; physical transport and feature semantics UNKNOWN. Analysis performed in-session against the existing uploaded bytes by targeted little-endian literal scans and Thumb instruction/branch decoding. Raw byte anchors in analysis/component05/at-ingress-registry.json.

## Actual AT parser and registry

Registry storage RAM 0x20006144 and count 0x200062C4 are populated by source 0x1009EE78 (veneer 0x101CEB20). The 12-byte group record is [command-row table pointer, row count, group-name pointer], not [name,count,table]. Initializer 0x101AB458 loads group 0x100F6B18 and calls registration at 0x101AB470. Table 0x101250E8 contains 15 rows and group name AUDIO_AT_CMDS at 0x100F39B2. Row 0x10125130 is [0x100F3A0D,2,0x101AAB6D], naming AT^HT. SENSOR_CMD group 0x100F6A70 contains [0x100F8B94,1,0x100F05D0]; row 0x100F8B94 is [0x100F05DB,1,0x10188C4D], naming AT^TSENSOR. SENSOR_CMD initializer starts at 0x1018A7E8; actual registration BL is 0x1018A800. These correct imprecise details in the prior checkpoint.

Second occurrences of both RAM literals at source 0x1009F584/588 are loaded at 0x1009F426/428 in parser source 0x1009F274. At 0x1009F3DC..0x1009F3F0 it scans a command prefix until '=' (0x3D) or CR (0x0D), with a 32-byte limit. Registry loops at 0x1009F426..0x1009F46C read group count, iterate groups by 12, compare per-group row count and walk command rows by 12, calling comparison routine 0x100BBCF0 with name and prefix. Matched row type loaded at 0x1009F46C; gating branches follow. At 0x1009F506..0x1009F50E it computes argument pointer from buffer and prefix length+1, loads row+8 and BLX r3. Thus the shared registry is directly connected to command dispatch, including AT^HT subject to state gates. The prefix grammar supports candidate internal strings AT^HT=0 or AT^HT=1 followed by CR; neither semantics nor hardware operation proven.

## Queue task 9 and selector symmetry

The one direct BL to parser 0x1009F274 found by halfword scan is at 0x1009F61E, in manufacture_task entry 0x1009F5CC (task 9 confirmed in previous callsite artifact). Loop calls receive API 0x100A033C with r0=9 at 0x1009F5EA, reads queue tag byte at sp+0, accepts 0xAA/AB/AC, stores tag in RAM 0x2000112C and invokes parser r0=record pointer from sp+0x24, r1=uint16 length from sp+0x28. Same selector used by previously confirmed response sink. No claim of concurrency-safe response pairing.

Source 0x1009F67C allocates/copies incoming data, builds a record (tag byte, pointer, uint16 length) and calls queue-send API 0x100A0368 with index 9 at 0x1009F6D4. Veneer 0x101CEB60 points to 0x8B1B5, inverse-copy -> 0x1009F67C. Raw halfword branch scan found three producer tails: 0x10094B58 (direct, AA), 0x1015A4F6 (veneer, AB), 0x1015B9A8 (veneer, AC). Indirect calls/computed pointers are not excluded.

## AA: commu_task to AT parser

At 0x100956E0 commu initialization registers response selector AA with pointer 0x80EE5 at 0x100956E6. Separately BL at 0x100956F0 calls commu-registration source 0x10094F58 with r0=0, r1=0x80665, r2=0x39. Stored layout is [dispatch tag, callback, context], table RAM 0x20005528/count 0x20005750. Copied callback 0x80665 resolves to source 0x10094B2C. commu_task matches data first byte to stored tag at 0x1009558E..0x10095594, then indirect BLX at 0x100955DC with context, data pointer, length. Callback source 0x10094B2C copies six input bytes into header RAM 0x20005520, forwards pointer+6, length-6 (uint16), tag AA to 0x1009F67C at 0x10094B58. This is a static internal type-zero packet-to-AT path, not a verified on-air header or physical UART protocol.

AB branch 0x1015A4E4 forms length from record bytes +0xA/+0xB, subtracts offset and passes data pointer+offset to queue veneer with tag AB. AC branch 0x1015B99A..0x1015B9A8 passes tag AC, length-7 and data+7. Upstream physical protocols and conditions unresolved.

## Validation and next gates

Host tool tools/inspect_internal_at_frame.py is a conservative offline fixture reader for type-zero internal AA packets, not a physical transport encoder. It rejects malformed/short fixtures and does not send commands; guards do not replicate every firmware state gate. Tests validate raw anchors, good fixtures and invalid input. Continue upstream AB/AC and commu front-end; trace task37 envelope tags 8/B and real publication; stage verified components 03/04 first. Hardware acceptance still requires actual protocol capture, command semantics, connection and live orientation stream.
