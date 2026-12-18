#!/usr/bin/env python3
"""Hojas del proceso 121: los seis centros de cerca (recorte alrededor del centro), en una grilla.

    python3 proceso/121-estandartes-y-emblema/hoja.py <fase> <salida.jpg> [edad] [ancho_celda]
    python3 proceso/121-estandartes-y-emblema/hoja.py par <fase_a> <fase_b> <salida.jpg> [edad]

`par` pone antes y después lado a lado, un pueblo por fila.
"""
import os
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

SCR = Path(os.environ.get("SCR121", "/tmp/claude-1000/-home-humodev--01-Projects-open-age/481c6f08-db17-4268-bf0b-14788944cecc/scratchpad/c121"))
PUEBLOS = ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]
NOMBRES = {"tawantinsuyu": "Tawantinsuyu", "mapuches": "Mapuches", "guaranies": "Guaraníes", "etiopia": "Etiopía",
           "palmares": "Palmares", "ayutthaya": "Ayutthaya"}
CAJA = (560, 0, 1360, 800)


def fuente(t=26):
    try:
        return ImageFont.truetype("/usr/share/fonts/TTF/DejaVuSans-Bold.ttf", t)
    except OSError:
        return ImageFont.load_default()


def recorte(fase, civ, edad, w):
    p = SCR / fase / f"centro_{civ}_e{edad}.png"
    if not p.exists():
        return Image.new("RGB", (w, w), (40, 40, 40))
    im = Image.open(p).convert("RGB").crop(CAJA)
    return im.resize((w, w), Image.LANCZOS)


def rotulo(im, texto, t=26):
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, im.width, t + 12], fill=(30, 26, 22))
    d.text((8, 5), texto, fill=(240, 230, 210), font=fuente(t))


def grilla(fase, salida, edad=4, w=420):
    hoja = Image.new("RGB", (3 * w, 2 * w), (20, 20, 20))
    for i, civ in enumerate(PUEBLOS):
        im = recorte(fase, civ, edad, w)
        rotulo(im, f"{NOMBRES[civ]} · edad {edad}")
        hoja.paste(im, ((i % 3) * w, (i // 3) * w))
    hoja.save(salida, quality=80, optimize=True)


def par(fa, fb, salida, edad=4, w=300, civs=PUEBLOS):
    hoja = Image.new("RGB", (2 * w * 3, w * ((len(civs) + 2) // 3)), (20, 20, 20))
    for i, civ in enumerate(civs):
        for j, (f, t) in enumerate(((fa, "antes"), (fb, "después"))):
            im = recorte(f, civ, edad, w)
            rotulo(im, f"{NOMBRES[civ]} · {t}", 17)
            hoja.paste(im, (((i % 3) * 2 + j) * w, (i // 3) * w))
    hoja.save(salida, quality=78, optimize=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[0] == "par":
        par(a[1], a[2], a[3], int(a[4]) if len(a) > 4 else 4)
    else:
        grilla(a[0], a[1], int(a[2]) if len(a) > 2 else 4, int(a[3]) if len(a) > 3 else 420)
