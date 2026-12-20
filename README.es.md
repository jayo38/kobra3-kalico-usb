# Kobra 3 + Kalico desde un pendrive (reversible)

Notas y scripts para arrancar **Debian + Kalico + Moonraker + Mainsail** desde un pendrive en la placa original (Rockchip) de la Anycubic Kobra 3. **Quitas el pendrive y la impresora vuelve a ser la original** (con sus actualizaciones OTA).

> Puede que ya se supiera; yo no lo vi escrito. Correcciones bienvenidas. [English](README.md)

## Qué se consigue
- Con pendrive: Kalico + Moonraker + Mainsail + GuppyScreen (mi fork GuppyV) + Happy Hare + Tailscale + Spoolman a la vez, ~92 de 212 MB de RAM.
- Sin pendrive: firmware original. El firmware de los MCU cambia solo (Katapult + `mcu_auto.sh`).
- Recuperación tras corte de luz con macros.

## Qué NO hace
- **No es un instalador**: es documentación y mis scripts, adaptados a mi impresora. Léelos antes de ejecutar nada.
- No incluye nada de Anycubic (ni firmware, ni volcados, ni `.swu`, ni bootloader). Los docs explican cómo sacarlos de tu impresora.
- La recuperación tras corte aún no está probada con un corte real. El OTA oficial de los MCU deja de aplicarse con Katapult (ver docs).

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
