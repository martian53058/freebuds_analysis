package org.freebuds.research;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import android.view.WindowManager;
import android.widget.*;
import java.util.Locale;

/** Native app-local head-tracked stereo WAV demonstration. */
public final class HeadTrackedAudioActivity extends Activity {
    private static final int PICK_AUDIO=41;
    private final Handler handler=new Handler(Looper.getMainLooper());
    private Uri selected;
    private Spinner axis,direction;
    private TextView fileState,poseState,playState;
    private Button play;
    private HeadTrackedWavPlayer player;
    private final Runnable refresh=new Runnable(){@Override public void run(){updatePose();handler.postDelayed(this,300);}};

    @Override protected void onCreate(Bundle state){
        super.onCreate(state);getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        ScrollView scroll=new ScrollView(this);LinearLayout root=new LinearLayout(this);root.setOrientation(1);root.setPadding(24,36,24,24);scroll.addView(root);setContentView(scroll);
        TextView title=new TextView(this);title.setText("FreeBuds Pro 3 · 头部追踪音频实验");title.setTextSize(23);root.addView(title);
        addText(root,"本页面只处理本应用选择的 PCM16 双声道 WAV 文件。它使用耳机真实 HVS 姿态控制一个简化的虚拟立体声场，通过 Android AudioTrack 输出到当前音频路由。不能处理 Spotify、系统音乐或其他 App 的声音，也不是系统级 Spatializer。");
        fileState=addText(root,"尚未选择 WAV 文件");
        addButton(root,"选择 PCM16 双声道 WAV",this::chooseFile);
        addText(root,"头部转动轴尚未从固件坐标系完成标定，请先选择你实测的 yaw 轴和方向；不提供猜测默认值。");
        axis=new Spinner(this);axis.setAdapter(new ArrayAdapter<>(this,android.R.layout.simple_spinner_dropdown_item,new String[]{"请选择 yaw 轴","X","Y","Z"}));root.addView(axis);
        direction=new Spinner(this);direction.setAdapter(new ArrayAdapter<>(this,android.R.layout.simple_spinner_dropdown_item,new String[]{"请选择方向","正向","反向"}));root.addView(direction);
        poseState=addText(root,"等待 HVS 姿态数据");
        playState=addText(root,"音频尚未播放");
        play=addButton(root,"开始头部追踪音频",this::startPlayback);play.setEnabled(false);
        addButton(root,"停止音频",this::stopPlayback);
        addButton(root,"返回 HVS 控制页",this::finish);
        addText(root,"当前算法为工程验证用的简化声场：左右虚拟声源 ±30°、等功率声像、最大约 0.65 ms 耳间延迟。不是完整 HRTF，不模拟仰角/前后定位，也不代表已达到商业空间音频效果。HVS 当前每次试验仍有 30 秒自动停止限制。");
        updatePose();
    }
    private TextView addText(LinearLayout root,String value){TextView t=new TextView(this);t.setText(value);t.setTextSize(15);t.setPadding(0,10,0,10);root.addView(t);return t;}
    private Button addButton(LinearLayout root,String value,Runnable action){Button b=new Button(this);b.setText(value);b.setOnClickListener(v->action.run());root.addView(b);return b;}
    private void chooseFile(){
        Intent i=new Intent(Intent.ACTION_OPEN_DOCUMENT);i.addCategory(Intent.CATEGORY_OPENABLE);i.setType("audio/*");startActivityForResult(i,PICK_AUDIO);
    }
    @Override protected void onActivityResult(int request,int resultCode,Intent data){
        super.onActivityResult(request,resultCode,data);
        if(request==PICK_AUDIO&&resultCode==RESULT_OK&&data!=null&&data.getData()!=null){
            selected=data.getData();
            try{getContentResolver().takePersistableUriPermission(selected,data.getFlags()&Intent.FLAG_GRANT_READ_URI_PERMISSION);}catch(SecurityException ignored){}
            fileState.setText("已选择："+selected.getLastPathSegment()+"（播放时会校验 RIFF/WAVE PCM16 双声道格式）");
            updatePose();
        }
    }
    private void startPlayback(){
        if(player!=null){playState.setText("播放器正在运行");return;}
        if(selected==null){playState.setText("请先选择 WAV 文件");return;}
        if(axis.getSelectedItemPosition()<1||direction.getSelectedItemPosition()<1){playState.setText("必须先选择实测 yaw 轴和方向");return;}
        HeadPoseBus.Snapshot s=HeadPoseBus.latest();
        if(s==null||SystemClock.elapsedRealtimeNanos()-s.timestampNanos>500_000_000L){playState.setText("没有新鲜的耳机姿态数据；请返回 HVS 页面重新启动");return;}
        int selectedAxis=axis.getSelectedItemPosition()-1;float sign=direction.getSelectedItemPosition()==1?1.0f:-1.0f;
        playState.setText("正在启动 AudioTrack；请确认系统音频输出已路由到 FreeBuds Pro 3");
        player=new HeadTrackedWavPlayer(this,selected,selectedAxis,sign,message->runOnUiThread(()->{playState.setText(message);player=null;updatePose();}));
        try{player.start();}catch(RuntimeException e){player=null;playState.setText("播放器启动失败："+e.getClass().getSimpleName());}
    }
    private void stopPlayback(){if(player!=null){player.stop();playState.setText("正在停止音频");}}
    private void updatePose(){
        HeadPoseBus.Snapshot s=HeadPoseBus.latest();
        if(s==null){poseState.setText("尚未收到姿态；请返回 HVS 页面连接耳机并启动 HVS");play.setEnabled(false);return;}
        long age=Math.max(0,(SystemClock.elapsedRealtimeNanos()-s.timestampNanos)/1_000_000L);
        poseState.setText("HVS 姿态新鲜度："+age+" ms\nWXYZ="+String.format(Locale.ROOT,"%.4f, %.4f, %.4f, %.4f",s.wxyz[0],s.wxyz[1],s.wxyz[2],s.wxyz[3]));
        play.setEnabled(age<=500&&selected!=null&&axis.getSelectedItemPosition()>0&&direction.getSelectedItemPosition()>0&&player==null);
    }
    @Override protected void onResume(){super.onResume();handler.post(refresh);}
    @Override protected void onStop(){super.onStop();handler.removeCallbacks(refresh);if(player!=null)player.stop();}
    @Override protected void onDestroy(){super.onDestroy();if(player!=null)player.stop();}
}
