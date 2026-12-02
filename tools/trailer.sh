#!/usr/bin/env bash
# --- trailer (proceso/75) --- Rehace el tráiler entero desde cero a partir de data/trailer.json.
#
#   tools/trailer.sh                 todo: grabar las tomas, carteles, montaje y hoja de contactos
#   tools/trailer.sh grabar a,b      solo esas tomas (después: tools/trailer.sh montar)
#   tools/trailer.sh vista a,b       tres capturas por toma, sin grabar (para armar las claves)
#   tools/trailer.sh carteles|montar|hoja
#
# Los videos van a /home/humodev/_01_Projects/raices-trailer (o $TRAILER_SALIDA), fuera del
# repositorio. Hace falta: godot 4.7, ffmpeg con libx264, python3 con Pillow, 8 GB de memoria libre
# y unos 25 GB de disco (los cuadros PNG de una toma se borran apenas se pasan a video).
# Godot corre de a uno y con tope de memoria; la ventana se abre a 1920×1080 mientras graba.
# Si cambió el juego y una toma ya no muestra lo mismo (la partida de IA es otra), buscar el
# momento de nuevo con --explorar (proceso/75-trailer/README.md, «Cómo se rehace»).
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ $# -eq 0 ]]; then
	python3 tools/trailer.py grabar
	python3 tools/trailer.py carteles
	python3 tools/trailer.py montar
	python3 tools/trailer.py hoja
else
	python3 tools/trailer.py "$@"
fi
