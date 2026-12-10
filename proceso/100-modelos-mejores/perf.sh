#!/bin/bash
# FPS y VRAM del kit de murallas por preset (proceso 100): la demo de piezas con un recinto de
# 30 casillas de lado (≈ 120 muros, 4 torres, 4 puertas) en la sierra, 30 s, una a la vez.
#   proceso/100-modelos-mejores/perf.sh <civ> <preset> [kit_apagado]
D="$(cd "$(dirname "$0")" && pwd)"
cd "$D/../.." || exit 1
CIV="$1"; PRE="$2"; APAG="$3"
if [ -n "$APAG" ]; then sed -i 's/^ "activo": true,/ "activo": false,/' data/arte_kit_murallas.json; fi
"$D/lanzar.sh" 120 godot --path . -- --demo=piezas --lado=30 --civ="$CIV" --terreno=sierra --seed=100 --nofog --mute --perf --graficos="$PRE" --cam=esquina,-8,-6,22,50 --shot="$D/../../screenshots/perf_$CIV_$PRE.png" --shot-at=32 2>&1 | grep "^perf:" | tail -4
if [ -n "$APAG" ]; then sed -i 's/^ "activo": false,/ "activo": true,/' data/arte_kit_murallas.json; fi
