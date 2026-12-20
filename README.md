# Kobra 3 + Kalico from a USB stick (reversible)

Notes and scripts to run **Debian + Kalico + Moonraker + Mainsail** from a USB stick on the stock Rockchip board of the Anycubic Kobra 3. **Remove the stick and the printer is the original again** (stock firmware and its OTA updates still work).

> Maybe this was already known, I just didn't find it written down. Corrections welcome. / Quizá ya se sabía; yo no lo vi escrito. [Leer en español](README.es.md)

## Why this is different
This is **real, free Kalico** (a Klipper fork) on the Kobra 3's own hardware: the stock board and MCUs, nothing added. Not GoKlipper, not a port, not a bridge or tunnel to the stock firmware. Host and MCU firmware are Kalico, built from its upstream release, with a normal Debian, Moonraker and Mainsail, and you update them like on any Raspberry Pi, CB1 or Manta setup. It just reuses the original hardware. Pull the stick and the printer is stock again. I haven't seen another setup that does this, which is why I'm sharing it.

## Requirements
- A Kobra 3 with **[Rinkhals](https://github.com/jbatonnet/Rinkhals) installed** (this is mandatory: it gives root SSH and the stock-side hooks I build on; nothing of its code is copied here).
- A good-quality USB stick or SSD (>= 16 GB), an ST-Link (recovery), and a second Linux machine (ideally aarch64) to build the Debian rootfs and firmware.

## What it achieves
- Stick in: Kalico + Moonraker + Mainsail + GuppyScreen (my fork [GuppyV](https://github.com/jayo38/GuppyV), GPLv3) + Happy Hare + Tailscale + Spoolman, all at once, ~92 of 212 MB RAM.
- Stick out: stock firmware. MCU firmware switches by itself (Katapult + `mcu_auto.sh`).
- Power-loss recovery with plain G-code macros.

## What it does NOT do
- It is **not an installer**. It is documentation and my own scripts, adapted to my printer; read before running anything.
- It does not include or redistribute anything from Anycubic (no firmware, dumps, `.swu`, bootloader). The docs explain how to dump them from your own printer.
- Power-loss recovery is not tested with a real power cut yet. The stock OTA of the MCUs does not apply once Katapult is installed (see docs).

## How to set it up today (manual, no one-liner yet)
There is **no installer or `curl | sh` yet**: that comes after my exams. Today it is manual; this is the real order. Read each doc first.
1. Install Rinkhals (follow its own guide) and check `ssh root@<PRINTER_IP>` works (add `-o HostKeyAlgorithms=+ssh-rsa`).
2. **Dump your own MCU flash over SWD** (board and toolhead) and keep it private ([doc 4](docs/04-mcu-recovery.md), [doc 2](docs/02-mcu-and-katapult.md)).
3. Build a Debian trixie armhf rootfs on the stick (ext4, label `debian`, small journal) with Kalico, Moonraker, Mainsail, lighttpd, dropbear, `python3-numpy`. Use [GuppyV](https://github.com/jayo38/GuppyV) for the screen.
4. Copy `scripts/` to `/useremain/pk/`, adapt `main.sh` (included, see [doc 1](docs/01-boot-from-usb.md)) and add the hook in `start.sh`.
5. Put Katapult + Kalico on the MCUs, toolhead first ([doc 2](docs/02-mcu-and-katapult.md)); use `patches/` for safe flashing.
6. Use `config/` as a starting point (`printer_kalico.example.cfg` is my reference config).
7. Reboot with the stick in. Stick out = stock again.

**Planned (after exams):** an installer that does steps 3-5 with a couple of copy-paste `curl` commands over the Rinkhals SSH. **Known gap:** option A (Katapult) breaks the stock OTA; option B avoids that; and note that in "stock" mode the MCUs run the Kobra-S1 Klipper-fork MCU firmware (not Anycubic's own build).

## Status and honesty
This is a **work in progress, not a polished product**: it works on my printer, but it is rough, manual and will break in places on yours. I'm in exams season; I expect to improve it (installer, Katapult fix) in **about 2 months** when I have time; I'll keep updating it then. Anyone is welcome to improve it: please tell me (issue/PR), I'll gladly use your version too.

## Two ways to handle the MCU firmware
- **Option A, Katapult (what I did and tested):** Katapult as bootloader, firmware at 0x2000, every mode change (stick in/out) reflashes both MCUs over serial, 20-40 s each. It works for me, but it replaces the stock bootloader's OTA path, so the official MCU OTA no longer applies.
- **Option B, OTA only (not mine, I have not used it):** the **Kobra-S1 project** ([Kobra-S1/klipper-kobra-s1](https://github.com/Kobra-S1/klipper-kobra-s1/blob/Kobra-S1-Dev/), branch `Kobra-S1-Dev`) builds Klipper MCU firmware linked at 0x8000 and sends it by OTA, **without Katapult**, keeping the stock bootloader and OTA. Its author says it also works on the K3. I knew it was possible and used parts of their repo: their Klipper host until 13 Dec 2026, when I moved to Kalico; their OTA flasher, once (13 Dec 2026), to install Katapult through the stock OTA; and, still today, their MCU firmware (rebuilt for Katapult) for stock mode and their printer config as the base of mine and of the example. But I didn't fully understand how to use their OTA route, so I went with Katapult. If you can follow it, it is probably the cleaner option. I don't know whether it can handle the stick switching, which in my setup means reflashing the MCUs on every mode change.

Much of what I did builds on their work. What is mine: Kalico on a USB stick, the stick/stock mode switch, the recovery notes and the docs. Information and tools only; what you do with your printer is your call.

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
