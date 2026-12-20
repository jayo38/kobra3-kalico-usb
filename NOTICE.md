# Credits / Créditos
- **Rinkhals** by Julien Batonnet (jbatonnet), MIT: https://github.com/jbatonnet/Rinkhals . Studying how it hooks into the stock boot is what showed me where to start. Nothing of its code is copied here. / Estudiar cómo se engancha al arranque original me dio la pista de por dónde tirar. No se copia código suyo.
- **Kalico** (Klipper fork), **Katapult** (Eric Callahan "Arksine", GPLv3), **Klipper** (Kevin O'Connor).
- **Happy Hare** (moggieuk), MMU software.
- **GuppyScreen** (ballaswag, coreflake1) and my fork **GuppyV** (GPLv3, mine): https://github.com/jayo38/GuppyV (linked, not copied).
- **Antiriad** (K3 MCU OTA tool / Kobra-S1 Klipper fork): used by `scripts/flash_kalico.sh`, not included. Get it from its own project.
- ACEPRO notes by justinh-rahb on the front connector.
- Claude (Anthropic) helped me write the scripts and notes.
"Anycubic" and "Kobra" are trademarks of their owners; this project is unofficial and not affiliated. No Anycubic code, firmware or binaries are included.
- `config/printer_kalico.example.cfg` derives from the printer config of the Kobra-S1 Klipper fork (third-party; check that project for its license). If its author objects, I'll remove it.
- **Rinkhals is required** to use this (root SSH on stock).
- **Kobra-S1 project** ([Kobra-S1/klipper-kobra-s1](https://github.com/Kobra-S1/klipper-kobra-s1/blob/Kobra-S1-Dev/)): its Klipper MCU build linked at 0x8000 with OTA (works on the K3) is option B for the MCU firmware (I used parts of their repo, including their OTA flasher to install Katapult, but went with Katapult, option A, as I didn't fully understand their OTA route) and a big part of the idea I built on. My contribution is running Kalico from a USB stick, reversible.
