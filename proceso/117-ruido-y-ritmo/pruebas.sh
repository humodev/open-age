#!/bin/bash
# Proceso 117: corre pruebas sin ventana con el lanzador privado y deja la salida en .cache/res/t_<prueba>.txt.
#   proceso/117-ruido-y-ritmo/pruebas.sh guardado mecanicas arte_guerra ...
cd "$(dirname "$0")/../.." || exit 1
for t in "$@"; do
  ./proceso/117-ruido-y-ritmo/lanzar.sh 2400 godot --headless --path . -s "tests/$t.gd" > ".cache/res/t_$t.txt" 2>&1
  echo "$t (salida $?): $(grep -v '^$' ".cache/res/t_$t.txt" | grep -iE 'ok|falla|error|hash' | tail -3 | tr '\n' ' ' | cut -c1-300)"
done
