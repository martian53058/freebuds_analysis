#!/system/bin/sh
MOD=$(CDPATH= cd -- "${0%/*}" && pwd)
# No settings writes or mounts in the WebUI process.
"$MOD/bin/compat-ctl" boot >/dev/null 2>&1 || true
