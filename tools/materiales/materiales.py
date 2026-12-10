#!/usr/bin/env python3
"""Texturas de detalle de los materiales de los edificios (proceso/93).

De cada fuente CC0 (color 1K y normal OpenGL 1K, bajadas por tools/materiales/bajar.py) sale UNA
textura empaquetada de 1024 px, `assets/generados/materiales/<clase>.jpg`:

  R = detalle del valor: la luminancia dividida por su media borrosa (se va la luz grande del
      escaneo y queda el grano: juntas, fibras, grietas), centrada en 0,5;
  G, B = la normal (x, y) de la fuente.

El sombreador (`edificio_material.gdshader`) multiplica el color propio del modelo por el detalle,
así el gouache del modelo manda y el material solo le pone la textura. El color medio de cada
fuente se escribe en data/materiales_edificio.json → clases.<clase>.medio (tinte opcional).
"""
import json
import os

import numpy as np
from PIL import Image, ImageFilter

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CRUDO = "/home/humodev/_01_Projects/raices_assets/texturas"
SALIDA = os.path.join(REPO, "assets", "generados", "materiales")
LADO = 1024


def fuentes():
    d = json.load(open(os.path.join(REPO, "data", "fuentes_assets.json")))
    return [f for f in d["fuentes"] if f["tipo"] == "textura"]


def archivos(f):
    if f["sitio"] == "ambientCG":
        base = os.path.join(CRUDO, f["id"])
        col = os.path.join(base, "%s_1K-JPG_Color.jpg" % f["id"])
        nor = os.path.join(base, "%s_1K-JPG_NormalGL.jpg" % f["id"])
    else:
        col = os.path.join(CRUDO, "%s_diff_1k.jpg" % f["id"])
        nor = os.path.join(CRUDO, "%s_nor_gl_1k.jpg" % f["id"])
    return col, nor


def borrosa_envuelta(img, r):
    """Desenfoque gaussiano de una textura que se repite (se envuelve para no oscurecer bordes)."""
    w, h = img.size
    big = Image.new(img.mode, (w * 3, h * 3))
    for j in range(3):
        for i in range(3):
            big.paste(img, (i * w, j * h))
    big = big.filter(ImageFilter.GaussianBlur(r))
    return big.crop((w, h, 2 * w, 2 * h))


def main():
    os.makedirs(SALIDA, exist_ok=True)
    cfg_path = os.path.join(REPO, "data", "materiales_edificio.json")
    cfg = json.load(open(cfg_path))
    for f in fuentes():
        clase = f["clase"]
        col_p, nor_p = archivos(f)
        col = Image.open(col_p).convert("RGB").resize((LADO, LADO), Image.LANCZOS)
        nor = Image.open(nor_p).convert("RGB").resize((LADO, LADO), Image.LANCZOS)
        a = np.asarray(col).astype(np.float32) / 255.0
        lum = a @ np.array([0.2126, 0.7152, 0.0722], np.float32)
        lum_img = Image.fromarray((lum * 255).astype(np.uint8))
        media = np.asarray(borrosa_envuelta(lum_img, 48)).astype(np.float32) / 255.0
        det = lum / np.maximum(media, 0.05)  # ~1 de media
        # Contraste parejo entre materiales: desvío llevado a 0,16 alrededor de 0,5.
        dev = float(np.std(det))
        det = 0.5 + (det - 1.0) * min(0.16 / max(dev, 1e-3), 2.5)  # sin inflar el ruido de los lisos
        det = np.clip(det, 0.0, 1.0)
        n = np.asarray(nor).astype(np.uint8)
        out = np.dstack([(det * 255).astype(np.uint8), n[:, :, 0], n[:, :, 1]])
        dest = os.path.join(SALIDA, clase + ".jpg")
        Image.fromarray(out, "RGB").save(dest, quality=85, subsampling=0)
        medio = a.reshape(-1, 3).mean(axis=0)
        hexa = "%02x%02x%02x" % tuple(int(round(c * 255)) for c in medio)
        cfg["clases"].setdefault(clase, {})["medio"] = hexa
        print(clase, os.path.getsize(dest) // 1024, "KB", "medio", hexa, "desvío", round(dev, 3))
    with open(cfg_path, "w") as fp:
        json.dump(cfg, fp, ensure_ascii=False, indent=1)
        fp.write("\n")


if __name__ == "__main__":
    main()
