#!/system/bin/sh
MODDIR=${0%/*}
mkdir -p /data/adb/freebuds-headtracker
chmod 0700 /data/adb/freebuds-headtracker
echo "$MODDIR/system/bin/freebuds-headtracker" > /data/adb/freebuds-headtracker/daemon.path
chmod 0600 /data/adb/freebuds-headtracker/daemon.path
# Deliberately no automatic daemon launch; explicit user-authorized start is required.
