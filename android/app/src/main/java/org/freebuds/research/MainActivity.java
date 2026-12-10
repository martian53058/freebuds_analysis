package org.freebuds.research;

import android.Manifest;
import android.app.Activity;
import android.app.AlertDialog;
import android.bluetooth.*;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.media.AudioManager;
import android.media.Spatializer;
import android.os.*;
import android.view.WindowManager;
import android.widget.*;
import java.io.*;
import java.util.*;
import java.util.concurrent.*;

public final class MainActivity extends Activity {
    private static final UUID SPP=UUID.fromString("00001101-0000-1000-8000-00805f9b34fb");
    private static final long TRIAL_MS=30_000;
    private final Handler ui=new Handler(Looper.getMainLooper());
    private final ExecutorService readers=Executors.newCachedThreadPool();
    private final ExecutorService writer=Executors.newSingleThreadExecutor();
    private final List<BluetoothDevice> devices=new ArrayList<>();
    private Spinner picker;
    private TextView status, result, audio, lastPose;
    private Button start,stop,connect;
    private Connection current;
    private SessionLog log=new SessionLog(180_000);
    private boolean destroyed;
    private boolean handoffToAudio;

    private static final class Connection {
        volatile BluetoothSocket socket;
        volatile boolean closed;
        boolean connected,closing,stopQueued;
        final HvsSession trial=new HvsSession();
        final SessionLog log=new SessionLog(180_000);
        long startedNanos; String pairedAddress; NativePoseReport nativeConfig; NativePoseBridge bridge;
        synchronized boolean install(BluetoothSocket s){if(closed)return false;socket=s;return true;}
        synchronized void close(){
            closed=true;
            if(socket!=null)try{socket.close();}catch(IOException ignored){}
        }
    }
    @Override public void onCreate(Bundle state){
        super.onCreate(state);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        ScrollView scroll=new ScrollView(this);LinearLayout layout=new LinearLayout(this);
        layout.setOrientation(1);layout.setPadding(24,48,24,32);scroll.addView(layout);setContentView(scroll);
        TextView title=text(layout,"FreeBuds Pro 3 · 原生头部追踪实验");title.setTextSize(24);
        text(layout,"HVS 启停与真实姿态流已在非华�?Android 真机验证；坐标轴和空间音频听感仍待验证。不会自动启动，不刷固件，不发送其他控制�?);
        status=text(layout,"未连�?);picker=new Spinner(this);layout.addView(picker);
        button(layout,"加载已配�?FreeBuds Pro 3",this::refresh);
        connect=button(layout,"连接耳机（SPP�?,this::connect);
        text(layout,"佩戴双耳耳机，低音量播放音频；先头部静止，随后缓慢左右转头、抬头、低头。一次实验最�?30 秒�?);
        start=button(layout,"手动启动原生 HVS（候选）",this::confirmStart);
        stop=button(layout,"停止 HVS（候选）",()->{Connection c=current;if(c!=null)stopTrial(c,false);});
        button(layout,"停止并断开",()->{Connection c=current;if(c!=null)stopTrial(c,true);});
        result=text(layout,"尚无实验数据");lastPose=text(layout,"尚未收到真实 HVS 姿�?);
        button(layout,"配置系统头部追踪（需模块�?,this::setupNative);
        audio=text(layout,"Android 系统空间音频状态：未查�?);
        button(layout,"查询 Android 系统空间音频 / 头部跟踪能力",this::checkSpatializer);
        button(layout,"打开本应用头部追踪音频实�?,this::openHeadTrackedAudio);
        button(layout,"复制 HVS 实验日志（文本）",()->{
            android.content.ClipboardManager clip=getSystemService(android.content.ClipboardManager.class);
            if(clip!=null){clip.setPrimaryClip(android.content.ClipData.newPlainText("FreeBuds HVS trial",log.snapshot()+"\n"+result.getText()+"\n"+audio.getText()));Toast.makeText(this,"已复制。请先查看日志再分享�?,Toast.LENGTH_SHORT).show();}
        });
        buttons();
    }
    private TextView text(LinearLayout l,String s){TextView t=new TextView(this);t.setText(s);t.setTextSize(16);t.setPadding(0,12,0,12);l.addView(t);return t;}
    private Button button(LinearLayout l,String s,Runnable r){Button b=new Button(this);b.setText(s);b.setOnClickListener(v->r.run());l.addView(b);return b;}
    private void buttons(){
        Connection c=current;
        connect.setEnabled(c==null);
        start.setEnabled(c!=null&&c.connected&&!c.closing&&c.trial.phase==HvsSession.Phase.IDLE);
        stop.setEnabled(c!=null&&c.connected&&!c.closing&&c.trial.active()&&!c.stopQueued);
    }
    private boolean permitted(){return Build.VERSION.SDK_INT<31||checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT)==PackageManager.PERMISSION_GRANTED;}
    private void refresh(){
        if(!permitted()){requestPermissions(new String[]{Manifest.permission.BLUETOOTH_CONNECT},1);return;}
        try{
            BluetoothManager m=getSystemService(BluetoothManager.class);BluetoothAdapter a=m==null?null:m.getAdapter();
            if(a==null||!a.isEnabled()){status.setText("请在系统设置打开蓝牙并配对耳机");return;}
            devices.clear();List<String> labels=new ArrayList<>();
            for(BluetoothDevice d:a.getBondedDevices()){
                String n=d.getName();
                if(n!=null&&n.toLowerCase(Locale.ROOT).contains("freebuds pro 3")){devices.add(d);labels.add(n);}
            }
            picker.setAdapter(new ArrayAdapter<>(this,android.R.layout.simple_spinner_dropdown_item,labels));
            if(devices.isEmpty())status.setText("未找到已配对�?FreeBuds Pro 3；如重新命名过，请恢复名称�?);
        }catch(SecurityException e){status.setText("蓝牙权限不足");}
    }
    @Override public void onRequestPermissionsResult(int r,String[] p,int[] g){super.onRequestPermissionsResult(r,p,g);if(r==1&&permitted())refresh();}
    private void connect(){
        if(current!=null)return;
        if(!permitted()){refresh();return;}
        int i=picker.getSelectedItemPosition();if(i<0||i>=devices.size()){status.setText("请先选择已配对耳机");return;}
        BluetoothDevice d=devices.get(i);Connection c=new Connection();c.pairedAddress=d.getAddress();current=c;log=c.log;log.reset(SystemClock.elapsedRealtime());
        status.setText("连接中（15 秒超时）");lastPose.setText("尚未收到真实 HVS 姿�?);render(c);buttons();
        ui.postDelayed(()->{if(current==c&&!c.connected){c.close();finish(c,"连接超时");}},15000);
        readers.execute(()->{
            BluetoothSocket s=null;
            try{
                s=d.createRfcommSocketToServiceRecord(SPP);
                if(!c.install(s)){s.close();return;}
                s.connect();
                post(c,()->{c.connected=true;status.setText("SPP 已连接；等待手动启动");buttons();});
                Protocol.Parser p=new Protocol.Parser();InputStream in=s.getInputStream();byte[] b=new byte[4096];int n;
                while((n=in.read(b))!=-1&&!c.closed){
                    long receivedNanos=SystemClock.elapsedRealtimeNanos(); long now=receivedNanos/1_000_000L; p.feed(b,n);
                    for(Protocol.HvsEvent event:p.hvsEvents){
                        c.log.add(now,false,event.frame,event.frame.length);
                        post(c,()->{
                            if(event.ack!=null){status.setText(c.trial.ack(event.ack));}
                            else if ((c.trial.phase==HvsSession.Phase.IDLE||receivedNanos>=c.startedNanos)&&c.trial.pose(event.pose,now)&&!c.closed&&!c.stopQueued&&HvsSession.freshReceipt(c.startedNanos,receivedNanos,SystemClock.elapsedRealtimeNanos())){HeadPoseBus.publish(event.pose.values,receivedNanos);forwardNative(c,event.pose,receivedNanos);
                                lastPose.setText("真实接收 2B59 · seq="+event.pose.seq()+"\nwxyz="+Arrays.toString(event.pose.values)+"\n坐标轴仍待验�?);}
                            render(c);buttons();
                        });
                    }
                }
                post(c,()->finish(c,"连接结束；不能据此确认耳机已停�?));
            }catch(IOException|SecurityException e){post(c,()->finish(c,"连接/接收失败�?+e.getClass().getSimpleName()));}
            finally{c.close();}
        });
    }
    private void setupNative(){
        Connection c=current;
        if(c==null||!c.connected||c.closing||c.trial.phase!=HvsSession.Phase.IDLE){
            Toast.makeText(this,"请先连接耳机，在启动 HVS 前配�?,Toast.LENGTH_SHORT).show();return;
        }
        if(!NativePoseReport.validAddress(c.pairedAddress))return;
        LinearLayout inputs=new LinearLayout(this);inputs.setOrientation(LinearLayout.VERTICAL);
        EditText mapping=new EditText(this);mapping.setHint("校准三轴（格式示例：2,1,-3�?);mapping.setSingleLine(true);inputs.addView(mapping);
        RadioGroup dirs=new RadioGroup(this);
        RadioButton fromRef=new RadioButton(this);fromRef.setId(1);fromRef.setText("参考系 �?头部");
        RadioButton toRef=new RadioButton(this);toRef.setId(2);toRef.setText("头部 �?参考系");
        dirs.addView(fromRef);dirs.addView(toRef);inputs.addView(dirs);
        new AlertDialog.Builder(this).setTitle("仅本次启用系统头部追踪桥�?)
            .setMessage("请按实测填写 Android X/Y/Z 对应的固件轴和符号，并选择四元数方向。会请求 KernelSU 权限，停�?HVS 或离开页面即断开桥接�?)
            .setView(inputs).setNegativeButton("取消",null)
            .setNeutralButton("禁用桥接",(d,w)->c.nativeConfig=null)
            .setPositiveButton("同意本次桥接",(d,w)->{
                if(current!=c||c.trial.phase!=HvsSession.Phase.IDLE)return;
                try{
                    String[] f=mapping.getText().toString().trim().split("\\s*,\\s*",-1);
                    int dir=dirs.getCheckedRadioButtonId();
                    if(f.length!=3||dir==-1)throw new IllegalArgumentException();
                    c.nativeConfig=new NativePoseReport(new int[]{Integer.parseInt(f[0]),Integer.parseInt(f[1]),Integer.parseInt(f[2])},dir==2);
                    status.setText("已配置本次系统桥接；等待手动启动 HVS");
                }catch(IllegalArgumentException e){c.nativeConfig=null;status.setText("未启用：需要有效的三轴、符号及方向");}
            }).show();
    }
    private void closeBridge(Connection c){
        if(c.bridge!=null){c.bridge.close();c.bridge=null;}
        c.nativeConfig=null;
    }
    private void forwardNative(Connection c,Protocol.Pose pose,long received){
        if(c.nativeConfig==null)return;
        if(c.bridge==null){
            c.bridge=new NativePoseBridge(c.pairedAddress,c.nativeConfig,()->post(c,()->{
                if(c.bridge!=null){closeBridge(c);status.setText("系统桥接已退出；请检查模块及 KernelSU 授权");}
            }));
            c.bridge.start();
        }
        c.bridge.offer(pose.values,pose.seq(),received);
    }
    private void confirmStart(){
        Connection c=current;if(c==null||!c.connected||c.trial.phase!=HvsSession.Phase.IDLE||c.closing)return;
        new AlertDialog.Builder(this).setTitle("真机启停实验")
            .setMessage("将通过已配�?SPP 向你选择�?FreeBuds Pro 3 发送已在先前真机试验中验证�?HVS 开�?2B58=1；本次仍需明确授权�?0 秒后尝试发�?2B58=0。连接中断或进程异常时不能保证已关闭。仅在确认使用自己的耳机、同意本次实验时启动�?)
            .setNegativeButton("取消",null).setPositiveButton("同意并启�?,(d,w)->begin(c)).show();
    }
    private void begin(Connection c){
        if(current!=c||!c.connected||c.closing||c.trial.phase!=HvsSession.Phase.IDLE)return;
        HeadPoseBus.clear();c.trial.begin();c.startedNanos=SystemClock.elapsedRealtimeNanos();status.setText("启动请求排队；等�?2B58 ACK / 2B59");buttons();render(c);
        transmit(c,true);
        ui.postDelayed(()->{if(current==c&&!c.stopQueued)stopTrial(c,false);},TRIAL_MS);
    }
    private void transmit(Connection c,boolean on){
        writer.execute(()->{
            try{
                if(c.closed||c.socket==null)throw new IOException("closed");
                byte[] frame=Protocol.hvsControl(on);
                c.log.add(SystemClock.elapsedRealtime(),true,frame,frame.length);
                OutputStream out=c.socket.getOutputStream();out.write(frame);out.flush();
                post(c,()->{if(on&&c.trial.phase==HvsSession.Phase.START_REQUESTED)status.setText("启动指令已写�?SPP，等待耳机回复");});
            }catch(IOException|SecurityException e){
                post(c,()->{if(!c.stopQueued||!on){c.trial.uncertain();HeadPoseBus.clear();closeBridge(c);status.setText("发送失败，耳机开关状态未�?);render(c);buttons();}});
            }
        });
    }
    private void stopTrial(Connection c,boolean disconnect){
        if(current!=c)return;
        if(disconnect)c.closing=true;closeBridge(c);
        if(!c.connected||c.trial.phase==HvsSession.Phase.IDLE){if(disconnect){c.close();finish(c,"已断开");}return;}
        if(!c.stopQueued){
            c.stopQueued=true;HeadPoseBus.clear();c.trial.stop();
            status.setText("尝试停止 HVS，等待回�?);transmit(c,false);render(c);
            ui.postDelayed(()->{
                if(current!=c)return;
                if(c.trial.phase==HvsSession.Phase.STOP_REQUESTED){c.trial.uncertain();status.setText("停止响应超时；状态未�?);render(c);}
                if(c.closing||c.trial.phase==HvsSession.Phase.UNCERTAIN){c.close();finish(c,"已断开；请查看停止结果");}
                buttons();
            },3000);
        }else if(disconnect){
            ui.postDelayed(()->{if(current==c){c.close();finish(c,"已断开；请查看停止结果");}},3000);
        }
        buttons();
    }
    private void finish(Connection c,String message){
        if(current!=c)return;
        if(c.trial.active()||c.trial.phase==HvsSession.Phase.STOP_REQUESTED)c.trial.uncertain();
        closeBridge(c);c.close();HeadPoseBus.clear();render(c);current=null;status.setText(message);buttons();
    }
    private void render(Connection c){
        HvsSession t=c.trial;
        result.setText("实验状态："+t.phase+"\n启动 ACK�?+(t.startAck==null?"未收�?:t.startAck)+"�? 仅代表接受）"
            +"\n停止 ACK 候选："+(t.stopAck==null?"未收�?:t.stopAck)+"（迟到的启动回复无法排除�?
            +"\n启动前姿�?"+t.preStart+"；有效模长帧="+t.frames+"；递增序号="+t.advancing
            +"；重�?"+t.duplicate+"；乱�?"+t.reordered+"；序号缺�?"+t.missing+"；异常模�?"+t.invalidNorm+"；停止后�?"+t.postStop
            +"\n观测速率="+String.format(Locale.ROOT,"%.1f Hz",t.rate())+"；最大相对角="+String.format(Locale.ROOT,"%.1f°",t.maxAngle)
            +"\n旋转数据变化证据�?+(t.motionObserved()?"已观察到；仍需与动作对�?:"不足")
            +"\n不代表空间音频已实现�?);
    }
    private void openHeadTrackedAudio(){
        Connection c=current;HeadPoseBus.Snapshot pose=HeadPoseBus.latest();
        if(c==null||!c.connected||c.trial.phase!=HvsSession.Phase.OBSERVING||pose==null
            ||SystemClock.elapsedRealtimeNanos()-pose.timestampNanos>500_000_000L){
            status.setText("需要先连接耳机、手动启�?HVS，并收到新鲜的真实姿态数�?);return;
        }
        handoffToAudio=true;
        try{startActivity(new Intent(this,HeadTrackedAudioActivity.class));}
        catch(RuntimeException e){handoffToAudio=false;status.setText("无法打开音频实验�?+e.getClass().getSimpleName());}
    }
    private void checkSpatializer(){
        if(Build.VERSION.SDK_INT<32){audio.setText("Android 系统 Spatializer API 不可�?);return;}
        try{AudioManager m=getSystemService(AudioManager.class);Spatializer s=m.getSpatializer();
            String tracker=Build.VERSION.SDK_INT>=33?String.valueOf(s.isHeadTrackerAvailable()):"API 不支�?;
            audio.setText("当前系统音频路由（只读）\n可用="+s.isAvailable()+"；启�?"+s.isEnabled()+"；系统识别头部跟踪器="+tracker+"\n不是耳机端渲染证明�?);
        }catch(RuntimeException e){audio.setText("系统空间音频查询失败�?+e.getClass().getSimpleName());}
    }
    private void post(Connection c,Runnable r){ui.post(()->{if(!destroyed&&current==c)r.run();});}
    @Override protected void onResume(){super.onResume();handoffToAudio=false;}
    @Override protected void onStop(){super.onStop();Connection c=current;if(c!=null){closeBridge(c);if(!handoffToAudio)stopTrial(c,true);}}
    @Override protected void onDestroy(){super.onDestroy();destroyed=true;Connection c=current;if(c!=null){stopTrial(c,true);ui.postDelayed(c::close,3500);}writer.shutdown();readers.shutdown();}
}
