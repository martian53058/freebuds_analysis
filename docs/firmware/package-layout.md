# updatepkg.bin package-layout investigation

Last checked: 2026-12-04

## Source artifact identity

| Item | Value |
|---|---|
| ZIP member | data/accessory/firmware/para_data/firmware/btft0018/updatepkg.bin |
| ZIP SHA-256 | d62797fb0a4a5c546c1b8bac149ba72c7d4c5c23bbb1ddf2f2a45903615fa520 |
| ZIP size | 3,243,813 bytes |
| updatepkg.bin size | 3,639,735 bytes |
| updatepkg.bin SHA-256 | 4dadd55cec23bb4f02608daeee83d7c20040d741bca7725b65e378d58a2a9a77 |
| version.txt | HarmonyOS 5.0.0.232 (F003H003C00) |
| type | BTFT0018 |
| subtype | generic |
| compatibleVersion | 1 |
| date file | Sat Dec 7 15:53:39 CST 2024 |
| embedded package date/time | 2024-11-22 12:16:14 |

The ZIP SHA-256 exactly matches the hash recorded in the earlier research notes. The date file and embedded package timestamp are different metadata fields; preserve both rather than treating them as a contradiction.

## Observed package header and records

The big-endian 32-bit value at file offset 0 is 0x10088. Its semantic meaning has not yet been proven. A sequential-payload hypothesis uses it as the first payload offset, but that hypothesis is not verified by the digest fields.

The standard component records below were parsed at their observed file offsets. Each record has a 16-byte header followed by a 32-byte digest field.

| Component ID | Record offset | field0 | field1 | field2 |
|---:|---:|---:|---:|---:|
| 3 | 0xE4 | 0xCA | 0x91C65 | 0xDFD42 |
| 4 | 0x114 | 0xCA | 0xCB3DB | 0x135462 |
| 5 | 0x144 | 0xCA | 0xAAE2C | 0x13F4FA |
| 6 | 0x174 | 0xAC | 0 | 0x56599 |
| 7 | 0x1A4 | 0xAC | 0 | 0xBE202 |
| 9 | 0x1D4 | 0xAC | 0 | 0xDEEA |
| 10 | 0x204 | 0xAC | 0 | 0x3DD82 |

Do not yet label field0 as a compression algorithm. Its values are observed markers only. Likewise, field1/field2 are preserved as raw fields; their use as stored/output lengths is a working hypothesis.

A separate record begins at 0xB0 (ID 5, flags 0x0180, fields 0x10000, 0xAC, 0). It has not been assigned a reliable semantic interpretation.

The descriptor at 0x234 has component ID 8, field16 0x0046, and model string MXD2670x04. The bytes following this descriptor have not yet been fully decoded.

## Candidate sequential payload map — NOT VERIFIED

If 0x10088 is treated as the first payload offset, and if field1 is used when nonzero otherwise field2, the resulting candidate ranges are:

| ID | Candidate start | Candidate end | Candidate stored length |
|---:|---:|---:|---:|
| 3 | 0x10088 | 0xA1CED | 0x91C65 |
| 4 | 0xA1CED | 0x16D0C8 | 0xCB3DB |
| 5 | 0x16D0C8 | 0x217EF4 | 0xAAE2C |
| 6 | 0x217EF4 | 0x26E48D | 0x56599 |
| 7 | 0x26E48D | 0x32C68F | 0xBE202 |
| 9 | 0x32C68F | 0x33A579 | 0xDEEA |
| 10 | 0x33A579 | 0x3782FB | 0x3DD82 |

There are 0x6BC (1,724) bytes after the final candidate range. This remainder must not be named or assigned to component 8 until the descriptor and package layout are understood.

**Critical validation result:** for every candidate range above, SHA-256 of the stored slice does not equal the corresponding 32-byte digest field. Therefore the sequential offsets are a useful working hypothesis, not confirmed component offsets. The digest may cover decompressed/transformed content, the offset hypothesis may be wrong, or the digest field may have another meaning. Resolve this before promoting any candidate extraction to confirmed.

## hwcompress10@ observations

The byte sequence hwcompress10@ occurs at these file offsets:

| Candidate component | File offset of marker | Relative offset in candidate slice | Big-endian size field after marker | Component record field2 | Difference |
|---:|---:|---:|---:|---:|---:|
| 3 | 0x10764 | 0x6DC | 0xDFB40 | 0xDFD42 | 0x202 |
| 4 | 0xA23C9 | 0x1CDC | 0x135260 | 0x135462 | 0x202 |
| 5 | 0x16D7A4 | 0x6DC | 0x13F2F8 | 0x13F4FA | 0x202 |

The marker and following size values are directly observable in the binary. Their assignment to components 3/4/5 uses the candidate sequential layout above. The same 0x202 difference across all three is a strong structural clue, but the meaning of those 514 bytes is unknown.

The historical 1,307,384-byte figure for component 05 matches the embedded size field 0x13F2F8. The package record field2 is 0x13F4FA (1,307,898). Until the HWC stream is decoded, describe 1,307,384 as an embedded output-size field, not as a verified extracted payload size.

## Decoder strings in the package loader

The package contains a decoder-related string cluster, including:

- 0xD7BA: hwcompress
- 0xD7C5: [DEC]BOOT fota index:%d, no compress.
- 0xD7ED: [DEC]BOOT fota index:%d, has compress.
- 0xD816: [DEC]Component %d full decompress upgrade begin.
- 0xD97D: [DEC]BOOT fota bin index:%d, sha256 check fail!
- 0xDE42: [DEC]wrong blockSizeIn
- 0xDE59: [DEC]wrong binaryMaxIn
- 0xDEA4: [DEC]Hwimage_Init error
- 0xDEBC: [DEC]get blocksz failed
- 0xDED4: [DEC]block size %d unmatch %d
- 0xDEF2: [DEC]get decompress size failed
- 0xDF66: [DEC]maxDecompressLen:%d blockSize:%d newBinSize:%d
- 0xDFE0: [DEC]g_compressHeader malloc failed!
- 0xE091: [DEC]compress data checksum wrong
- 0xE0B3: [DEC]read compressedDataLen failed
- 0xE0D6: [DEC]get compressedDataLen failed
- 0xE0F8: [DEC]read compressedData failed
- 0xE118: [DEC]decompress failed, ret:%d
- 0xE152: [DEC]hwDecompress image size:%d
- 0xE419: copy LZMAPARA failed
- 0xE42E: DisplayHeader magic:%s, blockSize:%u, backupBlockNum:%u, newBinSize:%u, oldBinSize:%u
- 0xE4CF: get compressed_length failed
- 0xE519: get checksum_decompress_length failed
- 0xE5D7: get blockNum failed
- 0xE5EB: get oldBlockCheckSum failed

These strings support the existence of a block-aware decompression path with block-size checks, compressed-length parsing, checksum validation, and output-size limits. They do not by themselves reveal the exact codec or block structure. The separate LZMAPARA string is not proof that the hwcompress10@ stream is LZMA.

Additional strings:
- 0xEC9A: SSB|Debug uart init succ
- 0x338B14: FSB|Debug uart init succ

The latter lies inside the candidate component-9 range only under the unverified sequential-layout hypothesis.

## Reproduction

Run:

~~~bash
python tools/inspect_updatepkg.py /path/to/update_accessory_fw.zip
~~~

The script reports raw record fields, candidate offsets, stored-slice hashes, and HWC header values. It intentionally reports digest mismatches rather than pretending the component extraction is verified.

## Next work

1. Reverse the loader's HWC header parser and block decoder.
2. Explain the repeated 0x202 delta.
3. Resolve the digest semantics and true component payload offsets.
4. Extract/decompress candidate component 05 and verify its digest.
5. Only then re-check historical task strings and function offsets against the decoded image.
