#!/usr/bin/env python3
"""proceso/115: hojas de contacto (JPG de menos de 300 KB) con las capturas de antes y después.

    python3 proceso/115-niebla-y-suelo/hojas.py
"""
import io
import os

from PIL import Image, ImageDraw, ImageFont

D = os.path.dirname(os.path.abspath(__file__))
A = os.path.join(D, "capturas", "antes")
N = os.path.join(D, "capturas", "despues")
try:
    FONT = ImageFont.truetype("/usr/share/fonts/TTF/FiraSans-Regular.ttf", 22)
except OSError:
    FONT = ImageFont.load_default()


def celda(path, w, etiqueta):
    im = Image.open(path).convert("RGB")
    im = im.resize((w, int(im.height * w / im.width)), Image.LANCZOS)
    dr = ImageDraw.Draw(im)
    dr.rectangle((0, 0, 12 + 11 * len(etiqueta), 32), fill=(20, 20, 24))
    dr.text((6, 4), etiqueta, fill=(240, 232, 210), font=FONT)
    return im


def hoja(nombre, filas, w=700):
    cel = [[celda(p, w, e) for p, e in fila] for fila in filas]
    h = cel[0][0].height
    cols = max(len(f) for f in cel)
    out = Image.new("RGB", (cols * w + (cols - 1) * 4, len(cel) * h + (len(cel) - 1) * 4), (12, 12, 14))
    for j, fila in enumerate(cel):
        for i, im in enumerate(fila):
            out.paste(im, (i * (w + 4), j * (h + 4)))
    q = 85
    while True:
        b = io.BytesIO()
        out.save(b, "JPEG", quality=q, optimize=True)
        if b.tell() <= 295_000 or q <= 40:
            break
        q -= 5
    with open(os.path.join(D, nombre), "wb") as f:
        f.write(b.getvalue())
    print(nombre, b.tell() // 1024, "KB, calidad", q)


biomas = ["andino", "mapuche", "atlantico", "etiope", "siames"]
hoja("suelo_1.jpg", [[(f"{A}/{b}_suelo.jpg", f"{b} · antes"), (f"{N}/{b}_suelo.jpg", f"{b} · después")] for b in biomas[:3]])
hoja("suelo_2.jpg", [[(f"{A}/{b}_suelo.jpg", f"{b} · antes"), (f"{N}/{b}_suelo.jpg", f"{b} · después")] for b in biomas[3:]])
hoja("suelo_cerca.jpg", [[(f"{A}/{b}_cerca.jpg", f"{b} · antes"), (f"{N}/{b}_cerca.jpg", f"{b} · después")] for b in ["mapuche", "etiope", "siames"]])
hoja("niebla.jpg", [[(f"{A}/niebla_{b}_frente.jpg", f"{b} · antes"),
                     (f"{N}/niebla_{b}_gouache_frente.jpg", f"{b} · a) gouache"),
                     (f"{N}/niebla_{b}_pizarra_frente.jpg", f"{b} · b) pizarra")] for b in ["andino", "mapuche", "atlantico"]], w=560)
hoja("niebla_base.jpg", [[(f"{A}/niebla_{b}_base.jpg", f"{b} · antes"),
                          (f"{N}/niebla_{b}_gouache_base.jpg", f"{b} · a) gouache"),
                          (f"{N}/niebla_{b}_pizarra_base.jpg", f"{b} · b) pizarra")] for b in ["andino", "mapuche", "atlantico"]], w=560)
hoja("caminos.jpg", [[(f"{A}/caminos_m{m}_base.jpg", f"minuto {m} · antes"), (f"{N}/caminos_m{m}_base.jpg", f"minuto {m} · después")] for m in [2, 15]])
