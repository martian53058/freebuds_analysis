# AT^AUDIO and head-tracking command candidates

## Dispatcher

Component 05 registers `AT^AUDIO` under `AUDIO_AT_CMDS`:
- command-table entry payload offset: 0x95124;
- command string pointer: 0x100F3A04;
- handler Thumb pointer: 0x101AB455;
- dispatcher instruction address: 0x101AB168.

The dispatcher copies the input, splits on CR (delimiter byte 0x0D), then splits comma-separated fields. It matches a module name in the runtime module registry, matches a subcommand in that module's command table, and invokes the handler pointer.

Static-analysis-derived command shape:

~~~text
AT^AUDIO=<module>,<subcommand>,<parameters>\r
~~~

No command has been sent to the physical earbud. The MTS UART ingress and other possible AT tunnels remain unverified.

## Confirmed module registrations

| Module | Descriptor offset | Command table | Count | Relevant commands |
|---|---:|---:|---:|---|
| audio_manager | 0x5B118 | 0x10123FD8 | 52 | ancht_set_param, anc_start, anc_stop |
| audio_hal | 0x5B12C | 0x101242D8 | 7 | volume and EQ controls |
| hifi_misc | 0x5B140 | 0x10125020 | 6 | status, power, I2S delay |
| audio_drv | 0x5B9F8 | 0x10125728 | 5 | power, GPIO, codec |
| audio_fx_ancht_cs | 0x5B360 | 0x10125510 | 5 | anc_cs_msg_ctrl, set_algo_sw_mask, set_ahd |
| audio_fx_ancht_scene_rec | 0x5B384 | 0x1012554C | 1 | get_info |
| audio_fx_ancht_hal | 0x5BF70 | 0x10125798 | 11 | set_anc_param, get_anc_param, pipe/filter controls |
| cc0401 | 0x5BFA8 | 0x10125904 | 14 | read/write, route gain, set_ht_dl |
| cc0401_aha | 0x5BFC4 | 0x10128FF0 | 1 | filter_dump |

The cc0401 and cc0401_aha modules are distinct. The latter exposes only filter_dump in the recovered module registry.

## Candidate 1: HT downlink gate (registered under cc0401)

The full module registry confirms that `cc0401` is a registered module with 14 commands and its table contains `set_ht_dl`. The separate `cc0401_aha` module exposes only `filter_dump`; do not confuse the two.

Candidate invocation:

~~~text
AT^AUDIO=cc0401,set_ht_dl,1\\r
AT^AUDIO=cc0401,set_ht_dl,0\\r
~~~



The `cc0401` command table contains:
- `set_ht_dl` at command entry payload offset 0x959A0;
- handler Thumb pointer 0x101BBE85;
- handler instruction address 0x101BBE84.

The handler accepts 0/1, stores the input to global address 0x002A4EB8, and calls a bitfield helper to update mask 0x8000 at register address 0x5837B380 (computed from base parameter 0x2380 plus literal offset 0x58379000). Input 1 clears the bit; input 0 sets it. The function name strongly suggests an HT downlink control. Its registration under cc0401 is confirmed; whether the bit gates pose-data transport, an audio routing gate, or a DSP control is not yet proven.

Candidate invocations:

~~~text
AT^AUDIO=cc0401,set_ht_dl,1\r
AT^AUDIO=cc0401,set_ht_dl,0\r
~~~

These are statically derived from the registered module table and handler, not hardware-verified. Input 1 sets the global flag and clears the register bit; input 0 clears the global flag and sets the bit. Do not assume the user-visible effect until downstream semantics are understood.

## Candidate 2: ANCHT parameter setter

The `audio_manager` module table contains:
- `ancht_set_param` at payload offset 0x93FF0;
- handler Thumb pointer 0x101A0BFD;
- instruction address 0x101A0BFC.

The handler splits and parses three comma-separated numbers. It checks p1 <= 5 and p2 <= 10, narrows p3 to a byte, and passes the resulting three-byte record to shared state setter 0x1019F764.

Candidate invocation:

~~~text
AT^AUDIO=audio_manager,ancht_set_param,<p1>,<p2>,<p3>\r
~~~

The meanings of p1/p2/p3 and the external ingress path are unresolved.

## Candidate 3: AT^HT

The `AUDIO_AT_CMDS` table also registers `AT^HT` to handler 0x101AAB6C. It parses a 0/1 value and reaches the same shared state setter through wrappers 0x101C03C8 / 0x101C042C. It may be a higher-level ANCHT feature switch, but exact 0/1 semantics and persistence remain unresolved.

## Distinctions

- `AT^TSENSOR` reads raw sensor vectors; it does not prove head tracking is active.
- `AT^HT` appears to modify high-level ANCHT state.
- `AT^AUDIO=audio_manager,ancht_set_param,...` configures a three-byte ANCHT parameter record.
- `AT^AUDIO=cc0401,set_ht_dl,...` reaches a low-level HT downlink gate in the CC0401 module.
- None of these commands has been validated over a physical UART or Bluetooth transport.
- The final phone-facing quaternion output packet and consumer remain unidentified.


## AT^HT response output path

The AT^HT handler calls external veneer 0x101CECB8. Its literal target is Thumb pointer 0x0008ACD5. Under component05's startup copy map this address resolves to component05 source routine 0x1009F19C, which wraps queue writer 0x1009F0D0 and OS queue/callback helpers. This is evidence of an internal response queue/output path, not a confirmed UART or Bluetooth transport. Do not attribute the numeric address 0x0008ACD4 to component09: that image has a separate, overlapping address space.

The MTS service loop at 0x101885C8 calls upload helper 0x10188288 and dispatches through external tables at 0x002B4210 and 0x002B3EAC. No direct call to AudioCmdProcess is found; indirect dispatch contents remain unresolved.


## 2026-12-06: corrected component-05 control-chain evidence

The source mapping base is 0x10090000. Correct offsets are AT^HT 0x11AB6C, AT^AUDIO dispatcher 0x11B168, ancht_set_param 0x110BFC, set_ht_dl 0x12BE84.

- AT^HT parser veneer 0x101CE718 loads Thumb pointer 0x0008F7DD, inverse-mapped to source stub 0x100A3CA4; the stub branches to wrapper 0x100BBFC4, which branches to parser core 0x100BBECC.
- AT^AUDIO tokenization veneer 0x101CE408 loads 0x000A79FD, inverse-mapped to source thunk 0x100BBEC4, which branches to 0x100BBE74.
- AT^AUDIO dispatcher 0x101AB168 invokes the command-entry handler indirectly via BLX r3 at 0x101AB356. A second indirect call at 0x101AB3C6 is present but not yet assigned a role.
- set_ht_dl calls store helper 0x101BEB28, whose literal is 0x002A4EB8 (correcting the old global address 0x5837B8B8). It then updates bit 15 at 0x5837B380, computed from base literal 0x58379000 plus 0x2380; input 1 clears the bit and input 0 sets it.
- AT^HT value 1 and value 0 take distinct state/lifecycle paths; whether they correspond to user-visible start/stop remains inferred until hardware validation.
