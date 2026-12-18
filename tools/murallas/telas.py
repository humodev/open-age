#!/usr/bin/env python3
"""Las telas de los estandartes, una por pueblo (proceso/121-estandartes-y-emblema).

    python3 tools/murallas/telas.py [--muestra=ruta.jpg]

Cada tela es un paño vertical (256 × 384, u a lo ancho, v hacia abajo; arriba va la vara) con:

  tela_<pueblo>.png      el color de la tela (los tintes naturales de cada tradición) y el alfa
                         (los flecos, los dientes o la punta: la forma del borde de abajo)
  mascara_<pueblo>.png   dónde va el color del equipo (blanco): el campo grande del medio, donde
                         el sombreado pone además el emblema del jugador

El campo del equipo es grande (como en el AoE4: el color tiene que leerse de lejos); lo propio de
cada pueblo va en las guardas, los bordes y la forma de abajo. Nada sagrado (proceso/58): solo
dibujos geométricos de tela, sin cruces, chakana, inti, kultrun, wünelfe, dikenga, loto ni naga.
Las banderas de asta usan la misma tela girada (el lado de arriba junto al asta).
"""
import os
import random
import sys

from PIL import Image, ImageDraw, ImageFilter

R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SALIDA = os.path.join(R, "assets", "generados", "estandartes")
W, H = 256, 384


def hexc(s):
    s = s.lstrip("#")
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))


class Tela:
    def __init__(self, fondo):
        self.c = Image.new("RGB", (W, H), hexc(fondo))
        self.a = Image.new("L", (W, H), 255)
        self.m = Image.new("L", (W, H), 0)
        self.dc = ImageDraw.Draw(self.c)
        self.da = ImageDraw.Draw(self.a)
        self.dm = ImageDraw.Draw(self.m)

    def rect(self, x0, y0, x1, y1, col):
        self.dc.rectangle([x0, y0, x1 - 1, y1 - 1], fill=hexc(col))

    def poly(self, pts, col):
        self.dc.polygon(pts, fill=hexc(col))

    def campo(self, x0, y0, x1, y1):
        """El campo del equipo: gris neutro en el color (el sombreado lo tiñe) y blanco en la máscara."""
        self.rect(x0, y0, x1, y1, "#cccccc")
        self.dm.rectangle([x0, y0, x1 - 1, y1 - 1], fill=255)

    def flecos(self, y0, cols, paso=8, grueso=5, largo=(0.75, 1.0), seed=1):
        rng = random.Random(seed)
        self.da.rectangle([0, y0, W, H], fill=0)
        for i, x in enumerate(range(1, W, paso)):
            y1 = y0 + int((H - y0) * rng.uniform(*largo))
            self.dc.rectangle([x, y0, x + grueso - 1, H], fill=hexc(cols[i % len(cols)]))
            self.da.rectangle([x, y0, x + grueso - 1, y1], fill=255)

    def dientes(self, y0, n):
        self.da.rectangle([0, y0, W, H], fill=0)
        paso = W / n
        for i in range(n):
            self.da.polygon([(i * paso, y0), ((i + 1) * paso, y0), ((i + 0.5) * paso, H - 1)], fill=255)

    def punta(self, y0):
        self.da.rectangle([0, y0, W, H], fill=0)
        self.da.polygon([(0, y0), (W, y0), (W / 2, H - 1)], fill=255)

    def guardar(self, clave, seed=7):
        # La trama: un poco de ruido por hilo (filas y columnas) para que no sea plástico.
        rng = random.Random(seed)
        px = self.c.load()
        fil = [rng.uniform(-9, 9) for _ in range(H)]
        col = [rng.uniform(-7, 7) for _ in range(W)]
        for y in range(H):
            for x in range(W):
                r, g, b = px[x, y]
                d = fil[y] + col[x] + (6 if (x + y) % 2 else -6)
                px[x, y] = (max(0, min(255, int(r + d))), max(0, min(255, int(g + d))), max(0, min(255, int(b + d))))
        rgba = self.c.copy()
        rgba.putalpha(self.a)
        rgba.save(os.path.join(SALIDA, "tela_%s.png" % clave))
        self.m.filter(ImageFilter.GaussianBlur(0.6)).save(os.path.join(SALIDA, "mascara_%s.png" % clave))
        return rgba


# ---------------------------------------------------------------- motivos
def rombo_esc(t, cx, cy, n, s, col):
    for i in range(-n, n + 1):
        k = n - abs(i)
        t.rect(cx - (k + 0.5) * s, cy + i * s - s / 2, cx + (k + 0.5) * s, cy + i * s + s / 2, col)


def rombo(t, cx, cy, rx, ry, col):
    t.poly([(cx, cy - ry), (cx + rx, cy), (cx, cy + ry), (cx - rx, cy)], col)


def tocapu(t, x0, y0, w, h, tipo, c):
    """Un cuadro de tocapu (Frame 2007): damero, rombo escalonado, franjas o aspa escalonada."""
    t.rect(x0, y0, x0 + w, y0 + h, c[0])
    t.rect(x0 + 3, y0 + 3, x0 + w - 3, y0 + h - 3, c[1])
    if tipo == 0:
        s = (w - 6) / 4
        for i in range(4):
            for j in range(4):
                if (i + j) % 2 == 0:
                    t.rect(x0 + 3 + i * s, y0 + 3 + j * (h - 6) / 4, x0 + 3 + (i + 1) * s, y0 + 3 + (j + 1) * (h - 6) / 4, c[2])
    elif tipo == 1:
        rombo_esc(t, x0 + w / 2, y0 + h / 2, 3, (h - 8) / 7, c[2])
        rombo_esc(t, x0 + w / 2, y0 + h / 2, 0, (h - 8) / 7, c[1])  # el centro, un cuadro (no una cruz)
    elif tipo == 2:
        for k in range(4):
            t.rect(x0 + 6 + k * (w - 12) / 4, y0 + 6, x0 + 6 + k * (w - 12) / 4 + (w - 12) / 8, y0 + h - 6, c[2])
    else:
        for k in range(5):
            s = (h - 6) / 5
            t.rect(x0 + 3 + k * s * w / h, y0 + 3 + k * s, x0 + 3 + (k + 1) * s * w / h, y0 + 3 + (k + 1) * s, c[2])
            t.rect(x0 + w - 3 - (k + 1) * s * w / h, y0 + 3 + k * s, x0 + w - 3 - k * s * w / h, y0 + 3 + (k + 1) * s, c[2])


# ---------------------------------------------------------------- las telas
def tawantinsuyu():
    """Cumbi: el paño con una hilera de tocapu arriba y abajo, cochinilla, qolle (amarillo), negro y
    algodón, y flecos alternados. Ningún tocapu de los que se leen como emblema del Inka."""
    roj, ama, neg, alg, ver = "#9a2a22", "#d4a238", "#2a2420", "#e6dabe", "#4c6a3a"
    t = Tela(neg)
    t.rect(0, 0, W, 22, roj)
    pal = [(neg, ama, roj), (neg, alg, neg), (neg, roj, ama), (neg, alg, roj)]  # pocos colores: una hilera de cuadros multicolor se lee como wiphala
    for i in range(4):
        tocapu(t, i * 64, 22, 64, 48, i, pal[i])
    t.rect(0, 70, W, 76, ama)
    t.campo(0, 76, W, 290)
    t.rect(0, 290, W, 296, ama)
    for i in range(4):
        tocapu(t, i * 64, 296, 64, 48, (i + 2) % 4, pal[(i + 1) % 4])
    t.rect(0, 344, W, 350, roj)
    t.flecos(350, [roj, ama, neg], paso=7, grueso=4, seed=11)
    return t


def mapuches():
    """Makuñ y trariwe: guardas laterales de ñimin (rombos escalonados encadenados) en negro, crudo
    y rojo, la franja de arriba negra con rombitos y flecos negros."""
    neg, cru, roj, azu = "#26221f", "#e4d9c4", "#8c2a22", "#2e3550"
    t = Tela(neg)
    t.rect(0, 0, W, 40, neg)
    for i in range(8):
        rombo(t, 16 + i * 32, 20, 9, 11, cru)
        rombo(t, 16 + i * 32, 20, 4, 5, roj)
    t.rect(0, 40, W, 46, roj)
    for x0 in (0, W - 40):
        t.rect(x0, 46, x0 + 40, 300, cru)
        for k in range(6):
            cy = 66 + k * 42
            rombo_esc(t, x0 + 20, cy, 3, 5.5, neg)
            rombo_esc(t, x0 + 20, cy, 0, 5.5, roj)  # el centro, un cuadro (no una cruz)
    t.campo(40, 46, W - 40, 300)
    t.rect(0, 300, W, 306, roj)
    t.rect(0, 306, W, 340, cru)
    for i in range(9):
        x = i * 32
        t.poly([(x, 340), (x + 16, 310), (x + 32, 340)], neg)
    t.rect(0, 340, W, 346, neg)
    t.flecos(346, [neg, neg, azu], paso=6, grueso=4, seed=12)
    return t


def guaranies():
    """Paño de algodón crudo con líneas rojas de urucum y negras de genipa [verificar: documentadas sobre todo como pintura del cuerpo] (las de la
    cerámica tupiguaraní), el zigzag de la cestería y el borde de abajo en dientes."""
    cru, roj, neg = "#e4dbc4", "#9a3a24", "#262220"
    t = Tela(cru)
    t.rect(0, 0, W, 10, roj)
    pts = []
    for i in range(17):
        pts.append((i * 16, 46 if i % 2 else 18))
    t.dc.line(pts, fill=hexc(neg), width=7)
    t.dc.line([(x, y + 10) for x, y in pts], fill=hexc(roj), width=4)
    t.rect(0, 62, W, 68, neg)
    t.campo(0, 68, W, 292)
    t.rect(0, 292, W, 298, neg)
    for k, y in enumerate((306, 322)):
        t.dc.line([(i * 8, y + 5 * ((i % 4) in (1, 2))) for i in range(33)], fill=hexc(roj if k else neg), width=4)
    t.rect(0, 334, W, 340, roj)
    t.dientes(340, 8)
    for i in range(8):
        x = i * 32
        t.poly([(x + 8, 340), (x + 24, 340), (x + 16, 368)], roj)
    return t


def etiopia():
    """Shamma de algodón blanco con el tibeb (la guarda tejida de colores) arriba y abajo: rombos y
    triángulos en rojo, azul oscuro y oro, y la zela (los flecos) blanca. Sin las cruces del tibeb."""
    bla, roj, azu, oro, ver = "#ece6d6", "#a8302a", "#2a3a6a", "#c99a38", "#3e5a3a"
    t = Tela(bla)
    t.rect(0, 0, W, 14, bla)
    t.rect(0, 14, W, 18, roj)
    for i in range(16):
        rombo(t, 8 + i * 16, 28, 7, 9, [roj, azu, oro, azu][i % 4])  # sin verde: verde, oro y rojo juntos son la tricolor de hoy
    t.rect(0, 38, W, 42, roj)
    t.rect(0, 42, W, 52, bla)
    t.campo(0, 52, W, 286)
    t.rect(0, 286, W, 296, bla)
    t.rect(0, 296, W, 300, azu)
    for i in range(16):
        x = i * 16
        t.poly([(x, 300), (x + 16, 300), (x + 8, 312)], roj)
        t.poly([(x, 330), (x + 16, 330), (x + 8, 318)], oro)
        rombo(t, x + 8, 315, 4, 4, azu)
    t.rect(0, 330, W, 334, azu)
    t.rect(0, 334, W, 344, bla)
    t.flecos(344, [bla, "#ddd5c2"], paso=5, grueso=3, largo=(0.85, 1.0), seed=13)
    return t


def palmares():
    """Paño de rafia (la tela de la África central que se tejía y se usaba de moneda; Martin 1986, Vansina [verificar]): paja natural
    con la trama a la vista, guardas de cuadros y zigzag en pardo oscuro y rojo de tukula, y un
    fleco largo de rafia. Sin el cosmograma ni los nkisi."""
    paj, par, toc, osc = "#c6ad74", "#4a3422", "#8a3a28", "#2e241a"
    t = Tela(paj)
    for y in range(0, H, 4):
        t.rect(0, y, W, y + 1, "#b89e66")
    t.rect(0, 0, W, 16, par)
    for i in range(8):
        x = i * 32
        t.rect(x + 4, 22, x + 28, 46, par)
        t.rect(x + 10, 28, x + 22, 40, paj)
        t.rect(x + 13, 31, x + 19, 37, toc)
    t.rect(0, 52, W, 58, toc)
    t.rect(0, 58, 22, 290, paj)
    t.rect(W - 22, 58, W, 290, paj)
    for x0 in (0, W - 22):
        for k in range(12):
            y = 62 + k * 19
            t.poly([(x0 + 3, y), (x0 + 19, y + 9), (x0 + 3, y + 18)], par if k % 2 else toc)
    t.campo(22, 58, W - 22, 290)
    t.rect(0, 290, W, 296, toc)
    pts = [(i * 16, 300 if i % 2 else 320) for i in range(17)]
    t.dc.line(pts, fill=hexc(par), width=8)
    t.rect(0, 324, W, 330, osc)
    t.flecos(330, [paj, "#b89e66", "#d4bd86"], paso=4, grueso=3, largo=(0.6, 1.0), seed=14)
    return t


def ayutthaya():
    """Pha de seda: el mudmee (ikat) en rombos de bordes corridos arriba y abajo, en rojo, añil y
    oro, hilos de oro a los lados y la punta abajo (el banderín largo). Sin loto, rueda ni naga."""
    roj, ani, oro, osc = "#8e2430", "#2c2f5a", "#c9a040", "#3a1a20"
    t = Tela(osc)
    t.rect(0, 0, W, 12, oro)
    t.rect(0, 12, W, 64, ani)
    for i in range(6):
        cx = 22 + i * 42
        rombo(t, cx, 38, 20, 22, roj)
        rombo(t, cx, 38, 12, 13, oro)
        rombo(t, cx, 38, 5, 6, ani)
    t.rect(0, 64, W, 70, oro)
    t.rect(0, 70, 12, 300, oro)
    t.rect(W - 12, 70, W, 300, oro)
    t.campo(12, 70, W - 12, 300)
    t.rect(0, 300, W, 306, oro)
    t.rect(0, 306, W, 340, ani)
    for i in range(6):
        cx = 22 + i * 42
        rombo(t, cx, 323, 18, 15, roj)
        rombo(t, cx, 323, 8, 7, oro)
    # el borde corrido del ikat: el teñido por reserva no da bordes limpios
    for y0 in (12, 306):
        caja = (0, y0, W, y0 + (52 if y0 == 12 else 34))
        t.c.paste(t.c.crop(caja).filter(ImageFilter.BoxBlur(1.2)), caja[:2])
    t.punta(306)
    t.dc.line([(0, 306), (W / 2, H - 1), (W, 306)], fill=hexc(oro), width=6)
    return t


def comun():
    """Los rivales de la IA y los pueblos sin tela propia: guarda lisa oscura y flecos."""
    osc, cla = "#3a322a", "#d8cdb4"
    t = Tela(osc)
    t.rect(0, 0, W, 36, osc)
    t.rect(0, 36, W, 42, cla)
    t.campo(0, 42, W, 304)
    t.rect(0, 304, W, 310, cla)
    t.rect(0, 310, W, 340, osc)
    t.flecos(340, [osc, cla], paso=7, grueso=4, seed=15)
    return t


TELAS = {"tawantinsuyu": tawantinsuyu, "mapuches": mapuches, "guaranies": guaranies, "etiopia": etiopia,
         "palmares": palmares, "ayutthaya": ayutthaya, "_comun": comun}


def main():
    os.makedirs(SALIDA, exist_ok=True)
    hechas = {}
    for k, f in TELAS.items():
        hechas[k] = f().guardar(k)
        print("tela", k)
    for a in sys.argv[1:]:
        if a.startswith("--muestra="):
            ruta = a.split("=", 1)[1]
            fondo = Image.new("RGB", (len(hechas) * (W + 20) + 20, H + 40), (120, 140, 110))
            for i, (k, im) in enumerate(hechas.items()):
                m = Image.open(os.path.join(SALIDA, "mascara_%s.png" % k)).convert("L")
                eq = Image.new("RGB", (W, H), (51, 108, 203) if i % 2 == 0 else (200, 30, 30))
                rgb = im.convert("RGB")
                tint = Image.composite(eq, rgb, m)
                fondo.paste(tint, (20 + i * (W + 20), 20), im.split()[3])
            fondo.save(ruta, quality=88)


if __name__ == "__main__":
    main()
