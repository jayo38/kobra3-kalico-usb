# 6. Power-loss recovery with macros
`config/recuperacion.cfg` + `config/scripts/plr.sh`, same logic I use on another Klipper printer.
- Saves every 3 s to `plr_datos.cfg` (atomic write). Does not use `save_variables` (Happy Hare has its own) nor `START_PRINT`. Does not save while Z < 0.5 mm.
- After a power cut, Mainsail shows a Resume/Discard prompt (or run `PLR_AVISO`).
- `PLR_REANUDAR ESPERA=90 SUBIR=5`: heats, waits, lifts, homes X/Y, returns and continues. Z is raised by a margin (default 0.15 mm, `PLR_MARGEN VALOR=0.2`) because Z sags a little on cut. `PLR_DESCARTAR` discards. Filament must still be loaded.
- Paths assume `/root/printer_data/config`. **Not tested with a real power cut on this board yet.**
