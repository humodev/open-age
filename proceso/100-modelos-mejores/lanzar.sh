#!/bin/bash
# Lanzador privado del proceso 100: Godot o Blender con tope de 4 GB, solo si hay ≥ 6 GB libres.
#   lanzar.sh <segundos> godot|blender <args…>
WT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$WT" || exit 1
T="$1"; shift
while true; do
  L=$(awk '/MemAvailable/ {print int($2/1048576)}' /proc/meminfo)
  [ "$L" -ge 6 ] && break
  echo "esperando memoria ($L GB libres)" >&2; sleep 15
done
exec timeout "$T" systemd-run --user --scope -q -p MemoryMax=4G "$@"
