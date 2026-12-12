# Keep Screen Awake During Print for Snapmaker U1

Automatically prevents the Snapmaker U1 touchscreen from sleeping while a print is actively running, then restores normal screen sleep behavior once the print finishes, pauses, or is cancelled.

## What It Does

- **Monitors active print state** in the background via Moonraker/Klipper.
- **Keeps the touchscreen awake** for the duration of an active print so you can glance at progress, temperatures, and layer status without waking the display.
- **Restores normal screen sleep** automatically when the printer returns to standby or finishes a job, preventing unnecessary screen burn-in and power draw.
- **Lightweight & isolated**: Runs as a minimal background service outside the `firmware-config` memory cgroup.

---

## Enabling in Firmware Config

Toggle the feature from **Firmware Config → PRINT PREFERENCES**:

![Keep Screen Awake During Print Toggle](docs/images/firmware-config-toggle.png)

- **Enabled**: Starts the `lcd-keep-awake` background service and registers `lcd_keep_awake` in Moonraker's Update Manager.
- **Disabled**: Stops the service, restores standard touchscreen sleep behavior, and removes the Update Manager entry.

---

---

## Manual Installation (via SSH)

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
