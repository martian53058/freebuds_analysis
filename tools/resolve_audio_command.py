#!/usr/bin/env python3
"""Resolve an AT^AUDIO command against component-05's module registry.

Static lookup only: this script never opens a serial port or sends commands.
"""
from __future__ import annotations
import argparse,json
from pathlib import Path
from inspect_audio_modules import parse_module_descriptors

def parse_at_audio(command:str)->dict:
    line=command.split("\r",1)[0].split("\n",1)[0].strip()
    prefix="AT^AUDIO="
    if not line.startswith(prefix):raise ValueError("command must begin with AT^AUDIO=")
    fields=[x.strip() for x in line[len(prefix):].split(",")]
    if len(fields)<2 or not fields[0] or not fields[1]:raise ValueError("expected module and subcommand fields")
    return {"module":fields[0],"subcommand":fields[1],"arguments":fields[2:]}

def resolve(data:bytes,command:str)->dict:
    parsed=parse_at_audio(command)
    modules={m["name"]:m for m in parse_module_descriptors(data)}
    module=modules.get(parsed["module"])
    if module is None:raise LookupError(f"unknown module: {parsed['module']}")
    entry=next((x for x in module["commands"] if x["name"]==parsed["subcommand"]),None)
    if entry is None:raise LookupError(f"module {parsed['module']} has no command {parsed['subcommand']}")
    return {**parsed,"module_descriptor_payload_offset":module["descriptor_payload_offset"],"command_entry_payload_offset":entry["entry_payload_offset"],"handler_thumb_pointer":entry["handler_thumb_pointer"],"handler_instruction_address":entry["handler_instruction_address"],"hardware_execution":False}

def main():
    ap=argparse.ArgumentParser(description=__doc__);ap.add_argument("component05",type=Path);ap.add_argument("command");a=ap.parse_args()
    print(json.dumps(resolve(a.component05.read_bytes(),a.command),indent=2));return 0
if __name__=="__main__":raise SystemExit(main())
