#!/bin/bash
# Proceso 127: corre pruebas sin ventana con el lanzador privado; salida en .cache/res/t_<prueba>.txt.
#   proceso/127-produccion-comun/pruebas.sh civ_smoke guardado ...   (tutorial_letra:letra y tutorial_letra:indefenso para los modos)
cd "$(dirname "$0")/../.." || exit 1
mkdir -p .cache/res
for t in "$@"; do
  f="${t%%:*}"; modo="${t#*:}"
  if [ "$modo" != "$t" ]; then
    ./proceso/127-produccion-comun/lanzar.sh 2400 godot --headless --path . -s "tests/$f.gd" -- --modo="$modo" > ".cache/res/t_${f}_$modo.txt" 2>&1
    out=".cache/res/t_${f}_$modo.txt"
  else
    ./proceso/127-produccion-comun/lanzar.sh 2400 godot --headless --path . -s "tests/$f.gd" > ".cache/res/t_$f.txt" 2>&1
    out=".cache/res/t_$f.txt"
  fi
  echo "$t (salida $?): $(grep -v '^$' "$out" | grep -iE 'ok|falla|error|hash' | tail -3 | tr '\n' ' ' | cut -c1-300)"
done
