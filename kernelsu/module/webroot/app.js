'use strict';
const byId = id => document.getElementById(id);
const command = '/data/adb/modules/freebuds_hvs_headtracker/bin/web-ctl';
let counter = 0;
function run(args, timeoutMs = 55000) {
  return new Promise((resolve,reject)=>{
    if (typeof window.ksu?.exec !== 'function') return reject(new Error('请从 KernelSU Manager 打开模块 WebUI'));
    const callback = '__hvsWeb'+Date.now()+'_'+(++counter);
    let timer;
    const clear = () => { clearTimeout(timer); delete window[callback]; };
    window[callback]=(code,out,err)=>{clear();resolve((code ? '退出码 '+code+'\n' : '') + (out || err || '完成'));};
    timer=setTimeout(()=>{clear();reject(new Error('等待响应超时，请刷新系统状态'));},timeoutMs);
    try { window.ksu.exec(command+' '+args,'{}',callback); }
    catch(e){clear();reject(e);}
  });
}
function show(s){byId('out').textContent=s;}
function handle(a){ show('正在检查…'); run(a).then(show,e=>show(e.message));}
for(const id of ['status','probe','identify','route','stop']) byId(id).onclick=()=>handle(id);
byId('reconnect').onclick=()=>{
  if(window.confirm('将正常断开并重新连接 FreeBuds Pro 3，可能短暂中断音频。用于 HVS 无姿态或启动超时后的恢复。继续？')) handle('reconnect');
};
byId('enable').onclick=()=>{
  if(window.confirm('仅当系统已将虚拟头追踪器关联到当前 FreeBuds 音频路由时，才会调用 Spatializer.setHeadTrackerEnabled(true)。继续？')) handle('enable');
};
byId('capture').onclick=()=>{if(window.confirm('启动一次 30 秒 HVS 采样，不向 Android 写入姿态。确认？'))handle('capture');};
byId('listen').onclick=()=>{
  byId('listen').disabled=true;
  show('正在启动头部追踪…可点「刷新系统状态」查看，或随时停止。');
  run('listen',325000).then(show,e=>show(e.message)).finally(()=>{byId('listen').disabled=false;});
};
byId('start').onclick=()=>{
  const axes=byId('axes').value.trim().split(',').map(x=>x.trim());
  const dir=byId('dir').value;
  if(axes.length!==3||axes.some(x=>!(/^-?[123]$/).test(x))||new Set(axes.map(Math.abs)).size!==3||!['direct','inverse'].includes(dir)){
    return show('请填写互不重复的实测三轴，并选择四元数方向。');
  }
  if(window.confirm('只对当前连接的 FreeBuds Pro 3 启动一次 HVS 试验，最长 30 秒。确认？')) handle('start '+axes.join(' ')+' '+dir);
};
handle('status');
