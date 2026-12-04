# Research checkpoint — 2026-12-04: audio_manager / ancht_set_param external command candidate

## Module registry discovery

The generic `AT^AUDIO` dispatcher uses a runtime module registry whose entries contain a module name pointer, command-table pointer and command count.

A module descriptor was found at payload offset 0x5B118:

| Field | Value |
|---|---|
| module name pointer | 0x100F275B |
| module name | `audio_manager` |
| command table pointer | 0x10123FD8 |
| command count | 0x34 (52) |

The command table begins at payload offset 0x93FD8. Its entries have the pattern [command-name pointer, reserved/type field, handler Thumb pointer].

Relevant entry at payload offset 0x93FF0:

| Field | Value |
|---|---|
| command name pointer | 0x100F277C |
| command name | `ancht_set_param` |
| handler Thumb pointer | 0x101A0BFD |
| handler instruction address | 0x101A0BFC |

Other nearby commands include `anc_start`, `anc_stop`, `anc_training_start`, `anc_training_stop`, `asr_start`, `asr_stop`, `vad_start`, and voice-volume operations. This confirms that `ancht_set_param` is registered under `audio_manager`.

## Candidate external command syntax

The generic AT^AUDIO dispatcher:
- receives the parameter string after the AT command parser has identified `AT^AUDIO`;
- splits the line on CR;
- splits fields on comma;
- matches the first token against the module registry;
- matches the second token against that module's command table;
- invokes the handler with the remaining parameter data.

Therefore the statically supported command-shape candidate is:

~~~text
AT^AUDIO=audio_manager,ancht_set_param,<p1>,<p2>,<p3>\r
~~~

This is a firmware-derived syntax candidate. It has not been sent to the physical earbud, and the external ingress path (MTS UART vs another AT tunnel) is not yet proven.

## Handler behavior at 0x101A0BFC

The handler:
1. rejects missing/invalid input;
2. uses the generic split helper 0x101CE408 to extract three comma-separated fields;
3. converts each field through helper 0x101CE718;
4. converts the parsed values to byte-sized values;
5. checks the first parsed parameter is no greater than 5;
6. checks the second parsed parameter is no greater than 10;
7. places the three byte values into a 3-byte record in input order;
8. calls shared state setter 0x1019F764.

The third parameter is narrowed to an unsigned byte; the local handler does not show an explicit upper-bound check beyond that conversion. Do not claim a validated 0–255 range until the parser helper's exact semantics are resolved.

## Relation to AT^HT

The `AT^HT` handler at 0x101AAB6C also reaches shared state setter 0x1019F764 through wrapper 0x101C03C8. Its parameter is parsed as a 0/1 value, and it constructs a state record beginning with 1 on the value-1 branch; the value-0 branch uses wrapper 0x101C042C.

This provides a concrete static link between the high-level AT^HT control path and the same internal state-update routine used by `audio_manager,ancht_set_param`. It strongly suggests both commands affect a related ANCHT/audio state, but the exact semantic meaning of the three parameters and the 0/1 state remains to be proven.

## Distinguish from set_ht_dl

The separate low-level CC0401 AHA function table at payload offset 0x95930 contains `set_ht_dl` with handler 0x101BBE84. It is not part of the `audio_manager` command table.

The `cc0401_aha` module descriptor found so far exposes only `filter_dump`; therefore do not assume `set_ht_dl` is directly callable as `AT^AUDIO=cc0401_aha,set_ht_dl,...`.

## Immediate next steps

1. Inspect the other AT^AUDIO modules (especially `audio_hal` and `hifi_misc`) to find the command table owner for set_ht_dl.
2. Resolve the parser helper 0x101CE718 and confirm parameter parsing semantics.
3. Trace 0x1019F764 into ANCHT callbacks and determine exact parameter meanings.
4. Trace the MTS UART task to prove how AT^AUDIO commands enter the parser.
5. Trace orientation data output from the ANCHT state through DSP/Bluetooth to the phone.
