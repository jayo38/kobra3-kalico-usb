# Kobra 3 + Kalico desde un pendrive (reversible)

Notas y scripts para arrancar **Debian + Kalico + Moonraker + Mainsail** desde un pendrive en la placa original (Rockchip) de la Anycubic Kobra 3. **Quitas el pendrive y la impresora vuelve a ser la original** (con sus actualizaciones OTA).

> Puede que ya se supiera; yo no lo vi escrito. Correcciones bienvenidas. [English](README.md)

## Qué tiene de distinto
Es **Kalico (fork de Klipper) real y libre** en el hardware propio de la Kobra 3: la placa y los MCU de serie, sin añadir nada. No es GoKlipper, ni un port, ni un puente o túnel hacia el firmware stock. Host y firmware de los MCU son Kalico, compilados de su versión oficial, con Debian, Moonraker y Mainsail normales, y se actualizan como en cualquier Raspberry Pi, CB1 o Manta. Solo aprovecha el hardware original. Quitas el pendrive y vuelve a ser stock. No he visto otro montaje que haga esto, y por eso lo comparto.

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

**Previsto (tras exámenes):** un instalador que haga los pasos 3-5 con un par de `curl` copiar-pegar por el SSH de Rinkhals. **Falta:** la opción A (Katapult) rompe el OTA oficial; la B lo evita; y en modo "stock" los MCU llevan el firmware del fork Kobra-S1 de Klipper (no el propio de Anycubic).

## Estado y sinceridad
Es un **trabajo en curso, no un producto pulido**: funciona en mi impresora, pero es tosco, manual y en la tuya fallará en algún sitio. Estoy en exámenes; espero mejorarlo (instalador, arreglo de Katapult) en **unos 2 meses**, cuando tenga tiempo, y seguiré actualizándolo entonces. Quien quiera puede mejorarlo: avísame (issue/PR) y yo también usaré tu versión.

## Dos formas de llevar el firmware de los MCU
- **Opción A, Katapult (la que hice y probé):** Katapult como bootloader, firmware en 0x2000, cada cambio de modo (poner o quitar el pendrive) regraba los dos MCU por serie, 20-40 s cada uno. A mí me funciona, pero sustituye el camino OTA del bootloader stock, así que el OTA oficial de los MCU deja de aplicarse.
- **Opción B, solo OTA (no es mía, no la he usado):** el **proyecto Kobra-S1** ([Kobra-S1/klipper-kobra-s1](https://github.com/Kobra-S1/klipper-kobra-s1/blob/Kobra-S1-Dev/), rama `Kobra-S1-Dev`) compila firmware Klipper enlazado a 0x8000 y lo envía por OTA, **sin Katapult**, conservando el bootloader y el OTA stock. Su autor dice que también va en la K3. Yo sabía que se podía y usé partes de su repo: su Klipper hasta el 13/12/2026, cuando pasé a Kalico; su flasheador OTA, una vez (13/12/2026), para instalar Katapult por el OTA stock; y, todavía hoy, su firmware de MCU (recompilado para Katapult) para el modo stock y su config de impresora como base de la mía y del ejemplo. Pero no entendí bien cómo usar su vía OTA, así que fui con Katapult. Si la sigues, probablemente sea la opción más limpia. No sé si sirve para el cambio con pendrive, que en mi montaje supone regrabar los MCU en cada cambio de modo.

Gran parte de lo mío se apoya en su trabajo. Lo mío: Kalico en un pendrive, el cambio de modo pendrive/stock, las notas de recuperación y los documentos. Solo información y herramientas; lo que hagas con tu impresora es cosa tuya.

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
