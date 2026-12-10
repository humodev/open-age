#!/usr/bin/env python3
"""Mide la luz y el color de capturas (proceso/107, luz por bioma).

    python3 tools/medir_luz.py img1.png img2.png ...

Sobre el centro de la imagen (sin la interfaz: 18 % arriba y abajo, 14 % a los costados,
como tools/medir_imagen.py), escalado a 960 px de ancho:
- sat: saturación media (HSV); lum: luminancia (Rec. 709) media;
- histograma de luminancia en percentiles (p5, p25, p50, p75, p95) y en 8 franjas (%);
- luz y sombra: el color medio de los píxeles entre los percentiles 65 y 92 de luminancia
  (suelo al sol) y entre el 6 y el 22 (suelo a la sombra), con su saturación y su tibieza
  ((R − B) / (R + G + B), positiva = cálida, negativa = fría); razón: luminancia luz / sombra.
"""
import colorsys
import sys

import numpy as np
from PIL import Image


def recorte(path):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    im = im.crop((int(w * 0.14), int(h * 0.18), int(w * 0.86), int(h * 0.82)))
    k = 960 / im.size[0]
    return np.asarray(im.resize((960, int(im.size[1] * k)), Image.LANCZOS)).astype(np.float32) / 255.0


def franja(px, lum, lo, hi):
    a, b = np.percentile(lum, lo), np.percentile(lum, hi)
    m = (lum >= a) & (lum <= b)
    c = px[m].mean(axis=0)
    _, s, _ = colorsys.rgb_to_hsv(*c)
    tib = (c[0] - c[2]) / max(c.sum(), 1e-4)
    return c, s, tib, lum[m].mean()


def medir(path):
    px = recorte(path).reshape(-1, 3)
    lum = px @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32)
    mx, mn = px.max(axis=1), px.min(axis=1)
    sat = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-4), 0)
    hist, _ = np.histogram(lum, bins=8, range=(0, 1))
    luz = franja(px, lum, 65, 92)
    som = franja(px, lum, 6, 22)
    return {
        "sat": sat.mean(), "lum": lum.mean(),
        "p": np.percentile(lum, [5, 25, 50, 75, 95]),
        "hist": hist / hist.sum() * 100,
        "luz": luz, "sombra": som, "razon": luz[3] / max(som[3], 1e-3),
    }


def hexa(c):
    return "%02x%02x%02x" % tuple(int(round(v * 255)) for v in c)


def main():
    print(f"{'captura':30s} {'sat':>5s} {'lum':>5s}  {'p5':>4s} {'p25':>4s} {'p50':>4s} {'p75':>4s} {'p95':>4s}  "
          f"{'luz':>6s} {'sat':>4s} {'tib':>6s}  {'sombra':>6s} {'sat':>4s} {'tib':>6s} {'razón':>5s}  histograma (8 franjas, %)")
    for p in sys.argv[1:]:
        m = medir(p)
        lz, so = m["luz"], m["sombra"]
        print(f"{p.split('/')[-1][:30]:30s} {m['sat']:5.3f} {m['lum']:5.3f}  " + " ".join(f"{v:4.2f}" for v in m["p"]) +
              f"  {hexa(lz[0])} {lz[1]:4.2f} {lz[2]:+6.3f}  {hexa(so[0])} {so[1]:4.2f} {so[2]:+6.3f} {m['razon']:5.2f}  " +
              " ".join(f"{v:3.0f}" for v in m["hist"]))


if __name__ == "__main__":
    main()
