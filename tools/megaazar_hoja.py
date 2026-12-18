#!/usr/bin/env python3
"""--- megaazar (proceso/123) --- Arma la hoja de contactos con lo que deja tools/megaazar_hoja.gd:
las vistas de arriba en una grilla, cada una con su receta rotulada. JPG con calidad bajada hasta que
pese menos de --kb.

Uso: python3 tools/megaazar_hoja.py <carpeta de megaazar_hoja.gd> <salida.jpg> [--cols=6] [--kb=300]
"""
import sys
import textwrap
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

FUENTE = "/usr/share/fonts/TTF/DejaVuSans.ttf"


def main() -> None:
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    opts = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--"))
    src, out = Path(args[0]), Path(args[1])
    cols = int(opts.get("cols", 6))
    kb = int(opts.get("kb", 300))
    cell = int(opts.get("px", 300))
    filas = []
    for ln in (src / "recetas.tsv").read_text(encoding="utf-8").splitlines():
        p = ln.split("\t")
        if len(p) >= 5:
            filas.append(p)
    rot = 78
    rows = (len(filas) + cols - 1) // cols
    hoja = Image.new("RGB", (cols * (cell + 6) + 6, rows * (cell + rot + 6) + 6), (24, 24, 22))
    dr = ImageDraw.Draw(hoja)
    f = ImageFont.truetype(FUENTE, 11)
    fb = ImageFont.truetype(FUENTE, 12)
    for i, p in enumerate(filas):
        idx, t, np, sd, texto = p[0], p[1], p[2], p[3], p[4]
        img = next(src.glob(f"{idx}-*.png"))
        im = Image.open(img).convert("RGB").resize((cell, cell), Image.NEAREST)
        x = 6 + (i % cols) * (cell + 6)
        y = 6 + (i // cols) * (cell + rot + 6)
        hoja.paste(im, (x, y))
        cab = f"{'Tierra' if t.endswith('tierra') else 'Agua'} · {np} jug. · semilla {sd}"
        dr.text((x, y + cell + 2), cab, font=fb, fill=(240, 214, 140))
        cuerpo = texto.split(": ", 1)[-1]
        for k, linea in enumerate(textwrap.wrap(cuerpo, max(20, cell // 6 - 3))[:4]):
            dr.text((x, y + cell + 17 + k * 14), linea, font=f, fill=(225, 225, 220))
    q = 88
    while True:
        hoja.save(out, quality=q, optimize=True)
        if out.stat().st_size <= kb * 1024 or q <= 30:
            break
        q -= 6
    print(out, out.stat().st_size // 1024, "KB, calidad", q)


if __name__ == "__main__":
    main()
