#!/bin/bash
# FPS de la base completa con y sin la gramática de siluetas (proceso 118), por preset, una a la vez.
#   proceso/118-siluetas/perf.sh <civ> <preset> [apagado]
D="$(cd "$(dirname "$0")" && pwd)"
cd "$D/../.." || exit 1
CIV="$1"; PRE="$2"; APAG="$3"
if [ -n "$APAG" ]; then sed -i 's/^ "activo": true,/ "activo": false,/' data/arte_siluetas.json; fi
"$D/lanzar.sh" 150 godot --path "$(pwd)" -- --demo=base_completa --civ="$CIV" --terreno=llano --seed=118 --nofog --mute --perf --graficos="$PRE" --shot="$D/pruebas/perf_${CIV}_${PRE}${APAG:+_apagado}.png" --shot-at=32 2>&1 | grep "^perf:" | tail -3
if [ -n "$APAG" ]; then sed -i 's/^ "activo": false,/ "activo": true,/' data/arte_siluetas.json; fi
