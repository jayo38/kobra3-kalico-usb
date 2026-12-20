# Troubleshooting (symptom → probable cause → check → fix)

## 1. Stick in: printer hangs, neither my system nor stock loads (real case, 20/12/2026)
- **Cause:** the stick (Kingston DataTraveler 3.0) wore out and went **read-only**; ext4 could not replay its journal and boot waited forever. Without the stick, stock booted fine.
- **Check:** boot WITHOUT the stick, SSH into stock, plug the stick in hot, `dmesg | tail`. `[sda] Write Protect is on` = dead stick. Do not plug it into Windows (it may "repair" it).
- **Fix:** new, good-quality stick or SSD (≥16 GB), `mkfs.ext4 -L debian` (small journal) and restore your backup.
- **Prevention:** quality media + periodic backups: the system writes a lot. **Never publish backups: they contain passwords and keys.**

## 2. Stock boots, my system does not
- Stick not detected/mounted: `boot.sh` waits only 15 s; check `dmesg`, `ls /dev/sda1`, `mount`. Label/UUID must match what `boot.sh`/fstab expect.
- `main.sh` overwritten or hook lost: a stock update rewrites `start.sh`. Check the `# PK/begin..# PK/end` block exists; restore from the saved original copy and re-add it. `sh -n /useremain/pk/main.sh` must pass.
- Stick filesystem damaged after a power cut: `dmesg`, then `e2fsck -f /dev/sda1` from stock (not mounted). If it fails, see case 1.
- Disabled by the watchdog: `ls /useremain/pk/disable`; read `/useremain/pk/boot.log`. Fix the cause, `rm` the file, reboot.
- Rinkhals disabled itself (only port 80 answers): see doc 4 step 0.

## 3. No SSH / no wifi / IP changed
Check the router's client list first (IP changed after reboot once). In custom mode wifi is started by `main.sh` (modules `cfg80211` + `RTL8723DS`, wpa_supplicant, udhcpc); without the stock UI there is no `wlan0` unless done by hand. Wifi power-save hurts latency: `iw dev wlan0 set power_save off`. Dropbear :22; key change → `ssh-keygen -R <PRINTER_IP>`; stock needs `-o HostKeyAlgorithms=+ssh-rsa`.

## 4. Clock says 1970
Stock UI thought it was a crash loop and HTTPS fails. Fix: keep a saved timestamp (+300 s) at boot and `ntpclient -s -h pool.ntp.org`.

## 5. MCU hung or dead
- Hung (no answer, no Katapult): cut the power in person; `gpio41` does not reset it.
- Dead: doc 4 (ST-Link). Flashing with COMPLETE and a bad first block hangs it: use the patch.
- Wrong toolhead: a toolhead with the thermistor on another pin than stock gives a thermal shutdown — not a bug.

## 6. gklib steals the serial port
In stock mode `K3SysUi` relaunches `gklib`. `killall K3SysUi gklib` before testing (never `gkapi`).

## 7. Installs stall or kill Klipper (RAM / stick)
`/tmp` is RAM: pip builds there and the OOM killer takes Klipper. Stop services, `TMPDIR` on the stick, `pip --no-build-isolation`, `apt` python packages where possible, or install from an aarch64 machine. Don't install while printing ("Timer too close"). Before `SHAPER_CALIBRATE` stop Tailscale (`ram_guard.cfg`), watch `free -m` (column *available*) and `dmesg -w`.

## 8. Mainsail "connecting" every minute / service menu empty / version UNKNOWN
lighttpd `max-read-idle` 3600; `provider: supervisord_cli` + `supervisorctl`; DNS timeout (`options timeout:1`) and refresh `POST /machine/update/refresh?name=mainsail`; use `X.Y.Z` release tags.
