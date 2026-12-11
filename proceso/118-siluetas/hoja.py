#!/usr/bin/env python3
"""Hojas de contacto y recortes de la prueba de lectura del proceso 118.

    python3 proceso/118-siluetas/hoja.py <fase>        (antes | despues)
    python3 proceso/118-siluetas/hoja.py par           (antes y después lado a lado, en grises)

Lee las capturas de `capturas.py` (scratchpad, SCR118/<fase>): un papel por fila (centro, cuartel,
campo de tiro, casa), los seis pueblos por columna, sin color del equipo. Guarda en img/:
  hoja_<fase>.jpg         en color (el equipo con el color de los neutrales)
  hoja_<fase>_grises.jpg  en grises (la silueta sola)
y los 24 recortes en grises, sin rótulo y barajados con semilla fija, para la prueba del jugador
nuevo (SCR118/prueba_<fase>/NN.png y la clave aparte, en SCR118/clave_<fase>.json, para que la prueba sea a ciegas).
"""
import json
import os
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageOps

AQUI = Path(__file__).resolve().parent
SCR = Path(os.environ.get("SCR118", "/tmp/claude-1000/-mnt-games-01-Projects-open-age/481c6f08-db17-4268-bf0b-14788944cecc/scratchpad/c118"))
PUEBLOS = [("tawantinsuyu", "Tawantinsuyu"), ("mapuches", "Mapuches"), ("guaranies", "Guaraníes"),
           ("etiopia", "Etiopía"), ("palmares", "Palmares"), ("ayutthaya", "Ayutthaya")]
PAPELES = {"centro": "Centro", "cuartel": "Cuartel", "tiro": "Campo de tiro (donde se entrena el hondero)", "casa": "Casa"}
NOMBRES = {
    "antes": {"centro": ["Llaqta", "Lof", "Oga guasu", "Kätäma (IV)", "Cerca real", "Wang"],
              "cuartel": ["Kallanka", "Junta de guerra", "Aty de guerra", "Campamento de chewa", "Casa de guerra", "Cuartel de la guardia"],
              "tiro": ["Warak'a kancha", "(el cuartel)", "Guyrapa róga", "(el cuartel)", "Mocambo", "Sanam ying thanu"],
              "casa": ["Kancha", "Ruka", "Oga", "Gojjo bet", "Casa de palha", "Ruean"]},
}
NOMBRES["senal"] = dict(NOMBRES["antes"])
NOMBRES["despues"] = dict(NOMBRES["antes"])
NOMBRES["despues"]["tiro"] = ["Warak'a kancha", "Campo de tiro (nuevo)", "Guyrapa róga", "Campo de tiro (nuevo)", "Campo de tiro (nuevo)", "Sanam ying thanu"]
CELDA = (420, 300)
RECORTE = (600, 210, 1320, 720)  # el edificio de la demo, en una captura de 1920×1020


def fuente(t):
    for f in ["/usr/share/fonts/TTF/DejaVuSans-Bold.ttf", "/usr/share/fonts/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]:
        if Path(f).exists():
            return ImageFont.truetype(f, t)
    return ImageFont.load_default()


def recorte(fase, papel, civ):
    p = SCR / fase / f"{papel}_{civ}.png"
    if not p.exists():
        return Image.new("RGB", CELDA, (60, 60, 60))
    im = Image.open(p).convert("RGB")
    sx, sy = im.width / 1920, im.height / 1020
    x0, y0, x1, y1 = RECORTE
    return im.crop((int(x0 * sx), int(y0 * sy), int(x1 * sx), int(y1 * sy))).resize(CELDA, Image.LANCZOS)


def gris(im):
    return ImageOps.autocontrast(ImageOps.grayscale(im), cutoff=2).convert("RGB")


def guardar(out, nombre):
    out.thumbnail((2000, 2000))
    dest = AQUI / "img" / nombre
    q = 85
    while True:
        out.save(dest, quality=q)
        if dest.stat().st_size <= 300_000:
            break
        if q <= 50:
            out = out.resize((out.width * 9 // 10, out.height * 9 // 10), Image.LANCZOS)
        else:
            q -= 5
    print(dest, dest.stat().st_size // 1024, "KB")


def hoja(fase, gris_=False, papeles=tuple(PAPELES)):
    titulo, cab = 34, 30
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
            c = recorte(fase, papel, civ)
            if gris_:
                c = gris(c)
            dd = ImageDraw.Draw(c)
            dd.rectangle((0, CELDA[1] - 26, CELDA[0], CELDA[1]), fill=(20, 18, 16))
            dd.text((8, CELDA[1] - 23), NOMBRES[fase][papel][j], font=fuente(17), fill=(240, 230, 210))
            out.paste(c, (j * CELDA[0], y))
        y += CELDA[1]
    guardar(out, f"hoja_{fase}{'_grises' if gris_ else ''}.jpg")


def prueba(fase):
    d = SCR / f"prueba_{fase}"
    d.mkdir(parents=True, exist_ok=True)
    items = [(p, c) for p in PAPELES for c, _ in PUEBLOS]
    random.Random({"antes": 118, "senal": 1181, "despues": 811}[fase]).shuffle(items)
    clave = {}
    for i, (p, c) in enumerate(items):
        n = f"{i + 1:02d}.png"
        gris(recorte(fase, p, c)).save(d / n)
        clave[n] = {"papel": p, "pueblo": c}
    (SCR / f"clave_{fase}.json").write_text(json.dumps(clave, ensure_ascii=False, indent=1))
    print(d, len(items), "recortes")


def par():
    """Antes y después, en grises, por papel: dos filas por papel."""
    titulo, cab = 30, 30
    W = CELDA[0] * 6
    papeles = ["centro", "cuartel", "tiro"]
    H = cab + len(papeles) * 2 * (CELDA[1] + titulo)
    out = Image.new("RGB", (W, H), (32, 28, 24))
    d = ImageDraw.Draw(out)
    for j, (_, n) in enumerate(PUEBLOS):
        d.text((j * CELDA[0] + 8, 5), n, font=fuente(19), fill=(250, 220, 150))
    y = cab
    for papel in papeles:
        for fase in ("antes", "despues"):
            d.text((8, y + 4), f"{PAPELES[papel]} · {'antes' if fase == 'antes' else 'después'}", font=fuente(19), fill=(255, 255, 255))
            y += titulo
            for j, (civ, _) in enumerate(PUEBLOS):
                out.paste(gris(recorte(fase, papel, civ)), (j * CELDA[0], y))
            y += CELDA[1]
    guardar(out, "par_grises.jpg")


if __name__ == "__main__":
    f = sys.argv[1]
    if f == "par":
        par()
    else:
        hoja(f)
        hoja(f, gris_=True)
        prueba(f)
