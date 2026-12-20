#!/bin/sh
# Kobra3: arranque de todo lo nuestro. Log en /useremain/pk/boot.log
D=/tmp/deb; P=/useremain/pk; T=/useremain/pk_time
C="chroot $D /usr/bin/env -i HOME=/root PATH=/usr/sbin:/usr/bin:/sbin:/bin /bin/bash -c"
kn() { for p in $(ps | grep "$1" | grep -v grep | awk '{print $1}'); do kill $p 2>/dev/null; done; }
fallo() { echo "$(date) FALLO: $1 -> modo Rinkhals"; touch $P/disable; sync; reboot; }
echo "=== ARRANQUE $(date) ==="
set -x
# Reloj: hora guardada + 5 min (no volver a 1970)
[ -f $T ] && [ $(date +%s) -lt $(cat $T) ] && date -s "$(date -d @$(($(cat $T)+300)) "+%Y-%m-%d %H:%M:%S")"
hostname kobra3
[ -f /useremain/oc_watchdog.sh ] && sh /useremain/oc_watchdog.sh &   # opcional: mi vigilante de frecuencia (no incluido)
# Carpetas del sistema dentro del Debian
mkdir -p $D/run/udev $D/run/wpa_supplicant $D/useremain $D/userdata $D/oem
for d in proc sys dev dev/pts tmp run/udev run/wpa_supplicant useremain userdata oem; do grep -q " $D/$d " /proc/mounts || mount --bind /$d $D/$d; done
mount -o remount,bind,ro $D/oem
# Por si acaso: nada de Anycubic
kn gklib; kn K3SysUi; kn gkapi; kn gkcam
# Klipper, Moonraker, web, SSH
$C "cd /root/kalico && nohup /root/kalico-env/bin/python3 klippy/klippy.py -a /tmp/unix_uds1 -l /root/printer_data/logs/klippy.log /root/printer_data/config/printer_kalico.cfg >/dev/null 2>&1 &"
$C "nohup /root/moonraker-env/bin/python3 /root/moonraker/moonraker/moonraker.py -d /root/printer_data >/dev/null 2>&1 & lighttpd -f /root/lighttpd.conf; dropbear -R -p 22"
# Wifi (driver lo cargaba K3SysUi)
lsmod | grep -q cfg80211 || insmod /oem/usr/ko/cfg80211.ko
lsmod | grep -q RTL8723DS || insmod /oem/usr/ko/RTL8723DS.ko
i=0; while ! ifconfig wlan0 >/dev/null 2>&1 && [ $i -lt 15 ]; do sleep 1; i=$((i+1)); done
ps | grep -q "[w]pa_supplicant" || wpa_supplicant -B -Dnl80211 -i wlan0 -c /userdata/wifi_cfg/wpa_supplicant.conf
ps | grep -q "[u]dhcpc -b -i wlan0" || udhcpc -b -i wlan0
sleep 2; umount $D/run/wpa_supplicant 2>/dev/null; mount --bind /run/wpa_supplicant $D/run/wpa_supplicant
# Pantalla: GuppyV (https://github.com/jayo38/GuppyV), instalada en el chroot como /etc/init.d/S90guppyscreen
# (sin verificar en esta copia del script: ajusta a tu instalacion)
$C "/etc/init.d/S90guppyscreen start" >/dev/null 2>&1
[ -f /useremain/cam_monitor.sh ] && sh /useremain/cam_monitor.sh &   # opcional: camara (no incluido)
# IP, DNS y hora real
i=0; while ! ifconfig wlan0 | grep -q "inet addr" && [ $i -lt 60 ]; do sleep 1; i=$((i+1)); done
{ echo "options timeout:1 attempts:2"; cat /etc/resolv.conf 2>/dev/null; echo "nameserver 8.8.8.8"; } > $D/etc/resolv.conf
ntpclient -s -h pool.ntp.org && date +%s > $T
# Opcional: Tailscale (userspace) + reenviador de Spoolman (ver scripts/supervisorctl y ts_forward.py)
$C "supervisorctl start tailscale; supervisorctl start spoolfwd" >/dev/null 2>&1
# Lista para imprimir: prioridad a Klipper + 2 pitidos
( i=0; while ! chroot $D curl -s http://127.0.0.1:7125/printer/info | grep -q '"ready"' && [ $i -lt 180 ]; do sleep 1; i=$((i+1)); done; [ $i -lt 180 ] || exit 0
  renice -20 -p $(ps | grep "[k]lippy.py" | awk '{print $1}' | head -1)
  B=/sys/class/pwm/pwmchip0; [ -d $B/pwm0 ] || echo 0 > $B/export; echo 250000 > $B/pwm0/period; echo 125000 > $B/pwm0/duty_cycle
  for b in 1 2; do echo 1 > $B/pwm0/enable; usleep 150000; echo 0 > $B/pwm0/enable; usleep 100000; done ) &
# Vigilante SSH: si cae, relanzar; 3 fallos seguidos -> modo Rinkhals
set +x
f=0; while :; do sleep 30
  if netstat -ltn | grep -q ":22 "; then f=0; else f=$((f+1)); echo "$(date) SSH caido, relanzo ($f)"; $C "dropbear -R -p 22"; [ $f -ge 3 ] && fallo "SSH no levanta"; fi
done
