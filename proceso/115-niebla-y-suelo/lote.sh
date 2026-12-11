#!/usr/bin/env bash
# --- proceso/115 --- Lote de capturas (antes o después): suelo por bioma sin niebla, la niebla en el
# frente y la base a los minutos 2 y 15 (IA contra IA, la vista corriendo, para que se formen los
# caminos). Usa el lanzador con tope de memoria (tools/brecha_capturas.sh), una corrida por vez.
#   proceso/115-niebla-y-suelo/lote.sh <dir de salida absoluto> <partes: suelo,niebla,caminos> [args extra...]
# Se corre desde la raíz del repo que se quiere fotografiar (cwd).
set -u
d=$1; partes=$2; shift 2
if [[ $partes == *suelo* ]]; then
  for b in andino mapuche atlantico etiope siames; do
    tools/brecha_capturas.sh "$d" "${b}_" --civ=mapuches --terreno=pampa --bioma="$b" --seed=7 --nofog --ancho=1400 --cuadros=30 \
      --tomas=suelo@base@34,cerca@base@18 "$@"
  done
fi
if [[ $partes == *niebla* ]]; then
  for b in andino mapuche atlantico; do
    for e in ${NIEBLA-pizarra gouache}; do
      tools/brecha_capturas.sh "$d" "niebla_${b}_${e}_" --civ=mapuches --terreno=pampa --bioma="$b" --seed=7 --ancho=1400 --cuadros=30 \
        --niebla="$e" --esperar=20 --tomas=frente@frente@34,base@base@40 "$@"
    done
  done
fi
if [[ $partes == *caminos* ]]; then
  for m in 2 15; do
    tools/brecha_capturas.sh "$d" "caminos_m${m}_" --aivai --civ=mapuches --rival=etiopia --terreno=pampa --bioma=mapuche \
      --seed=5 --speed=6 --ancho=1400 --esperar=$((m * 60)) --tomas=base@base@34 "$@"
  done
fi
