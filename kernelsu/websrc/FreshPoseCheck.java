package org.freebuds.research;

import android.os.SystemClock;
import java.io.BufferedReader;
import java.io.Reader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.util.concurrent.TimeUnit;
import java.util.regex.Pattern;
import java.util.regex.Matcher;

/** On-demand verification from SensorService, without writing poses or polling at idle. */
final class FreshPoseCheck {
  private static final Pattern HEADER=Pattern.compile("^FreeBuds HVS Bridge: last (\\d{1,3}) events\\s*$");
  private static final Pattern EVENT=Pattern.compile("^\\s*\\d+\\s+\\(ts=(\\d{1,10})\\.(\\d{1,9}),\\s*wall=");
  static long latest(Reader source) throws IOException {
    BufferedReader lines=new BufferedReader(source);
    String line;
    boolean seen=false;
    int remaining=0;
    long latest=-1;
    for(int i=0;i<20000 && (line=lines.readLine())!=null;i++) {
      Matcher header=HEADER.matcher(line);
      if(header.matches()) {
        if(seen)return -1;
        seen=true;
        remaining=Integer.parseInt(header.group(1));
        if(remaining==0 || remaining>64)return -1;
        continue;
      }
      if(remaining==0)continue;
      Matcher event=EVENT.matcher(line);
      if(!event.find())return -1;
      long seconds=Long.parseLong(event.group(1));
      if(seconds>9_000_000_000L)return -1;
      long ns=Long.parseLong((event.group(2)+"000000000").substring(0,9));
      latest=Math.max(latest,seconds*1_000_000_000L+ns);
      remaining--;
    }
    return seen&&remaining==0?latest:-1;
  }
  static boolean fresh(long sample,long now) {
    return sample>0 && now>=sample && now-sample<=120_000_000L;
  }
  static boolean isFreshNow() {
    Process proc=null;
    try {
      proc=new ProcessBuilder("/system/bin/dumpsys","-t","1","sensorservice").redirectErrorStream(true).start();
      long last;
      try(Reader input=new InputStreamReader(proc.getInputStream(),java.nio.charset.StandardCharsets.UTF_8)) {
        last=latest(input);
      }
      return proc.waitFor(350,TimeUnit.MILLISECONDS) && proc.exitValue()==0 &&
          fresh(last,SystemClock.elapsedRealtimeNanos());
    } catch(Exception unavailable) {
      return false;
    } finally {
      if(proc!=null&&proc.isAlive())proc.destroy();
    }
  }
  public static void main(String[] args) {
    System.out.println("fresh_sensor_pose="+isFreshNow());
  }
}