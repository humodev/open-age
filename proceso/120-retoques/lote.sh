#!/usr/bin/env bash
# --- proceso/120 --- Capturas antes y después de los retoques, una corrida de Godot por vez.
#   proceso/120-retoques/lote.sh <repo a fotografiar> <sufijo> [partes: tef,arroz,inca,ariete,casa,sigilo,escalinata]
# Las tomas van a proceso/120-retoques/capturas/ de ESTE repo. LANZAR: el lanzador con tope de memoria
# (systemd-run con MemoryMax=4G, espera 6 GB libres y menos de 3 Godot de prueba); es privado.
set -u
R=$1; S=$2; P=${3:-tef,arroz,inca,ariete,casa,sigilo,escalinata}
AQUI=$(cd "$(dirname "$0")" && pwd)
OUT=$AQUI/capturas
mkdir -p "$OUT"
L=${LANZAR:?falta LANZAR}
shot() { # nombre, args
  local n=$1; shift
  timeout 600 "$L" --path "$R" --resolution 1600x900 -- --nofog --mute --seed=100 --shot="$OUT/$n.png" --shot-at=40 --speed=4 "$@" 2>&1 | grep -E "SCRIPT ERROR|rror:" | head -5
}
foto() { # prefijo, tomas, args (tools/brecha_fotos.gd: la cámara sobre el blanco, p. ej. la granja propia más cercana)
  local pre=$1 tomas=$2; shift 2
  timeout 600 "$L" --path "$R" --resolution 1600x900 -s tools/brecha_fotos.gd -- --nofog --mute --seed=100 --dir="$OUT" --prefijo="$pre" \
    --ancho=1600 --tomas="$tomas" "$@" 2>&1 | grep -E "SCRIPT ERROR|captura:|rror:" | head -5
}
[[ $P == *tef* ]] && foto "granja_tef_${S}_" "cerca@granja@5@40" --civ=etiopia --terreno=llano --demo=granjas --granjas=8 --esperar=45 --speed=4
[[ $P == *arroz* ]] && foto "granja_arrozal_${S}_" "cerca@granja@6@44" --civ=ayutthaya --terreno=llano --demo=granjas --granjas=8 --esperar=45 --speed=4
[[ $P == *inca* ]] && foto "granjero_inca_${S}_" "cerca@granja@4@34" --civ=tawantinsuyu --terreno=llano --demo=granjas --granjas=8 --esperar=30 --speed=4
if [[ $P == *ariete* ]]; then
  timeout 600 "$L" --path "$R" --resolution 1600x900 -s tools/sin_maquetas_asedio.gd -- --civ=castilla --demo=base --edad=4 \
    --terreno=llano --nofog --mute --dir="$OUT" --prefijo="ariete_${S}_" --zoom=22 2>&1 | grep -E "SCRIPT ERROR|captura|rror:" | head -5
fi
if [[ $P == *casa* ]]; then
  timeout 600 "$L" --path "$R" --resolution 1600x900 -s tools/estado_edificio_tiras.gd -- --civ=castilla --tipo=casa --terreno=llano \
    --nofog --mute --dir="$OUT" --nombre="obra_castilla_$S" 2>&1 | grep -E "SCRIPT ERROR|rror:" | head -5
fi
if [[ $P == *sigilo* ]]; then
  timeout 600 "$L" --path "$R" --resolution 1600x900 -s tools/brecha_fotos.gd -- --civ=guaranies --terreno=llano --seed=7 --nofog --mute \
    --dir="$OUT" --prefijo="sigilo_${S}_" --esperar=70 --ancho=1600 --tomas=monte@monte@9 2>&1 | grep -E "SCRIPT ERROR|captura:|rror:" | head -5
fi
if [[ $P == *escalinata* ]]; then
  for e in 3 4; do
    shot "escalinata_e${e}_$S" --civ=tawantinsuyu --terreno=cerro --demo=camino --edad=$e --cam=demo,6,0,11,48
  done
fi
