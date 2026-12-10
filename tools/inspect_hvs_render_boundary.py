#!/usr/bin/env python3
"""Read-only inventory of audio module names and codec markers for route A.
No control generation, transport, or claims about live execution.
"""
import argparse
import json
import struct
from pathlib import Path
from tools.inspect_audio_modules import parse_module_descriptors

DSP_NAMES = ("module_histen_tws", "module_histen_mini",
             "module_histen_mini_command", "module_ancht",
             "audio_binaural_sync", "sink_binaural_sync")
ARM_NAMES = ("audio_fx_ancht_cs", "audio_fx_ancht_scene_rec",
             "audio_fx_ancht_hal", "audio_fx_histen")
DSP_MARKERS = ("Histen Mini Version", "L2HC3.0",
               "l2hc_hybrid_v3/lossless/decoder/audio_decoder.c",
               "l2hc_hybrid_v3/hybrid/decoder/audio_hybrid_dec_api.c")
ARM_MARKERS = ("spatial=%d", "begin_play_binaural_ts_diff", "l2hc_dec",
               "A2DP:L2HC", "A2DP:L2HC_V3")

def offsets(data, needle):
    hits, start = [], 0
    while True:
        pos = data.find(needle, start)
        if pos < 0:
            return hits
        hits.append(pos)
        start = pos + len(needle)

def marker_inventory(data, names):
    return {n: [hex(p) for p in offsets(data, n.encode("ascii"))] for n in names}

def mapped_name_refs(data, directory, names):
    # Use the already recovered segment directory; candidate stored region 68.
    seg = next(r for r in directory["segments"] if r["id"] == 68)
    start = int(seg["offset_field"], 16)
    base = int(seg["load_address_candidate"], 16)
    size = int(seg["size_candidate"], 16)
    result = {}
    for name in names:
        rows = []
        for pos in offsets(data, name.encode("ascii") + b"\0"):
            if not start <= pos < start + size:
                continue
            addr = base + pos - start
            rows.append({"payload_offset": hex(pos),
                         "mapped_address_candidate": hex(addr),
                         "literal_payload_offsets": [hex(p) for p in offsets(data, struct.pack("<I", addr))]})
        result[name] = rows
    return result

def analyze(arm, dsp, directory):
    modules = {m["name"]: {"descriptor_payload_offset": m["descriptor_payload_offset"],
                          "entry_count": m["command_count"]}
               for m in parse_module_descriptors(arm) if m["name"] in ARM_NAMES}
    # Independent semantic clues, not a command interface or a renderer map.
    tags = {
        "anc_parameter": b"set_anc_param\0", "wind_microphone": b"set_wind_mic\0",
        "anc_control": b"anc_cs_msg_ctrl\0"
    }
    return {
        "scope": "read-only lexical and descriptor evidence; no runtime or audio pipeline proof",
        "arm_module_descriptors": modules,
        "arm_anc_context": {k: [hex(p) for p in offsets(arm, v)] for k, v in tags.items()},
        "arm_marker_payload_offsets": marker_inventory(arm, ARM_MARKERS),
        "dsp_marker_payload_offsets": marker_inventory(dsp, DSP_MARKERS),
        "dsp_named_literal_candidates": mapped_name_refs(dsp, directory, DSP_NAMES),
        "limitations": ["Histen and L2HC presence does not establish spatial renderer placement or activation",
                        "candidate literal references are not established call sites",
                        "binaural synchronization is not evidence of HRTF rendering",
                        "absence of a marker does not prove absence of code"]
    }

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("component05", type=Path)
    p.add_argument("component04", type=Path)
    p.add_argument("directory", type=Path)
    p.add_argument("--out", type=Path, required=True)
    args = p.parse_args()
    result = analyze(args.component05.read_bytes(), args.component04.read_bytes(),
                     json.loads(args.directory.read_text()))
    args.out.write_text(json.dumps(result, indent=2) + "\n")
if __name__ == "__main__":
    main()
