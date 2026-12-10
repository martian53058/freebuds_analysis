#!/system/bin/sh
STATE=/data/adb/freebuds_hvs_webui
[ ! -L "$STATE" ] || exit 0
[ -f "$STATE/compat-trial" ] || exit 0
# Clear only a trial created by this very boot.
if [ "$(cat "$STATE/compat-trial")" = "$(cat /proc/sys/kernel/random/boot_id)" ]; then
  rm -f "$STATE/compat-trial"
fi
