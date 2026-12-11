
#!/usr/bin/env python3
"""Host-only watcher tests. No Android device or actual dumpsys/app_process."""
from pathlib import Path
import os, shutil, subprocess, sys, tempfile, time
script=Path(__file__).resolve().parent/'module/bin/auto-ctl'
bash=(r'C:\Program Files\Git\bin\bash.exe' if sys.platform=='win32' else shutil.which('bash'))
checks=0
def check(v,label):
    global checks
    if not v: raise AssertionError(label)
    checks+=1
def unix(p):
    q=p.as_posix()
    return '/'+q[0].lower()+q[2:] if len(q)>=2 and q[1]==':' else q
def write(p,text):
    p.write_text(text,encoding='utf8',newline='\n')
    os.chmod(p,0o755)
def text(p):
    return p.read_text(encoding='utf8') if p.exists() else ''
def wait_for(fn,seconds=5):
    until=time.monotonic()+seconds
    while time.monotonic()<until:
        if fn():return True
        time.sleep(.04)
    return False
subprocess.run([bash,'-n',script.as_posix()],check=True)
with tempfile.TemporaryDirectory(prefix='freebuds-routewake-') as tmp:
    p=Path(tmp); mocks=p/'mocks'; mocks.mkdir()
    write(mocks/'getprop','#!/bin/sh\ncase "$1" in sys.boot_completed) echo 1;; *) echo true;; esac\n')
    write(mocks/'timeout','#!/bin/sh\nshift\nexec "$@"\n')
    write(mocks/'dumpsys','''#!/bin/sh
echo probe >>"$FIX/probes"
printf '  -STRATEGY_MEDIA (id: 1)\\n'
if [ -f "$FIX/connected" ]; then
  printf '    Selected Device: {AUDIO_DEVICE_OUT_BLUETOOTH_A2DP, @:11:22:33:44:55:66}\\n'
else
  printf '    Selected Device: {AUDIO_DEVICE_OUT_SPEAKER, @:}\\n'
fi
''')
    write(mocks/'app_process','''#!/bin/sh
for token in "$@"; do direction=$token; done
echo "$direction" >>"$FIX/wake"
case "$FIX_BEHAVIOR" in
  normal) touch "$FIX/connected"; exit 0;;
  contradictory) exit 0;;
  unavailable) exit 6;;
  fast-expiry) exit 5;;
  paused)
    if [ "$direction" = leave ]; then rm -f "$FIX/connected"; exit 0; fi
    touch "$FIX/connected"; exit 0;;
  *) exit 6;;
esac
''')
    def make_fixture(tag,paused=False):
        d=p/tag; state=d/'state'; mod=d/'module'; bin=mod/'bin'
        for x in (state,bin,mod/'lib'):x.mkdir(parents=True,exist_ok=True)
        write(state/'auto-target','11:22:33:44:55:66\n')
        write(mod/'lib/web-backend.jar','fake fixture to pass classpath check\n')
        write(bin/'auto-ctl',script.read_text(encoding='utf8').replace('/data/adb/freebuds_hvs_webui',unix(state)))
        write(bin/'web-ctl','''#!/bin/sh
echo "$*" >>"$FIX/launch"
touch "$FIX/module/disable"
''')
        if paused:
            write(state/'auto-snooze','')
            write(d/'connected','')
        return d,state,bin/'auto-ctl'
    def launch(d,w,behavior):
        command='export PATH="$1:$PATH"; exec bash "$2" watch'
        return subprocess.Popen([bash,'-c',command,'fixture',unix(mocks),unix(w)],
            env=dict(os.environ,FIX=unix(d),FIX_BEHAVIOR=behavior),stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,text=True)
    d,state,w=make_fixture('normal')
    proc=launch(d,w,'normal')
    try:
        out=proc.communicate(timeout=12)[0]
        check(proc.returncode==0,'normal callback and exact route: '+out)
        check(text(d/'wake')=='enter\n','only one wake helper armed')
        check(text(d/'launch')=='auto-listen 11:22:33:44:55:66\n','launch uses the exact matched route')
        check(text(d/'probes').splitlines()==['probe']*3,'initial probe plus two before launch')
    finally:
        if proc.poll() is None:proc.kill()
    d,state,w=make_fixture('paused',paused=True)
    proc=launch(d,w,'paused')
    try:
        out=proc.communicate(timeout=12)[0]
        check(proc.returncode==0,'pause/departure/rejoin: '+out)
        check(text(d/'wake')=='leave\nenter\n','manual pause needs confirmed leave then rejoin')
        check(not (state/'auto-snooze').exists(),'only confirmed other clears snooze')
        check(text(d/'launch')=='auto-listen 11:22:33:44:55:66\n','launch after verified return')
    finally:
        if proc.poll() is None:proc.kill()
    for tag in ('contradictory','unavailable','fast-expiry'):
        d,state,w=make_fixture(tag)
        proc=launch(d,w,tag)
        try:
            check(wait_for(lambda:(d/'wake').exists()),'waiting helper starts '+tag)
            time.sleep(1.1)
            check(text(d/'wake')=='enter\n','incompatible wake hint/short expiry does not start loops '+tag)
            check(not (d/'launch').exists(),'no launch for contradictory or unavailable input '+tag)
            (state/'auto-target').unlink()
            out=proc.communicate(timeout=6)[0]
            check(proc.returncode==0,'cancel while sleeping/politely faulted '+tag+': '+out)
        finally:
            if proc.poll() is None:proc.kill()
print(f'Route wake shell: syntax and {checks} mocked session assertions passed')

