'use strict';
const $=id=>document.getElementById(id);
const backend='/data/adb/modules/freebuds_hvs_headtracker/bin/web-ctl';
let nonce=0,inFlight=false,changing=false,snapshot={},route={},poseProfile={};
const shortCommands=new Set(['status','route','profile','request-listen','stop','recenter','auto-on','auto-off','request-reconnect','enable','disable-tracking','probe','capture','log-status','log-on','log-off','log-clear','log-read','report','profile-reset']);
const phases={waiting_for_unlock:'等待首次解锁',waiting_for_bound_media:'等待已绑定耳机',waiting_for_existing_session:'已有会话',paused_by_user:'已暂停',retrying_real_poses:'重试姿态',waiting_before_retry:'退避重试',sensor_ready_waiting_host:'已注册，等待系统',forwarding_real_poses:'已送入系统',starting:'启动中',off:'未开启',pose_unavailable:'姿态暂不可用'};
const transportLabels={connecting:'正在连接',waiting_for_real_pose:'等待真实姿态',receiving_real_poses:'收到真实姿态',waiting_in_backoff:'暂未收到，正在重试',socket_closed_or_stopping:'连接中断 / 正在恢复',ended:'会话已结束'};
function validProfile(p){const axes=p[0].split(',');return axes.length===3&&axes.every(n=>/^-?[123]$/.test(n))&&new Set(axes.map(n=>Math.abs(Number(n)))).size===3&&/^(direct|inverse)$/.test(p[1]);}
function checked(s){if(shortCommands.has(s))return s;const m=/^(profile-save|start) (-?[123]) (-?[123]) (-?[123]) (direct|inverse)$/.exec(s);if(m&&validProfile([m.slice(2,5).join(','),m[5]]))return s;throw new Error('未授权的模块指令');}
function exec(s,ms=22000){return new Promise((resolve,reject)=>{
  if(typeof window.ksu?.exec!=='function'){reject(new Error('请在 KernelSU 管理器中打开此模块的 WebUI。'));return;}
  const id='__freebuds_'+Date.now()+'_'+(++nonce);
  const timer=setTimeout(()=>{delete window[id];reject(new Error('模块响应超时，可稍后刷新。'));},ms);
  const remove=()=>{clearTimeout(timer);delete window[id];};
  window[id]=(code,out,err)=>{remove();resolve({code:Number(code),text:String(out||err||'')});};
  try{window.ksu.exec(backend+' '+checked(s),'{}',id);}catch(e){remove();reject(e);}
});}
function parse(s){const r={};for(const line of s.split(/\r?\n/)){const m=/^([a-z_0-9]+)=(.*)$/.exec(line);if(m)r[m[1]]=m[2];}return r;}
function yes(x){return x==='true';}
function redact(s){return s.replace(/(?:[a-f0-9]{2}:){5}[a-f0-9]{2}/gi,'[蓝牙地址]').replace(/[a-f0-9]{8}(?:-[a-f0-9]{4}){3}-[a-f0-9]{12}/gi,'[设备标识]');}
function note(s,error=false){const n=$('message');n.hidden=false;n.dataset.error=String(error);n.textContent=s;}
function put(id,text){$(id).textContent=text;}
function paint(){
  const s=snapshot,r=route,matched=yes(r.settings_media_route_matches_freebuds)&&yes(r.identity_matches_route),session=yes(s.session_active),enrolled=yes(s.auto_device_enabled);
  const supported=matched&&yes(r.settings_media_route_head_tracker_supported),enabled=matched&&yes(r.route_head_tracker_enabled);
  const available=yes(r.head_tracker_available_for_active_spatializer);
  const moving=r.actual_head_tracking_mode==='1'||r.actual_head_tracking_mode==='2';
  const input=session&&s.hvs_transport==='receiving_real_poses';
  put('version',s.module_version||'KernelSU');
  put('headline',matched&&supported&&available&&enabled&&moving&&input?'正在进行原生头追':supported&&available?'耳机已就绪':session?'正在准备耳机':'等待耳机');
  put('summary',matched&&supported&&available&&enabled&&moving&&input?'使用的是真实耳机姿态和 Android 原生空间音频。':supported&&available?(input?'系统已识别。播放兼容音频时，由 Android 决定是否进行追踪。':'系统已识别，正在等待新姿态。模块不会补发旧姿态。'):'请让 FreeBuds 成为媒体输出；如果已连接，请查看姿态及系统状态。');
  put('sensor',supported?(available?'已识别 · 可用':'已识别 · 等待关联'):matched?'尚未识别':'未匹配路由');
  put('transport',session?(transportLabels[s.hvs_transport]||phases[s.auto_state]||'等候数据'):'未在运行');
  put('native',matched?(moving?(input&&available&&enabled?'动态追踪':'动态状态待确认'):'未动态处理'):'非目标路由');
  put('service',yes(s.service_ready)?(phases[s.auto_state]||'服务就绪'):'服务未就绪');
  put('target',matched?'当前媒体输出 · FreeBuds Pro 3':'未匹配 FreeBuds 媒体输出');
  put('autobadge',enrolled?'自启已绑定':'自启未绑定');
  put('compat',matched?'空间音频：'+(yes(r.spatializer_enabled)?'已开启':'未开启')+' · 系统头追：'+(enabled?'已开启':'未开启')+' · 测试格式：'+(yes(r.can_spatialize_pcm_5_1)?'支持 5.1 PCM':'未报告支持 5.1 PCM'):'只读检查 Android 当前路由与空间音频支持，不更改应用名单或音频设置。');
  for(const id of ['listen','recenter','recenter-cal','stop','auto-on','auto-off','reconnect','enable','disable-tracking','profile-save','start'])$(id).disabled=changing;
  $('listen').disabled||=!matched||session||!yes(s.service_ready);
  $('recenter').disabled||=!matched||!moving||!input||!enabled||!available;
  $('recenter-cal').disabled=$('recenter').disabled;
  $('stop').disabled||=!session&&!enrolled;
  $('auto-on').disabled||=!matched||!yes(s.service_ready);
  $('auto-off').disabled||=!enrolled;
  $('reconnect').disabled||=!enrolled||!matched||!yes(s.service_ready);
  $('enable').disabled||=!supported||enabled;
  $('disable-tracking').disabled||=!supported||!enabled;
  $('profile-save').disabled||=!matched;$('start').disabled||=session||!matched;
}
async function refresh(){
  if(document.hidden||inFlight||changing)return;
  inFlight=true;
  try{
    const [a,b]=await Promise.all([exec('status'),exec('route')]);
    snapshot=a.code?{}:parse(a.text);route=b.code?{}:parse(b.text);paint();
  }catch(e){note(e.message,true);}finally{inFlight=false;}
}
async function refreshProfile(){try{
  const p=await exec('profile');poseProfile=parse(p.text);
  if(!p.code&&validProfile([poseProfile.profile_axes||'',poseProfile.profile_direction||''])){
    $('axes').value=poseProfile.profile_axes;$('dir').value=poseProfile.profile_direction;
  }
  put('profile-state',p.code?'先选中 FreeBuds 媒体输出。':yes(poseProfile.profile_custom)?'当前耳机已有已保存配置。':'当前使用临时默认，仍需物理验证。');
}catch(e){note(e.message,true);}}
async function refreshLog(){try{const r=parse((await exec('log-status')).text);put('log-state',(yes(r.report_enabled)?'已开启留存：只保留最近一份会话报告。':'留存已关闭。')+(yes(r.report_saved)?' 有一份报告可查看。':' 尚无留存报告。'));}catch(e){note(e.message,true);}}
async function action(cmd,msg,{show=false,long=false}={}){
  if(changing)return;
  changing=true;paint();note(long?'诊断进行中，请稍等。':'已向模块提交操作…');
  try{
    const results=await exec(cmd,long?55000:22000);
    if(show)put('out',redact(results.text)||'没有报告。');
    if(results.code)note('操作没有完成。'+(show?' 请查看下方报告。':' 请确认目标耳机、会话状态和系统开关。'),true);
    else note(msg);
  }catch(e){note(e.message,true);}finally{changing=false;paint();await refresh();}
}
const actions={
 'listen':['request-listen','后台启动请求已发送。'],
 'recenter':['recenter','已请求 Android 回正，请以实际听感为准。'],
 'recenter-cal':['recenter','已请求 Android 回正，请以实际听感为准。'],
 'stop':['stop','已暂停模块追踪。可用「重试姿态连接」恢复已绑定耳机。'],
 'auto-on':['auto-on','已请求绑定当前耳机并启用自动启动。','只为当前选中的 FreeBuds 启用自动启动？'],
 'auto-off':['auto-off','已解绑，后台会话将结束。'],
 'reconnect':['request-reconnect','姿态重试请求已发送，不改变蓝牙音频路由。'],
 'enable':['enable','已请求开启当前耳机的头追设置。'],
 'disable-tracking':['disable-tracking','已请求关闭当前耳机的头追设置。'],
 'route':['route','当前媒体能力已检查。'],
 'probe':['probe','连接探测结束。'],
 'capture':['capture','30 秒采集结束，没有写入系统。','只采集当前耳机的真实姿态 30 秒，不向系统发送？'],
 'log-on':['log-on','开启本地留存。'],
 'log-off':['log-off','停止留存，已有报告仍可清除。'],
 'log-clear':['log-clear','已清除留存报告，不影响当前会话。','清除模块留存的最近一份报告？'],
 'log-read':['log-read','留存报告已显示。']
};
for(const [id,[cmd,msg,confirmText]] of Object.entries(actions)){
  $(id).onclick=async()=>{if(confirmText&&!window.confirm(confirmText))return;await action(cmd,msg,{show:['route','probe','capture','log-read'].includes(id),long:id==='capture'});if(id.startsWith('log-'))await refreshLog();};
}
$('status').onclick=refresh;
function profileCmd(cmd){
  const p=[$('axes').value.trim().replace(/\s+/g,''),$('dir').value];
  return validProfile(p)?cmd+' '+p[0].split(',').join(' ')+' '+p[1]:null;
}
$('start').onclick=()=>{const c=profileCmd('start');if(c)action(c,'试听会话已结束。',{long:true});else note('请填不重复的三个轴，例如 1,2,-3。',true);};
$('profile-save').onclick=async()=>{const c=profileCmd('profile-save');if(c){await action(c,'已保存，下一次会话采用。');await refreshProfile();}else note('请填不重复的三个轴，例如 1,2,-3。',true);};
$('profile-reset').onclick=async()=>{if(window.confirm('恢复临时默认轴向，并在下次会话使用？')){await action('profile-reset','已恢复临时默认。');await refreshProfile();}};
$('copy-report').onclick=async()=>{try{
  const [a,b,r]=await Promise.all([exec('status'),exec('report'),exec('route')]);
  const safe=redact([a.text.split(/\r?\n/).filter(x=>/^(module_version|service_ready|auto_state|hvs_transport|session_active)=/.test(x)).join('\n'),b.text,r.text.split(/\r?\n/).filter(x=>/^(route_has_head_tracker|route_head_tracker_enabled|can_spatialize_pcm_5_1|head_tracker_available_for_active_spatializer|actual_head_tracking_mode)=/.test(x)).join('\n')].join('\n'));
  put('out',safe||'暂无数据。');
  try{await navigator.clipboard.writeText(safe);note('已复制脱敏报告。');}catch(_){$('out').focus();note('报告已显示，本机剪贴板不可用，可选择文字复制。');}
}catch(e){note(e.message,true);}};
for(const btn of document.querySelectorAll('[data-panel]'))btn.onclick=()=>{
  for(const button of document.querySelectorAll('[data-panel]'))button.setAttribute('aria-pressed',String(button===btn));
  for(const panel of document.querySelectorAll('.panel'))panel.hidden=panel.id!==btn.dataset.panel;
  if(btn.dataset.panel==='calibration')refreshProfile();if(btn.dataset.panel==='diagnostic')refreshLog();
};
document.addEventListener('visibilitychange',()=>{if(!document.hidden)refresh();});
paint();refresh();setInterval(refresh,10000);
