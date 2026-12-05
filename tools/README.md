# Local firmware analysis tools

All tools operate on hash-verified firmware layers. The repository owner has explicitly authorized storing the original firmware, extracted component payloads, filesystem images, and audio resources in this public repository. Preserve the provenance manifest and original SHA-256 values; never silently substitute transformed bytes.

## Extract and verify component payloads

~~~bash
python tools/extract_components.py /path/to/updatepkg.bin --out ./components
~~~

## Inspect the AT^AUDIO module registry

~~~bash
python tools/inspect_audio_modules.py ./components/component_05.bin --json ./audio-modules.json
~~~

The recovered BTFT0018 registry includes:
- `audio_manager` (52 commands), including `ancht_set_param`;
- `cc0401` (14 commands), including `set_ht_dl`;
- `cc0401_aha` (1 command), exposing `filter_dump` only.

## Resolve a candidate command without sending it

~~~bash
python tools/resolve_audio_command.py ./components/component_05.bin 'AT^AUDIO=cc0401,set_ht_dl,1'
python tools/resolve_audio_command.py ./components/component_05.bin 'AT^AUDIO=audio_manager,ancht_set_param,1,0,0'
~~~

This performs static table lookup only. It does not open a serial port, transmit commands, or validate the physical transport.

## Inspect task metadata and stack sizes

~~~bash
python tools/inspect_task_registry.py ./components/component_05.bin --json ./task-registry.json
~~~

The 48-entry metadata, stack-size and handle/state arrays do not store entrypoint pointers. The generic create wrapper at 0x100A0248 receives the entrypoint from its caller.

## Validate SBC resources

~~~bash
python tools/validate_sbc_resources.py ./sbc-files
~~~

Requires FFmpeg.

## Read-only AT^TSENSOR probe

~~~bash
python tools/fbpro3_uart_probe.py --port COM5 --baud 115200 --dry-run
~~~

The physical MTS UART route and electrical levels are not established. Do not connect a USB-TTL adapter based on this script alone. No AT^HT or AT^AUDIO hardware command has been tested.

## Run tests

~~~bash
python -m unittest discover -s tests -v
~~~

Firmware integration tests are skipped unless a local verified component path is provided. Never add component binaries to the repository.


## Inspect the component-04 HIF segment directory

~~~bash
python tools/inspect_hif_image.py ./components/component_04.bin --json ./component04-segments.json
~~~

The parser enumerates all 72 segment records and reports repeated offset fields. It deliberately does not extract or execute segments because the HIF offset/overlay semantics and exact Xtensa core configuration remain unresolved.


The HIF parser also extracts `.xtensa.info` metadata (core name, hardware version, config IDs and compiler version). The recovered component04 identifies `H_3Z_ides` / `LX7.0.5` / compiler 12.0.5. This does not replace the need for the matching XtensaTools configuration.


## Layer-first workflow

Before a new analysis stage, read docs/RESEARCH_HANDOFF_PROTOCOL.md and the latest manifest in docs/artifacts/. Use the uploaded component/layer directly. Do not rerun archive extraction unless the manifest reports a missing artifact, a hash mismatch, or an extraction defect. Derived disassembly and xref outputs should be committed as a separate immutable analysis layer.
