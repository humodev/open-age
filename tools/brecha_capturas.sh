#!/usr/bin/env bash
# --- proceso/110 --- Capturas de la revisión «brecha AAA», una corrida de Godot por vez, con tope de
# memoria (4 GB) y sin arrancar si hay menos de 6 GB libres o ya hay 3 Godot de prueba aparte del menú.
#   tools/brecha_capturas.sh <dir> <prefijo> <args de tools/brecha_fotos.gd y del juego…>
# Ejemplo: tools/brecha_capturas.sh proceso/110-brecha-aaa/capturas inca_e2_ --civ=tawantinsuyu \
#            --demo=base --edad=2 --tomas=lejos@base@30,cerca@base@15@40
set -u
cd "$(dirname "$0")/.."
dir=$1; pre=$2; shift 2
mkdir -p "$dir"
for i in $(seq 1 60); do
  disp=$(awk '/MemAvailable/ {print int($2/1048576)}' /proc/meminfo)
  pruebas=$(pgrep -fc '^(/usr/bin/)?godot .*(--headless|-s |--shot)' || true)
  if [ "$disp" -ge 6 ] && [ "$pruebas" -lt 3 ]; then break; fi
  echo "esperando: ${disp} GB libres, ${pruebas} Godot de prueba"; sleep 20
done
systemd-run --user --scope -q -p MemoryMax=4G -p MemorySwapMax=1G \
  timeout 600 godot --path . --resolution 1920x1080 -s tools/brecha_fotos.gd -- \
  --dir="$dir" --prefijo="$pre" --mute "$@" 2>&1 | grep -E "captura:|pelea:|ERROR|rror" | grep -v "^$" | head -20
