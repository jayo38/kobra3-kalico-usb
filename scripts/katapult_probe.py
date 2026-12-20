# katapult_probe.py <puerto> -> "KATAPULT" si Katapult contesta a CONNECT, si no "NO"
# Solo manda una orden CONNECT de Katapult (8 bytes). Un firmware Klipper la ignora.
import sys, serial, time
try:
    s = serial.Serial(sys.argv[1], 576000, timeout=0.5)
    s.reset_input_buffer()
    for _ in range(3):
        s.write(bytes.fromhex("01881100f17c9903"))
        r = s.read(64)
        if r.find(b"\x01\x88") >= 0 and b"\x99\x03" in r:
            print("KATAPULT"); sys.exit(0)
        time.sleep(0.2)
    print("NO")
except Exception as e:
    print("NO", e)
