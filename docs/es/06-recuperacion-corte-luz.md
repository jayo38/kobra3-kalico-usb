# 6. Recuperación tras corte de luz con macros
`config/recuperacion.cfg` + `config/scripts/plr.sh` (misma lógica que uso en otra Klipper).
- Guarda cada 3 s en `plr_datos.cfg` (escritura atómica). No usa `save_variables` (Happy Hare tiene el suyo) ni `START_PRINT`. No guarda con Z < 0,5 mm.
- Tras el corte, Mainsail avisa Reanudar/Descartar (o `PLR_AVISO`).
- `PLR_REANUDAR ESPERA=90 SUBIR=5`: calienta, espera, sube, home X/Y, vuelve y sigue. Sube la Z un margen (0,15 mm; `PLR_MARGEN VALOR=0.2`) porque la Z cae algo con el corte. `PLR_DESCARTAR` descarta. El filamento debe seguir cargado.
- Rutas en `/root/printer_data/config`. **Aún no probado con un corte real en esta placa.**
