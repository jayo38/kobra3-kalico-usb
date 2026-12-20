#!/bin/bash
# flash_kalico.sh - Kobra 3: pasar un MCU de fw Anycubic v1.4.0 a Katapult + Kalico
# Uso (dentro del Debian, como root):
#   bash /root/flash_kalico.sh estado        -> solo comprueba ficheros y procesos
#   bash /root/flash_kalico.sh cabezal       -> MCU del cabezal (/dev/ttyS0)  HACER PRIMERO
#   bash /root/flash_kalico.sh placa         -> MCU de la placa (/dev/ttyS3)
#   bash /root/flash_kalico.sh probar-host   -> arranca Kalico a mano (sin tocar main.sh)
# Log de cada ejecucion: /useremain/flash_kalico_<mcu>.log (eMMC, no pendrive)
#
# Pasos de cabezal/placa:
#  1 comprobar ficheros (deployer con CRC bueno, kalico .bin, flashtool)
#  2 parar Klipper (el del fork)
#  3 grabar el deployer por OTA (mcu_ota_flasher.py, pide escribir Yes)
#  4 enviar "reset" por serie (NO cortar corriente, NO gpio41)
#  5 comprobar que Katapult responde (flashtool -s)
#  6 grabar Kalico con flashtool
# Se para en cuanto algo no cuadra. NUNCA cortar la corriente entre 3 y 6.

BAUD=576000
DEPLOYER=/root/deployer_kobra_v2.1.0_20261213.bin
KALICO_BIN=/root/kalico_kobra_mcu_d13618c6.bin
FLASHTOOL=/root/flashtool.py
OTA=/root/klipper/mcu_ota_flasher.py
PY=/root/klippy-env/bin/python3

rojo() { printf '\033[1;31m%s\033[0m\n' "$*"; }
verde() { printf '\033[1;32m%s\033[0m\n' "$*"; }
amarillo() { printf '\033[1;33m%s\033[0m\n' "$*"; }
parar() { rojo "PARADO: $*"; rojo "No cortes la corriente. Pega el log a Claude: $LOG"; exit 1; }

confirmar() {
    amarillo "$1"
    printf 'Escribe SI (en mayusculas) para seguir: '
    read -r r
    [ "$r" = "SI" ] || { amarillo "Cancelado. No se ha hecho nada mas."; exit 1; }
}

comprobar_ficheros() {
    echo "== Ficheros =="
    for f in "$DEPLOYER" "$KALICO_BIN" "$FLASHTOOL" "$OTA" "$PY"; do
        [ -e "$f" ] || parar "falta $f"
        echo "  OK $f ($(stat -c%s "$f") bytes)"
    done
    "$PY" - "$DEPLOYER" <<'PYEOF' || parar "el deployer no tiene el CRC bien"
import sys, zlib
d = open(sys.argv[1], 'rb').read()
body, tail = d[:-9], d[-9:]
ok = tail[-1:] == b'\n' and int(tail[:8], 16) == (zlib.crc32(body) & 0xFFFFFFFF)
print("  CRC deployer:", tail[:8].decode(), "OK" if ok else "MAL")
sys.exit(0 if ok and len(body) <= 40960 else 1)
PYEOF
}

klippy_corriendo() { pgrep -f "klippy/klippy.py" >/dev/null; }

parar_klippy() {
    echo "== Parando Klipper =="
    if klippy_corriendo; then
        pkill -f "klippy/klippy.py"
        for i in 1 2 3 4 5 6 7 8 9 10; do klippy_corriendo || break; sleep 1; done
        klippy_corriendo && pkill -9 -f "klippy/klippy.py" && sleep 1
    fi
    klippy_corriendo && parar "Klipper no se para"
    verde "  Klipper parado"
}

enviar_reset() {
    "$PY" - "$PORT" "$BAUD" <<'PYEOF'
import sys, time
sys.path.insert(0, '/root/klipper')
import mcu_ota_flasher as f
port, baud = sys.argv[1], int(sys.argv[2])
ser, d, seq, _ = f.connect_and_query(port, baud)
seq, ok = f.send_simple_command(ser, "reset", [], seq)
time.sleep(0.3)
ser.close()
print("  reset enviado" if ok else "  ESTE MCU NO TIENE COMANDO reset")
sys.exit(0 if ok else 1)
PYEOF
}

katapult_status() {
    "$PY" "$FLASHTOOL" -d "$PORT" -b "$BAUD" -s 2>&1
}

flashear_mcu() {
    comprobar_ficheros
    [ -e "$PORT" ] || parar "no existe $PORT"
    confirmar "Vas a pasar el MCU '$NOMBRE' ($PORT) a Katapult + Kalico. El fw Anycubic de este MCU se pierde."

    parar_klippy

    echo "== Paso 3: OTA del deployer (escribe Yes cuando lo pida) =="
    "$PY" "$OTA" --port "$PORT" --baud "$BAUD" --firmware "$DEPLOYER" 2>&1 | tee -a "$LOG"
    st=${PIPESTATUS[0]}
    [ "$st" = "0" ] || parar "el flasher OTA ha fallado (codigo $st). El fw viejo sigue en el MCU: se puede reintentar"
    tail -40 "$LOG" | grep -qE "Final state: (finished|restarted)" || parar "el OTA no ha llegado a 'finished'"
    verde "  Deployer guardado en el MCU (aun no instalado)"

    confirmar "Paso 4: enviar reset. A partir de aqui se borra el bootloader de Anycubic."
    echo "== Paso 4: reset por serie ==" | tee -a "$LOG"
    enviar_reset 2>&1 | tee -a "$LOG"
    [ "${PIPESTATUS[0]}" = "0" ] || parar "no se pudo enviar reset"

    echo "== Paso 5: esperando a Katapult ==" | tee -a "$LOG"
    ok=0
    for i in 1 2 3 4 5 6; do
        sleep 3
        out=$(katapult_status)
        echo "$out" >> "$LOG"
        if echo "$out" | grep -q "Katapult Connected"; then ok=1; break; fi
        echo "  intento $i: todavia no responde"
    done
    [ "$ok" = "1" ] || parar "Katapult no responde en $PORT"
    echo "$out" | grep -E "Katapult Connected|Software Version|Application Start|MCU type"
    echo "$out" | grep -q "Application Start: 0x8002000" || parar "Katapult responde pero la direccion de app no es 0x8002000"
    verde "  Katapult instalado y esperando"

    echo "== Paso 6: grabar Kalico ==" | tee -a "$LOG"
    "$PY" "$FLASHTOOL" -d "$PORT" -b "$BAUD" -f "$KALICO_BIN" 2>&1 | tee -a "$LOG"
    tail -20 "$LOG" | grep -q "Programming Complete" || parar "flashtool no dice 'Programming Complete'"
    tail -20 "$LOG" | grep -q "Verification Complete" || parar "flashtool no dice 'Verification Complete'"
    verde "== MCU '$NOMBRE' con Kalico. =="
    amarillo "Klipper sigue PARADO (el del fork ya no sirve para este MCU)."
    [ "$NOMBRE" = "cabezal" ] && amarillo "Siguiente: bash /root/flash_kalico.sh placa"
    [ "$NOMBRE" = "placa" ] && amarillo "Siguiente: bash /root/flash_kalico.sh probar-host"
}

case "$1" in
    estado)
        LOG=/dev/null
        comprobar_ficheros
        klippy_corriendo && echo "Klipper: en marcha" || echo "Klipper: parado"
        ls -l /dev/ttyS0 /dev/ttyS3
        ;;
    cabezal)
        NOMBRE=cabezal; PORT=/dev/ttyS0
        LOG=/useremain/flash_kalico_cabezal.log; date >> "$LOG"
        flashear_mcu
        ;;
    placa)
        NOMBRE=placa; PORT=/dev/ttyS3
        LOG=/useremain/flash_kalico_placa.log; date >> "$LOG"
        flashear_mcu
        ;;
    probar-host)
        LOG=/dev/null
        parar_klippy
        echo "== Arrancando Kalico a mano (main.sh sin tocar) =="
        cd /root/kalico || parar "no existe /root/kalico"
        nohup /root/kalico-env/bin/python3 klippy/klippy.py -a /tmp/unix_uds1 \
            -l /root/printer_data/logs/klippy.log \
            /root/printer_data/config/printer_kalico.cfg >/dev/null 2>&1 &
        sleep 20
        grep -E "Loaded MCU|MCU '.*' config|error|Error" /root/printer_data/logs/klippy.log | tail -8
        amarillo "Mira Mainsail: mcu y nozzle_mcu deben salir con version v2026.12.00-1-gd13618c6"
        amarillo "Si reinicias la placa, main.sh arranca otra vez el fork (aun no cambiado)."
        ;;
    *)
        echo "Uso: bash $0 estado | cabezal | placa | probar-host"
        exit 1
        ;;
esac
