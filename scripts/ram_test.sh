#!/bin/bash
# Prueba de RAM para input shaper SIN mover motores (Kobra 3, Debian + Kalico).
# Simula lo que hace SHAPER_CALIBRATE: datos falsos del acelerometro (lis2dw, 1600 Hz)
# + el calculo real de Kalico (scripts/calibrate_shaper.py con numpy).
# Uso (dentro de Debian, impresora en reposo): bash /root/ram_test.sh
# Escribe en /root/ramtest (pendrive), NO en /tmp (puede ser RAM).

D=/root/ramtest
mkdir -p "$D"
PY=/root/kalico-env/bin/python
[ -x "$PY" ] || PY=/root/klippy-env/bin/python
KLIPPY=/root/kalico/klippy
[ -f "$KLIPPY/extras/shaper_calibrate.py" ] || KLIPPY=/root/klipper/klippy

avail() { awk '/MemAvailable/{print int($2/1024)}' /proc/meminfo; }

echo "===== 1. RAM ahora (columna 'available' = lo que queda de verdad) ====="
free -m
echo
echo "===== 2. Procesos que mas RAM usan (MB, RSS) ====="
for p in /proc/[0-9]*; do
  rss=$(awk '/VmRSS/{print $2}' "$p/status" 2>/dev/null)
  [ -n "$rss" ] || continue
  printf "%5d  %s\n" $((rss/1024)) "$(tr '\0' ' ' < "$p/cmdline" 2>/dev/null | cut -c1-70)"
done | sort -rn | head -12
echo
echo "/tmp:"; df -h /tmp | tail -1
echo "zram en el kernel: $(ls /sys/block 2>/dev/null | grep -c zram) dispositivos"
echo "Python usado: $PY"
echo "klippy: $KLIPPY"
echo

# Mide un comando: available minimo durante la ejecucion y pico del proceso
medir() {  # $1 = nombre, resto = comando
  local nombre=$1; shift
  local antes min peak h a t0 rc
  antes=$(avail); min=$antes; peak=0; t0=$(date +%s)
  "$@" <&0 > "$D/$nombre.log" 2>&1 &
  local pid=$!
  while kill -0 $pid 2>/dev/null; do
    a=$(avail); [ "$a" -lt "$min" ] && min=$a
    h=$(awk '/VmHWM/{print int($2/1024)}' /proc/$pid/status 2>/dev/null)
    [ -n "$h" ] && [ "$h" -gt "$peak" ] && peak=$h
    sleep 0.2
  done
  wait $pid; rc=$?
  echo "  $nombre: available antes ${antes} MB -> minimo ${min} MB | pico del proceso ${peak} MB | $(( $(date +%s)-t0 )) s | codigo $rc"
  [ $rc -ne 0 ] && { echo "  ERROR, ultimas lineas:"; tail -5 "$D/$nombre.log"; }
}

for caso in "real 45" "x3 135"; do
  set -- $caso; nombre=$1; secs=$2
  echo "===== 3. Caso '$nombre': $secs s de datos a 1600 Hz ====="
  echo "  generando datos falsos (no se mide)..."
  "$PY" - "$D/fake_$nombre.csv" 1600 "$secs" <<'EOF'
import sys, numpy as np
out, rate, secs = sys.argv[1], float(sys.argv[2]), float(sys.argv[3])
t = np.arange(0, secs, 1/rate)
f = 10 + t*(90/secs)                       # barrido 10->100 Hz como TEST_RESONANCES
ph = 2*np.pi*np.cumsum(f)/rate
amp = 1500 + 9000/(1+((f-48)/4)**2)        # resonancia falsa en 48 Hz
x = amp*np.sin(ph) + np.random.normal(0, 300, t.size)
y = np.random.normal(0, 300, t.size); z = 9800 + np.random.normal(0, 300, t.size)
np.savetxt(out, np.column_stack([t, x, y, z]), fmt='%.6f,%.2f,%.2f,%.2f',
           header='time,accel_x,accel_y,accel_z')
EOF
  n=$(grep -vc '^#' "$D/fake_$nombre.csv")
  echo "  $n muestras"
  # A) muestras guardadas en klippy mientras mide (lista de tuplas Python)
  medir "muestras_$nombre" "$PY" -c "
import time
s=[(i/1600.0, 1.0*i, 2.0*i, 3.0*i) for i in range($n)]
time.sleep(1)"
  # B) calculo del input shaper con numpy (lo pesado)
  #    Usa el mismo modulo que klippy (extras/shaper_calibrate.py), sin matplotlib
  medir "calculo_$nombre" "$PY" - "$KLIPPY" "$D/fake_$nombre.csv" <<'EOF'
import sys, numpy as np
sys.path.insert(0, sys.argv[1])
from extras import shaper_calibrate as sc
h = sc.ShaperCalibrate(None)
data = np.loadtxt(sys.argv[2], comments='#', delimiter=',')
cd = h.process_accelerometer_data(data)
cd.normalize_to_frequencies()
# Kalico y Klipper tienen firmas distintas: rellenar por nombre segun la que haya
import inspect
valores = {'shapers': None, 'damping_ratio': 0.1, 'scv': 5.0, 'shaper_freqs': None,
           'max_smoothing': None, 'test_damping_ratios': None, 'max_freq': None,
           'logger': print}
sig = inspect.signature(h.find_best_shaper)
print("firma:", sig)
args = {}
for n, p in list(sig.parameters.items())[1:]:
    if n in valores:
        args[n] = valores[n]
    elif p.default is p.empty:
        args[n] = None
r = h.find_best_shaper(cd, **args)
best = r[0] if isinstance(r, tuple) else r
print("Recommended shaper:", getattr(best, "name", best), getattr(best, "freq", ""))
EOF
  grep -i "recommended" "$D/calculo_$nombre.log" | head -2 | sed 's/^/  -> /'
  echo
done

echo "===== 4. Out of memory en dmesg (vacio = bien) ====="
dmesg 2>/dev/null | grep -i -E "out of memory|oom-kill" | tail -5
echo
echo "Leer: el 'minimo' de available no deberia bajar de ~20-30 MB."
echo "En SHAPER_CALIBRATE real se suman A y B (klippy guarda muestras y luego calcula)."
echo "Borrar al acabar: rm -rf $D"
