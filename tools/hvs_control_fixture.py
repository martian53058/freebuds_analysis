"""Offline internal 0x2B/0x58 control candidate and gated predictor model.

No transport or device writes. Values 0/1 and ack tag2 are static candidates;
session checks and actual external wire formats require hardware evidence.
"""
import argparse
import json
from pathlib import Path
from simulate_hvs_stream import run as predict_stream

def request_fixture(enabled):
    if type(enabled) is not bool:raise ValueError("enabled must be a boolean")
    return bytes((0x2b,0x58,1,1,int(enabled)))

def decode_control(body):
    if len(body)!=5 or body[:2]!=b"\x2b\x58" or body[3]!=1:
        raise ValueError("not a canonical short control fixture")
    tag,value=body[2],body[4]
    if tag==1 and value in (0,1):
        return dict(kind="request_candidate",enable=bool(value),raw_value=value)
    if tag==2 and value in (0,1,2):
        return dict(kind="response_candidate",raw_status=value,meaning="not hardware validated")
    raise ValueError("unsupported tag or value")

def simulate_session(payload):
    """Gate existing predictor model by candidate event-8 state, not a firmware emulator."""
    source=predict_stream(payload)
    changes=payload["control_events"]
    change_by_window={}
    for entry in changes:
        w=entry["window"]
        if type(w) is not int or not 0<=w<len(source["frames"]) or w in change_by_window:
            raise ValueError("invalid or duplicate control window")
        msg=bytes.fromhex(entry["body_hex"])
        d=decode_control(msg)
        if d["kind"]!="request_candidate":raise ValueError("expected request candidate")
        change_by_window[w]=(msg,d["enable"])
    enabled=False
    events=[]
    frames=[]
    for i,row in enumerate(source["frames"]):
        if i in change_by_window:
            msg,enabled=change_by_window[i]
            events.append(dict(window=i,body_hex=msg.hex(),model_enabled=enabled))
        if enabled:frames.append(row)
    return dict(model_only=True,hardware_execution=False,control_events=events,frames=frames,
                suppressed_windows=len(source["frames"])-len(frames),
                limitations=source["limitations"]+["abstract enable/disable gating only; real session state, acknowledgement and emission not modeled"])
def main():
    p=argparse.ArgumentParser(description=__doc__)
    modes=p.add_mutually_exclusive_group(required=True)
    modes.add_argument("--fixture",choices=("on","off"))
    modes.add_argument("--decode")
    modes.add_argument("--simulate",type=Path)
    args=p.parse_args()
    if args.fixture:
        print(request_fixture(args.fixture=="on").hex())
    elif args.decode:
        print(json.dumps(decode_control(bytes.fromhex(args.decode))))
    else:
        print(json.dumps(simulate_session(json.loads(args.simulate.read_text())),allow_nan=False,indent=2))
if __name__=="__main__":main()
