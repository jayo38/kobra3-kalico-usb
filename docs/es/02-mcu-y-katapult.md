# 2. Mapa de memoria de los MCU y Katapult
MCU placa GD32F303RBT6, cabezal GD32F303CBT6. 72 MHz, cristal 8 MHz, páginas de 2 KB, USART1 a 576000 (placa `ttyS3`, cabezal `ttyS0`).

| Región (stock, volcada por SWD de mi cabezal) | Dirección |
|---|---|
| Bootloader (código real < 0x4000) | 0x08000000 |
| APP1 | 0x08008000 |
| APP2 (OTA) | 0x08012000 |
| factory | 0x0801C000 |
| otadata | 0x0801E000 |

OTA stock = `[bin][8 hex CRC32 zlib][\n]`, máx 40960. Se graba en APP2, se marca `ota_data` app_flag 1 y al reiniciar el bootloader copia APP2 → APP1 y salta a 0x8000. El firmware stock v1.4.0 entiende "Request Serial Bootloader"/"CanBoot!" y puede saltar a Katapult.

**Lo que hice:** Katapult (8 KiB) en 0x08000000 y app en 0x08002000 (Kalico o un fork compatible con stock que declara versión `v1.4.0` para que no intente OTA). Config de Katapult: STM32F103, 8 MHz, USART1 PA10/PA9, 576000, 8 KiB, PB4. Instalado sin SWD enviando un *deployer* de Katapult por el OTA stock (necesita una herramienta OTA de terceros, ver NOTICE, y `scripts/flash_kalico.sh`). Primero cabezal, luego placa.

**Por qué el OTA oficial ya no se aplica:** con Katapult la app está en 0x2000, no en 0x8000, y ya no existe la copia APP2→APP1. Con un bootloader stock (de tu propio volcado) vuelve. Idea pendiente: un Katapult que quepa en 0x0–0x8000 e imite el OTA de Anycubic. Alternativa: trampolín en 0x2000 que salte a 0x8000.

**Vuelca el tuyo:** por SWD (doc 4): `pyocd cmd -t gd32f303rb -c "savemem 0x08000000 0x20000 backup.bin"`. Guárdalo privado, no lo publiques.

**Flashear seguro:** Katapult salta a la app tras `COMPLETE` **sin comprobarla**: bloque 0 = 0xFF + COMPLETE cuelga el MCU. Usa `patches/katapult_flashtool_no_complete.patch` (`KATAPULT_NO_COMPLETE=1`): pasada 1 = firmware con primer bloque 0xFF sin COMPLETE; pasada 2 = primera página real de 2 KB. Un corte entre pasadas deja Katapult vivo.
