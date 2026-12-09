"""Local inspection of raw RFCOMM RX capture, not HCI/btsnoop.
Recognize direct 5A envelopes; never send, upload, or infer unknown semantics.
"""
import argparse
import binascii
import collections
import json
from pathlib import Path

def analyze(data):
    """Parse valid CRC envelopes with offsets, preserve unknown bodies as counts."""
    frames=[]; skipped=bad_crc=bad_len=0; pos=0
    while pos<len(data):
        if data[pos]!=0x5a:
            pos+=1;skipped+=1;continue
        if pos+3>len(data):break
        length=int.from_bytes(data[pos+1:pos+3],"big")
        if not 3<=length<=4096:
            bad_len+=1;pos+=1;continue
        end=pos+length+5
        if end>len(data):break
        frame=data[pos:end]
        if binascii.crc_hqx(frame[:-2],0)!=int.from_bytes(frame[-2:],"big"):
            bad_crc+=1;pos+=1;continue
        group=frame[4]; command=frame[5]; body=frame[6:-2]; flag=frame[3]
        row={"offset":pos,"wire_length":len(frame),"flag":flag,"group":f"{group:02X}","command":f"{command:02X}","body_bytes":len(body)}
        if flag==0:
            fields=[]; i=0
            while i+2<=len(body):
                t,n=body[i:i+2]; i+=2
                if i+n>len(body): i=-1;break
                value=body[i:i+n];i+=n
                fields.append({"tag":t,"length":n,"value_hex":value.hex()})
            if i==len(body):
                row["tlv_fields"]=fields
                if (group,command) in ((1,8),(1,0x27)):
                    row["known_family"]="battery"
                elif (group,command)==(0x2b,0x2a):
                    row["known_family"]="ANC status"
                elif (group,command)==(0x2b,0x59):
                    row["candidate_family"]="HVS pose; semantics unverified"
                elif (group,command) in ((0x2b,0x58),(0x2b,0x5a)):
                    row["candidate_family"]="HVS control/capability; semantics unverified"
        frames.append(row);pos=end
    groups=collections.Counter(f'{f["flag"]:02X}/{f["group"]}{f["command"]}' for f in frames)
    return {"capture_bytes":len(data),"valid_crc_frames":len(frames),"crc_failures":bad_crc,"invalid_lengths":bad_len,"noise_bytes_skipped":skipped,"trailing_bytes":len(data)-pos,"opcode_counts":dict(groups),"frames":frames}
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument("capture",type=Path);args=p.parse_args()
    print(json.dumps(analyze(args.capture.read_bytes()),indent=2,ensure_ascii=False))
if __name__=="__main__": main()
