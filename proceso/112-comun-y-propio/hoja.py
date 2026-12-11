#!/usr/bin/env python3
"""Hojas de contacto del proceso 112: un papel por fila, los seis pueblos por columna.

    python3 proceso/112-comun-y-propio/hoja.py

Lee las capturas de `capturas.py` (scratchpad), recorta el edificio del medio con la cámara de juego,
rotula y guarda img/hoja_<papeles>.jpg (≤ 300 KB) y una versión en grises (la silueta sin color).
"""
import os
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageOps

AQUI = Path(__file__).resolve().parent
SCR = Path(os.environ.get("SCR112", "/tmp/claude-1000/-mnt-games-01-Projects-open-age/481c6f08-db17-4268-bf0b-14788944cecc/scratchpad/c112"))
PUEBLOS = [("tawantinsuyu", "Tawantinsuyu"), ("mapuches", "Mapuches"), ("guaranies", "Guaraníes"),
           ("etiopia", "Etiopía"), ("palmares", "Palmares"), ("ayutthaya", "Ayutthaya")]
PAPELES = {"centro": "Centro", "cuartel": "Cuartel", "tiro": "Arquería (donde se entrena el hondero)", "casa": "Casa"}
NOMBRES = {
    "centro": ["Llaqta", "Lof", "Oga guasu", "Kätäma", "Cerca real", "Wang"],
    "cuartel": ["Kallanka", "Junta de guerra", "Aty de guerra", "Campamento de chewa", "Casa de guerra", "Cuartel de la guardia"],
    "tiro": ["Warak'a kancha", "(cuartel)", "Guyrapa róga", "(cuartel)", "Mocambo", "Sanam ying thanu"],
    "casa": ["Kancha", "Ruka", "Oga", "Gojjo bet", "Casa de palha", "Ruean"],
}
CELDA = (420, 300)
RECORTE = (600, 210, 1320, 720)  # el edificio de la demo, en una captura de 1920×1020


def fuente(t):
    for f in ["/usr/share/fonts/TTF/DejaVuSans-Bold.ttf", "/usr/share/fonts/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]:
        if Path(f).exists():
            return ImageFont.truetype(f, t)
    return ImageFont.load_default()


def celda(papel, i, civ):
    p = SCR / f"{papel}_{civ}.png"
    if not p.exists():
        im = Image.new("RGB", CELDA, (60, 60, 60))
    else:
        im = Image.open(p).convert("RGB")
        sx, sy = im.width / 1920, im.height / 1020
        x0, y0, x1, y1 = RECORTE
        im = im.crop((int(x0 * sx), int(y0 * sy), int(x1 * sx), int(y1 * sy))).resize(CELDA, Image.LANCZOS)
    d = ImageDraw.Draw(im)
    d.rectangle((0, CELDA[1] - 26, CELDA[0], CELDA[1]), fill=(20, 18, 16))
    d.text((8, CELDA[1] - 23), NOMBRES[papel][i], font=fuente(17), fill=(240, 230, 210))
    return im


def hoja(papeles, nombre, gris=False):
    titulo = 34
    cab = 30
    W = CELDA[0] * 6
    H = cab + len(papeles) * (CELDA[1] + titulo)
    out = Image.new("RGB", (W, H), (32, 28, 24))
    d = ImageDraw.Draw(out)
    for j, (_, n) in enumerate(PUEBLOS):
        d.text((j * CELDA[0] + 8, 5), n, font=fuente(19), fill=(250, 220, 150))
    y = cab
    for papel in papeles:
        d.text((8, y + 6), PAPELES[papel], font=fuente(20), fill=(255, 255, 255))
        y += titulo
        for j, (civ, _) in enumerate(PUEBLOS):
            c = celda(papel, j, civ)
            if gris:
                c = ImageOps.autocontrast(ImageOps.grayscale(c), cutoff=2).convert("RGB")
            out.paste(c, (j * CELDA[0], y))
        y += CELDA[1]
    out.thumbnail((2000, 2000))
    dest = AQUI / "img" / nombre
    q = 85
    while True:
        out.save(dest, quality=q)
        if dest.stat().st_size <= 300_000 or q <= 40:
            break
        q -= 5
    print(dest, dest.stat().st_size // 1024, "KB")


if __name__ == "__main__":
    hoja(["centro", "cuartel"], "hoja_centros_cuarteles.jpg")
    hoja(["tiro", "casa"], "hoja_arquerias_casas.jpg")
    hoja(["centro", "cuartel", "tiro"], "hoja_grises.jpg", gris=True)
