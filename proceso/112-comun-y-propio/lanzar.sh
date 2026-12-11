#!/bin/bash
# Lanzador privado del proceso 112: Godot con tope de 4 GB, solo con >= 6 GB libres
# y como mucho 3 procesos de Godot en total (el menú del autor y menos de 3 de prueba).
#   lanzar.sh <segundos> godot <args…>
WT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$WT" || exit 1
T="$1"; shift
while true; do
  L=$(awk '/MemAvailable/ {print int($2/1048576)}' /proc/meminfo)
  N=$(pgrep -c -x godot)
  [ "$L" -ge 6 ] && [ "$N" -le 3 ] && break
  echo "esperando ($L GB libres, $N godot)" >&2; sleep 15
done
exec systemd-run --user --scope -q -p MemoryMax=4G -p MemorySwapMax=1G timeout "$T" "$@"
