# 1. Boot from USB and return to stock
Board: RV1106G (Cortex-A7, 1 core, 212 MB RAM, kernel 5.10, busybox, no swap, no IPv6, no `/dev/net/tun`). I started from [Rinkhals](https://github.com/jbatonnet/Rinkhals) (root SSH on stock) and hooked in after it.

## Idea
- Stick: ext4, label `debian`, Debian trixie armhf. Run via `chroot`, no systemd (services are launched by a script).
- Hook in `/userdata/app/gk/start.sh` (after `killall adbd`), original saved first:
  `[ ! -f /useremain/pk/disable ] && [ -x /useremain/pk/boot.sh ] && /useremain/pk/boot.sh && exit 0`
- `scripts/boot.sh`: waits up to 15 s for `/dev/sda1`, mounts it, checks Klipper and `sh -n main.sh`; if anything fails it `exit 1` and stock boots. A 240 s watchdog (wifi IP + Moonraker + SSH :22) creates `/useremain/pk/disable` and reboots into stock if the custom system did not come up.
- `scripts/main.sh` (my copy, to adapt; lives in `/useremain/pk/`; GuppyV launch line unverified): set clock, kill stock processes, bind mounts, start Kalico, Moonraker, lighttpd, dropbear, wifi (`insmod /oem/usr/ko/{cfg80211,RTL8723DS}.ko` + wpa_supplicant + udhcpc), GuppyScreen.
- `unset LD_LIBRARY_PATH` first: stock exports its own libs and breaks `curl` inside the chroot.

## Modes
| Situation | Result |
|---|---|
| Stick in | Kalico (MCUs flashed with Kalico by `mcu_auto.sh`) |
| Stick out, or `touch /useremain/pk/disable` | Stock (+Rinkhals) |
To go back to custom: `rm /useremain/pk/disable` and reboot. Boot takes ~40 s.

## MCU firmware switch
`scripts/mcu_auto.sh` flashes the right firmware on each MCU (Kalico or the stock-compatible fork) when the mode changes, 20–40 s per MCU. Disable: `touch /useremain/pk/mcu_auto.off`. Always ask Katapult first (`katapult_probe.py`), only then use `mcu_id.py`.

## Services notes
Moonraker needs Klipper in a venv; use `provider: supervisord_cli` with the fake `scripts/supervisorctl` to get the service menu in Mainsail. lighttpd needs `server.max-read-idle = 3600` or Mainsail reconnects every minute. Heavy installs: do them on another aarch64 machine (it can run the armhf chroot), never while printing.
