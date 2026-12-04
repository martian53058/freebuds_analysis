# SBC frame validation — 2026-12-04

## Observed signature

The exact repeated four-byte sequence is:

\`\`\`text
9C F1 11 CB
\`\`\`

The first byte is the SBC sync word. The second byte encodes 48 kHz, 16 blocks, mono, loudness allocation, and 8 subbands. The third byte is bitpool 17. The fourth byte is the SBC CRC-8.

## CRC check

The observed CRC matches the SBC CRC-8 calculation using polynomial \`0x1D\`, initial value \`0x0F\`, MSB-first, over:

\`\`\`text
F1 11 00 00 00 00
\`\`\`

for the first observed frame (the four scale-factor bytes are zero in that frame). The result is \`CB\`.

## Frame length

\`\`\`text
4-byte frame header
+ 4-byte scale factors (8 subbands × mono × 4 bits)
+ ceil(16 blocks × mono × bitpool 17 / 8) = 34 bytes
= 42 bytes
\`\`\`

## Scan counts

The exact signature scan found 227 candidate frame headers in component 05 and 1,474 in component 07. The frame headers recur at 42-byte intervals inside contiguous runs.

## Dynamic decode samples

- Component 05: a physically contiguous 22-frame run was extracted and decoded by FFmpeg as 48 kHz mono SBC.
- Component 07: a physically contiguous 18-frame run was extracted and decoded by FFmpeg as 48 kHz mono SBC.

The sample runs decode successfully. The entire set of frames must not be concatenated in physical flash order and treated as a single audio file: component 07 is LittleFS and the logical file block order must be reconstructed from filesystem metadata.

## Resource interpretation

Component 07 contains LittleFS prompt paths such as \`path_to_connected.sbc\`, \`path_to_disconnected.sbc\`, \`path_to_low_battery.sbc\`, \`path_to_find_phone.sbc\`, \`path_to_incoming_call_l.sbc\`, and \`path_to_incoming_call_r.sbc\`, among others.

Component 05 also contains an SBC resource-path table. The repeated frame records are therefore audio-resource data, not head-tracking weights or encrypted strings.
