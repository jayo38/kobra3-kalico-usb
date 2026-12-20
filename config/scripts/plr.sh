#!/bin/sh
# ---------------------------------------------------------------------
# plr.sh - guarda los datos de recuperacion tras corte de luz.
# Lo llama Klipper/Kalico desde comun/recuperacion.cfg (RUN_SHELL_COMMAND).
# CAMBIO 19-12-2026: creado.
#
# Escribe ../plr_datos.cfg (una macro _PLR_DATOS con variables) que
# Klipper lee al arrancar. Escritura ATOMICA: archivo .tmp + sync + mv,
# asi un corte de luz a mitad nunca deja el archivo roto.
#
# Uso:  plr.sh borrar
#       plr.sh guardar Zreal POS Z X Y E ABS_E CAMA BOQUILLA VENT ZOFF ARCHIVO...
# ---------------------------------------------------------------------
D="$(cd "$(dirname "$0")/.." && pwd)"
F="$D/plr_datos.cfg"
T="$F.tmp"

if [ "$1" = "ajuste" ] && [ $# -eq 2 ]; then
    # plr.sh ajuste MARGEN -> plr_ajustes.cfg (persistente; lo lee Klipper al arrancar)
    A="$D/plr_ajustes.cfg"
    printf '# Escrito por PLR_MARGEN. No editar.\n[gcode_macro _PLR_AJUSTES]\nvariable_margen: %s\ngcode:\n' "$2" > "$A.tmp"
    sync "$A.tmp" 2>/dev/null; mv -f "$A.tmp" "$A"; sync "$D" 2>/dev/null || sync
    exit 0
fi

if [ "$1" = "guardar" ] && [ $# -ge 13 ]; then
    ZR=$2; POS=$3; Z=$4; X=$5; Y=$6; E=$7; ABSE=$8
    CAMA=$9; BOQ=${10}; VENT=${11}; ZOFF=${12}
    shift 12
    ARCH=$(printf '%s' "$*" | sed 's/\\/\\\\/g; s/"/\\"/g')
    cat > "$T" <<EOF
# Escrito por scripts/plr.sh (recuperacion tras corte de luz). No editar.
[gcode_macro _PLR_DATOS]
variable_activo: 1
variable_archivo: "$ARCH"
variable_pos: $POS
variable_z_real: $ZR
variable_z: $Z
variable_x: $X
variable_y: $Y
variable_e: $E
variable_abs_e: $ABSE
variable_cama: $CAMA
variable_boquilla: $BOQ
variable_ventilador: $VENT
variable_z_offset: $ZOFF
gcode:
EOF
else
    cat > "$T" <<EOF
# Escrito por scripts/plr.sh (recuperacion tras corte de luz). No editar.
[gcode_macro _PLR_DATOS]
variable_activo: 0
gcode:
EOF
fi
sync "$T" 2>/dev/null
mv -f "$T" "$F"
sync "$D" 2>/dev/null || sync
