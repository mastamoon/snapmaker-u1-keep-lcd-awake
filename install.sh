#!/bin/sh
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_SRC="$SCRIPT_DIR/root"

echo "Installing Snapmaker U1 Keep LCD Awake..."

mkdir -p /etc/init.d \
         /usr/local/lcd-keep-awake \
         /oem/printer_data/config/extended

cp "$ROOT_SRC/etc/init.d/S99lcd-keep-awake" /etc/init.d/S99lcd-keep-awake
cp "$ROOT_SRC/usr/local/lcd-keep-awake/lcd-keep-awake.py" /usr/local/lcd-keep-awake/lcd-keep-awake.py

chmod 755 /etc/init.d/S99lcd-keep-awake /usr/local/lcd-keep-awake/lcd-keep-awake.py

if [ -d /usr/local/share/firmware-config/functions ]; then
    echo "Detected Extended Firmware Config UI; installing setting card..."
    cp "$ROOT_SRC/usr/local/share/firmware-config/functions/21_settings_print_preferences_lcd_awake.yaml" /usr/local/share/firmware-config/functions/
    chmod 644 /usr/local/share/firmware-config/functions/21_settings_print_preferences_lcd_awake.yaml
    if [ -x /etc/init.d/S99firmware-config ]; then
        /etc/init.d/S99firmware-config restart || true
    fi
else
    echo "Stock firmware environment detected; enabling Keep Screen Awake..."
    touch /oem/printer_data/config/extended/lcd_keep_awake.enabled
    chmod 644 /oem/printer_data/config/extended/lcd_keep_awake.enabled
fi

/etc/init.d/S99lcd-keep-awake restart

echo "Done! Touchscreen will stay awake during active prints."
