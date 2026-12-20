# mcu_id.py <puerto> -> imprime "VER <version>" o "VER NONE" (solo pregunta, no graba)
import sys, io, contextlib
sys.path.insert(0, '/root')
import mcu_ota_flasher as f
try:
    with contextlib.redirect_stdout(io.StringIO()):
        ser, d, seq, _ = f.connect_and_query(sys.argv[1], 576000, announce=False, attempts=3)
        ser.close()
    print("VER", d.get("version", "NONE"))
except Exception:
    print("VER NONE")
