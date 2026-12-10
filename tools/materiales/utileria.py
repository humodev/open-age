#!/usr/bin/env python3
"""Atlas y archivo final de la utilería (proceso/93).

Entrada: el JSON intermedio de utileria_blender.py (fuera de git). Salida:
  assets/generados/utileria/atlas.jpg      una imagen de lado_slot × columnas por filas, cada
                                           pieza (o textura de material) en su casilla;
  assets/generados/utileria/utileria.json  por pieza: pos, nor (float32) y uv (ya en el atlas),
                                           en base64, más la proporción de la caja.
El color de cada escaneo se apaga un poco (sat. 80 %), como el resto del mundo (proceso/81).
"""
import base64
import json
import os
import sys

import numpy as np
from PIL import Image, ImageEnhance

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SAL = os.path.join(REPO, "assets", "generados", "utileria")


def b64(a, tipo):
    return base64.b64encode(np.asarray(a, dtype=tipo).tobytes()).decode()


def main():
    crudo = json.load(open(sys.argv[1]))
    cfg = json.load(open(os.path.join(REPO, "data", "utileria.json")))
    at = cfg["atlas"]
    L, C, F = int(at["lado_slot"]), int(at["columnas"]), int(at["filas"])
    imgs = []
    for p in crudo.values():
        if p["imagen"] not in imgs:
            imgs.append(p["imagen"])
    assert len(imgs) <= C * F, "más imágenes que casillas en el atlas: %d" % len(imgs)
    atlas = Image.new("RGB", (L * C, L * F), (128, 110, 90))
    for i, f in enumerate(imgs):
        im = Image.open(f).convert("RGB").resize((L, L), Image.LANCZOS)
        im = ImageEnhance.Color(im).enhance(0.8)
        atlas.paste(im, ((i % C) * L, (i // C) * L))
    os.makedirs(SAL, exist_ok=True)
    atlas.save(os.path.join(SAL, "atlas.jpg"), quality=86)
    # medio texel de margen para que el filtro no tome la casilla vecina
    m = 2.0 / L
    out = {"_doc": "Generado por tools/materiales/utileria.py (proceso/93). No editar a mano.",
           "atlas": "res://assets/generados/utileria/atlas.jpg", "piezas": {}}
    for nombre, p in crudo.items():
        # Godot dibuja de frente los triángulos en sentido horario; Blender los da al revés:
        # se cambia el orden (segundo y tercer vértice) o la cara se ve de atrás, negra.
        orden = np.arange(len(p["pos"]) // 3).reshape(-1, 3)[:, [0, 2, 1]].reshape(-1)
        for k, ancho in (("pos", 3), ("nor", 3), ("uv", 2)):
            p[k] = np.asarray(p[k], np.float32).reshape(-1, ancho)[orden].reshape(-1).tolist()
        uv = np.asarray(p["uv"], np.float32).reshape(-1, 2)
        if "textura" in p:  # lo hecho: la textura de material, normalizada a su caja
            lo, hi = uv.min(axis=0), uv.max(axis=0)
            uv = (uv - lo) / np.maximum(hi - lo, 1e-4)
        uv = np.clip(uv, 0.0, 1.0) * (1.0 - 2 * m) + m
        i = imgs.index(p["imagen"])
        uv[:, 0] = (uv[:, 0] + i % C) / C
        uv[:, 1] = (uv[:, 1] + i // C) / F
        out["piezas"][nombre] = {"pos": b64(p["pos"], "<f4"), "nor": b64(p["nor"], "<f4"),
                                 "uv": b64(uv.reshape(-1), "<f4"), "vertices": len(p["pos"]) // 3,
                                 "proporcion": p["proporcion"]}
    with open(os.path.join(SAL, "utileria.json"), "w") as f:
        json.dump(out, f, separators=(",", ":"))
    print(len(imgs), "imágenes;", os.path.getsize(os.path.join(SAL, "utileria.json")) // 1024, "KB;",
          os.path.getsize(os.path.join(SAL, "atlas.jpg")) // 1024, "KB de atlas")


if __name__ == "__main__":
    main()
