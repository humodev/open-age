#!/usr/bin/env python3
"""Emblemas de los pueblos para la pantalla de elección (proceso/74-seleccion-de-pueblo).

    python3 tools/emblemas.py                 los seis y el de «al azar»
    python3 tools/emblemas.py --hoja X.jpg    además, una hoja con todos para el README

Un estandarte que cuelga de una vara: tela del color del pueblo con el grano del papel pintado
(proceso/68), la faja tejida del pueblo (assets/ui/hud/<pueblo>/faja.png) en los bordes y, al
centro, una carga a dos tonos sacada del arte en gouache del propio juego (proceso/48 y 49): la
silueta del dibujo, con su luz en tres valores y un filete de tinta, como una pieza heráldica.
La palmera de Palmares no tiene arte propio: se dibuja en código.

Lee data/civs/<pueblo>.json → seleccion.emblema (motivo, arte, campo, carga, forma) y
data/interfaz.json → seleccion_pueblo.azar. Escribe assets/ui/emblemas/<pueblo>.png, al doble
(el juego lo dibuja a la mitad). Sin FLUX: todo sale del arte y las fajas que ya están.
"""
import argparse
import json
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

REPO = Path(__file__).resolve().parent.parent
OUT = REPO / "assets/ui/emblemas"
CIVS = ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]
W, H = 300, 400          # al doble: 150 × 200 en la interfaz
TELA_X0, TELA_X1 = 26, 274
TELA_Y0 = 24
CUERPO_Y1 = 322          # donde empieza la forma de abajo
FAJA_ESC = 1.0           # la faja ya está al doble


def hexa(h):
    h = h.lstrip("#")
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], dtype=np.float64) / 255.0


def ruido(h, w, escalas, rng):
    out = np.zeros((h, w))
    for s, peso in escalas:
        g = rng.random((max(1, h // s), max(1, w // s)))
        im = Image.fromarray((g * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
        out += (np.asarray(im, dtype=np.float64) / 255.0 - 0.5) * peso
    return out


def grano(rng):
    """Grano del papel pintado (media 1) recortado al tamaño del emblema."""
    p = REPO / "assets/ui/hud/superficie.webp"
    a = np.asarray(Image.open(p).convert("L"), dtype=np.float64)
    y0, x0 = rng.integers(0, a.shape[0] - H), rng.integers(0, a.shape[1] - W)
    g = a[y0:y0 + H, x0:x0 + W]
    return g / g.mean()


def forma(tipo):
    """Polígono de la tela (sin la vara)."""
    x0, x1, y0, y1 = TELA_X0, TELA_X1, TELA_Y0, CUERPO_Y1
    cx = (x0 + x1) / 2
    if tipo == "punta":
        return [(x0, y0), (x1, y0), (x1, y1), (cx, H - 14), (x0, y1)]
    if tipo == "cola":
        return [(x0, y0), (x1, y0), (x1, H - 14), (cx, y1 + 8), (x0, H - 14)]
    return [(x0, y0), (x1, y0), (x1, H - 30), (x0, H - 30)]


def mascara(poli, rng):
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).polygon(poli, fill=255)
    # borde de pincel: un poco irregular
    a = np.asarray(m.filter(ImageFilter.GaussianBlur(1.6)), dtype=np.float64) / 255.0
    a = np.clip((a - 0.5 + ruido(H, W, [(6, 0.25), (2, 0.12)], rng)) * 6 + 0.5, 0, 1)
    return a


def tira(civ):
    """La faja tejida del pueblo (fila 0 = afuera), como arreglo RGB 0..1."""
    p = REPO / f"assets/ui/hud/{civ}/faja.png"
    return np.asarray(Image.open(p).convert("RGB"), dtype=np.float64) / 255.0


def poner_faja(rgb, al, t, poli, tipo):
    """Faja arriba, a los lados y (si la tela es recta) abajo. La tira se repite."""
    c = t.shape[0]                         # grueso
    h_y = lambda n: np.tile(t, (1, n // t.shape[1] + 2, 1))
    # arriba (afuera = arriba)
    top = h_y(W)[:, :TELA_X1 - TELA_X0]
    rgb[TELA_Y0:TELA_Y0 + c, TELA_X0:TELA_X1] = top
    # lados: la tira traspuesta (afuera = el borde)
    y1 = CUERPO_Y1 if tipo != "cola" else H - 14
    if tipo == "recto":
        y1 = H - 30
    largo = y1 - TELA_Y0
    v = np.transpose(h_y(largo + c), (1, 0, 2))[:largo]
    rgb[TELA_Y0:y1, TELA_X0:TELA_X0 + c] = v
    rgb[TELA_Y0:y1, TELA_X1 - c:TELA_X1] = v[:, ::-1]
    if tipo == "recto":
        bot = h_y(W)[::-1, :TELA_X1 - TELA_X0]
        rgb[H - 30 - c:H - 30, TELA_X0:TELA_X1] = bot
    return c


def recortar_fondo(im):
    """Arte sin alfa (las unidades): se saca el fondo liso llenando desde las esquinas."""
    rgb = im.convert("RGB")
    w, h = rgb.size
    tmp = rgb.copy()
    for xy in [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1), (w // 2, 0)]:
        ImageDraw.floodfill(tmp, xy, (255, 0, 255), thresh=34)
    a = np.asarray(tmp, dtype=np.int32)
    fondo = (a[..., 0] == 255) & (a[..., 1] == 0) & (a[..., 2] == 255)
    al = Image.fromarray(np.where(fondo, 0, 255).astype(np.uint8)).filter(ImageFilter.MedianFilter(5))
    out = rgb.convert("RGBA")
    out.putalpha(al)
    return out


def arte(civ, clave):
    d = REPO / f"assets/ui/arte/{civ}/gouache"
    p = d / f"{clave}.webp"
    if not p.exists():
        p = d / f"{clave}_v2.webp"
    im = Image.open(p)
    if im.mode != "RGBA" or np.asarray(im)[..., 3].min() > 200:
        im = recortar_fondo(im)
    return im.convert("RGBA")


def palmera(lado=320):
    """Palmera estilizada (pindoba): tronco curvo con anillos y una copa de hojas pinnadas.
    Devuelve RGBA con la luz en el valor (más clara arriba), lista para pasar a dos tonos."""
    s = 4
    L = lado * s
    im = Image.new("RGBA", (L, L), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # tronco: de abajo al centro, curvo a la izquierda
    base = (L * 0.56, L * 0.97)
    copa = (L * 0.47, L * 0.36)
    pts = []
    for i in range(41):
        t = i / 40
        x = base[0] + (copa[0] - base[0]) * t + math.sin(t * math.pi) * L * 0.06
        y = base[1] + (copa[1] - base[1]) * t
        pts.append((x, y, (1 - t) * L * 0.035 + L * 0.018))
    izq = [(x - w, y) for x, y, w in pts]
    der = [(x + w, y) for x, y, w in reversed(pts)]
    d.polygon(izq + der, fill=(120, 100, 80, 255))
    for i in range(3, 40, 3):  # anillos del tronco
        x, y, w = pts[i]
        d.line([(x - w, y), (x + w, y + w * 0.3)], fill=(70, 55, 40, 255), width=int(s * 2.2))
    # copa: hojas con folíolos
    cx, cy = copa
    angs = [-168, -140, -112, -84, -58, -32, -8, 18, 196]
    for k, a in enumerate(angs):
        ar = math.radians(a)
        largo = L * (0.40 if k not in (3, 4) else 0.30)
        caida = 0.55 if abs(math.cos(ar)) > 0.5 else 0.25
        raq = []
        for i in range(31):
            t = i / 30
            x = cx + math.cos(ar) * largo * t
            y = cy + math.sin(ar) * largo * t + (t * t) * largo * caida
            raq.append((x, y))
        luz = 235 if math.sin(ar) < -0.3 else 190
        for i in range(2, 30):
            x0, y0 = raq[i - 1]
            x1, y1 = raq[i]
            dx, dy = x1 - x0, y1 - y0
            n = math.hypot(dx, dy) or 1
            nx, ny = -dy / n, dx / n
            fl = L * 0.085 * math.sin(math.pi * (i / 30) ** 0.8)
            for sg in (1, -1):
                tip = (x1 + nx * fl * sg + dx * 2.2, y1 + ny * fl * sg + dy * 2.2 + fl * 0.45)
                d.polygon([(x0, y0), (x1, y1), tip], fill=(luz, luz, luz - 25, 255))
        d.line(raq, fill=(150, 140, 110, 255), width=int(s * 3))
    # frutos (racimo) bajo la copa
    for (ox, oy) in [(-0.03, 0.035), (0.0, 0.05), (0.03, 0.033), (-0.012, 0.07), (0.018, 0.068)]:
        r = L * 0.018
        x, y = cx + ox * L, cy + oy * L
        d.ellipse([x - r, y - r, x + r, y + r], fill=(95, 70, 50, 255))
    return im.resize((lado, lado), Image.LANCZOS)


def sin_claro(im, tope):
    """Saca del arte lo muy claro y poco saturado (la arena o el suelo bajo un objeto)."""
    a = np.asarray(im, dtype=np.float64)
    y = a[..., :3].mean(axis=2) / 255.0
    sat = (a[..., :3].max(axis=2) - a[..., :3].min(axis=2)) / 255.0
    a[..., 3] = np.where((y > tope) & (sat < 0.25), 0, a[..., 3])
    out = Image.fromarray(a.astype(np.uint8), "RGBA")
    al = out.getchannel("A").filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(3))
    out.putalpha(al)
    return out


def carga(fuente, campo, color, caja, rng):
    """Silueta del arte en dos tonos del color de la carga, con su luz en tres valores y filete
    de tinta. Devuelve (rgb, alfa) del tamaño del emblema."""
    bb = fuente.getbbox()
    im = fuente.crop(bb)
    bw, bh = caja[2] - caja[0], caja[3] - caja[1]
    k = min(bw / im.width, bh / im.height)
    im = im.resize((max(1, int(im.width * k)), max(1, int(im.height * k))), Image.LANCZOS)
    lienzo = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    ox = caja[0] + (bw - im.width) // 2
    oy = caja[1] + (bh - im.height) // 2
    lienzo.paste(im, (ox, oy), im)
    a = np.asarray(lienzo, dtype=np.float64) / 255.0
    al = a[..., 3]
    al = np.where(al > 0.5, 1.0, 0.0)
    al = np.asarray(Image.fromarray((al * 255).astype(np.uint8)).filter(ImageFilter.MedianFilter(3)), dtype=np.float64) / 255.0
    y = a[..., :3] @ np.array([0.3, 0.55, 0.15])
    dentro = al > 0.5
    if dentro.any():
        lo, hi = np.percentile(y[dentro], 8), np.percentile(y[dentro], 92)
        y = np.clip((y - lo) / max(1e-3, hi - lo), 0, 1)
    nivel = np.where(y > 0.62, 1.0, np.where(y > 0.3, 0.72, 0.45))
    # la carga clara sobre campo oscuro se sombrea hacia el campo; la oscura, hacia más oscura
    claro = color.mean() > campo.mean()
    sombra = color * 0.55 + campo * 0.45 if claro else color * 0.6
    luz = color if claro else color * 0.75 + np.array([1, 1, 1]) * 0.25
    tono = sombra[None, None, :] * (1 - nivel[..., None]) + luz[None, None, :] * nivel[..., None]
    if not claro:
        tono = luz[None, None, :] * (1 - nivel[..., None]) + sombra[None, None, :] * nivel[..., None]
        tono = np.where(nivel[..., None] > 0.9, color[None, None, :], tono)
    # filete de tinta: el borde dilatado
    m = Image.fromarray((al * 255).astype(np.uint8))
    gordo = np.asarray(m.filter(ImageFilter.MaxFilter(7)), dtype=np.float64) / 255.0
    tinta = hexa("15100c") if claro or campo.mean() > 0.5 else hexa("e8dcc0")
    rgb = np.where(al[..., None] > 0.5, tono, tinta[None, None, :])
    alfa = np.asarray(Image.fromarray((gordo * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.7)), dtype=np.float64) / 255.0
    return rgb, alfa


def vara(img, rng):
    """La vara de madera con sus remates, y los cordones de los que cuelga la tela."""
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([6, 12, W - 6, 26], radius=6, fill=(84, 56, 34, 255), outline=(30, 20, 12, 255), width=2)
    d.line([(12, 16), (W - 12, 16)], fill=(140, 100, 62, 255), width=2)
    for x in (8, W - 8):
        d.ellipse([x - 9, 10, x + 9, 28], fill=(110, 76, 44, 255), outline=(30, 20, 12, 255), width=2)


def emblema(civ, cfg, rng, faja_civ=None, texto=None, tiras=None):
    campo = hexa(cfg["campo"])
    color = hexa(cfg["carga"])
    tipo = cfg.get("forma", "recto")
    poli = forma(tipo)
    al = mascara(poli, rng)
    g = grano(rng)
    # tela: color del campo con grano de papel, aguada y pliegues verticales suaves
    xs = np.linspace(0, 1, W)
    pliegue = 1 + 0.05 * np.cos(xs * math.pi * 5.0 + 0.6) + 0.025 * np.cos(xs * math.pi * 13.0)
    agua = 1 + ruido(H, W, [(90, 0.10), (24, 0.06)], rng)
    rgb = campo[None, None, :] * (1 + (g[..., None] - 1) * 0.55) * agua[..., None] * pliegue[None, :, None]
    # luz de arriba, sombra abajo
    ys = np.linspace(0, 1, H)[:, None, None]
    rgb = rgb * (1.06 - 0.16 * ys)
    c = poner_faja(rgb, al, tiras if tiras is not None else tira(faja_civ or civ), poli, tipo)
    # carga
    caja = (TELA_X0 + c + 14, TELA_Y0 + c + 16, TELA_X1 - c - 14, CUERPO_Y1 - 14)
    if texto is None:
        fuente = palmera() if not cfg.get("arte") else arte(civ, cfg["arte"])
        if cfg.get("quitar_claro_pct"):
            fuente = sin_claro(fuente, int(cfg["quitar_claro_pct"]) / 100.0)
        crgb, calfa = carga(fuente, campo, color, caja, rng)
        sombra = np.asarray(Image.fromarray((calfa * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(4)), dtype=np.float64) / 255.0
        sombra = np.roll(np.roll(sombra, 4, 0), 3, 1)
        rgb = rgb * (1 - 0.35 * sombra[..., None])
        crgb = crgb * (1 + (g[..., None] - 1) * 0.45)
        rgb = rgb * (1 - calfa[..., None]) + crgb * calfa[..., None]
    else:
        texto(rgb, caja, color, g)
    # borde de la tela con tinta
    borde = np.asarray(Image.fromarray((al * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5)), dtype=np.float64) / 255.0
    rgb = np.clip(rgb, 0, 1)
    out = np.zeros((H, W, 4))
    tinta = hexa("120d09")
    out[..., :3] = rgb * al[..., None] + tinta * (1 - al[..., None])
    out[..., 3] = np.maximum(al, borde * 0.9)
    img = Image.fromarray((out * 255).astype(np.uint8), "RGBA")
    # sombra de la tela sobre lo de atrás
    sh = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sm = Image.fromarray((np.clip(borde, 0, 1) * 150).astype(np.uint8)).filter(ImageFilter.GaussianBlur(6))
    sh.putalpha(sm)
    sh = Image.fromarray(np.roll(np.roll(np.asarray(sh), 6, 0), 4, 1))
    fin = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    fin.alpha_composite(sh)
    fin.alpha_composite(img)
    vara(fin, rng)
    if tipo == "recto":  # flecos
        d = ImageDraw.Draw(fin)
        for x in range(TELA_X0 + 6, TELA_X1 - 4, 9):
            d.line([(x, H - 31), (x + 1, H - 12 - (x * 7) % 5)], fill=tuple(int(v * 255) for v in campo * 0.8) + (255,), width=3)
            d.line([(x + 1, H - 30), (x + 2, H - 14 - (x * 7) % 5)], fill=tuple(int(v * 255) for v in np.minimum(campo * 1.25, 1)) + (255,), width=1)
    return fin


def azar(cfg_az, civs_cfg, rng):
    """«Al azar»: tela de la faja común con una franja de los seis campos y un signo «?»."""
    fnt = ImageFont.truetype(str(REPO / "assets/fonts/FiraSans-Bold.ttf"), 190)

    def texto(rgb, caja, color, g):
        # franja con los seis campos, como hilos de una faja
        n = len(civs_cfg)
        x0, x1 = caja[0], caja[2]
        y0 = caja[3] - 34
        for i, cc in enumerate(civs_cfg):
            a = x0 + (x1 - x0) * i // n
            b = x0 + (x1 - x0) * (i + 1) // n
            rgb[y0:y0 + 22, a:b] = hexa(cc["campo"]) * (1 + (g[y0:y0 + 22, a:b, None] - 1) * 0.5)
            rgb[y0 + 22:y0 + 26, a:b] = hexa("15100c")
            rgb[y0 - 4:y0, a:b] = hexa("15100c")
        im = Image.new("L", (W, H), 0)
        d = ImageDraw.Draw(im)
        cx = (caja[0] + caja[2]) / 2
        d.text((cx, (caja[1] + y0) / 2), "?", font=fnt, anchor="mm", fill=255)
        a = np.asarray(im, dtype=np.float64) / 255.0
        fil = np.asarray(im.filter(ImageFilter.MaxFilter(9)), dtype=np.float64) / 255.0
        rgb[:] = rgb * (1 - fil[..., None]) + hexa("15100c") * fil[..., None]
        col = color * (1 + (g[..., None] - 1) * 0.45)
        rgb[:] = rgb * (1 - a[..., None]) + col * a[..., None]

    return emblema("azar", cfg_az, rng, faja_civ=cfg_az.get("faja", "neutro"), texto=texto)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--hoja")
    a = ap.parse_args()
    rng = np.random.default_rng(74)
    OUT.mkdir(parents=True, exist_ok=True)
    cfgs = []
    hechos = []
    for civ in CIVS:
        d = json.loads((REPO / f"data/civs/{civ}.json").read_text())
        cfg = d["seleccion"]["emblema"]
        cfgs.append(cfg)
        im = emblema(civ, cfg, rng)
        im.save(OUT / f"{civ}.png", optimize=True)
        hechos.append((civ, im))
        print(f"{civ}: {cfg['motivo']}")
    ui = json.loads((REPO / "data/interfaz.json").read_text())
    az = ui["seleccion_pueblo"]["azar"]
    im = azar(az, cfgs, rng)
    im.save(OUT / "azar.png", optimize=True)
    hechos.append(("azar", im))
    if a.hoja:
        fondo = Image.open(REPO / "assets/ui/hud/superficie.webp").convert("RGB").resize((W * len(hechos) + 20, H + 20))
        for i, (_, im) in enumerate(hechos):
            fondo.paste(im, (10 + i * W, 10), im)
        fondo.save(a.hoja, quality=88)


if __name__ == "__main__":
    main()
