package org.freebuds.research;

import android.Manifest;
import android.app.Activity;
import android.bluetooth.*;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.os.*;
import android.widget.*;
import java.io.*;
import java.util.*;
import java.util.concurrent.*;

public final class MainActivity extends Activity {
    private final Handler ui=new Handler(Looper.getMainLooper());
    private final ExecutorService io=Executors.newCachedThreadPool();
    private final List<BluetoothDevice> devices=new ArrayList<>();
    private final Object lock=new Object();
    private volatile BluetoothSocket socket;
    private int generation=0;
    private boolean connected, simulation;
    private int step;
    private TextView status, data, preview, batteryStatus, ancStatus, simulationStatus, simulationData, operation;
    private final SessionLog sessionLog=new SessionLog(48000);
    private byte[] pendingExport;
    private final Object writeLock=new Object();
    private Spinner picker;
    private ByteArrayOutputStream capture=new ByteArrayOutputStream();
    private static final int CAPTURE_LIMIT=1024*1024;
    private static final UUID SPP=UUID.fromString("00001101-0000-1000-8000-00805f9b34fb");
    private Protocol.Parser model=new Protocol.Parser();
    @Override public void onCreate(Bundle state){
        super.onCreate(state);
        ScrollView scroll=new ScrollView(this);LinearLayout layout=new LinearLayout(this);layout.setOrientation(1);layout.setPadding(24,48,24,24);scroll.addView(layout);setContentView(scroll);
        TextView title=new TextView(this);title.setText("FreeBuds Pro 3 · 头部追踪研究");title.setTextSize(24);layout.addView(title);
        addText(layout,"实验版：静态固件证据 + 离线模拟。真机 HVS 传输、控制、坐标与空间音频尚未验证。本应用只允许公开已验证的电量、降噪状态查询，不发送未验证控制指令。");
        status=addText(layout,"真机 SPP：未连接");
        operation=addText(layout,"操作：等待");
        picker=new Spinner(this);layout.addView(picker);
        button(layout,"加载已配对蓝牙设备",this::refresh);
        button(layout,"连接所选设备（SPP）",this::connect);
        button(layout,"读取电量（只读）",()->sendRead(true));
        button(layout,"读取降噪状态（只读）",()->sendRead(false));
        batteryStatus=addText(layout,"电量：未收到实际响应");
        ancStatus=addText(layout,"降噪：未收到实际响应");
        data=addText(layout,"真实姿态候选：尚未收到");
        button(layout,"断开连接",()->{disconnect();status.setText("真机 SPP：已断开");});
        button(layout,"复制真实收发日志（文本）",()->{
            android.content.ClipboardManager clip=(android.content.ClipboardManager)getSystemService(CLIPBOARD_SERVICE);
            if(clip!=null){clip.setPrimaryClip(android.content.ClipData.newPlainText("FreeBuds RFCOMM",sessionLog.snapshot()));operation.setText("操作：日志已复制，直接粘贴到聊天");}
        });
        button(layout,"导出本次接收字节（本地，最多 1 MiB）",()->{
            synchronized(lock){if(capture.size()==0){operation.setText("操作：尚无接收字节");return;}pendingExport=capture.toByteArray();}
            Intent i=new Intent(Intent.ACTION_CREATE_DOCUMENT);i.setType("application/octet-stream");i.addCategory(Intent.CATEGORY_OPENABLE);i.putExtra(Intent.EXTRA_TITLE,"pro3-rfcomm.bin");startActivityForResult(i,2);
        });
        addText(layout,"离线模型（不会发送蓝牙数据）");
        button(layout,"模拟开启头部追踪",()->setSimulation(true));
        button(layout,"模拟关闭头部追踪",()->setSimulation(false));
        preview=addText(layout,"控制候选：未设置");
        simulationStatus=addText(layout,"离线模拟：未运行");
        simulationData=addText(layout,"模拟数据：无");
    }
    private TextView addText(LinearLayout l,String s){TextView t=new TextView(this);t.setText(s);t.setTextSize(16);t.setPadding(0,12,0,12);l.addView(t);return t;}
    private void button(LinearLayout l,String s,Runnable action){Button b=new Button(this);b.setText(s);b.setOnClickListener(v->action.run());l.addView(b);}
    private boolean permitted(){return Build.VERSION.SDK_INT<31||checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT)==PackageManager.PERMISSION_GRANTED;}
    private void refresh(){
        if(!permitted()){requestPermissions(new String[]{Manifest.permission.BLUETOOTH_CONNECT},1);return;}
        try{
            BluetoothManager manager=getSystemService(BluetoothManager.class);BluetoothAdapter adapter=manager==null?null:manager.getAdapter();
            if(adapter==null||!adapter.isEnabled()){status.setText("请通过系统设置打开蓝牙并配对耳机");return;}
            devices.clear();devices.addAll(adapter.getBondedDevices());
            List<String> labels=new ArrayList<>();for(BluetoothDevice d:devices){String n=d.getName();labels.add(n==null?"未命名设备":n);}
            picker.setAdapter(new ArrayAdapter<>(this,android.R.layout.simple_spinner_dropdown_item,labels));operation.setText("操作：选择你的 FreeBuds Pro 3");
        }catch(SecurityException e){status.setText("蓝牙权限不足");}
    }
    @Override public void onRequestPermissionsResult(int req,String[] perms,int[] results){super.onRequestPermissionsResult(req,perms,results);if(req==1&&permitted())refresh();}
    private void connect(){
        if(!permitted()){refresh();return;}
        int index=picker.getSelectedItemPosition();
        if(index<0||index>=devices.size()){status.setText("请先加载并选择已配对的耳机");return;}
        setSimulation(false);disconnect();BluetoothDevice d=devices.get(index);
        final int token; synchronized(lock){token=++generation;capture.reset();sessionLog.reset(SystemClock.elapsedRealtime());}
        status.setText("真机 SPP：正在连接（15 秒超时）");batteryStatus.setText("电量：未收到实际响应");ancStatus.setText("降噪：未收到实际响应");data.setText("真实姿态候选：尚未收到");
        ui.postDelayed(()->{synchronized(lock){if(generation==token&&!connected){disconnect();status.setText("连接超时；请检查配对和服务");}}},15000);
        io.execute(()->{
            BluetoothSocket local=null;
            try{
                local=d.createRfcommSocketToServiceRecord(SPP);
                synchronized(lock){if(generation!=token){local.close();return;}socket=local;}
                local.connect();
                synchronized(lock){if(generation!=token)return;connected=true;}
                post(token,()->status.setText("SPP 已连接；可手动发起已知只读查询"));
                Protocol.Parser parser=new Protocol.Parser();byte[] b=new byte[4096];InputStream input=local.getInputStream();int n;
                long lastUpdate=0;
                while((n=input.read(b))!=-1){
                    synchronized(lock){if(generation!=token)break;int available=Math.min(n,CAPTURE_LIMIT-capture.size());if(available>0)capture.write(b,0,available);sessionLog.add(SystemClock.elapsedRealtime(),false,b,n);}
                    List<Protocol.Pose> received=parser.feed(b,n);long now=SystemClock.elapsedRealtime();
                    if(now-lastUpdate>=100||parser.lastReadReply!=null||!received.isEmpty()){lastUpdate=now;String stats=parser.summary();String batteryReply=parser.lastBatteryReply,ancReply=parser.lastAncReply;parser.lastReadReply=null;parser.lastBatteryReply=null;parser.lastAncReply=null;Protocol.Pose p=received.isEmpty()?null:received.get(received.size()-1);
                        post(token,()->{status.setText("实际接收（HVS 语义未验证） "+stats);if(p!=null)showPose(p,false);if(batteryReply!=null)batteryStatus.setText("电量 · 真机响应："+batteryReply);if(ancReply!=null)ancStatus.setText("降噪 · 真机响应："+ancReply);});}
                }
                post(token,()->status.setText("远端关闭连接"));
            }catch(IOException|SecurityException e){post(token,()->status.setText("SPP 连接 / 接收失败："+e.getClass().getSimpleName()));}
            finally{if(local!=null)try{local.close();}catch(IOException ignored){}synchronized(lock){if(generation==token){socket=null;connected=false;}}}
        });
    }
    private void sendRead(boolean battery){
        final BluetoothSocket s;final int token;
        synchronized(lock){if(!connected||socket==null){status.setText("请先连接耳机");return;}s=socket;token=generation;}
        io.execute(()->{try{synchronized(writeLock){byte[] frame=Protocol.readQuery(battery);s.getOutputStream().write(frame);s.getOutputStream().flush();synchronized(lock){if(generation==token)sessionLog.add(SystemClock.elapsedRealtime(),true,frame,frame.length);}}post(token,()->operation.setText("操作：已发送只读查询，等待响应"));}
            catch(IOException|SecurityException e){post(token,()->operation.setText("操作：只读查询失败："+e.getClass().getSimpleName()));}});
    }
    private void post(int token,Runnable action){ui.post(()->{synchronized(lock){if(generation==token)action.run();}});}
    private void disconnect(){BluetoothSocket previous; synchronized(lock){generation++;connected=false;previous=socket;socket=null;}if(previous!=null)try{previous.close();}catch(IOException ignored){}}
    private void setSimulation(boolean on){
        simulation=on;ui.removeCallbacks(tick);preview.setText("离线候选体："+Protocol.hex(Protocol.controlFixture(on))+" / "+Protocol.hex(Protocol.direct(Protocol.controlFixture(on)))+"（未发送）");
        if(on){step=0;model=new Protocol.Parser();simulationStatus.setText("离线模拟：运行中（真机连接保持独立）");ui.post(tick);}else{simulationStatus.setText("离线模拟：已停止");simulationData.setText("模拟数据：无");}
    }
    private final Runnable tick=new Runnable(){public void run(){if(!simulation)return;double a=step*0.025;byte[] frame=Protocol.direct(Protocol.poseFixture(step,new float[]{(float)Math.cos(a),0,0,(float)Math.sin(a)}));for(Protocol.Pose p:model.feed(frame,frame.length))showPose(p,true);step++;ui.postDelayed(this,50);}};
    private void showPose(Protocol.Pose p,boolean synthetic){(synthetic?simulationData:data).setText((synthetic?"模拟数据（不来自耳机）":"实际接收候选（尚未确认语义）")+"\n"+p.route+"\nopaque="+Protocol.hex(p.opaque)+"\n四分量 "+Arrays.toString(p.values)+"\n模长 "+String.format(Locale.ROOT,"%.6f",p.norm())+"\n轴顺序及坐标系尚未确定");}
    @Override protected void onActivityResult(int r,int c,Intent i){super.onActivityResult(r,c,i);if(r==2&&c==RESULT_OK&&i!=null&&i.getData()!=null){byte[] bytes=pendingExport;pendingExport=null;if(bytes==null)return;try(OutputStream out=getContentResolver().openOutputStream(i.getData())){if(out==null)throw new IOException("no output");out.write(bytes);operation.setText("操作：已保存 "+bytes.length+" 字节至选择的本地文件");}catch(IOException|SecurityException e){operation.setText("操作：导出失败");}}}
    @Override protected void onStop(){super.onStop();setSimulation(false);disconnect();status.setText("真机 SPP：已因应用离开前台而断开");}
    @Override protected void onDestroy(){super.onDestroy();ui.removeCallbacksAndMessages(null);io.shutdownNow();}
}
