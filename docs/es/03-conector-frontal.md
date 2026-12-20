# 3. Conector frontal (el del ACE Pro): USB, no CAN
4 pines: 24 V, GND, D+, D−.
- Apagado: ~26 kΩ entre los datos (sin 120 Ω → sin terminación CAN); por sí solo no concluye.
- Encendido: **0 V** en ambos datos (CAN en reposo daría ~2,5 V) → **USB** (sin VBUS). Coincide con justinh-rahb/ACEPRO.
- El SoC no tiene CAN y el kernel no tiene SocketCAN.

Consejos: mide primero apagado; encendido solo tensión y nunca juntes 24 V con D+/D−. D+/D− al revés no rompe nada, solo no enumera.

EBB42 (STM32G0B1) como MMU: compila Klipper en **modo USB** (USB PA11/PA12, CAN PB0/PB1), aliméntala a 24 V del conector, añádela como `[mcu mmu]` por `/dev/serial/by-id/...` y Happy Hare dentro de Klipper. Prueba antes con USB-C normal. Con Happy Hare la RAM iba bien (~92/212 MB).
