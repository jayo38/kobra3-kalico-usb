# 4. Recover a dead MCU (ST-Link / SWD)
Go in order and stop when it works.

**0. SSH.** Custom: `ssh root@<PRINTER_IP>`. Stock/Rinkhals: add `-o HostKeyAlgorithms=+ssh-rsa`. If only port 80 answers, Rinkhals disabled itself (`/useremain/rinkhals/.disable-rinkhals`): use a **FAT** USB drive with an empty `.enable-rinkhals` in the root *instead of* the ext4 stick, reboot, then remove that file.

**1. Free the ports (stock mode).** `killall K3SysUi gklib` (never `gkapi`: it carries the wifi) — otherwise gklib steals the serial ports.

**2. See the state.** Run `mcu_id.py /dev/ttyS3` and `flashtool.py -d /dev/ttyS3 -b 576000 -s`. `VER ...` = firmware alive. `Katapult Connected` = waiting in Katapult → step 3. Nothing → step 4.

**3. Flash over serial.** `flashtool.py -d /dev/ttyS3 -b 576000 -f firmware.bin` (use the patched one, 2 passes). Running firmware: `-r` first.

**4. ST-Link over SWD (in person).**
- Board: factory pads near the MCU: 3V, GND, DIO, CLK, Reset. Connect **DIO, CLK, GND** (Reset optional), printer powered by 24 V. **Do not connect the ST-Link 3.3 V.**
- `pyocd flash -t gd32f303rb -f 1m -a 0x08002000 firmware.bin`, then `pyocd reset -t gd32f303rb` (the long "svd" error is harmless). If Katapult itself is damaged, flash it to 0x08000000.
- Disconnect when done (with Reset held the MCU can stay halted).
- Debug: halt, `reg pc`: below 0x08002000 = Katapult, above = firmware.

Rules: never test automatic flashing without being able to cut power; `gpio41` only cuts USB, it does **not** reset the MCUs; a hung MCU needs a power cycle.
