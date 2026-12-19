#!/usr/bin/env python3
"""Hojas de las tropas por papel y la prueba a ciegas (proceso/131).

  python3 proceso/131-tropas-y-poder/hoja.py <dir de recortes> <fase>
      hoja_<fase>.jpg y hoja_<fase>_grises.jpg: una fila por pueblo, una columna por papel.
      ciegas_<fase>.jpg: los 24 recortes en grises, barajados con semilla fija y numerados.
      ciegas_<fase>/NN.png: los mismos, uno por archivo (para el jugador nuevo).
      clave_<fase>.json: qué es cada número (no se le muestra al que prueba).
  python3 proceso/131-tropas-y-poder/hoja.py --puntaje <fase> <respuestas.json>
      respuestas: {"01": "choque" | {"papel", "seguro", "por_que"}, ...}; imprime aciertos por papel y por pueblo.
Las imágenes se achican hasta quedar bajo 300 KB.
"""
import io
import json
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFont, ImageOps

AQUI = os.path.dirname(os.path.abspath(__file__))
PUEBLOS = ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]
PAPELES = ["choque", "lancero", "distancia", "montado"]
K = 3  # aumento sin suavizar (para ver los píxeles del juego)
CELDA = (78 * K, 78 * K)


def fuente(t):
    for f in ["/usr/share/fonts/TTF/DejaVuSans-Bold.ttf", "/usr/share/fonts/dejavu/DejaVuSans-Bold.ttf"]:
        if os.path.exists(f):
            return ImageFont.truetype(f, t)
    return ImageFont.load_default()


def guardar_jpg(img, ruta, tope=300 * 1024):
    img = img.convert("RGB")
    q = 88
    while True:
        b = io.BytesIO()
        img.save(b, "JPEG", quality=q, optimize=True)
        if b.tell() <= tope or q <= 40:
            break
        q -= 6
        if q < 60:
            img = img.resize((int(img.width * 0.9), int(img.height * 0.9)), Image.LANCZOS)
    open(ruta, "wb").write(b.getvalue())
    print(ruta, b.tell() // 1024, "KB")


def recorte(d, fase, pueblo, papel, grises):
    ruta = os.path.join(d, "rol_%s_%s_%s.png" % (pueblo, fase, papel))
    if not os.path.exists(ruta):
        return Image.new("RGB", CELDA, (40, 40, 40))
    im = Image.open(ruta).convert("RGB")
    if grises:
        im = ImageOps.grayscale(im).convert("RGB")
    im = ImageOps.fit(im, (CELDA[0] // K, CELDA[1] // K), Image.NEAREST, centering=(0.5, 0.5))
    return im.resize(CELDA, Image.NEAREST)


def hoja(d, fase, grises):
    m = 150
    top = 36
    W = m + CELDA[0] * len(PAPELES)
    H = top + CELDA[1] * len(PUEBLOS)
    out = Image.new("RGB", (W, H), (24, 24, 24))
    dr = ImageDraw.Draw(out)
    f = fuente(18)
    for j, pa in enumerate(PAPELES):
        dr.text((m + j * CELDA[0] + 8, 8), pa, fill=(230, 230, 230), font=f)
    for i, pu in enumerate(PUEBLOS):
        dr.text((8, top + i * CELDA[1] + CELDA[1] // 2 - 10), pu, fill=(230, 230, 230), font=fuente(15))
        for j, pa in enumerate(PAPELES):
            out.paste(recorte(d, fase, pu, pa, grises), (m + j * CELDA[0], top + i * CELDA[1]))
    guardar_jpg(out, os.path.join(AQUI, "img", "hoja_%s%s.jpg" % (fase, "_grises" if grises else "")))


def ciegas(d, fase):
    items = [(pu, pa) for pu in PUEBLOS for pa in PAPELES]
    rnd = random.Random(131)
    rnd.shuffle(items)
    sal = os.path.join(AQUI, "pruebas", "ciegas_%s" % fase)
    os.makedirs(sal, exist_ok=True)
    clave = {}
    cols = 6
    W = cols * CELDA[0]
    H = (len(items) + cols - 1) // cols * (CELDA[1] + 24)
    out = Image.new("RGB", (W, H), (24, 24, 24))
    dr = ImageDraw.Draw(out)
    for n, (pu, pa) in enumerate(items, 1):
        im = recorte(d, fase, pu, pa, True)
        im.save(os.path.join(sal, "%02d.png" % n))
        clave[str(n)] = {"pueblo": pu, "papel": pa}
        x = (n - 1) % cols * CELDA[0]
        y = (n - 1) // cols * (CELDA[1] + 24)
        out.paste(im, (x, y + 24))
        dr.text((x + 6, y + 2), str(n), fill=(240, 240, 240), font=fuente(18))
    json.dump(clave, open(os.path.join(AQUI, "pruebas", "clave_%s.json" % fase), "w"), indent=1)
    guardar_jpg(out, os.path.join(AQUI, "img", "ciegas_%s.jpg" % fase))


def puntaje(fase, resp_ruta):
    clave = json.load(open(os.path.join(AQUI, "pruebas", "clave_%s.json" % fase)))
    resp = json.load(open(resp_ruta))
    ok = 0
    por_papel = {p: [0, 0] for p in PAPELES}
    por_pueblo = {p: [0, 0] for p in PUEBLOS}
    errores = []
    for n, c in clave.items():
        v = resp.get(n, resp.get(n.zfill(2), ""))
        r = str(v.get("papel", "") if isinstance(v, dict) else v).strip().lower()
        bien = r == c["papel"]
        ok += bien
        por_papel[c["papel"]][0] += bien
        por_papel[c["papel"]][1] += 1
        por_pueblo[c["pueblo"]][0] += bien
        por_pueblo[c["pueblo"]][1] += 1
        if not bien:
            errores.append("%s: %s %s leído como %s" % (n, c["pueblo"], c["papel"], r))
    seg = [int(v.get("seguro", 0)) for v in resp.values() if isinstance(v, dict)]
    print("%s: %d de %d (%d %%), seguridad media %.2f" % (fase, ok, len(clave), ok * 100 // len(clave), sum(seg) / max(1, len(seg))))
    print("por papel:", {k: "%d/%d" % tuple(v) for k, v in por_papel.items()})
    print("por pueblo:", {k: "%d/%d" % tuple(v) for k, v in por_pueblo.items()})
    for e in errores:
        print("  ", e)


if __name__ == "__main__":
    if sys.argv[1] == "--puntaje":
        puntaje(sys.argv[2], sys.argv[3])
    else:
        d, fase = sys.argv[1], sys.argv[2]
        os.makedirs(os.path.join(AQUI, "img"), exist_ok=True)
        hoja(d, fase, False)
        hoja(d, fase, True)
        ciegas(d, fase)
