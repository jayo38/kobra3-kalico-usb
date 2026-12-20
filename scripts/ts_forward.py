#!/usr/bin/env python3
"""Reenviador TCP local -> servidor por Tailscale (modo userspace).
Tailscale sin /dev/net/tun no deja que los programas de la impresora lleguen a IPs 100.x;
solo ofrece un proxy SOCKS5 en 127.0.0.1:1055. Este script escucha en 127.0.0.1:7912 y reenvia
cada conexion por ese proxy al Spoolman del server. Moonraker usa http://127.0.0.1:7912.
Instalado en /root/ts_forward.py; servicio 'spoolfwd' del supervisorctl falso."""
import asyncio

LISTEN = ("127.0.0.1", 7912)
TARGET = ("<SERVER_TAILSCALE_IP>", 7912)   # server (your server) por Tailscale + puerto de Spoolman
SOCKS = ("127.0.0.1", 1055)


async def pipe(r, w):
    try:
        while True:
            d = await r.read(65536)
            if not d:
                break
            w.write(d)
            await w.drain()
    except Exception:
        pass
    finally:
        try:
            w.close()
        except Exception:
            pass


async def handle(cr, cw):
    sw = None
    try:
        sr, sw = await asyncio.wait_for(asyncio.open_connection(*SOCKS), 5)
        sw.write(b"\x05\x01\x00")
        await sr.readexactly(2)
        ip = bytes(int(x) for x in TARGET[0].split("."))
        sw.write(b"\x05\x01\x00\x01" + ip + TARGET[1].to_bytes(2, "big"))
        await sw.drain()
        h = await asyncio.wait_for(sr.readexactly(4), 15)
        if h[1] != 0:
            raise OSError("socks error %d" % h[1])
        await sr.readexactly({1: 4, 4: 16}.get(h[3], 0) + 2)
    except Exception:
        cw.close()
        if sw:
            sw.close()
        return
    await asyncio.gather(pipe(cr, sw), pipe(sr, cw))


async def main():
    srv = await asyncio.start_server(handle, *LISTEN)
    async with srv:
        await srv.serve_forever()

asyncio.run(main())
