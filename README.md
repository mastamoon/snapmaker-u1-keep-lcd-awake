# Snapmaker U1 Keep LCD Awake

Prevents the **Snapmaker U1** touchscreen from sleeping while a print is actively running, and automatically restores normal screen sleep once the print finishes, pauses, or stops.

## How It Works
- Polls Moonraker (`print_stats.state`) every 15 seconds.
- When `state == "printing"` and enabled, sends a lightweight non-destructive touch wake event to `/dev/input/event0` every 45 seconds so the LCD backlight stays active.
- Works on both **paxx12 Extended Firmware** (adds a toggle under *Firmware Config → Print Preferences*) and **stock Snapmaker U1 firmware** (with SSH enabled).

## Installation (via SSH)

```sh
mkdir -p /oem/printer_data/mods
cd /oem/printer_data/mods
rm -rf snapmaker-u1-keep-lcd-awake && mkdir -p snapmaker-u1-keep-lcd-awake && \
curl -fsSL https://github.com/mastamoon/snapmaker-u1-keep-lcd-awake/archive/refs/heads/main.tar.gz | \
tar -xz --strip-components=1 -C snapmaker-u1-keep-lcd-awake
sh /oem/printer_data/mods/snapmaker-u1-keep-lcd-awake/install.sh
```

## Toggling On / Off

- **Extended Firmware:** Open **Firmware Config → Print Preferences → Keep Screen Awake During Print** and choose **Enabled** or **Disabled**.
- **Stock Firmware (via SSH):** The installer enables it automatically. You can toggle it at any time without uninstalling:

```sh
# Enable
touch /oem/printer_data/config/extended/lcd_keep_awake.enabled

# Disable
rm -f /oem/printer_data/config/extended/lcd_keep_awake.enabled
```

## Moonraker Update Manager

`install.sh` automatically registers `lcd_keep_awake` in `/oem/printer_data/config/moonraker.conf` using Moonraker's `zip` updater so you can install future releases directly from **Machine → Update Manager** in Mainsail or Fluidd:

```ini
[update_manager]
enable_system_updates: False

[update_manager lcd_keep_awake]
type: zip
channel: stable
repo: mastamoon/snapmaker-u1-keep-lcd-awake
path: /usr/local/lcd-keep-awake
is_system_service: False
```

## Uninstall

```sh
sh /oem/printer_data/mods/snapmaker-u1-keep-lcd-awake/uninstall.sh
```
