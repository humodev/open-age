#!/usr/bin/env python3
"""Capturas del proceso 121: los centros de cerca, antes y después de los estandartes.

    python3 proceso/121-estandartes-y-emblema/capturas.py <fase> [edad] [pueblo…]

Una partida a la vez con el lanzador privado (tope de 4 GB). `--demo=base_completa --tipos=centro`
pone el centro solo; la cámara va de cerca (`--cam=demo,0,0,<zoom>,<inclinación>`). Las tomas quedan
en el scratchpad (SCR121/<fase>); `hoja.py` arma las hojas.
"""
import os
import subprocess
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
R = AQUI.parents[1]
SCR = Path(os.environ.get("SCR121", "/tmp/claude-1000/-home-humodev--01-Projects-open-age/481c6f08-db17-4268-bf0b-14788944cecc/scratchpad/c121"))
PUEBLOS = ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]
CENTRO = {"mapuches": "lof"}


def captura(fase, civ, edad=4, zoom=21, incl=50, extra=(), nombre=None, tipos=None):
    d = SCR / fase
    d.mkdir(parents=True, exist_ok=True)
    png = d / (nombre or f"centro_{civ}_e{edad}.png")
    if png.exists():
        return png
    tipo = tipos or CENTRO.get(civ, "centro")
    cmd = [str(AQUI / "lanzar.sh"), "240", "godot", "--path", str(R), "--", f"--civ={civ}", "--terreno=llano",
           "--seed=112", "--nofog", "--mute", f"--shot={png}", "--shot-at=5", "--demo=base_completa",
           f"--edad={edad}", f"--tipos={tipo}", f"--cam=demo,0,0,{zoom},{incl}"] + list(extra)
    r = subprocess.run(cmd, capture_output=True, text=True, cwd=R)
    print(fase, civ, edad, "OK" if png.exists() else "FALLÓ " + r.stderr[-600:], flush=True)
    return png


if __name__ == "__main__":
    fase = sys.argv[1]
    edad = int(sys.argv[2]) if len(sys.argv) > 2 else 4
    for civ in (sys.argv[3:] or PUEBLOS):
        captura(fase, civ, edad)
