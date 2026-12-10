#!/usr/bin/env python3
"""Hoja de contacto (segunda tanda del proceso 100): varias capturas en una grilla, con su nombre.

    python3 proceso/100-modelos-mejores/hoja.py salida.jpg cols ancho img1.jpg img2.jpg …
"""
import sys

from PIL import Image, ImageDraw


def main():
    sal, cols, ancho = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    ims = [Image.open(p).convert("RGB") for p in sys.argv[4:]]
    w = ancho // cols
    h = int(w * ims[0].height / ims[0].width)
    filas = (len(ims) + cols - 1) // cols
    hoja = Image.new("RGB", (w * cols, h * filas), (20, 20, 20))
    d = ImageDraw.Draw(hoja)
    for i, (im, p) in enumerate(zip(ims, sys.argv[4:])):
        x, y = (i % cols) * w, (i // cols) * h
        hoja.paste(im.resize((w, h)), (x, y))
        d.text((x + 6, y + h - 16), p.split("/")[-1].rsplit(".", 1)[0], fill=(255, 255, 0))
    q = 86
    while True:
        hoja.save(sal, quality=q)
        import os
        if os.path.getsize(sal) <= 300_000 or q <= 50:
            break
        q -= 6


if __name__ == "__main__":
    main()
