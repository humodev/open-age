#!/usr/bin/env python3
"""Mide capturas para comparar con el AoE4 (proceso/76 y 78-realismo-2).

    python3 tools/medir_imagen.py img1.png img2.png ...

Sobre el centro de la imagen (sin la interfaz: se recorta 18 % arriba y abajo y 14 % a los
costados), escalado a 960 px de ancho para que las capturas de distinto tamaño se comparen:
- valor: media del valor (HSV) y su desvío (contraste);
- sat: saturación media;
- detalle: energía de alta frecuencia (media del Laplaciano absoluto del valor, ×100): cuánto
  grano fino tiene la imagen (piedritas, hojas, grietas). El suelo liso da poco;
- verde: fracción de píxeles con tono verde (75°–165°) y saturación > 0,18.
"""
import sys

import numpy as np
from PIL import Image


def medir(path):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    im = im.crop((int(w * 0.14), int(h * 0.18), int(w * 0.86), int(h * 0.82)))
    k = 960 / im.size[0]
    im = im.resize((960, int(im.size[1] * k)), Image.LANCZOS)
    hsv = np.asarray(im.convert("HSV")).astype(np.float32) / 255.0
    v = hsv[..., 2]
    s = hsv[..., 1]
    hue = hsv[..., 0] * 360
    lap = np.abs(4 * v[1:-1, 1:-1] - v[:-2, 1:-1] - v[2:, 1:-1] - v[1:-1, :-2] - v[1:-1, 2:])
    verde = ((hue > 75) & (hue < 165) & (s > 0.18)).mean()
    return v.mean(), v.std(), s.mean(), lap.mean() * 100, verde


def main():
    print(f"{'captura':40s} {'valor':>6s} {'contr':>6s} {'sat':>6s} {'detalle':>8s} {'verde':>6s}")
    for p in sys.argv[1:]:
        m = medir(p)
        print(f"{p.split('/')[-1][:40]:40s} {m[0]:6.3f} {m[1]:6.3f} {m[2]:6.3f} {m[3]:8.2f} {m[4]:6.2f}")


if __name__ == "__main__":
    main()
