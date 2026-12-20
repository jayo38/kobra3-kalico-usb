# Kobra 3 + Kalico from a USB stick (reversible)

Notes and scripts to run **Debian + Kalico + Moonraker + Mainsail** from a USB stick on the stock Rockchip board of the Anycubic Kobra 3. **Remove the stick and the printer is the original again** (stock firmware and its OTA updates still work).

> Maybe this was already known, I just didn't find it written down. Corrections welcome. / Quizá ya se sabía; yo no lo vi escrito. [Leer en español](README.es.md)

## What it achieves
- Stick in: Kalico + Moonraker + Mainsail + GuppyScreen (my fork GuppyV) + Happy Hare + Tailscale + Spoolman, all at once, ~92 of 212 MB RAM.
- Stick out: stock firmware. MCU firmware switches by itself (Katapult + `mcu_auto.sh`).
- Power-loss recovery with plain G-code macros.

## What it does NOT do
- It is **not an installer**. It is documentation and my own scripts, adapted to my printer; read before running anything.
- It does not include or redistribute anything from Anycubic (no firmware, dumps, `.swu`, bootloader). The docs explain how to dump them from your own printer.
- Power-loss recovery is not tested with a real power cut yet. The stock OTA of the MCUs does not apply once Katapult is installed (see docs).

## Risk
You can **brick an MCU** (board or toolhead). Have an ST-Link and read [MCU recovery](docs/04-mcu-recovery.md) first. Never flash without being able to cut power. No warranty.

## Docs
1. [Boot from USB and return to stock](docs/01-boot-from-usb.md)
2. [MCU memory map and Katapult](docs/02-mcu-and-katapult.md)
3. [Front connector: USB, not CAN](docs/03-front-connector.md)
4. [MCU recovery over SWD](docs/04-mcu-recovery.md)
5. [Lessons learned](docs/05-lessons.md)
6. [Power-loss recovery (macros)](docs/06-power-loss-recovery.md)
7. [**Troubleshooting**](docs/troubleshooting.md)

`scripts/` and `config/` are examples with placeholders (`<PRINTER_IP>`, `<SERVER_TAILSCALE_IP>`). `patches/` is a tiny patch for Katapult's flashtool.

## Help
Improved something? Please open an issue or PR, or tell me: I want to download your better version. I'm in exams season, so replies may be slow.

## Credits and license
See [NOTICE.md](NOTICE.md). MIT (c) 2026 Diego (jayo38): use it freely, just keep my name and the license text.
