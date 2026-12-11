"""Cuarta tanda de edificios hechos a mano en Blender (proceso/118-siluetas): la gramática de siluetas
de docs/diseno/33 §3.2 para los centros, cuarteles y campos de tiro que la señal de papel sola no
arregla, y los modelos nuevos que suma la etapa 2 (campos de tiro, talleres y un establo).

    blender -b --factory-startup -P tools/murallas/arquitectura_4.py -- [--modelo=a,b] [--vista=dir]

Mismas piezas que tools/murallas/arquitectura*.py (piedra biselada, revoque gastado, paja gruesa con
el borde deshilachado, oclusión horneada, superficies con nombre que el juego pinta con la capa de
material real). Cada modelo es solo **el cuerpo** del edificio; el patio, el suelo y la utilería los
pone su recinto (data/arte_recintos.json) y la señal de papel, el kit (tools/murallas/senales.py).
Sin estandartes propios: el mástil del centro es la señal común.

Cuatro claves por papel (§3.2):
  centro   una masa central alta con dos anexos bajos y simétricos; la plaza adelante (nunca un anillo)
  cuartel  una nave larga (2:1) con techo a dos aguas; el patio adelante (nunca una casa grande)
  tiro     un cobertizo bajo de un agua en un lado; el patio abierto adelante (nunca cerrado)
  taller   un armazón abierto de postes y vigas, medio techado (nunca techo lleno)
  establo  un cobertizo bajo con el cerco (nunca un volumen alto)

Ejes: x a lo largo, el frente mira a -y, z arriba; suelo en z = 0. Lado mayor ≈ 1.
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_murallas as K  # noqa: E402
import arquitectura as A  # noqa: E402
import arquitectura_2 as A2  # noqa: E402

from mathutils import Vector  # noqa: E402

PIRCA = A2.PIRCA
PARDA = A2.PARDA
# Bahareque / pau-a-pique: barro sobre un entramado; el revoque de barro casi entero.
BARRO = {"aparejo": "ladrillo", "piedra_cm": [3.0, 6.0], "junta_cm": 0.4, "bisel_cm": 0.3, "abombado_cm": 0.15, "rustico": 0.5, "revoque_pct": 93}
# Ladrillo revocado y encalado (Ayutthaya).
ENCALADO = {"aparejo": "ladrillo", "piedra_cm": [2.5, 5.0], "junta_cm": 0.3, "bisel_cm": 0.25, "abombado_cm": 0.15, "rustico": 0.2, "revoque_pct": 88}


# ------------------------------------------------------------------ Ayudas

def poste(P, rng, x, y, z0, z1, r=0.011, sup="madera"):
    K.cilindro(P, (x, y), r, r * 0.9, z0, z1, 7, sup, K.tono(rng, 0.82, 0.1), tapa=True, anillos=2, ruido=0.05, rng=rng)


def viga(P, rng, a, b, r=0.008, sup="madera"):
    from senales import palo  # noqa: E402  (mismo palo que las señales)
    palo(P, a, b, r, r * 0.95, sup, K.tono(rng, 0.78, 0.08), lados=6)


def techo_un_agua(P, rng, x0, x1, y0, y1, z0, z1, grosor=0.03, sup="paja", sale=0.03):
    """Techo de un agua: alto (z1) atrás en y1, bajo (z0) adelante en y0; con grosor, alero
    deshilachado y cara de abajo oscura."""
    t = K.tono(rng, 0.95, 0.04)
    nx = max(4, int((x1 - x0) / 0.05))
    xa0, xa1 = x0 - sale, x1 + sale
    ya0 = y0 - sale

    def Q(x, f, d):
        y = ya0 + (y1 - ya0) * f
        z = z0 - sale * (z1 - z0) / max(y1 - y0, 0.01) + (z1 - z0 + sale * (z1 - z0) / max(y1 - y0, 0.01)) * f + d
        if f <= 0.001:
            z += 0.006 * math.sin(x * 61.0)
        return Vector((x, y, z))
    for i in range(nx):
        xa = xa0 + (xa1 - xa0) * i / nx
        xb = xa0 + (xa1 - xa0) * (i + 1) / nx
        for (fa, fb, sh) in ((0.0, 0.5, 0.9), (0.5, 1.0, 1.0)):
            f = P.cara([P.v(Q(xa, fa, grosor)), P.v(Q(xb, fa, grosor)), P.v(Q(xb, fb, grosor)), P.v(Q(xa, fb, grosor))], sup, (t[0] * sh, t[1] * sh, t[2] * sh), True)
            if f is not None:
                f.normal_update()
                if f.normal.z < 0:
                    f.normal_flip()
        f = P.cara([P.v(Q(xa, 0.0, grosor)), P.v(Q(xb, 0.0, grosor)), P.v(Q(xb, 0.0, 0.0)), P.v(Q(xa, 0.0, 0.0))], sup, (t[0] * 0.6, t[1] * 0.6, t[2] * 0.55), True)
        if f is not None:
            f.normal_update()
            if f.normal.y > 0:
                f.normal_flip()
        f = P.cara([P.v(Q(xa, 0.0, 0.0)), P.v(Q(xb, 0.0, 0.0)), P.v(Q(xb, 1.0, 0.0)), P.v(Q(xa, 1.0, 0.0))], sup, (0.35, 0.33, 0.3), False)
        if f is not None:
            f.normal_update()
            if f.normal.z > 0:
                f.normal_flip()
    for xx, sx in ((xa0, -1), (xa1, 1)):
        f = P.cara([P.v(Q(xx, 0.0, grosor)), P.v(Q(xx, 1.0, grosor)), P.v(Q(xx, 1.0, 0.0)), P.v(Q(xx, 0.0, 0.0))], sup, (t[0] * 0.6, t[1] * 0.6, t[2] * 0.55), True)
        if f is not None:
            f.normal_update()
            if f.normal.x * sx < 0:
                f.normal_flip()
    # Varas que atan la paja.
    for k in range(1, 4):
        fz = k / 4
        a, b = Q(xa0, fz, grosor + 0.003), Q(xa1, fz, grosor + 0.003)
        K.caja(P, ((a.x + b.x) / 2, a.y, a.z), (xa1 - xa0, 0.008, 0.008), "cuerda", (0.7, 0.7, 0.7), bisel=0.002)


def hastiales(P, rec, rng, ancho, fondo, alto, zc, cx=0.0, cy=0.0, semilla=0):
    """Hastiales (los triángulos de los costados) del mismo muro (techo con la cumbrera en x)."""
    for s in (-1, 1):
        m = A.mapa_cara((cx + s * ancho / 2, cy - s * fondo / 2, 0), (0, s, 0), (s, 0, 0))
        k = (zc - alto) / (fondo / 2)
        extra = [(-k, 1, alto), (k, 1, alto + k * fondo)]
        A.pared(P, rec, rng, m, 0.0, fondo, alto - 0.002, zc, extra=extra, semilla=semilla + s, sup="ladrillo" if rec.get("aparejo") == "ladrillo" else "piedra")


def puerta_oscura(P, x, y, ancho, alto, trapecio=False):
    per = ([(-ancho / 2, 0.0), (ancho / 2, 0.0), (ancho * 0.34, alto), (-ancho * 0.34, alto)] if trapecio
           else [(-ancho / 2, 0.0), (ancho / 2, 0.0), (ancho / 2, alto), (-ancho / 2, alto)])
    n0 = len(P.bm.verts)
    K.prisma(P, per, -0.006, 0.003, "oscuro", (1, 1, 1), bisel=0.0)
    A2.mover(P, n0, x, y, 0.0)


def nave(P, rng, rec, ancho, fondo, alto, pend, puertas=(), trapecio=False, techo="paja", sale=0.04, cx=0.0, cy=0.0, ancho_puerta=0.07, alto_puerta=0.13, grosor=0.034, semilla=0, ventanas=()):
    """Nave larga de muros (rec) con la cumbrera a lo largo de x, puertas al frente (-y) y hastiales.
    Devuelve el alto de la cumbrera."""
    vf = [(cx * 0 + ancho / 2 + u - ancho_puerta / 2, ancho / 2 + u + ancho_puerta / 2, -0.005, alto_puerta, 0.0) for u in puertas] if not trapecio else []
    vf += [(ancho / 2 + u - 0.022, ancho / 2 + u + 0.022, alto * 0.45, alto * 0.75, 0.0) for u in ventanas]
    sup_muro = "ladrillo" if rec.get("aparejo") == "ladrillo" else "piedra"
    A2.caja_muros(P, rec, rng, cx, cy, ancho, fondo, -0.01, alto, vanos_frente=vf, sup=sup_muro, semilla=semilla, tapa=False, jambas="tablas" if rec.get("revoque_pct", 0) else "piedra")
    if trapecio:
        for u in puertas:
            puerta_oscura(P, cx + u, cy - fondo / 2, ancho_puerta, alto_puerta, trapecio=True)
            K.caja(P, (cx + u, cy - fondo / 2 - 0.004, alto_puerta + 0.008), (ancho_puerta * 1.15, 0.02, 0.016), "piedra", K.tono(rng, 0.95, 0.04), bisel=0.004, rng=rng, tosco=0.001, suave=True)
    zc = alto + (fondo / 2) * math.tan(pend)
    hastiales(P, rec, rng, ancho, fondo, alto, zc, cx, cy, semilla=semilla + 7)
    n0 = len(P.bm.verts)
    if techo == "teja":
        A.tejado(P, ancho, fondo, alto - 0.004, pend, sale, rng, sobre_hastial=0.03)
    else:
        A2.paja_dos_aguas(P, ancho, fondo, alto - 0.004, pend, sale, rng, grosor=grosor, sup="paja")
    A2.mover(P, n0, cx, cy, 0.0)
    return zc


def ramada(P, rng, ancho, fondo, alto, pend, cx=0.0, cy=0.0, sale=0.04, grosor=0.03, muro_fondo=None, sup_poste="madera"):
    """Galpón abierto: postes y techo de paja a dos aguas (cumbrera en x); muro_fondo (rec) cierra
    solo el fondo."""
    nx = max(2, int(round(ancho / 0.2)))
    for i in range(nx + 1):
        x = cx - ancho / 2 + ancho * i / nx
        for y in (cy - fondo / 2, cy + fondo / 2):
            poste(P, rng, x, y, 0.0, alto + 0.01, sup=sup_poste)
    for y in (cy - fondo / 2, cy + fondo / 2):
        K.caja(P, (cx, y, alto), (ancho + 0.03, 0.016, 0.016), "madera", K.tono(rng, 0.75, 0.06), bisel=0.003)
    if muro_fondo is not None:
        m = A.mapa_cara((cx + ancho / 2, cy + fondo / 2, 0), (-1, 0, 0), (0, 1, 0))
        A.pared(P, muro_fondo, rng, m, 0.0, ancho, -0.01, alto * 0.8, sup="ladrillo" if muro_fondo.get("aparejo") == "ladrillo" else "piedra", semilla=3)
    n0 = len(P.bm.verts)
    zc = A2.paja_dos_aguas(P, ancho, fondo, alto - 0.004, pend, sale, rng, grosor=grosor)
    A2.mover(P, n0, cx, cy, 0.0)
    return zc


def cobertizo(P, rng, ancho, fondo, z_frente, z_fondo, cx=0.0, cy=0.0, muro=None, costados=True, sup_techo="paja", sup_poste="madera", grosor=0.03):
    """Cobertizo de un agua (bajo adelante, alto atrás) sobre postes al frente y un muro de fondo
    (rec o None: postes también atrás). Abierto al frente."""
    y0, y1 = cy - fondo / 2, cy + fondo / 2
    nx = max(2, int(round(ancho / 0.18)))
    for i in range(nx + 1):
        x = cx - ancho / 2 + ancho * i / nx
        poste(P, rng, x, y0, 0.0, z_frente, sup=sup_poste)
        if muro is None:
            poste(P, rng, x, y1, 0.0, z_fondo, sup=sup_poste)
    K.caja(P, (cx, y0, z_frente - 0.006), (ancho + 0.03, 0.016, 0.016), "madera", K.tono(rng, 0.75, 0.06), bisel=0.003)
    if muro is not None:
        sup = "ladrillo" if muro.get("aparejo") == "ladrillo" else "piedra"
        m = A.mapa_cara((cx + ancho / 2, y1, 0), (-1, 0, 0), (0, 1, 0))
        A.pared(P, muro, rng, m, 0.0, ancho, -0.01, z_fondo - 0.004, sup=sup, semilla=11)
        if costados:
            for s in (-1, 1):
                m = A.mapa_cara((cx + s * ancho / 2, y1 if s > 0 else y0 + fondo * 0.45, 0), (0, -s, 0), (s, 0, 0))
                L = fondo * 0.55
                k = (z_fondo - z_frente) / fondo
                A.pared(P, muro, rng, m, 0.0, L, -0.01, min(z_frente + (fondo * 0.45) * k, z_fondo) - 0.006, sup=sup, semilla=13 + s)
    techo_un_agua(P, rng, cx - ancho / 2, cx + ancho / 2, y0, y1, z_frente, z_fondo, grosor=grosor, sup=sup_techo)


def tronco_acostado(P, rng, x, y, z, largo, r, giro):
    A2.tronco(P, x, y, z, largo, r, giro, rng)


# ------------------------------------------------------------------ Centros (4×4)

def etiopia_centro():
    """La corte de Gondar como **sala central**: ancha y baja, no torre. Una nave de piedra parda
    de dos pisos, larga (≈ 2,2:1), con el cuerpo de la entrada adelantado y una cúpula encalada
    baja y ancha encima, balcón de madera de las audiencias con toldo del equipo, y dos tukul bajos
    y simétricos a los costados. Techo plano con pretil liso: sin almenas ni torres (no es una
    fortaleza; el castillo de Fasil es la maravilla)."""
    P = K.Pieza("modelo")
    rng = random.Random(11801)
    ancho, fondo = 0.8, 0.34
    cy = 0.08
    H1, H2 = 0.15, 0.29
    z0 = 0.026
    # Zócalo.
    K.caja(P, (0.0, cy - 0.02, 0.012), (ancho + 0.08, fondo + 0.12, 0.03), "piedra", K.tono(rng, 0.85, 0.04), bisel=0.006, rng=rng, tosco=0.001)
    vf = []
    for u in (0.06, 0.16, 0.26, 0.54, 0.64, 0.74):
        vf.append((u - 0.022, u + 0.022, H1 + 0.04, H1 + 0.095, 0.022))
        vf.append((u - 0.022, u + 0.022, z0 + 0.04, z0 + 0.09, 0.022))
    A2.caja_muros(P, PARDA, rng, 0.0, cy, ancho, fondo, z0 - 0.01, H2, vanos_frente=vf,
                  vanos_costado=[(0.12, 0.16, H1 + 0.04, H1 + 0.095, 0.02), (0.2, 0.24, H1 + 0.04, H1 + 0.095, 0.02)],
                  vanos_fondo=[(0.2, 0.24, H1 + 0.04, H1 + 0.095, 0.02), (0.56, 0.6, H1 + 0.04, H1 + 0.095, 0.02)], semilla=5)
    # Impostas claras.
    for (z, h) in ((H1, 0.01), (H2, 0.016)):
        for (x, y, sx, sy) in ((0, cy - fondo / 2 - 0.004, ancho + 0.012, 0.012), (0, cy + fondo / 2 + 0.004, ancho + 0.012, 0.012),
                               (-ancho / 2 - 0.004, cy, 0.012, fondo + 0.012), (ancho / 2 + 0.004, cy, 0.012, fondo + 0.012)):
            K.caja(P, (x, y, z), (sx, sy, h), "piedra", K.tono(rng, 1.15, 0.03), bisel=0.003)
    # Pretil liso.
    for (x, y, sx, sy) in ((0, cy - fondo / 2, ancho, 0.014), (0, cy + fondo / 2, ancho, 0.014), (-ancho / 2, cy, 0.014, fondo), (ancho / 2, cy, 0.014, fondo)):
        K.caja(P, (x, y, H2 + 0.018), (sx, sy, 0.02), "piedra", K.tono(rng, 1.05, 0.04), bisel=0.003)
    # El cuerpo de la entrada, adelantado y un poco más alto, con la puerta y la cúpula baja.
    ew, ef = 0.24, 0.12
    ey = cy - fondo / 2 - ef / 2 + 0.01
    HE = H2 + 0.04
    A2.caja_muros(P, PARDA, rng, 0.0, ey, ew, ef, z0 - 0.01, HE, vanos_frente=[(0.085, 0.155, z0, z0 + 0.11, 0.035)],
                  vanos_costado=[(0.04, 0.08, H1 + 0.04, H1 + 0.095, 0.02)], semilla=9)
    mf = A.mapa_cara((-ew / 2, ey - ef / 2, 0), (1, 0, 0), (0, -1, 0))
    A.puerta_tablas(P, mf, 0.085, 0.155, z0, z0 + 0.11, rng, fondo=0.02, arco=0.035)
    for (x, y, sx, sy) in ((0, ey - ef / 2, ew, 0.014), (-ew / 2, ey, 0.014, ef), (ew / 2, ey, 0.014, ef)):
        K.caja(P, (x, y, HE + 0.016), (sx, sy, 0.018), "piedra", K.tono(rng, 1.05, 0.04), bisel=0.003)
    K.caja(P, (0, ey, HE), (ew - 0.01, ef - 0.01, 0.01), "tierra", (0.85, 0.85, 0.85), bisel=0.0)
    K.cilindro(P, (0.0, cy), 0.13, 0.13, H2, H2 + 0.035, 22, "revoque", K.tono(rng, 0.95, 0.03), tapa=True)
    A2.cupula(P, 0.0, cy, 0.125, H2 + 0.034, "revoque", K.tono(rng, 0.97, 0.03), alto=0.62, lados=22)
    # Balcón de madera sobre la entrada, con el toldo del equipo.
    yb = ey - ef / 2 - 0.03
    K.caja(P, (0.0, yb, H1 + 0.006), (0.2, 0.06, 0.012), "tablas", K.tono(rng, 0.85, 0.05), bisel=0.002)
    for x in (-0.09, 0.09):
        K.cilindro(P, (x, yb - 0.025), 0.005, 0.005, z0, H1, 6, "tablas", K.tono(rng, 0.8, 0.05), tapa=True)
    K.caja(P, (0.0, yb - 0.028, H1 + 0.04), (0.2, 0.006, 0.006), "tablas", K.tono(rng, 0.8, 0.05), bisel=0.0)
    A.toldo(P, 0.0, yb - 0.03, H1 + 0.09, 0.21, 0.045, rng)
    # Dos tukul bajos y simétricos, adelante a los costados (enmarcan la plaza).
    from arquitectura_3 import tukul
    for sx in (-1, 1):
        tukul(P, rng, sx * 0.4, -0.2, 0.085, 0.1, 0.13)
    return P


def palmares_centro():
    """La casa del rei: una sala grande de pau-a-pique sobre una plataforma de tierra, con el techo
    de palma alto a cuatro aguas y un alpendre (galería) de postes al frente; dos casas bajas y
    simétricas a los costados. Sin estacada alrededor (se leía como fortaleza)."""
    P = K.Pieza("modelo")
    rng = random.Random(11802)
    # Plataforma de tierra apisonada con un escalón.
    K.caja(P, (0.0, 0.08, 0.015), (0.66, 0.42, 0.03), "tierra", K.tono(rng, 0.9, 0.04), bisel=0.01, rng=rng, tosco=0.002)
    K.caja(P, (0.0, -0.15, 0.008), (0.2, 0.05, 0.016), "tierra", K.tono(rng, 0.85, 0.04), bisel=0.006)
    ancho, fondo, alto = 0.56, 0.3, 0.2
    cy = 0.1
    n0 = len(P.bm.verts)
    A2.caja_muros(P, BARRO, rng, 0.0, cy, ancho, fondo, 0.02, alto, vanos_frente=[(0.24, 0.32, 0.02, 0.16, 0.0), (0.08, 0.12, 0.08, 0.14, 0.0), (0.44, 0.48, 0.08, 0.14, 0.0)],
                  sup="ladrillo", semilla=4, tapa=False, jambas="tablas")
    # Esquineros y soleras de madera del entramado, a la vista.
    for (x, y) in ((-ancho / 2, cy - fondo / 2), (ancho / 2, cy - fondo / 2), (-ancho / 2, cy + fondo / 2), (ancho / 2, cy + fondo / 2)):
        poste(P, rng, x, y, 0.02, alto, r=0.012)
    # Techo de palma a cuatro aguas, alto y grueso, que cubre también el alpendre.
    n1 = len(P.bm.verts)
    A.paja(P, ancho + 0.06, fondo + 0.16, alto - 0.004, math.radians(50), 0.04, rng, grosor=0.05)
    A2.mover(P, n1, 0.0, cy - 0.06, 0.0)
    # Alpendre: postes al frente.
    for x in (-0.25, -0.12, 0.12, 0.25):
        poste(P, rng, x, cy - fondo / 2 - 0.1, 0.02, alto, r=0.01)
    K.caja(P, (0.0, cy - fondo / 2 - 0.1, alto - 0.008), (ancho, 0.014, 0.014), "madera", K.tono(rng, 0.75, 0.06), bisel=0.003)
    # Bancos de troncos bajo el alpendre.
    for x in (-0.18, 0.18):
        tronco_acostado(P, rng, x, cy - fondo / 2 - 0.05, 0.02, 0.12, 0.012, 0.0)
    # Dos casas bajas y simétricas.
    for sx in (-1, 1):
        n2 = len(P.bm.verts)
        A2.caja_muros(P, BARRO, rng, 0.0, 0.0, 0.16, 0.14, -0.005, 0.1, vanos_frente=[(0.055, 0.105, -0.005, 0.08, 0.0)], sup="ladrillo", semilla=20 + sx, tapa=False, jambas="tablas")
        A2.paja_dos_aguas(P, 0.16, 0.14, 0.096, math.radians(48), 0.03, rng, grosor=0.03)
        A2.mover(P, n2, sx * 0.4, -0.12, 0.0, giro=sx * 0.12)
    return P


def ayutthaya_centro():
    """El wang como **sala de audiencias**: un zócalo encalado alto con escalinata, la sala de
    madera de teca con galería de columnas encaladas y el techo empinado de teja en dos tramos (sin
    chofa ni remates de templo); dos salas bajas y simétricas a los costados. Sin el muro
    encalado alrededor (se leía como fortaleza)."""
    P = K.Pieza("modelo")
    rng = random.Random(11803)
    # Zócalo alto encalado con molduras.
    ancho, fondo = 0.58, 0.32
    cy = 0.06
    zp = 0.07
    A2.caja_muros(P, ENCALADO, rng, 0.0, cy, ancho + 0.06, fondo + 0.08, -0.01, zp, sup="ladrillo", semilla=3, tapa=True, tapa_sup="tablas")
    for z in (0.012, zp - 0.004):
        K.caja(P, (0.0, cy, z), (ancho + 0.075, fondo + 0.095, 0.012), "revoque", K.tono(rng, 1.0, 0.02), bisel=0.003)
    # Escalinata al frente.
    for i in range(5):
        K.caja(P, (0.0, cy - fondo / 2 - 0.05 - (4 - i) * 0.016, zp * (i + 1) / 5 - 0.006), (0.14, 0.022, 0.014), "revoque", K.tono(rng, 0.97, 0.02), bisel=0.002)
    # La sala: paredes de tablas de teca entre pilares, con las puertas.
    alto = 0.16
    A2.caja_muros(P, {"aparejo": "ladrillo", "piedra_cm": [2.0, 4.0], "junta_cm": 0.3, "bisel_cm": 0.2, "abombado_cm": 0.1, "rustico": 0.1, "revoque_pct": 100},
                  rng, 0.0, cy, ancho - 0.06, fondo - 0.06, zp, zp + alto,
                  vanos_frente=[(0.2, 0.26, zp, zp + 0.12, 0.0), (0.26, 0.32, zp, zp + 0.12, 0.0)], sup="ladrillo", semilla=8, tapa=False, jambas="tablas")
    # Galería de columnas encaladas alrededor.
    for i in range(7):
        x = -ancho / 2 + ancho * i / 6
        for y in (cy - fondo / 2, cy + fondo / 2):
            K.cilindro(P, (x, y), 0.011, 0.01, zp, zp + alto, 8, "revoque", K.tono(rng, 0.98, 0.02), tapa=True)
    # Techo en dos tramos (el de arriba más empinado), de teja oscura, con el alero de abajo.
    n0 = len(P.bm.verts)
    A.tejado(P, ancho + 0.02, fondo + 0.02, zp + alto - 0.004, math.radians(40), 0.045, rng, sobre_hastial=0.02)
    A2.mover(P, n0, 0.0, cy, 0.0)
    zt = zp + alto + (fondo / 2 + 0.01) * math.tan(math.radians(40)) * 0.55
    n1 = len(P.bm.verts)
    A.tejado(P, ancho * 0.7, fondo * 0.62, zt, math.radians(55), 0.03, rng, sobre_hastial=0.02)
    A2.mover(P, n1, 0.0, cy, 0.0)
    zc = zt + (fondo * 0.31) * math.tan(math.radians(55))
    # Hastial de tablas del tramo de arriba (frontón liso, sin remates).
    for s in (-1, 1):
        x = s * ancho * 0.35
        vs = [P.v((x, cy - fondo * 0.31, zt)), P.v((x, cy + fondo * 0.31, zt)), P.v((x, cy, zc))]
        P.cara(vs, "tablas", K.tono(rng, 0.8, 0.05), False)
        P.cara(vs[::-1], "tablas", K.tono(rng, 0.8, 0.05), False)
    A.toldo(P, 0.0, cy - fondo / 2 - 0.004, zp + 0.14, 0.16, 0.04, rng)
    # Dos salas bajas (sala) a los costados.
    for sx in (-1, 1):
        n2 = len(P.bm.verts)
        for (x, y) in ((-0.07, -0.05), (0.07, -0.05), (-0.07, 0.05), (0.07, 0.05)):
            K.cilindro(P, (x, y), 0.008, 0.008, 0.0, 0.08, 6, "revoque", K.tono(rng, 0.98, 0.02), tapa=True)
        K.caja(P, (0, 0, 0.01), (0.17, 0.13, 0.02), "revoque", K.tono(rng, 0.95, 0.03), bisel=0.003)
        A.tejado(P, 0.15, 0.11, 0.076, math.radians(42), 0.03, rng, sobre_hastial=0.015)
        A2.mover(P, n2, sx * 0.42, -0.14, 0.0)
    return P


def mapuches_lof():
    """El lof (3×3) con la gramática del centro: la ruka grande del lonko al medio y atrás, dos
    rukas chicas, bajas y simétricas a los costados, y la plaza delantera (el fogón y el mástil
    son la señal común)."""
    P = K.Pieza("modelo")
    rng = random.Random(11804)
    n0 = len(P.bm.verts)
    A2.ruka(P, rng, 0.33, 0.21, 0.4)
    A2.mover(P, n0, 0.0, 0.12, 0.0)
    for sx in (-1, 1):
        n1 = len(P.bm.verts)
        A2.ruka(P, rng, 0.13, 0.1, 0.17)
        A2.mover(P, n1, sx * 0.38, -0.12, 0.0, giro=-sx * 0.35)
    # Leña y troncos para sentarse en la plaza.
    for (x, y, g) in ((-0.12, -0.3, 0.2), (0.14, -0.32, -0.3)):
        tronco_acostado(P, rng, x, y, 0.0, 0.14, 0.012, g)
    return P


# ------------------------------------------------------------------ Cuarteles (3×3)

def tawantinsuyu_cuartel():
    """La kallanka como cuartel: el galpón largo de pirca (2,4:1) con cuatro puertas trapezoidales
    y el techo de ichu alto a dos aguas; el patio adelante lo pone el recinto."""
    P = K.Pieza("modelo")
    rng = random.Random(11805)
    nave(P, rng, PIRCA, 0.94, 0.38, 0.2, math.radians(54), puertas=(-0.33, -0.11, 0.11, 0.33), trapecio=True,
         ancho_puerta=0.056, alto_puerta=0.12, grosor=0.036, semilla=5)
    return P


def mapuches_cuartel():
    """La ruka larga de la junta de guerra: muros bajos de varas y barro, techo de paja alto a dos
    aguas que baja casi al suelo, la puerta al medio con su alero, y una ramada abierta al costado."""
    P = K.Pieza("modelo")
    rng = random.Random(11806)
    nave(P, rng, BARRO, 0.82, 0.36, 0.1, math.radians(58), puertas=(0.0,), ancho_puerta=0.08, alto_puerta=0.09, sale=0.06, grosor=0.045, semilla=6)
    for s in (-1, 1):
        poste(P, rng, s * 0.05, -0.18 - 0.05, 0.0, 0.11)
    K.caja(P, (0, -0.2, 0.11), (0.14, 0.07, 0.014), "paja", K.tono(rng, 0.85, 0.04), bisel=0.006, rng=rng, tosco=0.002, suave=True)
    return P


def etiopia_cuartel():
    """El cuartel de los chewa: una casa larga rectangular de piedra parda (no redonda: las casas
    son tukul), techo de paja a dos aguas, tres puertas al frente y un alero de postes."""
    P = K.Pieza("modelo")
    rng = random.Random(11807)
    nave(P, rng, PARDA, 0.9, 0.36, 0.17, math.radians(50), puertas=(-0.25, 0.0, 0.25), ancho_puerta=0.06, alto_puerta=0.11, grosor=0.04, semilla=7)
    for x in (-0.4, -0.13, 0.13, 0.4):
        poste(P, rng, x, -0.18 - 0.07, 0.0, 0.15)
    techo_un_agua(P, rng, -0.43, 0.43, -0.25, -0.18, 0.14, 0.17, grosor=0.02, sale=0.01)
    return P


def palmares_cuartel():
    """La casa de guerra del mocambo: nave larga de pau-a-pique con el techo de palma a dos aguas
    y una galería de postes al frente, a todo lo largo."""
    P = K.Pieza("modelo")
    rng = random.Random(11808)
    nave(P, rng, BARRO, 0.86, 0.32, 0.15, math.radians(48), puertas=(-0.2, 0.2), ancho_puerta=0.07, alto_puerta=0.12, sale=0.05, grosor=0.04, semilla=8)
    for x in (-0.42, -0.21, 0.0, 0.21, 0.42):
        poste(P, rng, x, -0.16 - 0.1, 0.0, 0.14)
    techo_un_agua(P, rng, -0.44, 0.44, -0.27, -0.16, 0.13, 0.16, grosor=0.025, sale=0.015)
    return P


# ------------------------------------------------------------------ Campos de tiro (3×3)

def tawantinsuyu_campo_tiro():
    """Cobertizo bajo de pirca con el techo de ichu de un agua, abierto al frente, y el muro de
    fondo; el patio para las dianas, adelante."""
    P = K.Pieza("modelo")
    rng = random.Random(11809)
    cobertizo(P, rng, 0.9, 0.26, 0.25, 0.15, muro=PIRCA, grosor=0.032)
    return P


def guaranies_campo_tiro():
    """Ramada abierta de tacuara y palma (postes y techo a dos aguas), larga y baja."""
    P = K.Pieza("modelo")
    rng = random.Random(11810)
    ramada(P, rng, 0.86, 0.26, 0.15, math.radians(44), grosor=0.03, sup_poste="cana")
    return P


def ayutthaya_campo_tiro():
    """Sala abierta de madera (pilares y techo de teja oscura a dos aguas) sobre un piso bajo
    encalado, larga y baja."""
    P = K.Pieza("modelo")
    rng = random.Random(11811)
    K.caja(P, (0, 0, 0.012), (0.9, 0.28, 0.024), "revoque", K.tono(rng, 0.97, 0.02), bisel=0.004)
    for i in range(7):
        x = -0.42 + 0.84 * i / 6
        for y in (-0.12, 0.12):
            K.cilindro(P, (x, y), 0.01, 0.009, 0.02, 0.17, 7, "tablas", K.tono(rng, 0.8, 0.06), tapa=True)
    K.caja(P, (0, 0.12, 0.08), (0.84, 0.01, 0.12), "tablas", K.tono(rng, 0.75, 0.06), bisel=0.002)
    n0 = len(P.bm.verts)
    A.tejado(P, 0.88, 0.26, 0.166, math.radians(38), 0.04, rng, sobre_hastial=0.02)
    A2.mover(P, n0, 0, 0, 0)
    return P


def mapuches_campo_tiro():
    """Nuevo (etapa 2): ramada de colihue con techo de paja de un agua, abierta al frente."""
    P = K.Pieza("modelo")
    rng = random.Random(11812)
    cobertizo(P, rng, 0.86, 0.26, 0.23, 0.14, muro=None, sup_poste="cana", grosor=0.035)
    return P


def etiopia_campo_tiro():
    """Nuevo (etapa 2): cobertizo de piedra parda con techo de paja de un agua, abierto al frente."""
    P = K.Pieza("modelo")
    rng = random.Random(11813)
    cobertizo(P, rng, 0.9, 0.26, 0.24, 0.15, muro=PARDA, grosor=0.034)
    return P


def palmares_campo_tiro():
    """Nuevo (etapa 2): cobertizo de pau-a-pique con techo de palma de un agua, abierto al frente."""
    P = K.Pieza("modelo")
    rng = random.Random(11814)
    cobertizo(P, rng, 0.88, 0.26, 0.24, 0.15, muro=BARRO, grosor=0.034)
    return P


# ------------------------------------------------------------------ Talleres (3×3, nuevos)

def armazon(P, rng, ancho, fondo, alto, sup_techo="paja", techo_pct=0.5, muro=None, sup_poste="madera"):
    """Armazón abierto de postes y vigas (el taller): techo solo sobre la mitad de atrás, la otra
    mitad con las vigas al aire; un muro bajo de fondo si hay (rec)."""
    nx, ny = 4, 2
    for i in range(nx + 1):
        x = -ancho / 2 + ancho * i / nx
        for j in range(ny + 1):
            y = -fondo / 2 + fondo * j / ny
            poste(P, rng, x, y, 0.0, alto, r=0.012, sup=sup_poste)
    for j in range(ny + 1):
        y = -fondo / 2 + fondo * j / ny
        K.caja(P, (0, y, alto), (ancho + 0.04, 0.018, 0.018), "madera", K.tono(rng, 0.75, 0.06), bisel=0.003)
    for i in range(nx + 1):
        x = -ancho / 2 + ancho * i / nx
        K.caja(P, (x, 0, alto + 0.016), (0.016, fondo + 0.04, 0.016), "madera", K.tono(rng, 0.78, 0.06), bisel=0.003)
    # Riostras en cruz en los costados.
    for s in (-1, 1):
        x = s * ancho / 2
        for (ya, yb) in ((-fondo / 2, 0.0), (0.0, -fondo / 2)):
            from senales import palo
            palo(P, (x, ya, 0.02), (x, yb, alto - 0.02), 0.006, 0.006, "madera", K.tono(rng, 0.75, 0.06), lados=5)
    if muro is not None:
        m = A.mapa_cara((ancho / 2, fondo / 2, 0), (-1, 0, 0), (0, 1, 0))
        A.pared(P, muro, rng, m, 0.0, ancho, -0.01, alto * 0.45, sup="ladrillo" if muro.get("aparejo") == "ladrillo" else "piedra", semilla=17)
    # Techo de un agua sobre la mitad de atrás.
    y0 = fondo / 2 - fondo * techo_pct
    techo_un_agua(P, rng, -ancho / 2, ancho / 2, y0, fondo / 2, alto + 0.02, alto + 0.08, grosor=0.03, sup=sup_techo, sale=0.025)
    # Un armazón de ariete a medio hacer bajo el techo y vigas labradas.
    K.caja(P, (0.05, -0.02, 0.03), (0.3, 0.03, 0.03), "tablas", K.tono(rng, 0.85, 0.05), bisel=0.004)
    K.caja(P, (0.05, 0.06, 0.03), (0.3, 0.03, 0.03), "tablas", K.tono(rng, 0.85, 0.05), bisel=0.004)
    for x in (-0.08, 0.05, 0.18):
        K.caja(P, (x, 0.02, 0.06), (0.024, 0.13, 0.024), "tablas", K.tono(rng, 0.85, 0.05), bisel=0.004)
    tronco_acostado(P, rng, -0.28, -0.1, 0.0, 0.2, 0.02, 0.1)
    tronco_acostado(P, rng, -0.26, -0.05, 0.0, 0.2, 0.02, 0.15)


def tawantinsuyu_taller():
    """Nuevo (etapa 2): el taller inca, un armazón de troncos con techo de ichu sobre la mitad de
    atrás y un muro bajo de pirca al fondo."""
    P = K.Pieza("modelo")
    rng = random.Random(11815)
    armazon(P, rng, 0.86, 0.4, 0.2, muro=PIRCA)
    return P


def mapuches_taller():
    """Nuevo (etapa 2): armazón de troncos de roble con techo de paja sobre la mitad de atrás."""
    P = K.Pieza("modelo")
    rng = random.Random(11816)
    armazon(P, rng, 0.86, 0.4, 0.19)
    return P


def palmares_taller():
    """Nuevo (etapa 2): armazón de maderas del monte con techo de palma sobre la mitad de atrás y
    un muro bajo de pau-a-pique al fondo."""
    P = K.Pieza("modelo")
    rng = random.Random(11817)
    armazon(P, rng, 0.86, 0.4, 0.2, muro=BARRO)
    return P


# ------------------------------------------------------------------ Establo (3×3, nuevo)

def guaranies_establo():
    """Nuevo (si la etapa 2 lo pide para la rama de la misión): cobertizo bajo de palma de un agua
    sobre postes de tacuara; el cerco y el bebedero los pone la señal común."""
    P = K.Pieza("modelo")
    rng = random.Random(11818)
    cobertizo(P, rng, 0.9, 0.3, 0.13, 0.19, muro=None, sup_poste="cana", grosor=0.032)
    return P


MODELOS = {
    "etiopia_centro_sala": etiopia_centro,
    "palmares_centro_kit": palmares_centro,
    "ayutthaya_centro_kit": ayutthaya_centro,
    "mapuches_lof_kit": mapuches_lof,
    "tawantinsuyu_cuartel_kit": tawantinsuyu_cuartel,
    "mapuches_cuartel_kit": mapuches_cuartel,
    "etiopia_cuartel_kit": etiopia_cuartel,
    "palmares_cuartel_kit": palmares_cuartel,
    "tawantinsuyu_campo_tiro_kit": tawantinsuyu_campo_tiro,
    "guaranies_campo_tiro_kit": guaranies_campo_tiro,
    "ayutthaya_campo_tiro_kit": ayutthaya_campo_tiro,
    "mapuches_campo_tiro_kit": mapuches_campo_tiro,
    "etiopia_campo_tiro_kit": etiopia_campo_tiro,
    "palmares_campo_tiro_kit": palmares_campo_tiro,
    "tawantinsuyu_taller_kit": tawantinsuyu_taller,
    "mapuches_taller_kit": mapuches_taller,
    "palmares_taller_kit": palmares_taller,
    "guaranies_establo_kit": guaranies_establo,
}


def vista_grilla(ruta, obs, cols=6):
    """Control rápido: todos los modelos en una grilla, con la cámara de juego (de frente y arriba)."""
    import bpy
    for i, ob in enumerate(obs):
        ob.location = ((i % cols) * 1.4, -(i // cols) * 1.6, 0.0)
    filas = (len(obs) + cols - 1) // cols
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.display.shading.light = "STUDIO"
    sc.display.shading.color_type = "VERTEX"
    sc.display.shading.show_shadows = True
    sc.render.resolution_x, sc.render.resolution_y = 1800, 330 * filas
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    sc.collection.objects.link(cam)
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = cols * 1.4 + 0.4
    cx = (cols - 1) * 1.4 / 2
    cy = -(filas - 1) * 1.6 / 2
    a = math.radians(55)
    cam.location = (cx, cy - 10 * math.cos(a), 10 * math.sin(a))
    cam.rotation_euler = (math.radians(90) - a, 0, 0)
    sc.camera = cam
    sc.render.filepath = ruta
    bpy.ops.render.render(write_still=True)


def main():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    nombres = list(MODELOS.keys())
    vista_dir = None
    for a in args:
        if a.startswith("--modelo="):
            nombres = a.split("=", 1)[1].split(",")
        if a.startswith("--vista="):
            vista_dir = a.split("=", 1)[1]
    os.makedirs(A.SALIDA, exist_ok=True)
    import bpy
    obs = []
    for nombre in nombres:
        for ob in list(bpy.data.objects):
            ob.hide_render = True
        P = MODELOS[nombre]()
        K.hornear_ao(P, dist=0.1, fuerza=0.85)
        ob = K.a_objeto(P)
        ob.name = nombre
        tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
        # Exporta solo este (los anteriores se ocultan y se sacan de la escena un momento).
        otros = [o for o in bpy.context.scene.collection.objects if o is not ob]
        for o in otros:
            bpy.context.scene.collection.objects.unlink(o)
        ob.name = "modelo"
        ruta = os.path.join(A.SALIDA, nombre + ".glb")
        K.exportar(ruta)
        ob.name = nombre
        for o in otros:
            bpy.context.scene.collection.objects.link(o)
        obs.append(ob)
        print("ARQ %s: %d triángulos, %s" % (nombre, tris, ruta))
    if vista_dir:
        os.makedirs(vista_dir, exist_ok=True)
        for ob in obs:
            ob.hide_render = False
        vista_grilla(os.path.join(vista_dir, "arq4.png"), obs)


if __name__ == "__main__":
    main()
