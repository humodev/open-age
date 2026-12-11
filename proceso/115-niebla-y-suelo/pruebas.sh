#!/usr/bin/env bash
# --- proceso/115 --- Las pruebas de la etapa, una por vez, con tope de memoria; la salida va a pruebas/.
set -u
cd "$(dirname "$0")/../.."
o=proceso/115-niebla-y-suelo/pruebas
mkdir -p "$o"
esperar() {
  for i in $(seq 1 120); do
    disp=$(awk '/MemAvailable/ {print int($2/1048576)}' /proc/meminfo)
    pruebas=$(pgrep -fc '^(/usr/bin/)?godot .*(--headless|-s |--shot)' || true)
    if [ "$disp" -ge 6 ] && [ "$pruebas" -lt 3 ]; then return; fi
    sleep 15
  done
}
for t in test_determinism test_paleta materiales_utileria test_opciones bench; do
  esperar
  systemd-run --user --scope -q -p MemoryMax=4G -p MemorySwapMax=1G timeout 1800 \
    godot --headless --path . -s tests/$t.gd > "$o/$t.txt" 2>&1
  echo "$t: salida $? · $(tail -3 "$o/$t.txt" | tr '\n' ' ')"
done
