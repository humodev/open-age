#!/bin/bash
# Lanzador privado del proceso 122 (copia del de 117): Godot con tope de memoria.
#   lanzar.sh [--torneo] <segundos> godot <args…>
# Sin --torneo: espera >= 6 GB libres; tope 4 GB. Con --torneo: espera >= 10 GB libres y que no
# corra otro torneo (uno a la vez, 4 hilos); tope 4 GB.
T_MIN=6; MAXM=4G; TORNEO=0
if [ "$1" = "--torneo" ]; then TORNEO=1; T_MIN=10; MAXM=4G; shift; fi
T="$1"; shift
while true; do
  L=$(awk '/MemAvailable/ {print int($2/1048576)}' /proc/meminfo)
  OTRO=0
  if [ $TORNEO = 1 ] && pgrep -f '^(/usr/bin/)?godot .*(tests/torneo\.gd|tools/torneo_estilos\.gd)' >/dev/null; then OTRO=1; fi
  [ "$L" -ge $T_MIN ] && [ $OTRO = 0 ] && break
  echo "esperando ($L GB libres, otro torneo: $OTRO)" >&2; sleep 20
done
exec systemd-run --user --scope -q -p MemoryMax=$MAXM -p MemorySwapMax=1G timeout "$T" "$@"
