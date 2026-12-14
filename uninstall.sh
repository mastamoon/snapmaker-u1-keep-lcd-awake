#!/bin/sh
set -e

if command -v curl >/dev/null 2>&1 && curl -fsS "http://127.0.0.1:7125/printer/objects/query?print_stats" 2>/dev/null | grep -q '"state": *"printing"'; then
    echo "Error: A print is currently in progress. Please wait until it finishes." >&2
    exit 1
fi

echo "Uninstalling Snapmaker U1 Keep LCD Awake..."

if [ -x /etc/init.d/S99lcd-keep-awake ]; then
    /etc/init.d/S99lcd-keep-awake stop || true
fi

python3 -c '
import re
try:
    mp="/oem/printer_data/config/moonraker.conf"
    ms=open(mp,"r",encoding="utf-8").read()
    ms2=re.sub(r"\n*\[update_manager lcd_keep_awake\][\s\S]*?(?=\n\[|\Z)","",ms).rstrip()+"\n"
    if ms2 != ms:
        open(mp,"w",encoding="utf-8").write(ms2)
except FileNotFoundError:
    pass
'

rm -f /etc/init.d/S99lcd-keep-awake \
      /usr/local/lcd-keep-awake/lcd-keep-awake.py \
      /usr/local/share/firmware-config/functions/21_settings_print_preferences_lcd_awake.yaml \
      /oem/printer_data/config/extended/lcd_keep_awake.enabled

rm -rf /usr/local/lcd-keep-awake /oem/printer_data/config/extended/moonraker/lcd_keep_awake.cfg

if [ -x /etc/init.d/S99firmware-config ]; then
    /etc/init.d/S99firmware-config restart || true
fi

for s in /etc/init.d/*moonraker*; do [ -x "$s" ] && "$s" restart || true; done

echo "Uninstalled."
