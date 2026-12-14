#!/bin/sh
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT_SRC="$SCRIPT_DIR/root"

if command -v curl >/dev/null 2>&1 && curl -fsS "http://127.0.0.1:7125/printer/objects/query?print_stats" 2>/dev/null | grep -q '"state": *"printing"'; then
    echo "Error: A print is currently in progress. Please wait until it finishes." >&2
    exit 1
fi

echo "Installing Snapmaker U1 Keep LCD Awake..."

mkdir -p /etc/init.d \
         /usr/local/lcd-keep-awake \
         /oem/printer_data/config/extended

cp "$ROOT_SRC/etc/init.d/S99lcd-keep-awake" /etc/init.d/S99lcd-keep-awake
cp "$ROOT_SRC/usr/local/lcd-keep-awake/lcd-keep-awake.py" /usr/local/lcd-keep-awake/lcd-keep-awake.py

if [ ! -f /usr/local/lcd-keep-awake/release_info.json ]; then
    VERSION=""
    if [ -f "$SCRIPT_DIR/release_info.json" ]; then
        cp "$SCRIPT_DIR/release_info.json" /usr/local/lcd-keep-awake/release_info.json
    else
        if command -v curl >/dev/null 2>&1; then
            VERSION="$(curl -fsSL "https://api.github.com/repos/mastamoon/snapmaker-u1-keep-lcd-awake/releases/latest" 2>/dev/null | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n 1)"
        fi
        [ -n "$VERSION" ] || VERSION="v1.0.0"
        cat << RINFO > /usr/local/lcd-keep-awake/release_info.json
{
  "project_name": "snapmaker-u1-keep-lcd-awake",
  "project_owner": "mastamoon",
  "version": "$VERSION"
}
RINFO
    fi
fi

chmod 755 /usr/local/lcd-keep-awake /etc/init.d/S99lcd-keep-awake /usr/local/lcd-keep-awake/lcd-keep-awake.py
chmod 644 /usr/local/lcd-keep-awake/release_info.json

chown -hR root:root /usr/local/lcd-keep-awake 2>/dev/null || true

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

if [ -d /oem/printer_data/config/extended/moonraker ]; then
    if ! grep -rq '^\[update_manager lcd_keep_awake\]' /oem/printer_data/config/extended/moonraker/ 2>/dev/null; then
    cat << 'MRMOD' > /oem/printer_data/config/extended/moonraker/lcd_keep_awake.cfg
[update_manager lcd_keep_awake]
type: zip
channel: stable
repo: mastamoon/snapmaker-u1-keep-lcd-awake
path: /usr/local/lcd-keep-awake
is_system_service: False
MRMOD
        chmod 644 /oem/printer_data/config/extended/moonraker/lcd_keep_awake.cfg
    fi
    for s in /etc/init.d/*moonraker*; do [ -x "$s" ] && "$s" restart || true; done
elif [ -f /oem/printer_data/config/moonraker.conf ]; then
    grep -q '^\[update_manager\]' /oem/printer_data/config/moonraker.conf || cat << 'MRBASE' >> /oem/printer_data/config/moonraker.conf

[update_manager]
enable_system_updates: False
MRBASE
    grep -q '^\[update_manager lcd_keep_awake\]' /oem/printer_data/config/moonraker.conf || cat << 'MRMOD' >> /oem/printer_data/config/moonraker.conf

[update_manager lcd_keep_awake]
type: zip
channel: stable
repo: mastamoon/snapmaker-u1-keep-lcd-awake
path: /usr/local/lcd-keep-awake
is_system_service: False
MRMOD
    for s in /etc/init.d/*moonraker*; do [ -x "$s" ] && "$s" restart || true; done
fi

/etc/init.d/S99lcd-keep-awake restart

echo "Done! Touchscreen will stay awake during active prints."
