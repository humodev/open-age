#!/usr/bin/env python3
"""Texturas de las plazas del centro por edad (proceso/125-base-por-edad-y-vida).

    python3 tools/plazas.py

Sale assets/generados/plazas/<tipo>.png (color en gris cálido, con el borde que se apaga en el
alfa) y <tipo>_n.png (relieve), una por tipo de data/arte_edades.json → plazas.tipos. El color de
cada pueblo lo pone el juego (modulate de la calcomanía). Tipos:
  lajas      losas grandes e irregulares con juntas de tierra (Andes estatales, Etiopía);
  empedrado  canto rodado chico (Gondar);
  ladrillo   ladrillo en hiladas en diagonal (Ayutthaya); con «variacion» (proceso/130) cada pieza
             con su cocción, polvo y tierra en manchas («polvo») y huecos gastados;
  barrida    tierra barrida y apisonada, sin juntas (guaraníes, mapuches, Palmares).
Solo imagen; azar con semilla fija.
"""
import json
import os

import numpy as np
from PIL import Image

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SAL = os.path.join(REPO, "assets", "generados", "plazas")
N = 512


def ruido(rng, n, octavas=4):
    out = np.zeros((n, n))
    for o in range(octavas):
        k = 2 ** (o + 2)
        g = rng.random((k + 1, k + 1))
        xs = np.linspace(0, k, n, endpoint=False)
        i = xs.astype(int)
        f = xs - i
        f = f * f * (3 - 2 * f)
        a = g[np.ix_(i, i)]
        b = g[np.ix_(i, i + 1)]
        c = g[np.ix_(i + 1, i)]
        d = g[np.ix_(i + 1, i + 1)]
        fx = f[None, :]
        fy = f[:, None]
        out += ((a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy) / 2 ** o
    return out / out.max()


def voronoi(rng, n, celdas, estirar=1.0):
    """(F2 - F1, id de la celda) con puntos en una grilla movida al azar."""
    pts = (np.stack(np.meshgrid(np.arange(celdas), np.arange(celdas)), -1) + rng.random((celdas, celdas, 2)) * 0.85 + 0.075)
    yy, xx = np.mgrid[0:n, 0:n] / n * celdas
    cx = xx.astype(int)
    cy = yy.astype(int)
    f1 = np.full((n, n), 9.0)
    f2 = np.full((n, n), 9.0)
    ident = np.zeros((n, n))
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            gx = np.clip(cx + dx, 0, celdas - 1)
            gy = np.clip(cy + dy, 0, celdas - 1)
            p = pts[gy, gx]
            d = np.sqrt(((p[..., 0] - xx) * estirar) ** 2 + (p[..., 1] - yy) ** 2)
            menor = d < f1
            f2 = np.where(menor, f1, np.minimum(f2, d))
            ident = np.where(menor, gy * celdas + gx, ident)
            f1 = np.where(menor, d, f1)
    return f2 - f1, ident


def espina(n, largo):
    """Ladrillo en espina de pez: (junta 0..1, id del ladrillo)."""
    yy, xx = np.mgrid[0:n, 0:n] / n * largo
    u = xx + yy
    v = xx - yy
    bu = np.floor(u)
    bv = np.floor(v / 2.0 + np.where(bu % 2 == 0, 0.0, 0.5))
    fu = u - bu
    fv = v / 2.0 + np.where(bu % 2 == 0, 0.0, 0.5) - bv
    junta = np.minimum(np.minimum(fu, 1 - fu) * 2.0, np.minimum(fv, 1 - fv) * 4.0)
    return np.clip(junta * 6.0, 0, 1), bu * 131 + bv


def borde(rng, n, suave):
    yy, xx = np.mgrid[0:n, 0:n] / (n - 1) * 2 - 1
    d = np.maximum(np.abs(xx), np.abs(yy)) ** 3 + 0.15 * (xx ** 2 + yy ** 2)
    d = d / d.max()
    r = ruido(rng, n, 3)
    return np.clip((1.0 - d - (r - 0.5) * 0.25) / suave, 0, 1)


def normal_de(alto, k):
    gy, gx = np.gradient(alto)
    nx = -gx * k
    ny = -gy * k
    nz = np.ones_like(alto)
    ln = np.sqrt(nx ** 2 + ny ** 2 + nz ** 2)
    return np.stack([(nx / ln + 1) / 2, (ny / ln + 1) / 2, (nz / ln + 1) / 2], -1)


def main():
    cfg = json.load(open(os.path.join(REPO, "data", "arte_edades.json")))["plazas"]["tipos"]
    os.makedirs(SAL, exist_ok=True)
    for tipo, t in cfg.items():
        if tipo.startswith("_"):
            continue
        rng = np.random.default_rng(int(t.get("semilla", 7)))
        r = ruido(rng, N, 5)
        if t["patron"] == "voronoi":
            f, ident = voronoi(rng, N, int(t["celdas"]), float(t.get("estirar", 1.0)))
            junta = np.clip(f / float(t.get("junta", 0.08)), 0, 1)
            piedra = np.clip(f * 3.0, 0, 1) ** 0.5
        elif t["patron"] == "espina":
            junta, ident = espina(N, float(t["celdas"]))
            piedra = junta
        else:
            junta = np.ones((N, N))
            ident = np.zeros((N, N))
            piedra = np.zeros((N, N))
        tono = (np.sin(ident * 12.9898) * 43758.5453) % 1.0  # cada piedra con su tono
        claro = 0.78 + 0.16 * tono * (t["patron"] != "liso") + 0.12 * (r - 0.5)
        val = np.where(junta < 1.0, claro * (0.55 + 0.45 * junta), claro)
        if t["patron"] == "liso":
            val = 0.82 + 0.2 * (r - 0.5) + 0.08 * (ruido(rng, N, 6) - 0.5)
        alfa = borde(rng, N, float(t.get("borde", 0.35))) * float(t.get("alfa", 1.0))
        rgb = np.stack([val * 1.0, val * 0.96, val * 0.9], -1)
        var = float(t.get("variacion", 0.0))
        if var > 0.0:
            # --- proceso/130 --- ladrillo que no es baldosa: cada pieza con su cocción (más roja,
            # más amarilla o más quemada), polvo y tierra en manchas, y gastado donde se pisa más.
            h2 = (np.sin(ident * 78.233 + 1.3) * 12543.17) % 1.0
            h3 = (np.sin(ident * 39.425 + 4.1) * 31415.92) % 1.0
            val2 = val * (1.0 - var * 0.28 * (h3 < 0.08)) * (1.0 + var * 0.12 * (tono - 0.5))
            rgb = np.stack([val2, val2 * (0.88 + 0.08 * h2), val2 * (0.8 + 0.06 * h2)], -1)
            polvo = np.clip((ruido(rng, N, 5) - 0.45) * 1.8, 0, 1) * float(t.get("polvo", 0.5))
            tierra = np.array([0.86, 0.8, 0.7])
            rgb = rgb * (1 - polvo[..., None]) + (tierra * (0.8 + 0.2 * r[..., None])) * polvo[..., None]
            alfa = alfa * (1.0 - 0.45 * np.clip((ruido(rng, N, 4) - 0.55) * 3.0, 0, 1))
        img = np.concatenate([np.clip(rgb, 0, 1), alfa[..., None]], -1)
        Image.fromarray((img * 255).astype(np.uint8), "RGBA").save(os.path.join(SAL, tipo + ".png"), optimize=True)
        alto = piedra * 0.8 + r * 0.2
        Image.fromarray((normal_de(alto, float(t.get("relieve", 6.0))) * 255).astype(np.uint8), "RGB").save(os.path.join(SAL, tipo + "_n.png"), optimize=True)
        print(tipo, "listo")


main()
