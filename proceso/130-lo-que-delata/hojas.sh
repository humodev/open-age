#!/usr/bin/env bash
# Las hojas de antes y después de proceso/130 (antes: las tomas de proceso/129 sobre main; después: las
# de esta carpeta, con las mismas órdenes de tools/brecha_capturas.sh). Recorte opcional x0,y0,x1,y1.
cd "$(dirname "$0")/../.." || exit 1
A=proceso/129-revision/capturas
D=proceso/130-lo-que-delata/capturas
H=proceso/130-lo-que-delata/comparar
mkdir -p "$H"
hoja() { python3 proceso/130-lo-que-delata/antes_despues.py "$H/$1.jpg" "$A/$2.jpg" "$D/$2.jpg" "${3:--}"; }
hoja tierra_inca base_tawantinsuyu_e4_lejos
hoja tierra_mapuche base_mapuches_e1_lejos
hoja aves_delta base_ayutthaya_e4_lejos 380,180,1000,560
hoja aves_inca base_tawantinsuyu_e4_lejos 0,250,700,560
hoja humo base_mapuches_e4_lejos
hoja humo_tardio ia30_base
hoja corral base_mapuches_e1_cerca
hoja lof base_mapuches_e4_cerca
hoja lof_estandartes base_mapuches_e4_estandarte
hoja plaza_siamesa base_ayutthaya_e4_lejos
hoja plaza_siamesa_cerca base_ayutthaya_e4_cerca
hoja vado ia18_agua
hoja vado_cerca ia18_agua_cerca
hoja borde_niebla niebla_borde
hoja iconos ia18_base
hoja iconos_cerca ia18_granja
hoja bruma siluetas_ayutthaya_todo
