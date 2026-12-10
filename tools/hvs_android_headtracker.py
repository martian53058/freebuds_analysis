"""Offline conversion of calibrated Pro3 WXYZ into Android head tracker input report.

No hardware I/O, sensor registration, Bluetooth commands, or guessed axis defaults.
Time must be source-sample time (not packet-burst receive time).
"""
from math import acos, atan2, isfinite, pi, sqrt
import struct

def normalize(q):
    if len(q)!=4 or any(not isfinite(x) for x in q):raise ValueError("finite WXYZ required")
    n=sqrt(sum(x*x for x in q))
    if not .90<=n<=1.10:raise ValueError("unexpected quaternion norm")
    return tuple(x/n for x in q)

def conj(q):
    w,x,y,z=q
    return (w,-x,-y,-z)

def mul(a,b):
    w,x,y,z=a
    s,i,j,k=b
    return (w*s-x*i-y*j-z*k,w*i+x*s+y*k-z*j,w*j-x*k+y*s+z*i,w*k+x*j-y*i+z*s)

def rotvec(q):
    # Shortest angle; quaternion sign has no physical meaning.
    if q[0]<0:q=tuple(-x for x in q)
    w,*v=q; n=sqrt(sum(x*x for x in v))
    if n<1e-12:return (0.,0.,0.)
    return tuple(x*2*atan2(n,w)/n for x in v)

def axis_transform(v, mapping):
    # Signed permutation, components encoded as ±1, ±2, ±3. Axial vectors
    # acquire det(M) under a reflection (M R M^-1).
    if len(mapping)!=3 or sorted(map(abs,mapping))!=[1,2,3]:raise ValueError("signed axis permutation required")
    p=[abs(i)-1 for i in mapping]
    inversions=sum(p[i]>p[j] for i in range(3) for j in range(i+1,3))
    sign=(-1)**(inversions+sum(i<0 for i in mapping))
    return tuple(sign*(1 if j>0 else -1)*v[abs(j)-1] for j in mapping)

def report_payload(rotation,velocity,reset_counter):
    """AOSP example descriptor payload: 3 signed int16 @ ±π, 3 @ ±32, uint8 reset.
    Excludes any HID report-ID prefix. This is not a device driver."""
    if len(rotation)!=3 or len(velocity)!=3:raise ValueError("three axes")
    if not 0<=reset_counter<=255:raise ValueError("8-bit counter")
    if any(not isfinite(x) for x in (*rotation,*velocity)):raise ValueError("nonfinite")
    if sqrt(sum(x*x for x in rotation))>pi+1e-8:raise ValueError("rotation magnitude exceeds pi")
    def scaled(v,bound):
        if abs(v)>bound+1e-8:raise ValueError("out-of-range physical value")
        return round(max(-1,min(1,v/bound))*32767)
    return struct.pack("<6hB",*[scaled(x,pi) for x in rotation],*[scaled(x,32) for x in velocity],reset_counter)

class Converter:
    """Explicit coordinate calibration and quaternion direction required.
    Input orientation is relative to the firmware's reference frame.
    Output zero reference is the initial or explicitly recentered head pose.
    """
    def __init__(self,*,axis_mapping,firmware_direction):
        axis_transform((0,0,0),axis_mapping)
        if firmware_direction not in ("reference_to_head","head_to_reference"):raise ValueError("direction required")
        self.mapping=tuple(axis_mapping);self.direction=firmware_direction
        self.reference=None;self.previous=None;self.previous_time=None;self.reset_counter=0
    def recenter(self):
        self.reference=self.previous=self.previous_time=None
        self.reset_counter=(self.reset_counter+1)&255
    def update(self,wxyz,t_seconds):
        if not isfinite(t_seconds):raise ValueError("finite source timestamp required")
        if self.previous_time is not None and t_seconds<=self.previous_time:raise ValueError("non-increasing sample time")
        q=normalize(wxyz)
        if self.direction=="head_to_reference":q=conj(q)
        if self.reference is None:self.reference=q
        rotation=axis_transform(rotvec(mul(q,conj(self.reference))),self.mapping)
        velocity=None
        if self.previous is not None:
            dt=t_seconds-self.previous_time
            delta=rotvec(mul(q,conj(self.previous)))
            # ref->head mapping changes opposite to active physical head motion.
            velocity=axis_transform(tuple(-x/dt for x in delta),self.mapping)
        # First sample has no measured angular velocity; no fake zero report.
        payload=None if velocity is None else report_payload(rotation,velocity,self.reset_counter)
        self.previous=q;self.previous_time=t_seconds
        return {"rotation_rad":rotation,"velocity_rad_s":velocity,"reset_counter":self.reset_counter,"payload":payload}
