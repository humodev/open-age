#!/usr/bin/env python3
"""Arma las imágenes del README (antes y después, JPG de 300 KB como máximo) desde las capturas de
tools/legibilidad.gd en screenshots/p77/final/."""
import io
import sys
from pathlib import Path
from PIL import Image, ImageDraw

R = Path(__file__).resolve().parents[2]
F = R / "screenshots/p77/final"
O = Path(__file__).resolve().parent / "img"
O.mkdir(exist_ok=True)


def guardar(im, nombre, maximo=300_000):
    for q in (88, 82, 76, 70, 64, 58, 50):
        b = io.BytesIO()
        im.convert("RGB").save(b, "JPEG", quality=q, optimize=True)
        if b.tell() <= maximo:
            break
    (O / nombre).write_bytes(b.getvalue())
    print(nombre, b.tell() // 1024, "KB")


def rotulo(im, texto):
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 9 * len(texto) + 16, 26), fill=(20, 20, 20))
    d.text((8, 7), texto, fill=(240, 240, 240))
    return im


def antes_despues(base, caja, ancho):
    a = Image.open(F / f"{base}_antes.png").crop(caja)
    b = Image.open(F / f"{base}.png").crop(caja)
    k = ancho / a.width
    a = rotulo(a.resize((ancho, int(a.height * k))), "antes")
    b = rotulo(b.resize((ancho, int(b.height * k))), "despues")
    o = Image.new("RGB", (ancho, a.height * 2 + 6), (0, 0, 0))
    o.paste(a, (0, 0))
    o.paste(b, (0, a.height + 6))
    return o


# Las filas: el centro de la captura de 1600×900 (la distancia del juego), al doble sin suavizar.
for civ in ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]:
    if (F / f"fila_{civ}_antes.png").exists():
        caja = (380, 300, 1220, 600)
        a = Image.open(F / f"fila_{civ}_antes.png").crop(caja)
        b = Image.open(F / f"fila_{civ}.png").crop(caja)
        a = rotulo(a.resize((a.width * 2, a.height * 2), Image.NEAREST), f"{civ}: antes")
        b = rotulo(b.resize((b.width * 2, b.height * 2), Image.NEAREST), f"{civ}: despues")
        o = Image.new("RGB", (a.width, a.height * 2 + 6))
        o.paste(a, (0, 0))
        o.paste(b, (0, a.height + 6))
        guardar(o.resize((o.width * 3 // 4, o.height * 3 // 4), Image.LANCZOS), f"fila_{civ}.jpg")
if (F / "mezcla_guaranies.png").exists():
    guardar(antes_despues("mezcla_guaranies", (200, 100, 1400, 800), 1100), "mezcla_guaranies.jpg")
for t in ["05.0", "08.0"]:
    p = F / f"batalla_mapuches_etiopia_{t}"
    if Path(str(p) + "_antes.png").exists():
        guardar(antes_despues(f"batalla_mapuches_etiopia_{t}", (0, 0, 1600, 900), 1100), f"batalla_{t}.jpg")
for extra in sys.argv[1:]:
    src, nombre = extra.split("=")
    im = Image.open(R / src)
    guardar(im.resize((min(1400, im.width), int(im.height * min(1400, im.width) / im.width))), nombre)
