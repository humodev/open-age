#!/bin/bash
# Pruebas del proceso 118 (solo imagen): una a la vez con el lanzador privado; salidas en pruebas/.
WT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$WT" || exit 1
L="$WT/proceso/118-siluetas/lanzar.sh"
O="$WT/proceso/118-siluetas/pruebas"
for t in test_determinism civ_smoke iconos grilla test_paleta materiales_utileria siluetas; do
  "$L" 1500 godot --headless --path "$WT" -s "tests/$t.gd" > "$O/$t.txt" 2>&1
  echo "$t: $? $(grep -aE 'RESULTADO|OK$|hash|FALL' "$O/$t.txt" | tail -2 | tr '\n' ' ')"
done
