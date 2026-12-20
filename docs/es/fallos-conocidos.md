# Fallos conocidos (síntoma → causa → comprobación → arreglo)
Versión completa en inglés: [troubleshooting.md](../troubleshooting.md). Resumen:

1. **Con pendrive se queda pillada (caso real 20/12/2026)** — el pendrive (Kingston DataTraveler 3.0) murió por desgaste y quedó en **solo lectura**; el ext4 no pudo recuperar el journal y el arranque esperó para siempre. Comprobación: arrancar SIN pendrive, SSH a la original, enchufarlo en caliente y `dmesg | tail` → `[sda] Write Protect is on`. No lo conectes a Windows. Arreglo: pendrive/SSD de calidad, `mkfs.ext4 -L debian`, restaurar backup. Prevención: backups periódicos (el sistema escribe mucho); **no subas nunca los backups** (tienen contraseñas y claves).
2. **Arranca la original pero no mi sistema** — pendrive no detectado (`boot.sh` espera solo 15 s: `dmesg`, `ls /dev/sda1`, etiqueta/UUID); `main.sh` pisado o gancho perdido tras un update (comprueba el bloque `# PK/begin..# PK/end` y `sh -n main.sh`); ext4 dañado por corte (`e2fsck -f /dev/sda1` desde stock); vigilante activado (`/useremain/pk/disable`, `boot.log`); Rinkhals desactivado solo (doc 4, paso 0).
3. **Sin SSH / wifi / IP cambiada** — mira la lista del router; en modo propio la wifi la levanta `main.sh`; `iw dev wlan0 set power_save off`; `ssh-keygen -R <PRINTER_IP>`; stock con `-o HostKeyAlgorithms=+ssh-rsa`.
4. **Hora 1970** — guarda una hora al arrancar (+300 s) y `ntpclient -s -h pool.ntp.org`.
5. **MCU colgado o muerto** — colgado: corta la corriente (`gpio41` no resetea); muerto: ST-Link (doc 4); bloque 0 vacío + COMPLETE lo cuelga: usa el parche.
6. **gklib roba el puerto serie** — `killall K3SysUi gklib` (nunca `gkapi`).
7. **Instalaciones atascadas por RAM/pendrive** — `/tmp` es RAM: para servicios, `TMPDIR` en el pendrive, `--no-build-isolation`, no instales imprimiendo; para Tailscale antes de `SHAPER_CALIBRATE`.
8. **Mainsail reconecta cada minuto / sin menú de servicios / UNKNOWN** — `max-read-idle 3600` en lighttpd; `provider: supervisord_cli`; tags `X.Y.Z`.
