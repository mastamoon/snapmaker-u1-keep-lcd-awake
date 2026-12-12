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

## Updates

This mod is managed through **Moonraker Update Manager** (`lcd_keep_awake`). When a new release is published, you can update directly from **Machine → Update Manager** in Mainsail or Fluidd.
