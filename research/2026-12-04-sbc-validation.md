# SBC frame validation — 2026-12-04

## Observed signature

The repeated four-byte sequence is:

~~~text
9C F1 11 CB
~~~

- 0x9C: SBC sync word.
- 0xF1: 48 kHz, 16 blocks, mono, loudness allocation, 8 subbands.
- 0x11: bitpool 17.
- 0xCB: SBC CRC-8.

## Frame length

For 8 subbands, mono and 16 blocks:

~~~text
frame length = 4 + (4 × subbands × channels / 8)
                 + ceil(blocks × channels × bitpool / 8)
             = 4 + 4 + ceil(16 × 1 × 17 / 8)
             = 42 bytes
~~~

This matches the observed 42-byte spacing inside contiguous runs.

## CRC validation

For the observed mono/8-subband header, the CRC-8 uses polynomial 0x1D, initial value 0x0F, MSB-first. The input is the header fields after sync and before CRC, followed by four scale-factor bytes. For the first observed frame the scale-factor bytes are 00 00 00 00; calculated CRC is 0xCB, matching the stored byte.

## Strict scan results

The CRC-validated scan of the exact header found:

| Component | Valid candidates | Contiguous runs | Largest run |
|---|---:|---:|---:|
| 05 | 227 | 5 | 103 frames |
| 07 | 1,474 | 112 | 98 frames |

## Dynamic decode samples

FFmpeg was run against the largest physically contiguous candidate run from each component:

- Component 05: 103 frames, FFmpeg exit code 0, WAV output 26,446 bytes.
- Component 07: 98 frames, FFmpeg exit code 0, WAV output 25,166 bytes.

This validates that those sample runs are decodable SBC audio. It does not reconstruct complete logical files or prove that every matching header candidate belongs to an audio file.

## Resource interpretation and limitations

Component 07 is LittleFS v2.0, 4096-byte blocks, 190 blocks. It contains prompt-resource path strings including path_to_connected.sbc and path_to_disconnected.sbc. Component 05 also contains SBC resource-path strings.

Do not concatenate all physical matches in flash order and call the result a file. Reconstruct LittleFS metadata and CTZ chains first, then decode each logical file independently.

The repeated bytes 0xCB11F19C when viewed as a little-endian word are the SBC header bytes 9C F1 11 CB. They are not evidence of encryption or neural-network weights.
