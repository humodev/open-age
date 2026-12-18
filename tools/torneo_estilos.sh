#!/usr/bin/env bash
# Torneo de estilos en paralelo (proceso/35): reparte tools/torneo_estilos.gd en N procesos de K
# hilos, junta las partidas (una línea JSON cada una) y escribe el resumen del nivel.
# Uso: tools/torneo_estilos.sh NIVEL(experto|dia) CARPETA [MINUTOS=0: sin reloj, tope de 90 (proceso/122)] [POR_CRUCE=24] [PROCESOS=3] [HILOS=4]
# Sale: CARPETA/NIVEL.jsonl (partidas) y CARPETA/NIVEL-resumen.md (tablas).
set -u
nivel="$1"; dir="$2"; minutes="${3:-0}"; per="${4:-24}"; n="${5:-3}"; k="${6:-4}"
mkdir -p "$dir"
for ((i = 0; i < n; i++)); do
	godot --headless --path . -s tools/torneo_estilos.gd -- --nivel="$nivel" --minutes="$minutes" --por="$per" \
		--parte="$i/$n" --hilos="$k" 2>/dev/null | grep -E "^(PARTIDA|FIN)" > "$dir/$nivel-parte$i.txt" &
done
wait
grep -h "^PARTIDA " "$dir/$nivel"-parte*.txt | sed 's/^PARTIDA //' > "$dir/$nivel.jsonl"
grep -h "^FIN " "$dir/$nivel"-parte*.txt
rm -f "$dir/$nivel"-parte*.txt
python3 tools/torneo_estilos_resumen.py "$dir/$nivel.jsonl" > "$dir/$nivel-resumen.md"
cat "$dir/$nivel-resumen.md"
