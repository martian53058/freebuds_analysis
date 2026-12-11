#!/system/bin/sh
# KernelSU late_start: keep a dormant request reader outside WebUI's app cgroup.
# The worker never changes cgroups, freezer policy, audio routing, or preferences.
set -eu
umask 077
[ "$(id -u)" = 0 ] || exit 2
if grep -qE '^[0-9]+:[^:]*:/apps(/|$)' /proc/self/cgroup; then
  exit 3
fi
MODDIR=$(CDPATH= cd -- "${0%/*}" && pwd)
STATE=/data/adb/freebuds_hvs_webui
[ ! -L "$STATE" ] || exit 4
mkdir -p "$STATE"
chmod 700 "$STATE"
: > "$STATE/melody-relay" || exit 4
BOOT=$(cat /proc/sys/kernel/random/boot_id)
[ -n "$BOOT" ] || exit 4
# Clear only this module's abandoned lock from a previous boot.
if [ "$(cat "$STATE/service.boot" 2>/dev/null || true)" != "$BOOT" ]; then
  rmdir "$STATE/lock" 2>/dev/null || true
  if [ -f "$STATE/last.log" ]; then mv -f "$STATE/last.log" "$STATE/previous-boot.log"; fi
  rm -f "$STATE/auto-status"
  rm -f "$STATE/accessory.owner" "$STATE/accessory.request" "$STATE/accessory.result" "$STATE/accessory.state"
  rm -f "$STATE/stop" "$STATE/attempt-stop" "$STATE/auto-active" "$STATE/auto-snooze" "$STATE/transport-reset"
fi
FIFO="$STATE/service.fifo"
rm -f "$FIFO"
mkfifo "$FIFO"
chmod 600 "$FIFO"

# The KernelSU late_start hook starts outside the application process group.
# Opening both ends keeps the read asleep while there is no writer.
(
  exec 3<>"$FIFO"
  printf '%s\n' "$BOOT" >"$STATE/service.boot"
  watcher=
  ensure_watch() {
    if [ -z "$watcher" ] || ! kill -0 "$watcher" 2>/dev/null; then
      (
        # The supervisor only exists while enrolled. Restart a dead watcher
        # on its own, without opening another recorder or polling app state.
        delay=2
        while [ -s "$STATE/auto-target" ] && [ ! -e "$MODDIR/disable" ] && [ ! -e "$MODDIR/remove" ]; do
          "$MODDIR/bin/auto-ctl" watch || true
          [ -s "$STATE/auto-target" ] && [ ! -e "$MODDIR/disable" ] && [ ! -e "$MODDIR/remove" ] || break
          sleep "$delay"
          if [ "$delay" -lt 16 ]; then delay=$((delay*2)); fi
        done
      ) </dev/null >/dev/null 2>&1 3<&- &
      watcher=$!
    fi
  }
  if [ -f "$STATE/auto-target" ]; then ensure_watch; fi
  while IFS= read -r action <&3; do
    [ ! -e "$MODDIR/disable" ] && [ ! -e "$MODDIR/remove" ] || exit 0
    case "$action" in
      watch) ensure_watch ;;
      listen)
        # The worker itself claims the stable lease and can reclaim an
        # abandoned legacy lock directory, even on the same boot.
        "$MODDIR/bin/web-ctl" listen </dev/null >/dev/null 2>&1 3<&- &
        ;;
    esac
  done
) </dev/null >/dev/null 2>&1 &
