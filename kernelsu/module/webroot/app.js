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
byId('enable').onclick=()=>{
  if(window.confirm('仅当系统已将虚拟头追踪器关联到当前 FreeBuds 音频路由时，才会调用 Spatializer.setHeadTrackerEnabled(true)。继续？')) handle('enable');
};
byId('capture').onclick=()=>{if(window.confirm('启动一次 30 秒 HVS 采样，不向 Android 写入姿态。确认？'))handle('capture');};
byId('listen').onclick=()=>{
  byId('listen').disabled=true;
  show('正在初始化。请面向希望的正前方，短暂停住头部，再正常转头。');
  run('request-listen').then(result=>{
    if(result.includes('listen_request_sent=true')) show('已请求后台启动。请保持面向正前方，直到 Android 开始追踪。可点「刷新系统状态」检查。');
    else if(result.includes('listen_request_skipped=already_active')) show('追踪会话已运行。可刷新状态、回正或停止。');
    else if(result.includes('listen_request_skipped=service_')) show('后台服务未就绪。请确认模块升级后已重启。');
    else show(result);
  },e=>show(e.message)).finally(()=>{byId('listen').disabled=false;});
};
byId('recenter').onclick=()=>{
  show('正在请求系统回正…');
  run('recenter').then(result=>{
    if (result.includes('recenter_request_sent=true')) show('已向 Android 请求回正。');
    else if (result.includes('recenter_skipped=')) show('正在实际追踪时才能回正，请先启动追踪并让耳机保持媒体输出。');
    else show(result);
  },e=>show(e.message));
};
byId('start').onclick=()=>{
  const axes=byId('axes').value.trim().split(',').map(x=>x.trim());
  const dir=byId('dir').value;
  if(axes.length!==3||axes.some(x=>!(/^-?[123]$/).test(x))||new Set(axes.map(Math.abs)).size!==3||!['direct','inverse'].includes(dir)){
    return show('请填写互不重复的实测三轴，并选择四元数方向。');
  }
  if(window.confirm('只对当前连接的 FreeBuds Pro 3 启动一次 HVS 试验，最长 30 秒。确认？')) handle('start '+axes.join(' ')+' '+dir);
};
byId('auto-on').onclick=()=>{
  if(window.confirm('只为当前已配对的 FreeBuds Pro 3 开启自动接入？不会改动 Android 的空间音频或头部跟踪开关。')) handle('auto-on');
};
byId('auto-off').onclick=()=>handle('auto-off');
handle('status');
