#!/usr/bin/env python3
"""Emblemas del jugador (proceso/121-estandartes-y-emblema).

    python3 tools/murallas/emblemas.py [--muestra=ruta.png]

Dibuja los emblemas de data/emblemas.json (en ese orden) con primitivas simples sobre un lienzo de
100 × 100 (y hacia abajo) y escribe:

  assets/generados/estandartes/emblemas/<id>.svg   un SVG por emblema (color: currentColor)
  assets/generados/estandartes/emblemas.png        la hoja que lee el sombreado del estandarte
                                                   (blanco con alfa, celdas de 128, columnas × filas
                                                   de data/emblemas.json)

Formas sacadas de la tradición textil y gráfica de cada pueblo, nada sagrado (ver la nota de cada uno
en data/emblemas.json). Cada primitiva pinta (1) o borra (0), en orden: el SVG lo hace con una máscara.
"""
import json
import math
import os
import sys

from PIL import Image, ImageDraw, ImageFont

R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SALIDA = os.path.join(R, "assets", "generados", "estandartes")
CELDA = 128
SS = 4  # sobremuestreo


# ---------------------------------------------------------------- primitivas
def P(pts, on=1):
    return ("p", [tuple(p) for p in pts], on)


def C(cx, cy, r, on=1):
    return ("e", cx, cy, r, r, on)


def E(cx, cy, rx, ry, on=1):
    return ("e", cx, cy, rx, ry, on)


def Rr(x0, y0, x1, y1, on=1):
    return ("p", [(x0, y0), (x1, y0), (x1, y1), (x0, y1)], on)


def L(pts, w, on=1):
    return ("l", [tuple(p) for p in pts], w, on)


def anillo(cx, cy, r, w):
    return [C(cx, cy, r + w / 2), C(cx, cy, r - w / 2, 0)]


def rombo(cx, cy, r, on=1):
    return P([(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)], on)


def rombo_escalonado(cx, cy, n, s, on=1):
    out = []
    for i in range(-n, n + 1):
        k = n - abs(i)
        y0 = cy + i * s - s / 2
        out.append(Rr(cx - (k + 0.5) * s, y0, cx + (k + 0.5) * s, y0 + s, on))
    return out


def hoja(bx, by, ang, largo, ancho, n=8):
    """Hoja de palmera: un huso curvado desde (bx, by) hacia `ang` (grados, 0 = derecha)."""
    a = math.radians(ang)
    d = (math.cos(a), math.sin(a))
    nrm = (-d[1], d[0])
    izq, der = [], []
    for i in range(n + 1):
        t = i / n
        caida = 10 * t * t  # se dobla hacia abajo
        cx = bx + d[0] * largo * t
        cy = by + d[1] * largo * t + caida
        w = ancho * math.sin(math.pi * t) * 0.5
        izq.append((cx + nrm[0] * w, cy + nrm[1] * w))
        der.append((cx - nrm[0] * w, cy - nrm[1] * w))
    return P(izq + der[::-1])


def onda(y, amp, w, n=24):
    return L([(6 + 88 * i / n, y + amp * math.sin(i / n * 4 * math.pi)) for i in range(n + 1)], w)


# ---------------------------------------------------------------- los emblemas
def formas():
    f = {}
    f["escalon"] = rombo_escalonado(50, 50, 4, 10) + rombo_escalonado(50, 50, 2, 10, 0) + [Rr(45, 45, 55, 55)]
    f["greca"] = [L([(14, 86), (86, 86), (86, 14), (30, 14), (30, 66), (66, 66), (66, 36), (48, 36), (48, 50)], 11),
                  Rr(8, 80, 20, 92)]
    d = [Rr(12, 12, 88, 88), Rr(17, 17, 83, 83, 0)]
    for i in range(4):
        for j in range(4):
            if (i + j) % 2 == 0:
                d.append(Rr(17 + i * 16.5, 17 + j * 16.5, 17 + (i + 1) * 16.5, 17 + (j + 1) * 16.5))
    f["damero"] = d
    f["llama"] = [E(46, 58, 25, 13), P([(60, 56), (68, 20), (78, 20), (74, 58)]), E(80, 23, 11, 7),
                  P([(68, 20), (69, 6), (74, 17)]), P([(74, 18), (77, 5), (80, 17)]),
                  Rr(25, 62, 31, 92), Rr(35, 64, 41, 92), Rr(54, 64, 60, 92), Rr(63, 62, 69, 92), E(21, 54, 5, 7)]
    f["rombos"] = []
    for cx in (17, 50, 83):
        f["rombos"] += [rombo(cx, 50, 18), rombo(cx, 50, 9, 0), rombo(cx, 50, 3.5)]
    f["rombos"] += [rombo(33.5, 22, 7), rombo(66.5, 22, 7), rombo(33.5, 78, 7), rombo(66.5, 78, 7)]
    f["caballo"] = [E(46, 52, 27, 13), P([(60, 50), (70, 18), (82, 20), (78, 54)]),
                    P([(70, 17), (93, 30), (90, 39), (77, 33)]), P([(72, 18), (74, 8), (78, 17)]),
                    Rr(24, 58, 30, 92), Rr(33, 60, 39, 92), Rr(56, 60, 62, 92), Rr(65, 58, 71, 92),
                    P([(20, 44), (8, 74), (15, 76), (25, 50)]), L([(66, 22), (58, 46)], 4)]
    f["zigzag"] = [L([(6, 38), (22, 16), (38, 38), (54, 16), (70, 38), (86, 16), (96, 30)], 10),
                   L([(4, 70), (14, 84), (30, 62), (46, 84), (62, 62), (78, 84), (94, 62)], 10)]
    f["ondas"] = [onda(26, 7, 7), onda(50, 7, 7), onda(74, 7, 7)]
    f["pez"] = [E(44, 50, 32, 17), P([(70, 50), (94, 28), (90, 50), (94, 72)]), P([(36, 34), (50, 20), (56, 36)]),
                C(26, 46, 4, 0), L([(52, 36), (52, 64)], 3, 0)]
    t = [Rr(6, 22, 94, 30), Rr(6, 70, 94, 78)]
    for i in range(4):
        cx = 17 + i * 22
        t += [rombo(cx, 50, 13), rombo(cx, 50, 5, 0)]
        t += [P([(cx - 7, 30), (cx + 7, 30), (cx, 38)]), P([(cx - 7, 70), (cx + 7, 70), (cx, 62)])]
    f["tibeb"] = t
    tach = [C(50 + 27 * math.cos(a * math.pi / 4 + math.pi / 8), 50 + 27 * math.sin(a * math.pi / 4 + math.pi / 8), 3.5) for a in range(8)]
    f["escudo"] = [E(50, 50, 40, 44), E(50, 50, 33, 37, 0), E(50, 50, 30, 34)] + [C(50, 50, 12, 0), C(50, 50, 8)] + \
        [c[:-1] + (0,) for c in tach]
    f["rafia"] = [Rr(8, 8, 92, 92), Rr(17, 17, 83, 83, 0), Rr(25, 25, 75, 75), Rr(34, 34, 66, 66, 0), Rr(42, 42, 58, 58),
                 Rr(8, 46, 17, 54, 0), Rr(83, 46, 92, 54, 0), Rr(46, 8, 54, 17, 0), Rr(46, 83, 54, 92, 0)]
    # trenza lineal: dos cordones que se cruzan a lo largo (no cuatro lazos, que se leen como cruz)
    tr = []
    for k in range(4):
        y0 = 12 + k * 20
        tr += [P([(30, y0), (44, y0), (70, y0 + 22), (56, y0 + 22)]), P([(70, y0), (56, y0), (30, y0 + 22), (44, y0 + 22)])]
        tr.append(Rr(47, y0 + 8, 53, y0 + 14, 0))
    tr += [Rr(24, 8, 30, 96), Rr(70, 8, 76, 96)]
    f["trenza"] = tr
    f["palmera"] = [P([(46, 94), (56, 94), (58, 44), (51, 44)]), L([(47, 82), (57, 82)], 2, 0), L([(48, 70), (57, 70)], 2, 0),
                    L([(49, 58), (57, 58)], 2, 0)] + \
        [hoja(54, 40, a, l, 14) for a, l in ((-160, 40), (-125, 34), (-90, 24), (-55, 34), (-20, 40))] + [C(54, 42, 7)]
    f["ikat"] = [rombo(50, 50, 38), rombo(50, 50, 28, 0), rombo(50, 50, 16), rombo(50, 50, 7, 0)] + \
        [rombo(50, 7, 6), rombo(50, 93, 6), rombo(7, 50, 6), rombo(93, 50, 6)]
    f["elefante"] = [E(46, 50, 30, 20), C(76, 42, 15), L([(86, 48), (91, 66), (88, 82), (82, 86)], 8),
                     Rr(22, 58, 31, 90), Rr(35, 62, 44, 90), Rr(52, 62, 61, 90), Rr(63, 58, 72, 90),
                     E(70, 44, 8, 12, 0), E(70, 44, 5, 9), L([(16, 44), (10, 62)], 3), P([(84, 56), (96, 60), (84, 61)])]
    m = [E(50, 38, 17, 30)]
    for y in (18, 28, 38, 48, 58):
        m.append(L([(34, y), (66, y)], 2.5, 0))
    m += [L([(43, 10), (43, 64)], 2.5, 0), L([(57, 10), (57, 64)], 2.5, 0)]
    m += [P([(50, 94), (20, 40), (30, 42), (46, 72)]), P([(50, 94), (80, 40), (70, 42), (54, 72)]), Rr(46, 70, 54, 96)]
    f["mazorca"] = m
    f["lanzas"] = [Rr(33, 24, 39, 94), Rr(61, 24, 67, 94),  # paralelas: en aspa recordaban la cruz de Borgoña
                   P([(36, 2), (44, 26), (36, 32), (28, 26)]), P([(64, 2), (72, 26), (64, 32), (56, 26)]),
                   Rr(32, 88, 40, 95), Rr(60, 88, 68, 95)]  # regatones (sin travesaño: no se lee cruz)
    return f


# ---------------------------------------------------------------- dibujo
def pintar(prims, tam):
    k = tam / 100.0
    im = Image.new("L", (tam, tam), 0)
    dr = ImageDraw.Draw(im)
    for p in prims:
        if p[0] == "p":
            dr.polygon([(x * k, y * k) for x, y in p[1]], fill=255 if p[2] else 0)
        elif p[0] == "e":
            _, cx, cy, rx, ry, on = p
            dr.ellipse([(cx - rx) * k, (cy - ry) * k, (cx + rx) * k, (cy + ry) * k], fill=255 if on else 0)
        elif p[0] == "l":
            _, pts, w, on = p
            col = 255 if on else 0
            dr.line([(x * k, y * k) for x, y in pts], fill=col, width=max(1, int(w * k)), joint="curve")
            for x, y in (pts[0], pts[-1]):
                r = w * k / 2
                dr.ellipse([x * k - r, y * k - r, x * k + r, y * k + r], fill=col)
    return im


def svg(prims):
    el = []
    for p in prims:
        col = "#fff" if p[-1] else "#000"
        if p[0] == "p":
            el.append('<polygon points="%s" fill="%s"/>' % (" ".join("%.1f,%.1f" % q for q in p[1]), col))
        elif p[0] == "e":
            _, cx, cy, rx, ry, _on = p
            el.append('<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="%s"/>' % (cx, cy, rx, ry, col))
        elif p[0] == "l":
            _, pts, w, _on = p
            el.append('<polyline points="%s" fill="none" stroke="%s" stroke-width="%.1f" stroke-linecap="round" stroke-linejoin="round"/>'
                      % (" ".join("%.1f,%.1f" % q for q in pts), col, w))
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" width="100" height="100">\n'
            '<mask id="m" maskUnits="userSpaceOnUse" x="0" y="0" width="100" height="100">\n%s\n</mask>\n'
            '<rect width="100" height="100" fill="currentColor" mask="url(#m)"/>\n</svg>\n') % "\n".join(el)


def main():
    cfg = json.load(open(os.path.join(R, "data", "emblemas.json")))
    lista = cfg["lista"]
    cols, filas = int(cfg["columnas"]), int(cfg["filas"])
    assert len(lista) <= cols * filas, "más emblemas que celdas"
    fs = formas()
    os.makedirs(os.path.join(SALIDA, "emblemas"), exist_ok=True)
    hoja = Image.new("RGBA", (cols * CELDA, filas * CELDA), (255, 255, 255, 0))
    for i, e in enumerate(lista):
        prims = fs[e["id"]]
        a = pintar(prims, CELDA * SS).resize((CELDA, CELDA), Image.LANCZOS)
        # un margen de 6 px: el filtro de la textura no se lleva la celda vecina
        a = a.resize((CELDA - 12, CELDA - 12), Image.LANCZOS)
        cel = Image.new("L", (CELDA, CELDA), 0)
        cel.paste(a, (6, 6))
        blanco = Image.new("RGBA", (CELDA, CELDA), (255, 255, 255, 0))
        blanco.putalpha(cel)
        hoja.paste(blanco, ((i % cols) * CELDA, (i // cols) * CELDA))
        with open(os.path.join(SALIDA, "emblemas", e["id"] + ".svg"), "w") as fh:
            fh.write(svg(prims))
    hoja.save(os.path.join(SALIDA, "emblemas.png"))
    print("emblemas:", len(lista), "→", os.path.join(SALIDA, "emblemas.png"))
    for a in sys.argv[1:]:
        if a.startswith("--muestra="):
            muestra(lista, fs, a.split("=", 1)[1])


def muestra(lista, fs, ruta):
    """Hoja para el proceso: cada emblema sobre dos colores de equipo, con su nombre."""
    w, h = 6, (len(lista) + 5) // 6
    cw, ch = 220, 250
    im = Image.new("RGB", (w * cw, h * ch), (236, 229, 214))
    dr = ImageDraw.Draw(im)
    try:
        fuente = ImageFont.truetype("/usr/share/fonts/TTF/DejaVuSans.ttf", 17)
    except OSError:
        fuente = ImageFont.load_default()
    for i, e in enumerate(lista):
        x0, y0 = (i % w) * cw, (i // w) * ch
        for j, (fondo, tinta) in enumerate((((51, 108, 203), (240, 230, 208)), ((200, 30, 30), (240, 230, 208)))):
            a = pintar(fs[e["id"]], 400).resize((90, 90), Image.LANCZOS)
            bx = x0 + 15 + j * 100
            dr.rectangle([bx, y0 + 15, bx + 90, y0 + 175], fill=fondo)
            capa = Image.new("RGB", (90, 90), tinta)
            im.paste(capa, (bx, y0 + 50), a)
        dr.text((x0 + 15, y0 + 185), e["nombre"], fill=(40, 34, 30), font=fuente)
        dr.text((x0 + 15, y0 + 210), e["pueblo"], fill=(110, 96, 80), font=fuente)
    im.save(ruta, quality=88)


if __name__ == "__main__":
    main()
