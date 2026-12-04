# Research checkpoint — 2026-12-04: cc0401/set_ht_dl command registration confirmed

## Key discovery

A full scan of the component-05 module registry found 19 registered modules. The module `cc0401` (not `cc0401_aha`) owns the command table containing `set_ht_dl`.

Module descriptor at payload offset 0x5BFA8:
- name pointer 0x100F59A4 → `cc0401`;
- command table pointer 0x10125904;
- command count 14.

The command table begins at payload offset 0x95904 and contains:
`read`, `write`, `dump`, `read_reg`, `write_reg`, `write_bin`, `read_bin`, `get_tx_power_on_mode`, `set_tx_power_on_mode`, `set_sidetone_mode`, `set_route_gain`, `get_route_gain`, `set_io_drv`, `set_ht_dl`.

The `set_ht_dl` entry is at payload offset 0x959A0, type 0, handler Thumb pointer 0x101BBE85 (instruction address 0x101BBE84).

## Candidate external commands

The generic `AT^AUDIO` dispatcher splits CR-terminated input into comma-separated module/subcommand/argument fields and invokes the matched module command handler. Thus the command-shape candidates are:

~~~text
AT^AUDIO=cc0401,set_ht_dl,1\r
AT^AUDIO=cc0401,set_ht_dl,0\r
~~~

The handler accepts only 0 or 1, writes the input value to global address 0x5837B8B8, and updates mask 0x8000 at register address 0x5837B380. It clears the bit for input 1 and sets the bit for input 0. The function name strongly suggests HT downlink control; whether the bit gates pose-data transport or another audio route remains unresolved.

## Important distinction: cc0401_aha

A separate module descriptor at payload offset 0x5BFC4 registers `cc0401_aha`, table pointer 0x10128FF0, count 1. Its only command is `filter_dump`. Therefore `set_ht_dl` is not registered under `cc0401_aha`; earlier syntax guesses using that module name are not supported.

## Other module registry results

A local parser identified 19 module descriptors and validated command tables:
- `audio_manager`: 52 commands, including `ancht_set_param` (handler 0x101A0BFC).
- `audio_hal`: 7 commands.
- `hifi_misc`: 6 commands.
- `audio_drv`: 5 commands.
- `audio_fx_ancht_cs`: 5 commands.
- `audio_fx_ancht_scene_rec`: 1 command.
- `audio_fx_ancht_hal`: 11 commands.
- `cc0401`: 14 commands, including `set_ht_dl`.
- `cc0401_aha`: 1 command, `filter_dump`.

A read-only script `tools/inspect_audio_modules.py` and an integration test were added. Running the test against the verified local component-05 payload passed and confirmed:
- audio_manager / ancht_set_param → 0x101A0BFD;
- cc0401 / set_ht_dl → 0x101BBE85;
- cc0401_aha exposes only filter_dump.

## Remaining uncertainties

- Physical command ingress (MTS UART, Bluetooth AT tunnel, or another transport).
- Whether set_ht_dl enables an actual head-pose data downlink or only a hardware/audio route.
- Exact high-level AT^HT semantics and its relationship to set_ht_dl.
- Whether the three ANCHT parameters configure prediction, scene recognition, ANC, or another state.
- The actual quaternion output packet and phone-side consumer.
