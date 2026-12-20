# 1. Arranque desde pendrive y vuelta a stock
Placa RV1106G (Cortex-A7, 1 núcleo, 212 MB, kernel 5.10, busybox, sin swap, sin IPv6, sin `/dev/net/tun`). Partí de [Rinkhals](https://github.com/jbatonnet/Rinkhals) (SSH root en stock) y me enganché después.

- Pendrive ext4, etiqueta `debian`, Debian trixie armhf en `chroot`, sin systemd.
- Gancho en `/userdata/app/gk/start.sh` (tras `killall adbd`), guardando antes el original: `[ ! -f /useremain/pk/disable ] && [ -x /useremain/pk/boot.sh ] && /useremain/pk/boot.sh && exit 0`
- `scripts/boot.sh`: espera 15 s a `/dev/sda1`, monta y comprueba Klipper y `sh -n main.sh`; si algo falla, `exit 1` y arranca stock. Vigilante de 240 s (IP wifi + Moonraker + SSH): si falla crea `/useremain/pk/disable` y reinicia a stock.
- `scripts/main.sh` (mi copia, para adaptar; va en `/useremain/pk/`; la línea de GuppyV sin verificar): hora, matar procesos stock, binds, Kalico, Moonraker, lighttpd, dropbear, wifi (`insmod` + wpa_supplicant + udhcpc), GuppyScreen.
- `unset LD_LIBRARY_PATH` al principio: el stock exporta sus libs y rompe `curl` en el chroot.

| Situación | Resultado |
|---|---|
| Con pendrive | Kalico (`mcu_auto.sh` graba los MCU) |
| Sin pendrive o `touch /useremain/pk/disable` | Stock (+Rinkhals) |
Volver: `rm /useremain/pk/disable` y reiniciar (~40 s).

`scripts/mcu_auto.sh` cambia el firmware de cada MCU (Kalico o fork compatible con stock) al cambiar de modo (20–40 s por MCU). Desactivar: `touch /useremain/pk/mcu_auto.off`. Pregunta siempre primero a Katapult (`katapult_probe.py`) y luego `mcu_id.py`.

Notas: Moonraker con `provider: supervisord_cli` + `scripts/supervisorctl` falso da el menú de servicios; lighttpd con `server.max-read-idle = 3600` evita que Mainsail reconecte cada minuto. Instalaciones pesadas: en otra máquina aarch64, nunca imprimiendo.
