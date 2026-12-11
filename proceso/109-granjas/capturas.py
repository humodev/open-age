#!/usr/bin/env python3
"""Capturas del proceso 109 (granjas), una partida a la vez con el lanzador privado.

    python3 proceso/109-granjas/capturas.py <lote> <sufijo> [--solo=a,b] [args de Godot…]

Lotes:
  juego   20 granjas por pueblo a distancia de juego (--demo=granjas, zoom 26)
  cerca   las mismas de cerca (zoom 9)
  ladera  granjas (y andenes) en las lomas, en el cerro
  rivales los pueblos de la IA, a media distancia

Las capturas quedan en img/<lote>_<pueblo>_<sufijo>.jpg (JPG ≤ 300 KB, para GitHub). El lanzador
(tope de 4 GB, espera 6 GB libres) es privado y no se commitea: LANZAR en el entorno.
"""
import os
import subprocess
import sys
from pathlib import Path

from PIL import Image

AQUI = Path(__file__).resolve().parent
R = AQUI.parents[1]
IMG = AQUI / "img"
SCR = Path(os.environ.get("SCR", str(R / ".claude" / "scr")))
LANZAR = os.environ.get("LANZAR", str(R / ".claude" / "l" / "lanzar.sh"))

PUEBLOS = ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]
RIVALES = ["castilla", "adal", "birmanos"]
# Lotes con serie: una partida, varias capturas (--serie y --cams); los nombres van en NOMBRES.
SERIES = {
    # juego (zoom 26) y cerca (zoom 7) de las 20 granjas
    "par": ([(c, "llano", ["--demo=granjas", "--granjas=20"]) for c in PUEBLOS],
            "40,41", "demo,0,0,26,52;demo,2,3,7,40", ["juego", "cerca"]),
    # las cuatro etapas de cerca: semilla, joven, madura, cosecha
    "etapas": ([(c, "llano", ["--demo=granjas", "--granjas=8"]) for c in PUEBLOS],
               "6,26,46,72", "demo,2,3,6,40", ["etapa1", "etapa2", "etapa3", "etapa4"]),
}
LOTES = {
    "juego": [(c, "llano", ["--demo=granjas", "--granjas=20", "--cam=demo,0,0,26,52"]) for c in PUEBLOS],
    "cerca": [(c, "llano", ["--demo=granjas", "--granjas=12", "--cam=demo,4,5,7,38"]) for c in PUEBLOS],
    "ladera": [(c, "cerro", ["--demo=granjas", "--granjas=12", "--ladera=1", "--cam=demo,0,0,15,48"]) for c in PUEBLOS],
    "rivales": [(c, "llano", ["--demo=granjas", "--granjas=10", "--cam=demo,3,4,12,46"]) for c in RIVALES],
}


def captura(civ, terreno, args, salida, extra):
    SCR.mkdir(parents=True, exist_ok=True)
    png = SCR / f"{salida.stem}.png"
    if png.exists():
        png.unlink()
    cmd = [LANZAR, "170", "godot", "--path", str(R), "--", f"--civ={civ}", f"--terreno={terreno}",
           "--seed=100", "--nofog", "--mute", f"--shot={png}", "--shot-at=40", "--speed=4"] + args + extra
    r = subprocess.run(cmd, capture_output=True, text=True, cwd=R)
    if not png.exists():
        print("FALLÓ", civ, r.stdout[-800:], r.stderr[-800:])
        return
    for linea in r.stdout.splitlines():
        if linea.startswith("GRANJAS:") or linea.startswith("perf:") or "SCRIPT ERROR" in linea:
            print(" ", civ, linea)
    im = Image.open(png).convert("RGB")
    im.thumbnail((1600, 900))
    q = 84
    while True:
        im.save(salida, quality=q)
        if salida.stat().st_size <= 300_000 or q <= 50:
            break
        q -= 6
    png.unlink()
    print(salida.name, salida.stat().st_size // 1024, "KB")


def serie(civ, terreno, args, tiempos, cams, nombres, suf, extra):
    SCR.mkdir(parents=True, exist_ok=True)
    png = SCR / f"serie_{civ}.png"
    fin = float(tiempos.split(",")[-1]) + 3
    cmd = [LANZAR, "240", "godot", "--path", str(R), "--", f"--civ={civ}", f"--terreno={terreno}",
           "--seed=100", "--nofog", "--mute", f"--shot={png}", f"--shot-at={fin}", "--speed=4",
           f"--serie={tiempos}", f"--cams={cams}"] + args + extra
    r = subprocess.run(cmd, capture_output=True, text=True, cwd=R)
    for linea in r.stdout.splitlines():
        if linea.startswith("GRANJAS:") or linea.startswith("perf:") or "SCRIPT ERROR" in linea:
            print(" ", civ, linea)
    for i, nom in enumerate(nombres):
        p = SCR / f"serie_{civ}_{i + 1}.png"
        if not p.exists():
            print("FALLÓ", civ, nom, r.stderr[-500:])
            continue
        guardar(p, IMG / f"{nom}_{civ}_{suf}.jpg")
    if png.exists():
        png.unlink()


def guardar(png, salida):
    im = Image.open(png).convert("RGB")
    im.thumbnail((1600, 900))
    q = 84
    while True:
        im.save(salida, quality=q)
        if salida.stat().st_size <= 300_000 or q <= 50:
            break
        q -= 6
    png.unlink()
    print(salida.name, salida.stat().st_size // 1024, "KB", flush=True)


def main():
    lote, suf = sys.argv[1], sys.argv[2]
    if lote in SERIES:
        extra = sys.argv[3:]
        solo = [a.split("=", 1)[1] for a in extra if a.startswith("--solo=")]
        extra = [a for a in extra if not a.startswith("--solo=")]
        lista, tiempos, cams, nombres = SERIES[lote]
        for civ, ter, args in lista:
            if solo and civ not in solo[0].split(","):
                continue
            serie(civ, ter, args, tiempos, cams, nombres, suf, extra)
        return
    extra = sys.argv[3:]
    solo = [a.split("=", 1)[1] for a in extra if a.startswith("--solo=")]
    extra = [a for a in extra if not a.startswith("--solo=")]
    for civ, ter, args in LOTES[lote]:
        if solo and civ not in solo[0].split(","):
            continue
        captura(civ, ter, args, IMG / f"{lote}_{civ}_{suf}.jpg", extra)


if __name__ == "__main__":
    main()
