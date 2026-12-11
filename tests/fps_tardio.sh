#!/usr/bin/env bash
# --- proceso/119 --- Control de cuadros del juego tardío: el 4 contra 4 y el FFA de 8 en el minuto 40,
# con la cámara del juego, por preset. Sale con 1 si alguna mediana queda bajo su umbral
# (data/rendimiento.json → control_fps). Necesita ventana (GPU): correrlo sin otras ventanas de Godot
# aparte del menú. Una corrida por vez, con tope de 4 GB de memoria.
#
#   tests/fps_tardio.sh [presets]          # de fábrica: "alto bajo"
#
# La primera vez arma las partidas guardadas (tools/partida_tardia.gd, 12 y 17 minutos sin ventana).
cd "$(dirname "$0")/.." || exit 2
presets="${1:-alto bajo}"
correr() { # con tope de memoria si hay systemd-run
	if command -v systemd-run >/dev/null 2>&1; then
		systemd-run --user --scope -q -p MemoryMax=4G -p MemorySwapMax=1G godot "$@"
	else
		godot "$@"
	fi
}
fallas=0
for partida in 4v4 ffa8; do
	f="user://pruebas/control_${partida}_min40.json"
	for pr in $presets; do
		salida=$(correr --path . -s tools/fps_partida.gd -- --cargar="$f" --mute --rondas=3 --graficos="$pr" --control="$partida" 2>&1)
		codigo=$?
		if [ $codigo -eq 2 ]; then # falta la partida: se arma y se vuelve a medir
			extra=""
			[ "$partida" = ffa8 ] && extra="--partida=ffa8"
			correr --headless --path . -s tools/partida_tardia.gd -- --minutos=40 --salida="$f" $extra | grep TARDIA
			salida=$(correr --path . -s tools/fps_partida.gd -- --cargar="$f" --mute --rondas=3 --graficos="$pr" --control="$partida" 2>&1)
			codigo=$?
		fi
		echo "$salida" | grep -E "^FPS_PARTIDA|^FPS_CONTROL" | sed "s/^/[$partida $pr] /"
		if [ $codigo -ne 0 ]; then
			fallas=$((fallas + 1))
			echo "$salida" | grep -E "^ronda|SCRIPT ERROR" | head -8
		fi
	done
done
if [ $fallas -gt 0 ]; then
	echo "FPS_TARDIO: FALLA ($fallas)"
	exit 1
fi
echo "FPS_TARDIO: OK"
