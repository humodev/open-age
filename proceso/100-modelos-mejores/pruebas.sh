#!/bin/bash
# Pruebas del proceso 100 (solo imagen): una a la vez, con el lanzador privado.
#   proceso/100-modelos-mejores/pruebas.sh iconos grilla test_paleta materiales_utileria
D="$(cd "$(dirname "$0")" && pwd)"
cd "$D/../.." || exit 1
for t in "$@"; do
  "$D/lanzar.sh" 1500 godot --headless --path . -s "tests/$t.gd" > "$D/pruebas/$t.txt" 2>&1
  echo "== $t rc=$?"
  grep -v "^ *at:\|resources still\|ObjectDB\|^Godot\|^$" "$D/pruebas/$t.txt" | tail -3
done
