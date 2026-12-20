#!/bin/bash
# make_minipy.sh - crea /useremain/pk/minipy: Python 3 minimo (sacado del Debian
# del pendrive) para poder grabar los MCU con flashtool.py / mcu_ota_flasher.py
# cuando NO hay pendrive (no depende de Rinkhals).
# Ejecutar DENTRO del Debian (chroot del pendrive), como root:
#   bash /root/make_minipy.sh
# No toca nada de lo que funciona: solo crea /useremain/pk/minipy (unos 50-70 MB).
set -e
DST=${DST:-/useremain/pk/minipy}
TMP=$DST.tmp
PYV=${PYV:-python3.13}

[ -x /usr/bin/$PYV ] || { echo "No existe /usr/bin/$PYV"; exit 1; }
/usr/bin/$PYV -c "import serial" || { echo "Falta python3-serial en el Debian"; exit 1; }

rm -rf "$TMP"
mkdir -p "$TMP/usr/bin" "$TMP/usr/lib" "$TMP/dev" "$TMP/proc" "$TMP/tmp" "$TMP/root" "$TMP/etc"
# Debian trixie es merged-usr: /bin y /lib son enlaces a usr/
ln -s usr/bin "$TMP/bin"
ln -s usr/lib "$TMP/lib"
ln -s usr/bin "$TMP/sbin"

copia() {  # copia un fichero (y su destino real si es enlace) conservando la ruta
    for f in "$@"; do
        [ -e "$f" ] || continue
        cp -a --parents "$f" "$TMP"
        t=$(readlink -f "$f")
        [ "$t" != "$f" ] && cp -a --parents "$t" "$TMP"
    done
    return 0
}
libs_de() {  # librerias que necesita un binario o .so
    ldd "$1" 2>/dev/null | awk '/=>/ {print $3} /^[ \t]*\// {print $1}'
}

echo "== Binarios =="
BINS="/usr/bin/$PYV /usr/bin/dash /usr/bin/stty /usr/bin/sleep"
copia $BINS
ln -sf $PYV "$TMP/usr/bin/python3"
ln -sf dash "$TMP/usr/bin/sh"

echo "== Libreria estandar de Python (sin tests ni GUI) =="
tar -C / -cf - \
    --exclude="usr/lib/$PYV/test" --exclude="usr/lib/$PYV/idlelib" \
    --exclude="usr/lib/$PYV/tkinter" --exclude="usr/lib/$PYV/turtledemo" \
    --exclude="usr/lib/$PYV/ensurepip" --exclude="usr/lib/$PYV/pydoc_data" \
    --exclude="usr/lib/$PYV/lib2to3" \
    "usr/lib/$PYV" | tar -C "$TMP" -xf -
rm -f "$TMP/usr/lib/$PYV/sitecustomize.py"  # en Debian es enlace a /etc (no existe aqui)
echo "== pyserial =="
SER=$(/usr/bin/$PYV -c "import serial,os;print(os.path.dirname(serial.__file__))")
copia "$SER"

echo "== Librerias del sistema =="
for b in $BINS $(find /usr/lib/$PYV/lib-dynload -name "*.so"); do
    for l in $(libs_de "$b"); do copia "$l"; done
done
copia /lib/ld-linux-armhf.so.3
# Rutas de librerias para el cargador dentro del chroot
find "$TMP" -name "*.so*" \( -type f -o -type l \) -printf '%h\n' | sed "s#^$TMP##" | grep -v "/$PYV" | sort -u > "$TMP/etc/ld.so.conf"
ldconfig -r "$TMP" 2>/dev/null || true

rm -rf "$DST.old"; [ -d "$DST" ] && mv "$DST" "$DST.old"
mv "$TMP" "$DST"
rm -rf "$DST.old"
echo "== Tamano: $(du -sh "$DST" | cut -f1) =="

echo "== Prueba 1: chroot desde el Debian =="
chroot "$DST" /usr/bin/python3 -c "import serial, termios, fcntl, asyncio, hashlib, zlib, json, socket, struct, argparse, pathlib, subprocess, re; print('OK minipy', serial.VERSION)"
echo "== Prueba 2: chroot desde el sistema de la placa (como sin pendrive) =="
chroot /proc/1/root /bin/sh -c "chroot $DST /usr/bin/python3 -c \"import serial, asyncio, hashlib; print('OK minipy desde la placa')\""
chroot "$DST" /usr/bin/stty --version >/dev/null && echo "OK stty"
echo "== LISTO: $DST =="
