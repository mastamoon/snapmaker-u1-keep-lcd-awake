# Snapmaker U1 Keep LCD Awake

Prevents the **Snapmaker U1** touchscreen from sleeping while a print is actively running, and automatically restores normal screen sleep once the print finishes, pauses, or stops.

## How It Works
- Polls Moonraker (`print_stats.state`) every 15 seconds.
- When `state == "printing"` and enabled, sends a lightweight non-destructive touch wake event to `/dev/input/event0` every 45 seconds so the LCD backlight stays active.
- Works on both **paxx12 Extended Firmware** (adds a toggle under *Firmware Config → Print Preferences*) and **stock Snapmaker U1 firmware** (with SSH enabled).

## Installation (via SSH)

    mkdir -p /oem/printer_data/mods
    cd /oem/printer_data/mods
    git clone https://github.com/mastamoon/snapmaker-u1-keep-lcd-awake.git
    sh /oem/printer_data/mods/snapmaker-u1-keep-lcd-awake/install.sh

## Toggling On / Off

- **Extended Firmware:** Open **Firmware Config → Print Preferences → Keep Screen Awake During Print** and choose **Enabled** or **Disabled**.
- **Stock Firmware (via SSH):** The installer enables it automatically. You can toggle it at any time without uninstalling:

    # Enable
    touch /oem/printer_data/config/extended/lcd_keep_awake.enabled

    # Disable
    rm -f /oem/printer_data/config/extended/lcd_keep_awake.enabled

## Optional: Moonraker Update Manager

Add this to `/oem/printer_data/config/moonraker.conf` to update directly from Mainsail or Fluidd:

    [update_manager lcd_keep_awake]
    type: git_repo
    path: /oem/printer_data/mods/snapmaker-u1-keep-lcd-awake
    origin: https://github.com/mastamoon/snapmaker-u1-keep-lcd-awake.git
    primary_branch: main
    install_script: install.sh
    managed_services: lcd-keep-awake

## Uninstall

    sh /oem/printer_data/mods/snapmaker-u1-keep-lcd-awake/uninstall.sh
