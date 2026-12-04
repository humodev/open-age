#!/usr/bin/env python3
"""Mapas de normales derivados del color para los modelos de edificios (proceso/78-realismo-2).

    python3 tools/normales_modelos.py [--lado 512] [--fuerza 2.2] [--rehacer]

Los modelos de Meshy y del pipeline local traen solo el color (los de Meshy, sin normal; los
locales, con la textura proyectada). Sin modelo de alta para hornear, la normal sale del color:
la luminancia con un pasa-altos (se le saca el desenfoque grande, así las manchas de color no
son relieve) es la altura, y su gradiente (Sobel) la normal, en OpenGL. Se guarda a `--lado` px
junto a la textura: <textura>_n.jpg. WorldView._matte la usa si existe.

Edificios: assets/generados/modelos/local/*.jpg y los de Meshy de la raíz que no son gente.
"""
import argparse
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

REPO = Path(__file__).resolve().parent.parent
MOD = REPO / "assets/generados/modelos"
GENTE = ("aldeano", "jinete", "elefante", "hondero", "arquero", "guerrero", "lancero", "soldado", "caballo", "flecheiro")


def texturas():
    out = sorted(MOD.glob("local/*_Image_*.jpg"))
    out += [p for p in sorted(MOD.glob("*_Image_*.jpg")) if not any(g in p.name for g in GENTE)]
    return [p for p in out if not p.stem.endswith("_n")]


def normal(path, lado, fuerza):
    im = Image.open(path).convert("L").resize((lado, lado), Image.LANCZOS)
    g = np.asarray(im).astype(np.float32) / 255.0
    blur = np.asarray(im.filter(ImageFilter.GaussianBlur(lado / 64))).astype(np.float32) / 255.0
    h = g - blur  # pasa-altos: grietas, juntas, tejas y vetas
    h = np.clip(h, -0.25, 0.25)
    hs = np.asarray(Image.fromarray(((h + 0.25) * 510).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.6))).astype(np.float32) / 510.0 - 0.25
    kx = np.zeros_like(hs)
    ky = np.zeros_like(hs)
    kx[:, 1:-1] = hs[:, 2:] - hs[:, :-2]
    ky[1:-1, :] = hs[2:, :] - hs[:-2, :]
    nx = -kx * fuerza * lado / 128
    ny = ky * fuerza * lado / 128  # OpenGL: +Y arriba en la imagen
    nz = np.ones_like(nx)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    n = np.dstack([nx / ln, ny / ln, nz / ln]) * 0.5 + 0.5
    return Image.fromarray((n * 255 + 0.5).astype(np.uint8), "RGB")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--lado", type=int, default=512)
    ap.add_argument("--fuerza", type=float, default=2.2)
    ap.add_argument("--rehacer", action="store_true")
    a = ap.parse_args()
    total = 0
    hechas = 0
    for p in texturas():
        out = p.with_name(p.stem + "_n.jpg")
        if out.exists() and not a.rehacer:
            continue
        normal(p, a.lado, a.fuerza).save(out, quality=88)
        total += out.stat().st_size
        hechas += 1
    print(f"{hechas} normales, {total / 1e6:.1f} MB")


if __name__ == "__main__":
    main()
