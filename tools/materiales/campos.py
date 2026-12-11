#!/usr/bin/env python3
"""Textura de la tierra arada de las granjas (proceso/109-granjas).

De `farm_soil` (Poly Haven, CC0; color y normal OpenGL 1K, bajadas a
/home/humodev/_01_Projects/raices_assets/texturas por tools/materiales/bajar.py) sale
`assets/generados/materiales/campo_tierra.jpg`, empaquetada como las de los edificios (proceso/93):

  R = detalle del valor (luminancia sobre su media borrosa, centrada en 0,5): terrones y grano;
  G, B = la normal (x, y) de la fuente.

El color lo pone el sombreador (`granja_suelo.gdshader`) con la tierra del bioma, así el mismo
campo sirve en todos los mapas. Los surcos no salen de la foto: los dibuja el sombreador con el
paso del cultivo, para que las matas queden sobre los lomos.
"""
import os

import numpy as np
from PIL import Image, ImageFilter

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CRUDO = "/home/humodev/_01_Projects/raices_assets/texturas"
SALIDA = os.path.join(REPO, "assets", "generados", "materiales", "campo_tierra.jpg")
LADO = 512


def borrosa_envuelta(img, r):
    w, h = img.size
    big = Image.new(img.mode, (w * 3, h * 3))
    for j in range(3):
        for i in range(3):
            big.paste(img, (i * w, j * h))
    return big.filter(ImageFilter.GaussianBlur(r)).crop((w, h, 2 * w, 2 * h))


def main():
    col = Image.open(os.path.join(CRUDO, "farm_soil_diff_1k.jpg")).convert("RGB").resize((LADO, LADO), Image.LANCZOS)
    nor = Image.open(os.path.join(CRUDO, "farm_soil_nor_gl_1k.jpg")).convert("RGB").resize((LADO, LADO), Image.LANCZOS)
    a = np.asarray(col).astype(np.float32) / 255.0
    lum = a @ np.array([0.2126, 0.7152, 0.0722], np.float32)
    media = np.asarray(borrosa_envuelta(Image.fromarray((lum * 255).astype(np.uint8)), 24)).astype(np.float32) / 255.0
    det = lum / np.maximum(media, 0.05)
    dev = float(np.std(det))
    det = np.clip(0.5 + (det - 1.0) * min(0.2 / max(dev, 1e-3), 2.5), 0.0, 1.0)
    n = np.asarray(nor).astype(np.uint8)
    out = np.dstack([(det * 255).astype(np.uint8), n[:, :, 0], n[:, :, 1]])
    Image.fromarray(out, "RGB").save(SALIDA, quality=88, subsampling=0)
    medio = a.reshape(-1, 3).mean(axis=0)
    print(SALIDA, os.path.getsize(SALIDA) // 1024, "KB", "medio %02x%02x%02x" % tuple(int(round(c * 255)) for c in medio), "desvío", round(dev, 3))


if __name__ == "__main__":
    main()
