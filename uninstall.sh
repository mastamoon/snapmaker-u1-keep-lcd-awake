#!/bin/sh
set -e

echo "Uninstalling Snapmaker U1 Keep LCD Awake..."

if [ -x /etc/init.d/S99lcd-keep-awake ]; then
    /etc/init.d/S99lcd-keep-awake stop || true
fi

rm -f /etc/init.d/S99lcd-keep-awake \
      /usr/local/lcd-keep-awake/lcd-keep-awake.py \
      /usr/local/share/firmware-config/functions/21_settings_print_preferences_lcd_awake.yaml \
      /oem/printer_data/config/extended/lcd_keep_awake.enabled

if [ -x /etc/init.d/S99firmware-config ]; then
    /etc/init.d/S99firmware-config restart || true
fi

echo "Uninstalled."
