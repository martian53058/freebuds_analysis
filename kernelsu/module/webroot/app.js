'use strict';
const $=id=>document.getElementById(id);
const backend='/data/adb/modules/freebuds_hvs_headtracker/bin/web-ctl';
let nonce=0,inFlight=false,changing=false,snapshot={},route={},poseProfile={},compat={};
const shortCommands=new Set(['accessory-status','accessory-refresh','formats','audio-status','apps-list','apps-system','apps-labels','apps-installed','apps-clear','compat-reset','audio-rate on','audio-rate off','audio-offload on','audio-offload off','status','route','profile','request-listen','stop','recenter','auto-on','auto-off','request-reconnect','enable','disable-tracking','probe','capture','log-status','log-on','log-off','log-clear','log-read','report','profile-reset']);
const standbyLabels={standby_no_spatial_track:"当前无空间化音轨，姿态已暂停",standby_playback_unverified:"等待确认音轨空间化",standby_relay_waiting:"等待无线耳机 App",standby_spatial_off:'空间音频已关闭',standby_fixed:'未选择头部追踪',standby_unverified:'等待确认系统模式'};
const phases={...standbyLabels,waiting_for_unlock:'等待首次解锁',waiting_for_bound_media:'等待已绑定耳机',waiting_for_existing_session:'已有会话',paused_by_user:'已暂停',retrying_real_poses:'重试姿态',waiting_before_retry:'退避重试',sensor_ready_waiting_host:'已注册，等待系统',forwarding_real_poses:'已送入系统',starting:'启动中',off:'未开启',pose_unavailable:'姿态暂不可用'};
const transportLabels={...standbyLabels,pose_output_unavailable:'收到姿态，但暂未生成有效输出',paused_communication:'通话期间暂停',waiting_original_media:'等待绑定耳机',connecting:'正在连接',waiting_for_real_pose:'等待真实姿态',receiving_real_poses:'收到真实姿态',waiting_in_backoff:'暂未收到，正在重试',socket_closed_or_stopping:'连接中断 / 正在恢复',ended:'会话已结束'};
function validProfile(p){const axes=p[0].split(',');return axes.length===3&&axes.every(n=>/^-?[123]$/.test(n))&&new Set(axes.map(n=>Math.abs(Number(n)))).size===3&&/^(direct|inverse)$/.test(p[1]);}
function validApp(s){return s.length<=190&&/^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+$/.test(s);}
function checked(s){if(shortCommands.has(s))return s;if(/^accessory-(?:anc (?:off|anc|transparency)|level [0-3]|(?:wear|dual|game|quality) [01]|eq [1239])$/.test(s))return s;const pkg=/^(?:apps-add|apps-remove) ([^ ]+)$/.exec(s);if(pkg&&validApp(pkg[1]))return s;const m=/^(profile-save|start) (-?[123]) (-?[123]) (-?[123]) (direct|inverse)$/.exec(s);if(m&&validProfile([m.slice(2,5).join(','),m[5]]))return s;throw new Error('未授权的模块指令');}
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
const accessorySwitches={wear:'wear_detection',dual:'dual_connect',game:'game_low_latency',quality:'high_quality'};
const accessoryDataKeys=['anc_mode','anc_level','battery_left','battery_right','battery_case','charging_left','charging_right','charging_case',...Object.values(accessorySwitches),'eq_preset','eq_supported'];
const accessoryModeNames=['off','anc','transparency'];
const accessoryEqLabels={1:'均衡',2:'低音增强',3:'高音增强',9:'清晰人声'};
function parseAccessory(data){
  const rows=parse(data), out={};
  for(const k of accessoryDataKeys){
    if(k==='eq_supported')out[k]=typeof rows[k]==='string'?rows[k].split(',').filter(v=>/^[1239]$/.test(v)).slice(0,64):[];
    else if(/^[0-9]{1,3}$/.test(rows[k]||''))out[k]=Number(rows[k]);
  }
  return out;
}
let accReading=false, accSnapshot={}, accMatch=false;
function hasAccessoryRoute(){return yes(route.settings_media_route_matches_freebuds)&&yes(route.identity_matches_route);}
function paintAccessory(matched){
  const a=accSnapshot,ready=matched&&!accReading&&!changing;
  $('accessory-refresh').disabled=!ready;
  const u=accMatch&&matched?a:{};
  for(const side of ['left','right','case']){
    const v=u['battery_'+side],charging=u['charging_'+side];
    put('accessory-'+side,Number.isInteger(v)&&v<=100?v+'%'+(charging===1?' · 充电中':''):'—');
  }
  const m=accessoryModeNames[u.anc_mode]||'';
  $('accessory-anc').value=m;
  $('accessory-anc').disabled=!ready||!m;
  $('accessory-level').value=Number.isInteger(u.anc_level)&&u.anc_level<=3?String(u.anc_level):'';
  $('accessory-level').disabled=!ready||m!=='anc'||$('accessory-level').value==='';
  for(const [op,k] of Object.entries(accessorySwitches)){
    const el=$('accessory-'+op),v=u[k];
    el.disabled=!ready||(v!==0&&v!==1);el.checked=v===1;
    put('accessory-'+op+'-label',v===1?'已开启':v===0?'已关闭':'待耳机确认');
  }
  const eq=$('accessory-eq'), presetList=[...new Set(u.eq_supported||[])];
  const option=document.createElement('option');option.value='';option.textContent=presetList.length?'选择耳机预设':'耳机未返回可用预设';
  eq.replaceChildren(option);
  for(const id of presetList){
    const o=document.createElement('option');o.value=id;o.textContent=accessoryEqLabels[id]||('耳机预设 '+id);eq.append(o);
  }
  eq.value=presetList.includes(String(u.eq_preset))?String(u.eq_preset):'';
  eq.disabled=!ready||!presetList.length;
}
async function runAccessory(cmd,quiet=false){
  if($('accessory-section').hidden||accReading||!hasAccessoryRoute())return;
  accReading=true;paintAccessory(true);
  if(!quiet)put('accessory-status','正在等耳机回读…');
  try{
    const result=await exec(cmd,36000);const vals=parse(result.text);
    if(!hasAccessoryRoute())return;
    accSnapshot=parseAccessory(result.text);
    if(quiet)return;
    const errors={busy:'另一个耳机操作正在运行，请稍后重试。',timeout:'耳机没有及时回读，状态未确认。',transport_unavailable:'耳机控制通道不可用，请确认没有其他耳机控制模块正在连接。',module_disabled:'本模块未启用。',readback_mismatch:'回读与所选设置不一致，没有显示为已应用。',unsupported:'耳机未确认支持这项操作。'};
    if(result.code)put('accessory-status',errors[vals.accessory_error]||'没有确认这项设置，请刷新耳机状态。');
    else put('accessory-status',vals.accessory_result==='partial'?'已读取部分状态，未返回的项目保持不可用。':'已由耳机回读确认。');
  }catch(e){if(!quiet)put('accessory-status',e.message);}
  finally{accReading=false;paintAccessory(hasAccessoryRoute());}
}
$('accessory-refresh').onclick=()=>runAccessory('accessory-refresh');
$('accessory-anc').onchange=()=>{const v=$('accessory-anc').value;if(accessoryModeNames.includes(v))runAccessory('accessory-anc '+v);};
$('accessory-level').onchange=()=>{const v=$('accessory-level').value;if(/^[0-3]$/.test(v))runAccessory('accessory-level '+v);};
$('accessory-eq').onchange=()=>{const v=$('accessory-eq').value;if((accSnapshot.eq_supported||[]).includes(v))runAccessory('accessory-eq '+v);};
for(const op of Object.keys(accessorySwitches)){
  $('accessory-'+op).onchange=()=>runAccessory('accessory-'+op+' '+($('accessory-'+op).checked?'1':'0'));
}

function paint(){
  const s=snapshot,r=route,matched=yes(r.settings_media_route_matches_freebuds)&&yes(r.identity_matches_route),session=yes(s.session_active),enrolled=yes(s.auto_device_enabled);
  const supported=matched&&yes(r.settings_media_route_head_tracker_supported),enabled=matched&&yes(r.route_head_tracker_enabled);
  const spatial=matched&&yes(r.spatializer_enabled);
  const selected=spatial&&enabled&&r.desired_head_tracking_mode==='1';
  const standby=session&&matched&&supported&&!selected;
  const available=yes(r.head_tracker_available_for_active_spatializer);
  const moving=r.actual_head_tracking_mode==='1'||r.actual_head_tracking_mode==='2';
  const input=session&&s.hvs_transport==='receiving_real_poses';
  const dynamic=selected&&supported&&available&&moving&&input;
  put('version',s.module_version||'KernelSU');
  put('headline',dynamic?'正在进行原生头追':standby?'已就绪 · 轻量待命':supported?'耳机已就绪':session?'正在准备耳机':'等待耳机');
  put('summary',dynamic?'使用的是真实耳机姿态和 Android 原生空间音频。':standby?'请在系统空间音频中选择「头部跟踪」。关闭或固定时，模块不接收耳机姿态。':supported?(input?'系统已识别。播放兼容音频时，由 Android 决定是否进行追踪。':'系统已识别，正在等待新姿态。模块不会补发旧姿态。'):'请让 FreeBuds 成为媒体输出；如果已连接，请查看姿态及系统状态。');
  put('sensor',supported?(available?'已识别 · 可用':'已识别 · 未在渲染'):matched?'尚未识别':'未匹配路由');
  put('transport',session?(transportLabels[s.hvs_transport]||phases[s.auto_state]||'等候数据'):'未在运行');
  put('native',matched?(dynamic?'动态追踪':!spatial?'空间音频关闭':!selected?'未选择头部追踪':'已选择 · 未动态处理'):'非目标路由');
  put('service',yes(s.service_ready)?(phases[s.auto_state]||'服务就绪'):'服务未就绪');
  put('target',matched?'当前媒体输出 · FreeBuds Pro 3':'未匹配 FreeBuds 媒体输出');
  put('autobadge',enrolled?'自启已绑定':'自启未绑定');
  put('compat',matched?'空间音频：'+(yes(r.spatializer_enabled)?'已开启':'未开启')+' · 头部追踪模式：'+(selected?'已选择':'未选择')+' · 测试格式：'+(yes(r.can_spatialize_pcm_5_1)?'支持 5.1 PCM':'未报告支持 5.1 PCM'):'只读检查 Android 当前路由与空间音频支持，不更改应用名单或音频设置。');
  for(const id of ['listen','recenter','recenter-cal','stop','reconnect','profile-save','start','probe','capture'])$(id).disabled=changing;
  $('listen').disabled||=!matched||session||!yes(s.service_ready);
  $('recenter').disabled||=!dynamic;
  $('recenter-cal').disabled=$('recenter').disabled;
  $('stop').disabled||=!session&&!enrolled;
  $('auto-toggle').checked=enrolled;
  $('auto-toggle').disabled=changing||(!enrolled&&(!matched||!yes(s.service_ready)));
  put('auto-setting',enrolled?'当前耳机已绑定':'关闭 · 可绑定当前耳机');
  $('tracking-toggle').checked=enabled;
  $('tracking-toggle').disabled=changing||!supported;
  put('tracking-setting',supported?(selected?'系统已选择头部追踪':'实际模式以系统空间音频设置为准'):'等待系统识别耳机');
  $('reconnect').disabled||=!enrolled||!selected||!yes(s.service_ready);
  $('probe').disabled||=!selected;$('capture').disabled||=!selected||session;
  $('profile-save').disabled||=!matched;$('start').disabled||=session||!selected;
  $("accessory-section").hidden=true;
  if(matched!==accMatch){accMatch=matched;accSnapshot={};}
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
let logEnabled=false;
async function refreshLog(){try{
  const result=await exec('log-status');
  if(result.code){put('log-state','无法读取留存状态');return;}
  const r=parse(result.text);logEnabled=yes(r.report_enabled);
  $('log-toggle').checked=logEnabled;
  $('log-toggle').disabled=changing;
  put('log-state',(logEnabled?'只保留最近一份':'已关闭')+(yes(r.report_saved)?' · 有留存报告':''));
}catch(e){note(e.message,true);}}
$('log-toggle').onchange=async()=>{
  const desired=$('log-toggle').checked;$('log-toggle').checked=logEnabled;$('log-toggle').disabled=true;
  await action(desired?'log-on':'log-off',desired?'已开启本地留存。':'已停止留存。');
  await refreshLog();
};
async function action(cmd,msg,{show=false,long=false}={}){
  if(changing)return;
  changing=true;paint();note(long?'诊断进行中，请稍等。':'已向模块提交操作…');
  try{
    const results=await exec(cmd,long?55000:22000);
    if(show)put('out',redact(results.text)||'没有报告。');
    const codes={head_tracking_not_selected:'请先在系统空间音频中选择「头部跟踪」。',prepare_temp_failed:'无法准备采样率测试文件，设置未保存。',source_record_failed:'无法校验或保存本机原音频配置，未更改。',option_write_failed:'无法写入模块设置，未保存。',unsupported_or_conflict:'当前系统不支持该覆盖，或有其他启用的模块修改同一项。',unsupported_rate_profile:'当前 ROM 的空间音频端口与预期配置不同，未更改。',unsupported_online_or_conflict:'目前有在线白名单优先、模块冲突，或无法确认设备环境。',restore_stock_first:'本次启动还在使用旧覆盖，请先恢复系统原配置。',app_not_installed:'应用包名在本机未找到。',unsupported_app_list:'当前系统白名单结构无法安全处理。',bad_package:'不是有效的 Android 应用包名。'};
    if(results.code){
      const resultFields=parse(results.text);
      const code=resultFields.compat_error||resultFields.hvs_error;
      const isCompat=/^(audio-|apps-|compat-)/.test(cmd);
      note(codes[code]||(isCompat?'音频兼容设置没有保存。可刷新重试；它不依赖耳机是否正在播放。':('操作没有完成。'+(show?' 请查看下方报告。':' 请确认目标耳机、会话状态和系统开关。'))),true);
    }
    else note(msg);
  }catch(e){note(e.message,true);}finally{changing=false;paint();await refresh();}
}
const actions={
 'listen':['request-listen','后台启动请求已发送。'],
 'recenter':['recenter','已请求 Android 回正，请以实际听感为准。'],
 'recenter-cal':['recenter','已请求 Android 回正，请以实际听感为准。'],
 'stop':['stop','已暂停模块追踪。可用「重试姿态连接」恢复已绑定耳机。'],
 'reconnect':['request-reconnect','姿态重试请求已发送，不改变蓝牙音频路由。'],
 'route':['route','当前媒体能力已检查。'],
 'probe':['probe','连接探测结束。'],
 'capture':['capture','30 秒采集结束，没有写入系统。','只采集当前耳机的真实姿态 30 秒，不向系统发送？'],
 'log-clear':['log-clear','已清除留存报告，不影响当前会话。','清除模块留存的最近一份报告？'],
 'log-read':['log-read','留存报告已显示。']
};
for(const [id,[cmd,msg,confirmText]] of Object.entries(actions)){
  $(id).onclick=async()=>{if(confirmText&&!window.confirm(confirmText))return;await action(cmd,msg,{show:['route','probe','capture','log-read'].includes(id),long:id==='capture'});if(id.startsWith('log-'))await refreshLog();};
}
$('status').onclick=refresh;
$('auto-toggle').onchange=async()=>{
  const desired=$('auto-toggle').checked;
  if(desired&&!window.confirm('仅绑定当前已选的 FreeBuds，开启自动连接？')){paint();return;}
  paint();
  await action(desired?'auto-on':'auto-off',desired?'已请求自动连接。':'已请求停止自动连接。');
};
$('tracking-toggle').onchange=async()=>{
  const desired=$('tracking-toggle').checked;
  paint();await action(desired?'enable':'disable-tracking','已提交系统头追设置。');
};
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
const bootReasons={source_changed_or_conflict:'ROM 已更新或存在覆盖冲突',recovery_guard:'保护模式：上次试验启动未完成',online_list_has_priority:'系统在线名单优先',not_prepared:'未能准备覆盖',unsupported_environment:'环境不受支持',source_record_failed:'无法校验原音频配置'};
let compatBusy=false;
async function refreshCompat(){
  if(compatBusy)return;compatBusy=true;
  try{
    const [a,b,system]=await Promise.all([exec('audio-status'),exec('apps-list'),exec('apps-system')]);
    const c=parse(a.text);compat=c;
    const current=(wanted,applied,caption='本次已挂载')=>applied?(wanted?caption:caption+' · 待重启撤回'):(wanted?'已安排 · 待验证':'保持系统原样');
    const ratesAvailable=yes(c.compat_supported)&&!yes(c.compat_rates_conflict);
    const ratesWanted=yes(c.compat_rate_requested)||(yes(c.compat_rate_default)&&ratesAvailable&&!yes(c.compat_rate_user_disabled));
    const ratesMounted=yes(c.compat_rates_mounted);
    const ratesBlocked=bootReasons[c.compat_boot_rates];
    put('rate-state',ratesBlocked&&!ratesMounted?ratesBlocked:ratesMounted?(ratesWanted?'本次已挂载':'已关闭 · 重启后撤回'):ratesWanted?(yes(c.compat_rate_default)?'默认开启 · 下次开机':'已安排 · 下次开机'):'未开启');
    $('rate-toggle').checked=ratesWanted;
    $('rate-toggle').disabled=!ratesAvailable&&!ratesWanted||changing;
    $('offload-toggle').checked=yes(c.compat_offload_requested);
    $('offload-toggle').disabled=changing||(!yes(c.compat_offload_requested)&&(!yes(c.compat_supported)||yes(c.compat_offload_conflict)));
    put('offload-state',current(yes(c.compat_offload_requested),yes(c.compat_offload_effective),'硬件卸载已关闭'));
    put('app-state',current(yes(c.compat_apps_requested),yes(c.compat_apps_mounted)));
    const issues=[c.compat_boot_rates,c.compat_boot_apps,c.compat_boot_offload].map(x=>bootReasons[x]).filter(Boolean);
    if(yes(c.compat_online_list))issues.push('检测到系统在线名单');
    if(yes(c.compat_rates_conflict)||yes(c.compat_apps_conflict)||yes(c.compat_offload_conflict))issues.push('检测到其他模块修改相同配置');
    put('compat-banner',!yes(c.compat_supported)?'未确认当前机型或系统覆盖环境。':issues.length?[...new Set(issues)].join('；'):'可以安排配置。文件挂载不等于每种音频都能进入头追，实际模式仍由 Android 和内容决定。');
    $('app-add').disabled=!yes(c.compat_supported)||yes(c.compat_online_list)||yes(c.compat_apps_conflict);
    catalog.custom=new Set(b.text.split(/\r?\n/).filter(l=>l.startsWith('CUSTOM\t')).map(l=>l.slice(7)).filter(validApp));
    catalog.stock=new Set(system.text.split(/\r?\n/).filter(l=>l.startsWith('SYSTEM\t')).map(l=>l.slice(7)).filter(validApp));
    catalog.effective=new Set(system.text.split(/\r?\n/).filter(l=>l.startsWith('EFFECTIVE_CUSTOM\t')).map(l=>l.slice(17)).filter(validApp));
    catalog.incomplete=system.text.includes('compat_system_source=mounted_unclassified');
    catalog.unclassified=new Set(system.text.split(/\r?\n/).filter(l=>l.startsWith('EFFECTIVE\t')).map(l=>l.slice(10)).filter(validApp));
    catalog.stockRead=!system.code&&!catalog.incomplete;
    paintAppList();
  }catch(e){note(e.message,true);}finally{compatBusy=false;}
}
$('compat-refresh').onclick=refreshCompat;
$('format-test').onclick=async()=>{try{
  const r=await exec('formats'),supported=parse(r.text);
  if(r.code){put('format-results','先将 FreeBuds 设为媒体输出，再检测。');return;}
  const label=x=>x==='true'?'可空间化':x==='false'?'系统不匹配':'未报告';
  const rates=[44100,48000,88200,96000,176400,192000];
  put('format-results',rates.map(hz=>(hz/1000)+' kHz  |  双声道 '+label(supported['pcm24_'+hz+'_2ch'])+'  /  5.1 '+label(supported['pcm24_'+hz+'_6ch'])).join('\n'));
}catch(e){note(e.message,true);}};
for(const [id,cmd,question] of [
  ['apps-clear','apps-clear','仅清除本模块追加的应用？系统原名单不变。'],
  ['compat-reset','compat-reset','撤回所有兼容配置？手机不会立即重启。']
])$(id).onclick=async()=>{if(question&&!window.confirm(question))return;await action(cmd,'设置已保存，下次开机后验证。');await refreshCompat();};
for(const [id,cmd,confirmOn] of [
  ['rate-toggle','audio-rate'],
  ['offload-toggle','audio-offload','关闭硬件卸载可能增加耗电，确定下次开机应用？']
]){
  $(id).onchange=async()=>{
    const state=$(id).checked;
    const shown=id==='rate-toggle'
      ?yes(compat.compat_rate_requested)||(yes(compat.compat_rate_default)&&yes(compat.compat_supported)&&!yes(compat.compat_rates_conflict)&&!yes(compat.compat_rate_user_disabled))
      :yes(compat.compat_offload_requested);
    $(id).checked=shown;
    if(state&&confirmOn&&!window.confirm(confirmOn))return;
    $('rate-toggle').disabled=true;$('offload-toggle').disabled=true;
    await action(cmd+(state?' on':' off'),'设置已保存，下次开机生效。');await refreshCompat();
  };
}
const catalog={stock:new Set(),custom:new Set(),effective:new Set(),unclassified:new Set(),installed:new Map(),stockRead:false,incomplete:false,loaded:false,loading:false,scope:'all',limit:24};
const searchKey=s=>s.normalize('NFKC').toLocaleLowerCase().trim();
function matchList(needle,scope,info){
  return [...new Set([...info.stock,...info.custom,...info.effective,...info.unclassified,...info.installed.keys()])]
    .map(pkg=>({pkg,label:info.installed.get(pkg)||'',stock:info.stock.has(pkg),custom:info.custom.has(pkg),effective:info.effective.has(pkg),unclassified:info.unclassified.has(pkg),isInstalled:info.installed.has(pkg)}))
    .filter(x=>(scope==='all'||(scope==='system'&&x.stock)||(scope==='custom'&&(x.custom||x.effective))||(scope==='installed'&&x.isInstalled))
      &&(!needle||searchKey(x.pkg+' '+x.label).includes(needle)))
    .sort((x,y)=>(Number(y.custom)-Number(x.custom))||(Number(y.isInstalled)-Number(x.isInstalled))||(x.label||x.pkg).localeCompare(y.label||y.pkg,'zh-CN'));
}
async function appChange(pkg,remove){
  if(!validApp(pkg))return;
  await action((remove?'apps-remove ':'apps-add ')+pkg,remove?'已移除自定项，下次开机生效。':'已加入自定名单，下次开机生效。');
  await refreshCompat();
}
function paintAppList(){
  const rows=matchList(searchKey($('app-search').value),catalog.scope,catalog);
  const items=rows.slice(0,catalog.limit);
  $('app-list').replaceChildren(...items.map(r=>{
    const li=document.createElement('li');li.className='app-row';
    const box=document.createElement('div');box.className='app-text';
    const name=document.createElement('strong');name.textContent=r.label||r.pkg;box.append(name);
    if(r.label&&r.label!==r.pkg){const pkg=document.createElement('small');pkg.textContent=r.pkg;box.append(pkg);}
    li.append(box);
    if(r.stock&&!r.custom){const tag=document.createElement('span');tag.className='badge';tag.textContent='系统';li.append(tag);}
    else if(r.effective&&!r.custom){const tag=document.createElement('span');tag.className='badge';tag.textContent='重启后移除';li.append(tag);}
    else if(r.unclassified&&!r.custom){const tag=document.createElement('span');tag.className='badge';tag.textContent='当前名单';li.append(tag);}
    else if(r.custom||r.isInstalled){
      const btn=document.createElement('button');btn.type='button';btn.className='flat compact-action';
      btn.textContent=r.custom?'移除':'添加';btn.setAttribute('aria-label',btn.textContent+' '+(r.label||r.pkg));
      btn.disabled=changing||(!r.custom&&$('app-add').disabled);
      btn.onclick=()=>appChange(r.pkg,r.custom);li.append(btn);
    }
    return li;
  }));
  $('app-more').hidden=rows.length<=catalog.limit;
  const counts=[catalog.stockRead?'系统 '+catalog.stock.size:catalog.incomplete?'系统名单需下次启动确认':'系统名单未读到','自定 '+catalog.custom.size,catalog.loaded?'已安装 '+catalog.installed.size:(catalog.loading?'读取应用中':'已安装待查询')];
  put('app-count',(rows.length?'找到 '+rows.length+' 项':'没有匹配的应用')+' · '+counts.join(' / '));
}
async function loadAppLabels(force=false){
  if(catalog.loading||(catalog.loaded&&!force))return;
  catalog.loading=true; paintAppList();
  try{
    let rows=new Map();
    const r=await exec('apps-labels',25000);
    if(!r.code){
      for(const line of r.text.split(/\r?\n/)){
        const m=/^APP\t([^\t]+)\t([^\t]+)$/.exec(line);
        if(m&&validApp(m[1]))rows.set(m[1],m[2]);
      }
    }
    if(!rows.size){
      const ids=await exec('apps-installed');
      for(const id of ids.text.split(/\r?\n/).filter(validApp))rows.set(id,id);
    }
    catalog.installed=rows;
    catalog.loaded=!!rows.size;
  }catch(e){note(e.message,true);}finally{catalog.loading=false;paintAppList();}
}
$('apps-load').onclick=()=>loadAppLabels(true);
$('app-search').oninput=()=>{catalog.limit=24;paintAppList();};
$('app-more').onclick=()=>{catalog.limit+=24;paintAppList();};
for(const button of document.querySelectorAll('[data-app-scope]')){
  button.onclick=()=>{
    catalog.scope=button.dataset.appScope;catalog.limit=24;
    for(const x of document.querySelectorAll('[data-app-scope]'))x.setAttribute('aria-pressed',String(x===button));
    paintAppList();
  };
}
for(const id of ['app-add','app-remove'])$(id).onclick=async()=>{
  const p=$('app-package').value.trim();
  if(!validApp(p)){note('请输入有效的 Android 应用包名。',true);return;}
  await action((id==='app-add'?'apps-add ':'apps-remove ')+p,'应用名单已保存，下次开机后验证。');
  await refreshCompat();
};
for(const btn of document.querySelectorAll('[data-panel]'))btn.onclick=()=>{
  for(const button of document.querySelectorAll('[data-panel]'))button.setAttribute('aria-pressed',String(button===btn));
  for(const panel of document.querySelectorAll('.panel'))panel.hidden=panel.id!==btn.dataset.panel;
  if(btn.dataset.panel==='calibration')refreshProfile();if(btn.dataset.panel==='diagnostic')refreshLog();if(btn.dataset.panel==='compatibility'){refreshCompat();loadAppLabels();}
};
document.addEventListener('visibilitychange',()=>{if(!document.hidden)refresh();});
paint();refresh();setInterval(refresh,10000);
