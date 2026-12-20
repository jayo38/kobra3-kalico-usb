#!/bin/sh
# mcu_auto.sh v2 - deja los 2 MCU con el firmware del modo de arranque
#   mcu_auto.sh kalico | stock     (FORCE=1 para ejecutar aunque exista mcu_auto.off)
# Regla clave: si Katapult esta esperando NUNCA hablarle en protocolo Klipper
# (mcu_id): lo deja sin contestar. Primero katapult_probe.py, luego mcu_id.
unset LD_LIBRARY_PATH
MODO="$1"
M=/useremain/pk/minipy
LOG=/useremain/pk/mcu_auto.log
BAUD=576000
PUERTOS="/dev/ttyS0 /dev/ttyS3"
KALICO_BIN=/root/kalico_kobra_mcu_d13618c6.bin
KALICO_VER="v2026.12.00-1-gd13618c6"
STOCK_BIN=/root/fork_kobra-s1_8k_72mhz_v1.4.0.bin
STOCK_VER="v1.4.0"
log() { echo "$(date '+%F %T') [$MODO] $*" >> "$LOG"; }
[ -f /useremain/pk/mcu_auto.off ] && [ -z "$FORCE" ] && exit 0
case "$MODO" in
    kalico) BIN=$KALICO_BIN; VER=$KALICO_VER ;;
    stock)  BIN=$STOCK_BIN;  VER=$STOCK_VER ;;
    *) echo "uso: $0 kalico|stock"; exit 1 ;;
esac
for f in /usr/bin/python3 /root/flashtool.py /root/mcu_ota_flasher.py /root/mcu_id.py /root/katapult_probe.py "$BIN"; do
    [ -e "$M$f" ] || { log "FALTA $M$f -> no hago nada"; exit 0; }
done
grep -q "KATAPULT_NO_COMPLETE" "$M/root/flashtool.py" || { log "flashtool sin parche -> no hago nada"; exit 0; }
grep -q " $M/dev " /proc/mounts || mount --bind /dev "$M/dev"
py() { chroot "$M" /usr/bin/python3 "$@" 2>&1 | tr -d '\000'; }
probe() { py /root/katapult_probe.py "$1" | head -1; }
P1="$BIN.p1"; P2="$BIN.p2"
py -c "
d=open('$BIN','rb').read()
open('$P1','wb').write(b'\xff'*64 + d[64:])
open('$P2','wb').write(d[:2048])
" >/dev/null
grabar() {  # grabar <puerto> <fichero> <1=sin COMPLETE>
    out=$(KATAPULT_NO_COMPLETE=$3 chroot "$M" /usr/bin/python3 /root/flashtool.py -d "$1" -b $BAUD -f "$2" 2>&1 | tr -d '\000')
    echo "$out" | tail -4 | sed "s#^#    $1 #" >> "$LOG"
    echo "$out" | grep -q "Programming Complete" && echo "$out" | grep -q "Verification Complete"
}
sleep 2
for P in $PUERTOS; do
    if [ "$(probe $P)" = "KATAPULT" ]; then
        log "$P Katapult esperando -> grabo $VER"
    else
        actual=$(py /root/mcu_id.py "$P" | sed -n 's/^VER //p' | tail -1)
        if [ "$actual" = "$VER" ]; then log "$P ya lleva $VER"; continue; fi
        log "$P lleva '${actual:-NONE}', toca $VER"
        [ "$actual" != "NONE" ] && [ -n "$actual" ] && { py /root/flashtool.py -d "$P" -b $BAUD -r >/dev/null; sleep 3; }
        [ "$(probe $P)" = "KATAPULT" ] || { log "$P ERROR: Katapult no responde, no toco nada"; continue; }
    fi
    if grabar "$P" "$P1" 1 && grabar "$P" "$P2" ""; then
        sleep 3
        nueva=$(py /root/mcu_id.py "$P" | sed -n 's/^VER //p' | tail -1)
        [ "$nueva" = "$VER" ] && log "$P OK -> $VER" || log "$P ERROR: tras grabar dice '${nueva:-NONE}'"
    else
        log "$P ERROR al grabar (Katapult sigue esperando: el proximo arranque reintenta)"
    fi
done
exit 0
