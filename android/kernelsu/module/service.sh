#!/system/bin/sh
# Intentionally does not auto-start. The app/owner must start the bridge.
MODDIR=${0%/*}
mkdir -p /data/adb/freebuds-headtracker
chmod 0700 /data/adb/freebuds-headtracker
# Record the installed binary location for explicit root launch.
echo "$MODDIR/freebuds-headtracker" > /data/adb/freebuds-headtracker/daemon.path
chmod 0600 /data/adb/freebuds-headtracker/daemon.path
