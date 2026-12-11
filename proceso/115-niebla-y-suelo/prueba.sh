#!/usr/bin/env bash
# --- proceso/115 --- Vuelta corta de ajuste: dos biomas de suelo y la niebla en los dos estilos.
#   proceso/115-niebla-y-suelo/prueba.sh <prefijo>
set -u
cd "$(dirname "$0")/../.."
p=$1
d=proceso/115-niebla-y-suelo/prueba
for b in ${BIOMAS:-siames mapuche}; do
  tools/brecha_capturas.sh "$d" "${p}_${b}_" --civ=mapuches --terreno=pampa --bioma="$b" --seed=7 --nofog --ancho=1400 --cuadros=30 --tomas=suelo@base@34
done
for e in ${NIEBLA-pizarra gouache}; do
  tools/brecha_capturas.sh "$d" "${p}_niebla_${e}_" --civ=mapuches --terreno=pampa --bioma=andino --seed=7 --ancho=1400 \
    --niebla="$e" --esperar=20 --cuadros=30 --tomas=frente@frente@34,lejos@frente@55
done
