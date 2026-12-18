#!/usr/bin/env python3
"""Capturas del proceso 118: el mismo papel en los seis pueblos, a distancia de juego, sin color del equipo.

    python3 proceso/118-siluetas/capturas.py <fase> [papel…]     (fase: antes | despues)

Como `proceso/112-comun-y-propio/capturas.py`, con `--equipo_neutro` (todos los equipos con el color
de los neutrales). Una partida a la vez con el lanzador privado (tope de 4 GB). Las capturas quedan en
el scratchpad (SCR118/<fase>); `hoja.py` arma las hojas de contacto y los recortes de la prueba.

En «despues», los campos de tiro que la etapa 2 todavía no puso en el juego (mapuches, Etiopía y
Palmares) se ven con `--como=cuartel:campo_tiro`: el cuartel se dibuja con el modelo y la señal del
campo de tiro nuevo (data/arte_siluetas.json → nuevos). Solo imagen.
"""
import os
import subprocess
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
R = AQUI.parents[1]
SCR = Path(os.environ.get("SCR118", "/tmp/claude-1000/-mnt-games-01-Projects-open-age/481c6f08-db17-4268-bf0b-14788944cecc/scratchpad/c118"))
PUEBLOS = ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]
PAPELES = {
    "centro": {"mapuches": "lof"},
    "cuartel": {},
    "tiro": {"tawantinsuyu": "campo_tiro", "mapuches": "cuartel", "guaranies": "campo_tiro",
             "etiopia": "cuartel", "palmares": "mocambo", "ayutthaya": "campo_tiro"},
    "casa": {},
}
# En «despues», los campos de tiro nuevos (modelo listo para la etapa 2).
COMO = {("tiro", "mapuches"): ("cuartel", "cuartel:campo_tiro"), ("tiro", "etiopia"): ("cuartel", "cuartel:campo_tiro"),
        ("tiro", "palmares"): ("cuartel", "cuartel:campo_tiro")}
CAM = "--cam=demo,0,0,30,55"


def captura(fase, papel, civ):
    d = SCR / fase
    d.mkdir(parents=True, exist_ok=True)
    png = d / f"{papel}_{civ}.png"
    if png.exists():
        return
    tipo = PAPELES[papel].get(civ, papel)
    extra = []
    if fase in ("despues", "prueba") and (papel, civ) in COMO:
        tipo, como = COMO[(papel, civ)]
        extra = [f"--como={como}"]
    cmd = [str(AQUI / "lanzar.sh"), "240", "godot", "--path", str(R), "--", f"--civ={civ}", "--terreno=llano",
           "--seed=112", "--nofog", "--mute", f"--shot={png}", "--shot-at=5", "--demo=base_completa",
           "--equipo_neutro", f"--tipos={tipo}", CAM] + extra
    r = subprocess.run(cmd, capture_output=True, text=True, cwd=R)
    print(fase, papel, civ, "OK" if png.exists() else "FALLÓ " + r.stderr[-400:], flush=True)


if __name__ == "__main__":
    fase = sys.argv[1]
    for papel in (sys.argv[2:] or list(PAPELES)):
        for civ in PUEBLOS:
            captura(fase, papel, civ)
