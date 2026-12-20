# 3. Front connector (the ACE Pro one): USB, not CAN
4 pins: 24 V, GND, D+, D−.
- Unpowered: ~26 kΩ between the two data pins (no 120 Ω → no CAN termination). Not conclusive alone.
- Powered: **0 V** on both data pins (idle CAN would be ~2.5 V) → **USB** (no VBUS). Matches justinh-rahb/ACEPRO.
- The SoC has no CAN and the kernel has no SocketCAN.

Tips: measure with power off first; with power on only measure voltage and never let a probe join 24 V with D+/D−. D+/D− swapped does not break anything, it just does not enumerate.

Using a BTT EBB42 (STM32G0B1) as MMU: build Klipper firmware in **USB mode** (USB on PA11/PA12, CAN on PB0/PB1), power it at 24 V from the same connector, add it as `[mcu mmu]` via `/dev/serial/by-id/...`, and run Happy Hare inside Klipper. Test it with a normal USB-C cable first. In my tests RAM was fine (~92/212 MB with Happy Hare).
