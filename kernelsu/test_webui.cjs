
'use strict';
const assert=require('node:assert/strict'),fs=require('node:fs'),path=require('node:path'),vm=require('node:vm');
const root=path.join(__dirname,'module','webroot');
const app=fs.readFileSync(path.join(root,'app.js'),'utf8');
const html=fs.readFileSync(path.join(root,'index.html'),'utf8');
const buttonIds=[...html.matchAll(/\bid="([^"]+)"/g)].map(x=>x[1]);
assert.equal(new Set(buttonIds).size,buttonIds.length);

function item(id){return {id,textContent:'',hidden:false,disabled:false,value:'',dataset:{},children:[],focus(){},setAttribute(){},
  append(...children){this.children.push(...children);},replaceChildren(...children){this.children=children;}};}
const elements=Object.fromEntries(buttonIds.map(id=>[id,item(id)]));
const nav=['home','calibration','diagnostic','compatibility'].map(panel=>({dataset:{panel},setAttribute(){}}));
let commands=[], clipboard='', shown=0;
const base='/data/adb/modules/freebuds_hvs_headtracker/bin/web-ctl ';
const common='service_ready=true\nsession_active=true\nauto_device_enabled=true\nmodule_version=0.5.3-rc1\n';
const matching='settings_media_route_matches_freebuds=true\nidentity_matches_route=true\nsettings_media_route_head_tracker_supported=true\nhead_tracker_available_for_active_spatializer=true\nroute_head_tracker_enabled=true\nspatializer_enabled=true\ndesired_head_tracking_mode=1\ncan_spatialize_pcm_5_1=true\n';
let fixture={
 status:common+'hvs_transport=waiting_in_backoff\n',
 route:matching+'actual_head_tracking_mode=-1\n',
 profile:'profile_axes=2,1,-3\nprofile_direction=inverse\nprofile_custom=true\n',
 report:'hvs_transport=waiting_in_backoff AA:BB:CC:DD:EE:FF',
 'log-status':'report_enabled=true\nreport_saved=true\n',
 'audio-status':'compat_supported=true\ncompat_rate_requested=true\n',
 'apps-list':'CUSTOM\tcom.example.music\n',
 'apps-system':'SYSTEM\tcom.example.stock\n',
 'apps-labels':'APP\tcom.example.stock\t系统播放器\nAPP\tcom.example.music\t测试音乐\nAPP\tcom.example.video\t示例视频\n',
};
const document={
 hidden:false,getElementById:id=>elements[id],
 createElement:name=>item(name),
 querySelectorAll:s=>s==='.panel'?nav.map(n=>elements[n.dataset.panel]):s==='[data-app-scope]'?[]:nav,
 addEventListener(){},
};
const window={confirm:()=>true};
window.ksu={exec(command,options,cb){
  assert.ok(command.startsWith(base));assert.equal(options,'{}');
  const action=command.slice(base.length);commands.push(action);
  setImmediate(()=>window[cb](0,fixture[action]||'',null));
}};
const c={document,window,navigator:{clipboard:{async writeText(s){clipboard=s;}}},setTimeout,clearTimeout,setInterval(){return 1;}};
vm.createContext(c);
vm.runInContext(app,c);
const wait=()=>new Promise(r=>setImmediate(r));
(async()=>{
 await wait();await wait();
 assert.equal(elements.headline.textContent,'耳机已就绪');
 assert.notEqual(elements.native.textContent,'动态追踪');
 assert.equal(elements.recenter.disabled,true);
 shown++;
 fixture.route=matching+'actual_head_tracking_mode=1\n';
 await elements.status.onclick();
 assert.equal(elements.headline.textContent,'耳机已就绪');
 assert.equal(elements.native.textContent,'已选择 · 未动态处理');
 shown++;
 fixture.status=common+'hvs_transport=receiving_real_poses\n';
 await elements.status.onclick();
 assert.equal(elements.headline.textContent,'正在进行原生头追');
 assert.equal(elements.recenter.disabled,false);
 await elements.recenter.onclick();
 assert.ok(commands.includes('recenter'));
 shown++;
 await elements.reconnect.onclick();
 assert.ok(commands.includes('request-reconnect'));
 shown++;
 nav[1].onclick();await wait();await wait();
 assert.equal(elements.calibration.hidden,false);
 assert.equal(elements.home.hidden,true);
 assert.equal(elements.axes.value,'2,1,-3');
 elements.axes.value='1,-1,3';elements.dir.value='direct';
 const before=commands.length;
 await elements['profile-save'].onclick();
 assert.equal(commands.length,before);
 elements.axes.value='-1,2,3';await elements['profile-save'].onclick();
 assert.ok(commands.includes('profile-save -1 2 3 direct'));
 shown++;
 nav[2].onclick();await wait();await wait();
 assert.equal(elements.diagnostic.hidden,false);
 await elements['copy-report'].onclick();
 assert.match(clipboard,/waiting_in_backoff/);assert.doesNotMatch(clipboard,/AA:BB:CC:DD:EE:FF/);
 shown++;
 nav[3].onclick();await wait();await wait();
 assert.equal(elements.compatibility.hidden,false);
 assert.match(elements['rate-state'].textContent,/已安排/);
 assert.match(elements['app-count'].textContent,/系统 1/);
 assert.match(elements['app-count'].textContent,/已安装 3/);
 elements['app-search'].value='测试音';elements['app-search'].oninput();
 assert.equal(elements['app-list'].children.length,1);
 assert.equal(elements['app-list'].children[0].children[0].children[0].textContent,'测试音乐');
 elements['app-search'].value='COM.EXAMPLE.STOCK';elements['app-search'].oninput();
 assert.equal(elements['app-list'].children.length,1);
 assert.equal(elements['app-list'].children[0].children[1].textContent,'系统');
 elements['app-search'].value='不存在';elements['app-search'].oninput();
 assert.equal(elements['app-list'].children.length,0);
 assert.equal(elements['rate-toggle'].checked,true);
 assert.equal(elements['rate-toggle'].disabled,false);
 elements['app-package'].value='com.example.audio;id';const noBad=commands.length;
 await elements['app-add'].onclick();assert.equal(commands.length,noBad);
 elements['app-package'].value='com.example.audio';await elements['app-add'].onclick();
 assert.ok(commands.includes('apps-add com.example.audio'));
 elements['offload-toggle'].checked=true;await elements['offload-toggle'].onchange();assert.ok(commands.includes('audio-offload on'));
 await elements['compat-reset'].onclick();assert.ok(commands.includes('compat-reset'));
 fixture['audio-status']='compat_supported=true\ncompat_rate_default=true\n';
 await elements['compat-refresh'].onclick();
 assert.equal(elements['rate-toggle'].checked,true);
 assert.match(elements['rate-state'].textContent,/默认开启/);
 fixture['audio-status']='compat_supported=true\ncompat_rate_user_disabled=true\n';
 elements['rate-toggle'].checked=false;await elements['rate-toggle'].onchange();
 assert.ok(commands.includes('audio-rate off'));assert.equal(elements['rate-toggle'].checked,false);
 shown++;
 // Off may leave the previous desired/actual mode and per-device permission intact.
 fixture.status=common+'hvs_transport=standby_spatial_off\n';
 fixture.route=matching.replace('spatializer_enabled=true','spatializer_enabled=false')+'actual_head_tracking_mode=1\n';
 await elements.status.onclick();
 assert.equal(elements.headline.textContent,'已就绪 · 轻量待命');
 assert.equal(elements.native.textContent,'空间音频关闭');
 assert.equal(elements.reconnect.disabled,true);
 assert.equal(elements.capture.disabled,true);
 assert.equal(elements['tracking-toggle'].disabled,false);
 shown++;
 fixture.status=common+'hvs_transport=standby_fixed\n';
 fixture.route=matching.replace('desired_head_tracking_mode=1','desired_head_tracking_mode=-1')+'actual_head_tracking_mode=1\n';
 await elements.status.onclick();
 assert.equal(elements.transport.textContent,'未选择头部追踪');
 assert.equal(elements.probe.disabled,true);
 assert.equal(elements.recenter.disabled,true);
 shown++;
 fixture.status=common+'hvs_transport=standby_fixed\n';
 fixture.route=matching.replace('desired_head_tracking_mode=1','desired_head_tracking_mode=2')+'actual_head_tracking_mode=2\n';
 await elements.status.onclick();
 assert.equal(elements.reconnect.disabled,true);
 assert.equal(elements.native.textContent,'未选择头部追踪');
 shown++;
 fixture.status=common+'hvs_transport=waiting_for_real_pose\n';
 fixture.route=matching.replace('head_tracker_available_for_active_spatializer=true','head_tracker_available_for_active_spatializer=false')+'actual_head_tracking_mode=-1\n';
 await elements.status.onclick();
 assert.equal(elements.native.textContent,'已选择 · 未动态处理');
 assert.equal(elements.reconnect.disabled,false);
 assert.equal(elements.recenter.disabled,true);
 shown++;
 assert.ok(commands.includes('accessory-status'));
 assert.ok(!commands.includes('accessory-refresh'),'WebUI must not query the radio on its own');
 fixture.route=matching+'actual_head_tracking_mode=-1\n';
 await elements.status.onclick();
 await wait();
 assert.equal(elements['accessory-refresh'].disabled,false);
 assert.equal(elements['accessory-dual'].disabled,true);
 fixture['accessory-refresh']='accessory_result=partial\nanc_mode=1\nanc_level=2\nbattery_left=90\nbattery_right=89\ncharging_right=1\nwear_detection=1\ndual_connect=0\ngame_low_latency=0\neq_preset=1\neq_supported=1,2,9,255,4;ls\n';
 await elements['accessory-refresh'].onclick();
 assert.equal(elements['accessory-left'].textContent,'90%');
 assert.match(elements['accessory-right'].textContent,/\u5145\u7535/);
 assert.equal(elements['accessory-case'].textContent,'\u2014');
 assert.equal(elements['accessory-wear'].checked,true);
 assert.equal(elements['accessory-quality'].disabled,true);
 assert.equal(elements['accessory-dual'].disabled,false);
 assert.equal(elements['accessory-eq'].children.length,4);
 assert.equal(elements['accessory-level'].value,'2');
 shown++;
 elements['accessory-eq'].value='4;ls';
 elements['accessory-eq'].onchange();
 assert.ok(!commands.some(c=>c.includes(';ls')));
 assert.throws(()=>vm.runInContext("checked('accessory-wear 1;id')",c));
 assert.throws(()=>vm.runInContext("checked('accessory-level 9')",c));
 const beforeDual=commands.length;
 fixture['accessory-dual 1']='accessory_result=verified\ndual_connect=1\n';
 elements['accessory-dual'].checked=true;elements['accessory-dual'].onchange();
 await wait();await wait();
 assert.equal(commands[beforeDual],'accessory-dual 1');
 assert.equal(elements['accessory-dual'].checked,true);
 shown++;
 fixture.route='settings_media_route_matches_freebuds=false\nidentity_matches_route=false\n';
 await elements.status.onclick();
 assert.equal(elements['accessory-left'].textContent,'\u2014');
 assert.equal(elements['accessory-refresh'].disabled,true);
 shown++;
 document.hidden=true;
 const last=commands.length;await elements.status.onclick();
 assert.equal(commands.length,last);
 shown++;
 console.log(shown+' WebUI scenarios passed: idle, stale renderer, live, reconnect, validated calibration, redaction, hidden refresh');
})().catch(e=>{console.error(e);process.exitCode=1;});
