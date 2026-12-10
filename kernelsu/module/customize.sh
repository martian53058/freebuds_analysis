# Sourced by the KernelSU module installer.
SKIPMOUNT=true
[ "$(getprop ro.product.model)" = PJZ110 ] || abort "! Only OnePlus 13 PJZ110 is supported"
[ "$(getprop ro.build.version.sdk)" = 37 ] || abort "! Only Android 17 (SDK 37) is supported"
case ",$(getprop ro.product.cpu.abilist)," in
  *,arm64-v8a,*) ;;
  *) abort "! ARM64 support is required" ;;
esac
[ -s "$MODPATH/bin/freebuds-hid-bridge" ] || abort "! Bridge binary is missing"
set_perm "$MODPATH/bin" 0 0 0755
set_perm "$MODPATH/bin/freebuds-hid-bridge" 0 0 0755
touch "$MODPATH/skip_mount" || abort "! Could not set skip_mount"
ui_print "- Passive module installed. Activation is manual."
if [ -f "$MODPATH/bin/web-ctl" ]; then
  [ -s "$MODPATH/lib/web-backend.jar" ] || abort "! WebUI backend is missing"
  set_perm "$MODPATH/bin/web-ctl" 0 0 0755
  [ -s "$MODPATH/service.sh" ] || abort "! Module worker is missing"
  [ -s "$MODPATH/bin/auto-ctl" ] || abort "! Auto-resume control is missing"
  set_perm "$MODPATH/bin/auto-ctl" 0 0 0755
  set_perm "$MODPATH/service.sh" 0 0 0755
  for helper in bin/compat-ctl bin/prepare-rates bin/prepare-apps post-fs-data.sh boot-completed.sh; do
    [ -s "$MODPATH/$helper" ] || abort "! Compatibility helper missing: $helper"
    set_perm "$MODPATH/$helper" 0 0 0755
  done
fi
