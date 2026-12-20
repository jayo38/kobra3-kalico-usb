#!/bin/sh
# Kobra3: arranque propio desde pendrive (Debian). Lo llama /userdata/app/gk/start.sh.
# Si no hay pendrive o falta algo: exit 1 -> start.sh sigue como de fabrica (Anycubic + Rinkhals).
# Si a los 4 min no hay wifi+IP, Moonraker y SSH :22 -> marca /useremain/pk/disable y reinicia en modo Rinkhals.
D=/tmp/deb; P=/useremain/pk; L=$P/boot.log
i=0; while [ ! -b /dev/sda1 ] && [ $i -lt 15 ]; do sleep 1; i=$((i+1)); done
[ -b /dev/sda1 ] || exit 1
mkdir -p $D; grep -q " $D " /proc/mounts || mount /dev/sda1 $D || exit 1
[ -f $D/root/klipper/klippy/klippy.py ] || { umount $D; exit 1; }
sh -n $P/main.sh || { umount $D; exit 1; }
ok() { ifconfig wlan0 2>/dev/null | grep -q "inet addr" && wget -q -O /dev/null http://127.0.0.1:7125/server/info && netstat -ltn | grep -q ":22 "; }
( sleep 240; ok || { echo "$(date) FALLO comprobacion 4 min (wifi/moonraker/ssh) -> modo Rinkhals" >> $L; touch $P/disable; sync; reboot; } ) &
( sh $P/main.sh >> $L 2>&1 ) &
exit 0
