#!/bin/bash
# Todos los casos de red en condiciones reales (proceso/70-rendimiento-y-red), uno por vez, con
# tools/red_netem.sh y tests/red_condiciones.gd. Salidas en <dir>/red_<caso>.txt y el resumen
# (las líneas CONDICIONES) en <dir>/red_resumen.txt.
#
#   tools/red_condiciones.sh [dir] [ticks] [--antes=1]
cd "$(dirname "$0")/.."
dir=${1:-proceso/70-rendimiento-y-red/pruebas}
ticks=${2:-1200}
extra_todos=${3:-}
mkdir -p "$dir"
: > "$dir/red_resumen.txt"
# nombre demora_ms vaiven_ms perdida_pct args
while read -r nombre d j l extra; do
  [ -z "$nombre" ] && continue
  systemd-run --user --scope -q -p MemoryMax=4G -p MemorySwapMax=1G timeout 900 \
    tools/red_netem.sh "$d" "$j" "$l" -- godot --headless --path . -s tests/red_condiciones.gd -- \
    --ticks="$ticks" --perfil="$nombre" $extra $extra_todos > "$dir/red_$nombre.txt" 2>&1
  grep -E "^CONDICIONES" "$dir/red_$nombre.txt" | tee -a "$dir/red_resumen.txt"
  grep -q "^CONDICIONES" "$dir/red_$nombre.txt" || echo "CONDICIONES $nombre: SIN RESULTADO" | tee -a "$dir/red_resumen.txt"
done <<'EOF'
local_0ms 0 0 0
ping150 75 10 0
ping300 150 20 0
ping150_perdida2 75 10 2
ping300_perdida5 150 20 5
ping150_perdida2_caida 75 10 2 --caida=400
ping300_perdida5_caida 150 20 5 --caida=400
relevo_ping150_perdida2 38 5 1 --relevo=1
relevo_ping300_perdida5_caida 75 10 2.5 --relevo=1 --caida=400
EOF
