# Kobra 3 + Kalico desde un pendrive (reversible)

Notas y scripts para arrancar **Debian + Kalico + Moonraker + Mainsail** desde un pendrive en la placa original (Rockchip) de la Anycubic Kobra 3. **Quitas el pendrive y la impresora vuelve a ser la original** (con sus actualizaciones OTA).

> Puede que ya se supiera; yo no lo vi escrito. Correcciones bienvenidas. [English](README.md)

## Requisitos
- Una Kobra 3 con **[Rinkhals](https://github.com/jbatonnet/Rinkhals) instalado** (obligatorio: da SSH root y los ganchos del lado stock sobre los que me apoyo; aquí no se copia nada de su código).
- Pendrive o SSD de calidad (>= 16 GB), un ST-Link (recuperación) y otra máquina Linux (mejor aarch64) para construir el rootfs de Debian y los firmware.

## Qué se consigue
- Con pendrive: Kalico + Moonraker + Mainsail + GuppyScreen (mi fork [GuppyV](https://github.com/jayo38/GuppyV), GPLv3) + Happy Hare + Tailscale + Spoolman a la vez, ~92 de 212 MB de RAM.
- Sin pendrive: firmware original. El firmware de los MCU cambia solo (Katapult + `mcu_auto.sh`).
- Recuperación tras corte de luz con macros.

## Qué NO hace
- **No es un instalador**: es documentación y mis scripts, adaptados a mi impresora. Léelos antes de ejecutar nada.
- No incluye nada de Anycubic (ni firmware, ni volcados, ni `.swu`, ni bootloader). Los docs explican cómo sacarlos de tu impresora.
- La recuperación tras corte aún no está probada con un corte real. El OTA oficial de los MCU deja de aplicarse con Katapult (ver docs).

## Cómo montarlo hoy (manual, aún sin una sola línea)
**No hay instalador ni `curl | sh` todavía**: llegará tras los exámenes. Hoy es manual; este es el orden real. Lee antes cada documento.
1. Instala Rinkhals (con su guía) y comprueba `ssh root@<PRINTER_IP>` (añade `-o HostKeyAlgorithms=+ssh-rsa`).
2. **Vuelca por SWD el flash de tus MCU** (placa y cabezal) y guárdalo en privado ([doc 4](docs/es/04-recuperar-mcu.md), [doc 2](docs/es/02-mcu-y-katapult.md)).
3. Crea en el pendrive un rootfs Debian trixie armhf (ext4, etiqueta `debian`, journal pequeño) con Kalico, Moonraker, Mainsail, lighttpd, dropbear, `python3-numpy`. Pantalla: [GuppyV](https://github.com/jayo38/GuppyV).
4. Copia `scripts/` a `/useremain/pk/`, adapta `main.sh` (incluido, ver [doc 1](docs/es/01-arranque-pendrive.md)) y añade el gancho en `start.sh`.
5. Pon Katapult + Kalico en los MCU, primero el cabezal ([doc 2](docs/es/02-mcu-y-katapult.md)); usa `patches/` para flashear seguro.
6. Usa `config/` como base (`printer_kalico.example.cfg` es mi config de referencia).
7. Reinicia con el pendrive. Sin pendrive = stock otra vez.

**Previsto (tras exámenes):** un instalador que haga los pasos 3-5 con un par de `curl` copiar-pegar por el SSH de Rinkhals. **Falta:** arreglar/portar Katapult para respetar el mapa stock y que el OTA oficial vuelva a funcionar; y en modo "stock" los MCU llevan el firmware del fork Kobra-S1 de Klipper (no el propio de Anycubic).

## Estado y sinceridad
Es un **trabajo en curso, no un producto pulido**: funciona en mi impresora, pero es tosco, manual y en la tuya fallará en algún sitio. Estoy en exámenes; espero mejorarlo (instalador, arreglo de Katapult) en **unos 2 meses**, cuando tenga tiempo, y seguiré actualizándolo entonces. Quien quiera puede mejorarlo: avísame (issue/PR) y yo también usaré tu versión.

## Idea más simple (medio probada, no hecha)
El bootloader stock de los MCU ya acepta firmware por OTA (APP2 -> APP1 en 0x08008000). En teoría se podría compilar Kalico (y el fork compatible con stock) enlazados a 0x8000 y enviarlos con una herramienta OTA, **sin instalar Katapult**, conservando el bootloader stock y el OTA oficial. Lo que sí probé: instalar Katapult por el OTA stock con un deployer. Lo que no: correr Kalico en 0x8000 y cambiar de modo solo por OTA. Solo información y herramientas; lo que hagas con tu impresora es cosa tuya.

## Riesgo
Puedes **dejar un MCU muerto** (placa o cabezal). Ten un ST-Link y lee antes la [recuperación de MCU](docs/es/04-recuperar-mcu.md). Nunca flashees sin poder cortar la corriente. Sin garantía.

## Documentos
1. [Arranque desde pendrive y vuelta a stock](docs/es/01-arranque-pendrive.md)
2. [Mapa de memoria de los MCU y Katapult](docs/es/02-mcu-y-katapult.md)
3. [Conector frontal: USB, no CAN](docs/es/03-conector-frontal.md)
4. [Recuperar un MCU por SWD](docs/es/04-recuperar-mcu.md)
5. [Lecciones aprendidas](docs/es/05-lecciones.md)
6. [Recuperación tras corte de luz](docs/es/06-recuperacion-corte-luz.md)
7. [**Fallos conocidos**](docs/es/fallos-conocidos.md)

## Ayuda
¿Lo mejoraste? Abre un issue/PR o avísame: quiero descargar tu versión mejorada. Estoy en exámenes, tardaré en contestar.

## Créditos y licencia
Ver [NOTICE.md](NOTICE.md). MIT (c) 2026 Diego (jayo38): úsalo libremente, solo conserva mi nombre y la licencia.
