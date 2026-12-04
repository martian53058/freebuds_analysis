# Research checkpoint — 2026-12-04: AT^AUDIO dispatcher and HT downlink table

## AT^AUDIO registration

The `AUDIO_AT_CMDS` group descriptor at payload offset 0x66B20 points to a command table beginning at 0x9519C. The `AT^AUDIO` entry is at payload offset 0x95124:
- command-name pointer 0x100F3A04 → string `AT^AUDIO` at payload offset 0x63A04;
- type field 2;
- handler Thumb pointer 0x101AB455 (instruction address 0x101AB454).

The entry at 0x101AB454 tail-branches to generic dispatcher code at 0x101AB168.

## Dispatcher behavior

The dispatcher:
1. copies/normalizes the input command string;
2. splits the input line on CR using delimiter string at source address 0x100F1EB0 (byte 0x0D);
3. splits fields on comma using delimiter string at source address 0x100F1D74 (byte 0x2C);
4. iterates a registered module list;
5. compares the first token against a module name;
6. looks up the second token in that module's command table;
7. invokes the matching function pointer with the remaining parameter data.

This strongly supports a generic command shape of:

~~~text
AT^AUDIO=<module_name>,<subcommand_name>,<parameters>\r
~~~

The exact parser behavior for escaping, empty parameters, and multiple parameter fields still needs to be checked. This syntax is inferred from static dispatch logic, not yet tested on hardware.

## cc0401_aha module registry limitation

The module descriptor at payload offset 0x5BFC4 contains:
- module name pointer 0x100F61EC → `cc0401_aha`;
- module table pointer 0x10128FF0;
- count/field value 1.

The table at 0x10128FF0 begins with one command entry:
- name pointer 0x100F61F7 → `filter_dump`;
- type 0;
- handler Thumb pointer 0x101BD1ED.

Thus the currently recovered `cc0401_aha` module descriptor exposes `filter_dump` as its single registered AT^AUDIO subcommand. It does **not** prove that `set_ht_dl` can be invoked as `AT^AUDIO=cc0401_aha,set_ht_dl,...`.

## Separate CC0401 AHA function table

A separate table at payload offset 0x95930 contains entries with the pattern [name pointer, type, handler pointer]. Relevant names:
- write_reg → handler 0x101BC30C;
- write_bin → 0x101BC4B4;
- read_bin → 0x101BC594;
- get_tx_power_on_mode → 0x101BBE44;
- set_tx_power_on_mode → 0x101BC220;
- set_sidetone_mode → 0x101BC148;
- set_route_gain → 0x101BBFEC;
- get_route_gain → 0x101BC3AC;
- set_io_drv → 0x101BBECC;
- set_ht_dl → 0x101BBE84.

The table appears in a CC0401 AHA-related region (near strings `CC0401 CMD INIT FAILED` and `cc0401_aha`). Its registration/consumer is not yet located. Treat it as a low-level driver/HAL function table, not as an externally callable AT^AUDIO table until the consumer is found.

## set_ht_dl static behavior

Handler code at 0x101BBE84 (Thumb pointer 0x101BBE85):
- rejects a null input;
- calls numeric parser/helper 0x101CE988 with a range argument of 10;
- accepts only parsed values 0 or 1 (values greater than 1 go to the error path);
- stores the parsed value through helper 0x101BEB28 to global address 0x5837B8B8;
- calls bitfield helper 0x101BA164 with:
  - base parameter 0x2380,
  - mask 0x8000,
  - value 0 when input is 1,
  - value 1 when input is 0.

The bitfield helper adds the base parameter to literal offset 0x58379000, giving target register address 0x5837B380, then updates the masked bit. This is static firmware behavior. The logical meaning of the active-low bit and whether it gates HT pose data, audio, or another downlink path is still unresolved.

## Relationship to AT^HT / ANCHT

- `AT^HT` handler 0x101AAB6C parses a single value 0/1 and routes to state helpers 0x101C03C8 / 0x101C042C.
- `ancht_set_param` handler 0x101A0BFC parses three comma-separated numeric values, validates the first two ranges, and calls shared state setter 0x1019F764.
- `AT^HT` and `ancht_set_param` both reach 0x1019F764 through their respective paths.
- The `audio_fx_ancht_cs`, `audio_fx_ancht_scene_rec`, and `audio_fx_ancht_hal` registration names remain strong evidence of an ANCHT-related audio subsystem.

No direct call edge has yet been established from AT^HT to set_ht_dl. Do not collapse the high-level ANCHT state, low-level HT downlink gate, DSP transport, and phone-facing orientation output into one function.

## Next steps

1. Find the consumer/registration path for the separate 0x95930 function table.
2. Determine whether it is called by the ANCHT HAL, a CC0401 driver service, or another module.
3. Trace AT^HT state changes through 0x1019F764 into ANCHT module callbacks.
4. Trace the MTS UART service to the common AT command parser and establish the physical command ingress.
5. Identify the actual packet carrying predicted orientation to the phone.
