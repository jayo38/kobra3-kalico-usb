# 4. Recuperar un MCU muerto (ST-Link / SWD)
En orden, y para en cuanto funcione.

0. **SSH.** Propio: `ssh root@<PRINTER_IP>`. Stock/Rinkhals: añade `-o HostKeyAlgorithms=+ssh-rsa`. Si solo responde el puerto 80, Rinkhals se desactivó (`/useremain/rinkhals/.disable-rinkhals`): un USB **FAT** con `.enable-rinkhals` vacío en la raíz, *en lugar del* pendrive ext4, reiniciar y borrar ese fichero.
1. **Liberar puertos (stock):** `killall K3SysUi gklib` (nunca `gkapi`, lleva la wifi).
2. **Ver el estado:** `mcu_id.py /dev/ttyS3` y `flashtool.py -d /dev/ttyS3 -b 576000 -s`. `VER ...` = vivo; `Katapult Connected` = paso 3; nada = paso 4.
3. **Grabar por serie:** `flashtool.py -d /dev/ttyS3 -b 576000 -f firmware.bin` (el parcheado, 2 pasadas). Si tiene firmware, antes `-r`.
4. **ST-Link por SWD (en persona):** pads de fábrica junto al MCU (3V, GND, DIO, CLK, Reset). Conecta **DIO, CLK, GND** (Reset opcional) con la impresora a 24 V. **No conectes el 3,3 V del ST-Link.** `pyocd flash -t gd32f303rb -f 1m -a 0x08002000 firmware.bin` y `pyocd reset -t gd32f303rb` (el error largo de "svd" es inofensivo). Si Katapult está dañado, grábalo en 0x08000000. Desconecta el ST-Link al acabar. Diagnóstico: `halt`, `reg pc` (< 0x08002000 = Katapult).

Reglas: no pruebes grabación automática sin poder cortar la corriente; `gpio41` solo corta USB, **no** resetea los MCU.
