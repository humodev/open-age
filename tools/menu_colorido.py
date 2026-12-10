#!/usr/bin/env python3
"""Texturas del menú colorido y del tema claro (proceso/80-menu-y-construccion).

    python3 tools/menu_colorido.py            papel claro, botones claros y fondos del menú
    python3 tools/menu_colorido.py --hoja X   además, una hoja con la paleta para el README

Lee data/interfaz.json → menu_colorido y temas.claro. Escribe en assets/ui/menu/:
- superficie_clara.webp: el papel de proceso/68 (assets/ui/hud/superficie.webp) llevado a algodón
  claro (el blanco cálido de la shamma etíope y del algodón guaraní): se guarda la variación del
  grano y se lleva el valor medio al color `papel` del tema; nunca más oscuro que `papel_min`, para
  que la tinta se lea (tests/test_paleta.gd lo mide).
- boton_claro_<estado>.png: botones de papel claro con filete de pincel ocre (4 estados), al doble.
- fondo_<clave>.webp: los cuadros en gouache del fondo, desde las fuentes de FLUX guardadas en
  proceso/80-menu-y-construccion/fuentes/ (JPG). Se suben un poco la luz y el color (de día) y se
  guardan a 1920 de ancho.

Sin FLUX acá: los fondos se piden una vez (ver el README de la etapa) y quedan como fuentes.
"""
import argparse
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

REPO = Path(__file__).resolve().parent.parent
OUT = REPO / "assets/ui/menu"
FUENTES = REPO / "proceso/80-menu-y-construccion/fuentes"


def hexa(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], dtype=np.float64) / 255.0


def lum(rgb):
    lin = np.where(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055) ** 2.4)
    return lin[..., 0] * 0.2126 + lin[..., 1] * 0.7152 + lin[..., 2] * 0.0722


def superficie(cfg):
    """El papel oscuro de proceso/68 pasado a algodón claro, con el mismo grano."""
    src = np.asarray(Image.open(REPO / "assets/ui/hud/superficie.webp").convert("RGB"), dtype=np.float64) / 255.0
    v = src.mean(axis=2)
    rel = v / v.mean() - 1.0                      # variación del grano (±)
    tinte = src / np.maximum(src.mean(axis=2, keepdims=True), 1e-4)  # viraje de color de cada fibra
    base = hexa(cfg["papel"])
    fuerza = float(cfg.get("grano", 0.5))
    out = base[None, None, :] * (1.0 + rel[..., None] * fuerza)
    out = out * (1.0 + (tinte - 1.0) * 0.12)
    # Nunca más oscuro que papel_min (la tinta tiene que leerse en todo el papel).
    tope = lum(hexa(cfg["papel_min"])[None, None, :])[0, 0]
    L = lum(np.clip(out, 0, 1))
    bajo = L < tope
    out[bajo] *= ((tope / np.maximum(L[bajo], 1e-4)) ** (1 / 2.2))[:, None]
    return Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8))


def boton(estado, papel, cfg, w=96, h=64):
    """Botón claro: papel de algodón y filete de pincel ocre; hover más cálido, pulsado hundido."""
    f = cfg["boton"][estado]
    p = np.asarray(papel, dtype=np.float64)[:h, :w] / 255.0 * float(f["luz"])
    p = p * (1 - float(f.get("tinte_alfa", 0))) + hexa(f.get("tinte", "ffffff")) * float(f.get("tinte_alfa", 0))
    p = np.clip(p, 0, 1)
    S = 4
    big = Image.fromarray((p * 255).astype(np.uint8)).resize((w * S, h * S), Image.BICUBIC).convert("RGBA")
    mask = Image.new("L", (w * S, h * S), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, w * S - 1, h * S - 1], radius=7 * S, fill=255)
    big.putalpha(mask)
    d = ImageDraw.Draw(big)
    fil = tuple(int(c * 255) for c in hexa(f["filete"]))
    for k, al in ((0, 255), (1, 110)):
        d.rounded_rectangle([S * (2 + k), S * (2 + k), w * S - 1 - S * (2 + k), h * S - 1 - S * (2 + k)], radius=6 * S,
                            outline=fil + (al,), width=S * 2 if estado == "hover" else S + S // 2)
    if estado == "pressed":
        d.rectangle([S * 5, S * 5, w * S - S * 5, S * 9], fill=(90, 60, 20, 24))
    return big.resize((w, h), Image.LANCZOS)


def fondo(clave, cfg):
    """Fondo pintado: la fuente de FLUX elegida, con algo más de luz y color, a 1920 de ancho."""
    src = (REPO / cfg["carpeta"] if "carpeta" in cfg else FUENTES) / f"{cfg['fuente']}.jpg"  # proceso/91: fuentes de otra etapa
    if not src.exists():
        print("falta la fuente", src)
        return None
    im = Image.open(src).convert("RGB")
    im = ImageEnhance.Brightness(im).enhance(float(cfg.get("luz", 1.05)))
    im = ImageEnhance.Color(im).enhance(float(cfg.get("color", 1.1)))
    w = 1920
    im = im.resize((w, round(im.height * w / im.width)), Image.LANCZOS)
    return im.filter(ImageFilter.UnsharpMask(1.2, 40, 2))


def hoja(ruta, temas):
    """Muestras de la paleta del tema claro con su nombre y su fuente, para el README."""
    cols = temas["claro"]["paleta"]
    w, fila = 1400, 64
    im = Image.new("RGB", (w, fila * len(cols) + 20), tuple(int(c * 255) for c in hexa(temas["claro"]["ui"]["bg"][:6])))
    d = ImageDraw.Draw(im)
    tinta = tuple(int(c * 255) for c in hexa(temas["claro"]["ui"]["texto"]))
    for i, c in enumerate(cols):
        y = 10 + i * fila
        d.rounded_rectangle([12, y + 6, 130, y + fila - 6], radius=8, fill=tuple(int(x * 255) for x in hexa(c["color"])))
        d.text((146, y + 12), f"{c['nombre']}  #{c['color']}", fill=tinta)
        d.text((146, y + 34), c["fuente"][:190], fill=tinta)
    im.save(ruta, quality=88)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--hoja", default="")
    a = ap.parse_args()
    data = json.loads((REPO / "data/interfaz.json").read_text())
    mc = data["menu_colorido"]
    OUT.mkdir(parents=True, exist_ok=True)
    pc = mc["papel"]
    sup = superficie(pc)
    sup.save(OUT / "superficie_clara.webp", quality=88)
    for est in ("normal", "hover", "pressed", "disabled"):
        boton(est, sup, pc).save(OUT / f"boton_claro_{est}.png")
    for clave, fc in mc["fondos"].items():
        im = fondo(clave, fc)
        if im is not None:
            im.save(OUT / f"fondo_{clave}.webp", quality=84)
            print(clave, im.size, (OUT / f"fondo_{clave}.webp").stat().st_size // 1024, "KB")
    if a.hoja:
        hoja(a.hoja, data["temas"])
    print("listo:", OUT)


if __name__ == "__main__":
    main()
