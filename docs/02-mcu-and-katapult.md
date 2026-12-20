# 2. MCU memory map and Katapult
Board MCU: GD32F303RBT6. Toolhead: GD32F303CBT6. 72 MHz, 8 MHz crystal, 2 KB pages, USART1 at 576000 (board `ttyS3`, toolhead `ttyS0`).

## Stock layout (dumped by SWD from my own toolhead)
| Region | Address |
|---|---|
| Bootloader (real code < 0x4000) | 0x08000000 |
| APP1 | 0x08008000 |
| APP2 (OTA staging) | 0x08012000 |
| factory | 0x0801C000 |
| otadata | 0x0801E000 |

Stock OTA file = `[bin][8 hex CRC32 (zlib)][\n]`, max payload 40960. The image is written to APP2, `ota_data` app_flag 1 (APP_FLAG2) is set, and on reboot the bootloader copies APP2 → APP1 and jumps to 0x8000. The stock MCU firmware (v1.4.0) understands "Request Serial Bootloader" / "CanBoot!", so you can jump from it to Katapult.

## What I did
- Katapult (8 KiB) at 0x08000000, app at 0x08002000 (Kalico, or a stock-compatible fork reporting version `v1.4.0` so the stock host does not try OTA). Katapult config: STM32F103, 8 MHz, USART1 PA10/PA9, 576000, 8 KiB, button/pin PB4.
- Installed without SWD by sending a Katapult **deployer** through the stock OTA (the stock bootloader installs the deployer, the deployer writes Katapult). Needs a third-party OTA tool (see NOTICE) and `scripts/flash_kalico.sh`. Toolhead first, board second.

## Why the official OTA no longer applies
Katapult sits at a different layout (app at 0x2000, not 0x8000), so the stock APP2→APP1 copy no longer exists. Restoring a stock bootloader (from your own dump) at 0x0 brings stock OTA back. Idea not done: a Katapult built to fit 0x0–0x8000 and mimic the stock OTA handling (`otadata`, APP2→APP1) — then stock updates would work *and* serial flashing with Katapult. Alternative: a trampoline at 0x2000 jumping to 0x8000.

## Dump your own
Toolhead or board by SWD (see doc 4): `pyocd cmd -t gd32f303rb -c "savemem 0x08000000 0x20000 backup.bin"`. Keep it private; do not publish it.

## Flashing safely
Katapult jumps to the app after `COMPLETE` **without checking it**. Flashing with block 0 = 0xFF + COMPLETE hangs the MCU. Use `patches/katapult_flashtool_no_complete.patch` (env `KATAPULT_NO_COMPLETE=1`): pass 1 = firmware with first block 0xFF, no COMPLETE; pass 2 = real first 2 KB page. A power cut between passes leaves Katapult still alive.
