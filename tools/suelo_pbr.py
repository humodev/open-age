#!/usr/bin/env python3
"""Arma las texturas PBR del suelo en dos atlas para Texture2DArray (proceso/78-realismo-2).

    python3 tools/suelo_pbr.py [--fuente DIR] [--lado 2048]

Fuente: conjuntos de Poly Haven (CC0) en 2K bajados a DIR (fuera del repositorio):
<id>_diff_2k.jpg, _nor_gl_2k.jpg, _rough_2k.jpg, _ao_2k.jpg y _disp_2k.jpg. Las capas, en el
orden de CAPAS, van en una grilla de 4 × 2:

- assets/texturas/suelo2/suelo_color.webp: RGB color, A altura (para mezclar por altura);
- assets/texturas/suelo2/suelo_normal.webp: RG normal (OpenGL), B rugosidad, A oclusión, a 1K por capa.

El color de cada capa se lleva a la media de color de la textura de antes que reemplaza
(assets/texturas/suelo/*_color.jpg, de proceso/16 y 76), así los tintes por bioma de
data/ambiente.json siguen dando lo mismo; el detalle y el contraste son los de la textura nueva.
"""
import argparse
from pathlib import Path

import numpy as np
from PIL import Image

REPO = Path(__file__).resolve().parent.parent
# (nombre de la capa, id de Poly Haven, textura de antes para la media de color o None, contraste)
CAPAS = [
    ("pasto", "forrest_ground_01", "pasto_color", 1.0),
    ("pasto_seco", "withered_grass", "pasto_seco_color", 1.1),
    ("tierra", "rocky_trail", "tierra_color", 1.0),
    ("pisada", "dirt_floor", "tierra_color", 1.0),
    ("roca", "aerial_rocks_02", "roca_color", 1.0),
    ("arena", "coast_sand_01", None, 1.0),
    ("barro", "brown_mud_02", "barro_color", 1.0),
    ("orilla", "river_small_rocks", "barro_color", 1.0),
]
COLS = 4


def cargar(path, lado, modo):
    im = Image.open(path).convert(modo)
    if im.size[0] != lado:
        im = im.resize((lado, lado), Image.LANCZOS)
    return np.asarray(im).astype(np.float32) / 255.0


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--fuente", default="/home/humodev/_01_Projects/raices_realismo2/suelo")
    ap.add_argument("--lado", type=int, default=2048)
    ap.add_argument("--calidad", type=int, default=80)
    a = ap.parse_args()
    f = Path(a.fuente)
    L = a.lado
    filas = (len(CAPAS) + COLS - 1) // COLS
    col = np.zeros((filas * L, COLS * L, 4), np.uint8)
    nor = np.zeros((filas * L, COLS * L, 4), np.uint8)
    for i, (nombre, pid, viejo, contraste) in enumerate(CAPAS):
        d = cargar(f / f"{pid}_diff_2k.jpg", L, "RGB")
        if viejo:
            ref = np.asarray(Image.open(REPO / f"assets/texturas/suelo/{viejo}.jpg").convert("RGB")).astype(np.float32) / 255.0
            m_ref = ref.reshape(-1, 3).mean(0)
        else:
            m_ref = d.reshape(-1, 3).mean(0)
        m = d.reshape(-1, 3).mean(0)
        # contraste alrededor de la media y media llevada a la de antes (por canal)
        d = (d - m) * contraste + m
        d = d * (m_ref / np.maximum(m, 1e-4))
        h = cargar(f / f"{pid}_disp_2k.jpg", L, "L")
        h = (h - h.min()) / max(h.max() - h.min(), 1e-4)
        n = cargar(f / f"{pid}_nor_gl_2k.jpg", L, "RGB")
        r = cargar(f / f"{pid}_rough_2k.jpg", L, "L")
        o = cargar(f / f"{pid}_ao_2k.jpg", L, "L")
        y0, x0 = (i // COLS) * L, (i % COLS) * L
        col[y0:y0 + L, x0:x0 + L, :3] = np.clip(d * 255 + 0.5, 0, 255).astype(np.uint8)
        col[y0:y0 + L, x0:x0 + L, 3] = np.clip(h * 255 + 0.5, 0, 255).astype(np.uint8)
        nor[y0:y0 + L, x0:x0 + L, 0] = np.clip(n[..., 0] * 255 + 0.5, 0, 255).astype(np.uint8)
        nor[y0:y0 + L, x0:x0 + L, 1] = np.clip(n[..., 1] * 255 + 0.5, 0, 255).astype(np.uint8)
        nor[y0:y0 + L, x0:x0 + L, 2] = np.clip(r * 255 + 0.5, 0, 255).astype(np.uint8)
        nor[y0:y0 + L, x0:x0 + L, 3] = np.clip(o * 255 + 0.5, 0, 255).astype(np.uint8)
        print(f"{i} {nombre:11s} {pid:20s} media {np.round(m, 3)} -> {np.round(m_ref, 3)}  rugosidad {r.mean():.2f}")
    out = REPO / "assets/texturas/suelo2"
    out.mkdir(parents=True, exist_ok=True)
    Image.fromarray(col, "RGBA").save(out / "suelo_color.webp", quality=a.calidad, alpha_quality=70, method=4)
    # La normal con pérdida alta se nota en la luz rasante: más calidad.
    # La normal, la rugosidad y la oclusión a la mitad (1K por capa): con una repetición cada 2,2
    # casillas siguen siendo más de 400 píxeles por casilla, y el ruido de la normal pesa el doble.
    nim = Image.fromarray(nor, "RGBA")
    nim = nim.resize((nim.size[0] // 2, nim.size[1] // 2), Image.LANCZOS)
    nim.save(out / "suelo_normal.webp", quality=a.calidad, alpha_quality=70, method=4)
    for p in sorted(out.glob("*.webp")):
        print(p.name, f"{p.stat().st_size / 1e6:.1f} MB")


if __name__ == "__main__":
    main()
