#!/usr/bin/env python3
"""Capturas del proceso 100 (antes y después), una partida a la vez con el lanzador privado.

    python3 proceso/100-modelos-mejores/capturas.py <lote> <sufijo> [extra args de Godot…]

Lotes: muros (la demo de piezas por pueblo, de cerca), bases (base completa por pueblo),
rivales (los pueblos de la IA de campaña). Las capturas quedan en img/<lote>_<pueblo>_<sufijo>.jpg
(JPG ≤ 300 KB, para verlas en GitHub).
"""
import subprocess
import sys
from pathlib import Path

from PIL import Image

AQUI = Path(__file__).resolve().parent
R = AQUI.parents[1]
IMG = AQUI / "img"
SCR = Path("/tmp/claude-1000/-mnt-games-01-Projects-open-age/481c6f08-db17-4268-bf0b-14788944cecc/scratchpad/s2/c100")
IA = "deposito,cuartel,torre,mercado,fortaleza,hito_economia,hito_guerra,maravilla,casa"

# (pueblo, terreno, argumentos)
LOTES = {
    "muros": [
        ("tawantinsuyu", "cerro", ["--demo=piezas", "--lado=10", "--cam=esquina,1,2,13,45"]),
        ("etiopia", "cerro", ["--demo=piezas", "--lado=10", "--cam=esquina,1,2,13,45"]),
        ("ayutthaya", "llano", ["--demo=piezas", "--lado=10", "--cam=esquina,1,2,13,45"]),
        ("adal", "llano", ["--demo=piezas", "--lado=10", "--cam=esquina,1,2,13,45"]),
        ("mapuches", "cerro", ["--demo=piezas", "--lado=10", "--cam=esquina,1,2,13,45"]),
        ("guaranies", "llano", ["--demo=piezas", "--lado=10", "--cam=esquina,1,2,13,45"]),
        ("palmares", "cerro", ["--demo=piezas", "--lado=10", "--cam=esquina,1,2,13,45"]),
        ("tupies", "llano", ["--demo=piezas", "--lado=10", "--cam=esquina,1,2,13,45"]),
    ],
    "bases": [(c, "llano", ["--demo=base_completa", "--colores=0,1"]) for c in
              ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]],
    "rivales": [(c, "llano", ["--demo=base_completa", "--colores=0,1", f"--tipos={IA}"]) for c in
                ["castilla", "portugal", "adal", "birmanos", "chankas", "tupies"]],
    "nuevos": [("tawantinsuyu", "llano", ["--demo=base_completa", "--colores=0,1", "--tipos=qorikancha,casa"]),
               ("ayutthaya", "llano", ["--demo=base_completa", "--colores=0,1", "--tipos=fortaleza_rio,casa"]),
               ("etiopia", "llano", ["--demo=base_completa", "--colores=0,1", "--tipos=casa", "--neutrales=sitio_lalibela"]),
               ("castilla", "llano", ["--demo=base_completa", "--colores=0,1", "--tipos=deposito,casa,hito_economia"])],
    "colores": [(c, "llano", ["--demo=base_completa", "--colores=2,1"]) for c in ["tawantinsuyu", "ayutthaya"]],
}

# --- segunda tanda --- de cerca: un edificio solo (o una fila) con la cámara de la demo.
HITOS = {
    "tawantinsuyu": "ushnu,pukara_mayor,kallanka_real,aqllawasi,vilcabamba,maravilla",
    "mapuches": "rewe_malon,rewe_lonko,rewe_caballeria,rewe_monte,parlamento,weichan,maravilla",
    "guaranies": "karai_palabra,aty_guasu,mision,monte,tava,yvy_marane,maravilla",
    "etiopia": "iglesia,remonta,monasterio,amba,gondar,alianza,maravilla",
    "palmares": "quilombo_central,mocambo_guerra,cerca_real,ferraria,pacto_cucau,guerra_zumbi,maravilla",
    "ayutthaya": "wat,kraal_real,puerto_real,junco_tributo,guardia_extranjera,maravilla",
}
LOTES["hitos"] = [(c, "llano", ["--demo=base_completa", "--colores=0,1", f"--tipos={t}", "--cam=demo,0,0,30,50"])
                  for c, t in HITOS.items()]
LOTES["edificios"] = [(c, "llano", ["--demo=base_completa", "--colores=0,1", "--cam=demo,0,0,30,50",
                                    "--tipos=centro,casa,cuartel,mercado,torre,fortaleza,deposito,almacen_madera,almacen_mina,almacen_alimento,establo,taller,campo_tiro,muelle"])
                      for c in HITOS]
CERCA = [("tawantinsuyu", "maravilla"), ("etiopia", "maravilla"), ("mapuches", "rewe_malon"), ("mapuches", "weichan"),
         ("adal", "hito_economia"), ("adal", "maravilla"), ("tawantinsuyu", "kallanka_real"), ("tawantinsuyu", "aqllawasi"),
         ("adal", "casa"), ("mapuches", "rewe_caballeria"), ("etiopia", "centro"), ("ayutthaya", "torre"), ("etiopia", "alianza"),
         ("birmanos", "casa")]
LOTES["cerca"] = [(c, "llano", ["--demo=base_completa", "--colores=0,1", f"--tipos={t}", "--cam=demo,0,0,20,45"]) for c, t in CERCA]


def captura(civ, terreno, args, salida, extra):
    SCR.mkdir(parents=True, exist_ok=True)
    png = SCR / f"{salida.stem}.png"
    if png.exists():
        png.unlink()
    cmd = [str(R / ".lanzar.sh") if (R / ".lanzar.sh").exists() else str(AQUI / "lanzar.sh"), "170", "godot", "--path", str(R), "--", f"--civ={civ}", f"--terreno={terreno}",
           "--seed=100", "--nofog", "--mute", f"--shot={png}", "--shot-at=5"] + args + extra
    r = subprocess.run(cmd, capture_output=True, text=True, cwd=R)
    if not png.exists():
        print("FALLÓ", civ, r.stdout[-600:], r.stderr[-600:])
        return
    im = Image.open(png).convert("RGB")
    im.thumbnail((1600, 900))
    q = 84
    while True:
        im.save(salida, quality=q)
        if salida.stat().st_size <= 300_000 or q <= 50:
            break
        q -= 6
    png.unlink()
    print(salida, salida.stat().st_size // 1024, "KB")


def main():
    lote, suf = sys.argv[1], sys.argv[2]
    extra = sys.argv[3:]
    solo = [a.split("=", 1)[1] for a in extra if a.startswith("--solo=")]
    extra = [a for a in extra if not a.startswith("--solo=")]
    for civ, ter, args in LOTES[lote]:
        nombre = civ
        if lote == "cerca":
            nombre += "_" + [a for a in args if a.startswith("--tipos=")][0].split("=", 1)[1]
        if solo and civ not in solo[0].split(",") and nombre not in solo[0].split(","):
            continue
        captura(civ, ter, args, IMG / f"{lote}_{nombre}_{suf}.jpg", extra)


if __name__ == "__main__":
    main()
