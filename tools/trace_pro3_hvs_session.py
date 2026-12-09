#!/usr/bin/env python3
"""Extract HVS session/control cross-core evidence; never transmit anything."""
from __future__ import annotations
import argparse
import json
import struct
from pathlib import Path
from capstone import Cs, CS_ARCH_ARM, CS_MODE_THUMB
from capstone.arm import ARM_OP_MEM, ARM_REG_PC
from tools.inspect_component03_mapping import parse_directory, runtime_to_offset, offset_to_runtime

BASE05 = 0x10090000
WINDOWS05 = {
    "dispatch_context": (0x10160C88, 0x10160D06),
    "session_event_dispatch": (0x10156534, 0x10156560),
    "session_event_8400": (0x10155690, 0x10155720),
    "session_manager": (0x1014EC30, 0x1014EE1C),
    "active_session_getter": (0x1014EA9C, 0x1014EAF0),
    "session_selection": (0x1014F11C, 0x1014F1F8),
    "runtime_request": (0x101643D0, 0x101645F0),
    "runtime_sync": (0x101646A4, 0x101646F8),
    "restore_request": (0x10164714, 0x101647E4),
    "restore_read": (0x10164820, 0x10164834),
    "restore_sync": (0x10164838, 0x10164864),
    "restore_ipc": (0x101641DC, 0x101642A0),
    "event8_gate": (0x10163A90, 0x10163ADC),
    "runtime_gate": (0x10163AE8, 0x10163B44),
    "restore_gate": (0x10163BAC, 0x10163BE4),
    "stream_gate": (0x101640F0, 0x10164196),
    "state_writer": (0x10156298, 0x10156370),
    "gate1_writer": (0x10159640, 0x10159750),
}
WINDOWS03 = {
    "session_event_producer": (0xBE180, 0xBE1C8),
    "session_event_sender": (0xBDF74, 0xBDF90),
    "internal_event_descriptor_dispatch": (0xBD334, 0xBD3E0),
    "internal_event_frame": (0xBD29C, 0xBD328),
    "session_event_caller": (0x9CC64, 0x9CC82),
    "receiver_811d": (0xBDC24, 0xBDC58),
    "receiver_queue": (0xBD6F4, 0xBD6FA),
    "queue_handler": (0x97B02, 0x97B0C),
    "connection_record": (0xA7BE0, 0xA7C0C),
    "hvs_controller_request": (0xA8370, 0xA84B0),
    "controller_vendor_command": (0x7F128, 0x7F15C),
    "controller_enqueue": (0x90290, 0x902DC),
    "restore_receiver_8128": (0xBEFD0, 0xBEFF8),
    "restore_queue_consumer": (0x9833C, 0x983CC),
    "restore_peer_setter": (0xA44B0, 0xA450C),
    "restore_peer_getter": (0xA451C, 0xA4532),
    "restore_peer_record_update": (0xA1B5C, 0xA1BB8),
    "restore_peer_sync": (0xA2822, 0xA2844),
    "state_event_841a_producer": (0xBE914, 0xBE938),
    "state_event_caller": (0xBB96A, 0xBB9B6),

}

def extract(c03, c05, outdir=None):
    mapping = parse_directory(c03)
    md = Cs(CS_ARCH_ARM, CS_MODE_THUMB)
    md.detail = True
    def off03(a): return runtime_to_offset(mapping, a)
    def off05(a): return a - BASE05
    def read_window(data, off, a, b):
        p = off(a)
        if p is None or p < 0 or p+b-a > len(data):
            raise ValueError(f"window outside mapped data: {a:#x}")
        lines = []
        for i in md.disasm(data[p:p+b-a], a):
            extra = ""
            for op in i.operands:
                if op.type == ARM_OP_MEM and op.mem.base == ARM_REG_PC:
                    addr = ((i.address + 4) & ~3) + op.mem.disp
                    v = off(addr)
                    if v is not None and 0 <= v <= len(data)-4:
                        extra = f" ; [{addr:08x}]={struct.unpack_from('<I', data, v)[0]:08x}"
            lines.append(f"{i.address:08x} {i.bytes.hex():8} {i.mnemonic:9} {i.op_str}{extra}")
        return "\n".join(lines) + "\n"
    windows = {}
    for component, data, off, defs in (("05", c05, off05, WINDOWS05), ("03", c03, off03, WINDOWS03)):
        for name, (a,b) in defs.items():
            content = read_window(data, off, a, b)
            windows[f"component_{component}/{name}.asm"] = content
    rows = []
    for component, data, pos in (("05", c05, 0x67ED8), ("05", c05, 0x67EE0),
          ("05", c05, 0x67EE8), ("05", c05, 0x67908), ("05", c05, 0x67D18),
          ("05", c05, 0x67D20), ("03", c03, 0xDED7C), ("03", c03, 0xDEDE4),
          ("03", c03, 0xDF174), ("03", c03, 0xDF334), ("05", c05, 0x679D8)):
        cmd, ptr = struct.unpack_from("<II", data, pos)
        rows.append({"component":component,"payload_offset":hex(pos),"id":hex(cmd),
                     "thumb_pointer":hex(ptr),"address_space":"source address" if component=="05" else "runtime address"})
    p = off03(0xCDA4)
    descriptors = []
    for i in range(69):
        msg,n,t,z=struct.unpack_from("<HHBB",c03,p+i*6)
        if msg in (0x8400,0x8410,0x841a):
            descriptors.append({"id":hex(msg),"payload_offset":hex(p+i*6),
                                "length":n,"selector":t,"reserved":z})
    # TBH at runtime 0xBEE62 uses table at the next instruction boundary.
    # Recover the actual type 0xF target rather than treating the jump table as code.
    jump_base = 0xBEE66
    jump_off = off03(jump_base)
    type_f_target = jump_base + 2*struct.unpack_from("<H",c03,jump_off+2*0xF)[0]
    if outdir:
        for name,content in windows.items():
            out=outdir/name;out.parent.mkdir(parents=True,exist_ok=True);out.write_text(content,encoding="utf-8")
    return {"tables":rows,"component03_event_descriptors":descriptors,
            "component03_8128_type_f_target_runtime":hex(type_f_target),
            "disassembly_paths":list(windows),
            "scope":"static extraction only; no file identity check, no device communication"}

def model_2b58(current_state, requested, *, global_state, saved_peer, active_peer, command_peer,
               gate1, gate3, block_flag):
    """Boolean abstraction of exact conditional branches, NOT a firmware emulator.
    Assumes parser/copy success, six-byte identities, and requested 0 or 1."""
    if requested not in (0,1) or current_state not in (0,1):
        raise ValueError("model only covers binary HVS controls")
    if global_state == 2:
        return {"ack":1,"runtime_state":current_state,"event8":None}
    if saved_peer == active_peer and saved_peer != command_peer and (current_state == 1 or requested == 1):
        return {"ack":2,"runtime_state":current_state,"event8":None}
    event = requested if not block_flag and (requested == 0 or (gate1 == 1 and gate3 == 1)) else None
    return {"ack":0,"runtime_state":requested,"event8":event}

def model_restore(desired, gate1, gate3, block_flag, current):
    """Abstracts 10163BAC -> 10163AE8 -> 10163A90."""
    if desired == gate1 == gate3 == 1:
        return {"runtime_state":1,"event8":None if block_flag else 1}
    return {"runtime_state":current,"event8":None}

def model_stream(runtime_state, gate1, gate3, block_flag, role):
    """Task-38 branch at 101640F0 onward for normal pose records."""
    if gate1 != 1 or gate3 != 1:
        runtime_state = 0
    return {"runtime_state":runtime_state,
            "serialize":runtime_state == 1 and not block_flag and role == 2}

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--component03",type=Path,default=Path("firmware/components/component_03.bin"))
    p.add_argument("--component05",type=Path,default=Path("firmware/components/component_05.bin"))
    p.add_argument("--asm-dir",type=Path)
    a=p.parse_args()
    print(json.dumps(extract(a.component03.read_bytes(),a.component05.read_bytes(),a.asm_dir),indent=2))

if __name__ == "__main__":
    main()
