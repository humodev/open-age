#!/usr/bin/env python3
"""Capturas del proceso 112: el mismo papel en los seis pueblos, a distancia de juego.

    python3 proceso/112-comun-y-propio/capturas.py [papel…]

Una partida a la vez con el lanzador privado (tope de 4 GB). Cada captura queda en el
scratchpad como PNG; `hoja.py` arma las hojas de contacto (JPG <= 300 KB) en img/.
"""
import os
import subprocess
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
R = AQUI.parents[1]
SCR = Path(os.environ.get("SCR112", "/tmp/claude-1000/-mnt-games-01-Projects-open-age/481c6f08-db17-4268-bf0b-14788944cecc/scratchpad/c112"))
PUEBLOS = ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]
# El edificio que cumple cada papel en cada pueblo (lo que construye el aldeano).
PAPELES = {
    "centro": {"mapuches": "lof"},
    "cuartel": {},
    "tiro": {"tawantinsuyu": "campo_tiro", "mapuches": "cuartel", "guaranies": "campo_tiro",
             "etiopia": "cuartel", "palmares": "mocambo", "ayutthaya": "campo_tiro"},
    "casa": {},
}
CAM = "--cam=demo,0,0,30,55"


def tipo(papel, civ):
    return PAPELES[papel].get(civ, papel)


def captura(papel, civ):
    SCR.mkdir(parents=True, exist_ok=True)
    png = SCR / f"{papel}_{civ}.png"
    if png.exists():
        return
    cmd = [str(AQUI / "lanzar.sh"), "240", "godot", "--path", str(R), "--", f"--civ={civ}", "--terreno=llano",
           "--seed=112", "--nofog", "--mute", f"--shot={png}", "--shot-at=5", "--demo=base_completa",
           "--colores=0,1", f"--tipos={tipo(papel, civ)}", CAM]
    r = subprocess.run(cmd, capture_output=True, text=True, cwd=R)
    print(papel, civ, "OK" if png.exists() else "FALLÓ " + r.stderr[-400:], flush=True)


if __name__ == "__main__":
    for papel in (sys.argv[1:] or list(PAPELES)):
        for civ in PUEBLOS:
            captura(papel, civ)
