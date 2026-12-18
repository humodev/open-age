#!/bin/bash
# Las pruebas del proceso 121, una a la vez con el lanzador privado. Salidas en pruebas/.
cd "$(dirname "$0")/../.." || exit 1
P=proceso/121-estandartes-y-emblema
for t in ${@:-test_determinism civ_smoke test_opciones test_paleta iconos siluetas emblemas red red_relevo}; do
  "$P/lanzar.sh" 1500 godot --headless --path . -s "tests/$t.gd" > "$P/pruebas/$t.txt" 2>&1
  echo "$t: $? $(grep -E 'RESULTADO|hash|OK$|FALL' "$P/pruebas/$t.txt" | tail -2 | tr '\n' ' ')"
done
