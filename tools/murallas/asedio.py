"""Máquinas de asedio hechas a mano en Blender (proceso/116-sin-maquetas), con las piezas del kit
de murallas (cajas biseladas, cilindros con anillos, oclusión horneada en el color por vértice,
superficies con nombre que el juego pinta con las capas de material real).

    blender -b --factory-startup -P tools/murallas/asedio.py -- [--modelo=ariete,catapulta,canon] [--vista=dir]

Son **comunes** (docs/diseno/33: el asedio converge a números comunes y la forma es piel): una
sola malla por máquina para todos los pueblos; el juego pone la piel de cada pueblo por superficie
(data/arte_asedio.json → pieles: el color de la madera, el cuero, el caño, la cuerda).

  ariete     armazón de vigas sobre cuatro ruedas de tablas, techo a dos aguas de cueros cosidos
             (cada cuero con su tono y su comba), el tronco colgado de dos sogas con la cabeza de
             hierro y zunchos, amarres en las uniones y paños del equipo en los aleros
  catapulta  mangonel de torsión: bastidor sobre cuatro ruedas, el haz de sogas retorcidas, el
             brazo con la cuchara de cuero y la piedra, el tope acolchado con cuero, el torno de
             atrás y un gallardete del equipo
  canon      pieza de campaña: cureña de dos gualderas con dos ruedas de rayos, el caño con sus
             refuerzos (la piel lo hace de hierro, de bronce o de tacuara con amarras de cuero),
             la contera y el cajón de munición con un paño del equipo

Cada GLB trae varios objetos con su pivote, para que el juego los anime (src/game/asedio_modelo.gd):
cuerpo (fijo), rueda_<i> (giran con lo que se anda, eje x), tronco (el ariete: péndulo en x desde
la cumbrera), brazo (la catapulta: gira en x desde el haz de sogas; en reposo, tendido atrás) y
cano (el cañón: retrocede en z). Medidas en unidades de la maqueta (la persona mide 0,92).
Ejes: x de costado, el frente mira a -y, z arriba (Godot: x, y, -z → el frente queda a +z).
"""
import math
import os
import random
import sys

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_murallas as K  # noqa: E402

SALIDA = os.path.join(K.REPO, "assets", "generados", "asedio")


# ------------------------------------------------------------------ Ayudas

def transformar(P, n0, M):
    P.bm.verts.ensure_lookup_table()
    for i in range(n0, len(P.bm.verts)):
        v = P.bm.verts[i]
        v.co = M @ v.co


def cil_eje(P, a, b, r0, r1, lados, sup, t, tapa=True, anillos=1, ruido=0.0, rng=None):
    """Cilindro de `a` a `b` (puntos 3D), con radios r0 y r1."""
    a, b = Vector(a), Vector(b)
    d = b - a
    L = d.length
    n0 = len(P.bm.verts)
    K.cilindro(P, (0, 0), r0, r1, 0.0, L, lados, sup, t, tapa=tapa, anillos=anillos, ruido=ruido, rng=rng)
    q = Vector((0, 0, 1)).rotation_difference(d.normalized())
    transformar(P, n0, Matrix.Translation(a) @ q.to_matrix().to_4x4())


def viga(P, a, b, s, sup, t, rng, bisel=0.008):
    """Viga escuadrada de `a` a `b` con sección s (ancho, alto), con un poco de tosquedad."""
    a, b = Vector(a), Vector(b)
    d = b - a
    L = d.length
    n0 = len(P.bm.verts)
    K.caja(P, (0, 0, L / 2), (s[0], s[1], L), sup, t, bisel=bisel, rng=rng, tosco=0.003)
    q = Vector((0, 0, 1)).rotation_difference(d.normalized())
    transformar(P, n0, Matrix.Translation(a) @ q.to_matrix().to_4x4())


def amarre(P, c, r, eje, rng, vueltas=3):
    """Vueltas de soga alrededor de una unión (anillos finos)."""
    c = Vector(c)
    e = Vector(eje).normalized()
    for k in range(vueltas):
        o = c + e * (k - (vueltas - 1) / 2) * 0.016
        cil_eje(P, o - e * 0.006, o + e * 0.006, r, r, 8, "cuerda", K.tono(rng, 0.9, 0.08), tapa=False)


def rueda_tablas(P, r, ancho, rng):
    """Rueda maciza de tablas con llanta y cubo, centrada en el origen, eje x."""
    n0 = len(P.bm.verts)
    t = K.tono(rng, 0.9, 0.06)
    # Tres tablas: un disco partido en franjas (se ven las juntas por el tono).
    for k in range(3):
        n1 = len(P.bm.verts)
        K.cilindro(P, (0, 0), r * 0.94, r * 0.94, -ancho / 2, ancho / 2, 18, "tablas", K.tono(rng, 0.95, 0.08), tapa=True)
        P.bm.verts.ensure_lookup_table()
        y0 = -r + 2 * r * k / 3
        y1 = -r + 2 * r * (k + 1) / 3
        for i in range(n1, len(P.bm.verts)):
            v = P.bm.verts[i]
            v.co.y = min(max(v.co.y, y0 + 0.003), y1 - 0.003)
    K.cilindro(P, (0, 0), r, r, -ancho / 2 - 0.004, ancho / 2 + 0.004, 22, "hierro", (0.9, 0.9, 0.9), tapa=False, anillos=1)
    K.cilindro(P, (0, 0), r * 0.22, r * 0.2, -ancho / 2 - 0.03, ancho / 2 + 0.03, 10, "madera", t, tapa=True)
    for s in (-1, 1):  # travesaños que sujetan las tablas
        K.caja(P, (0, 0, s * (ancho / 2 + 0.008)), (r * 1.6, 0.05, 0.016), "madera", K.tono(rng, 0.8, 0.05), bisel=0.004)
    # Acostar: el eje z del armado pasa a ser el x del mundo.
    transformar(P, n0, Matrix.Rotation(math.pi / 2, 4, "Y"))


def rueda_rayos(P, r, ancho, rng, rayos=10):
    """Rueda de rayos con llanta de hierro (la cureña), centrada en el origen, eje x."""
    n0 = len(P.bm.verts)
    t = K.tono(rng, 0.9, 0.05)
    K.cilindro(P, (0, 0), r, r, -ancho / 2, ancho / 2, 24, "hierro", (0.9, 0.9, 0.9), tapa=False)
    K.cilindro(P, (0, 0), r * 0.97, r * 0.97, -ancho / 2 - 0.002, ancho / 2 + 0.002, 24, "tablas", t, tapa=False)
    K.cilindro(P, (0, 0), r * 0.84, r * 0.84, -ancho / 2 + 0.004, ancho / 2 - 0.004, 24, "tablas", t, tapa=False)
    K.cilindro(P, (0, 0), r * 0.17, r * 0.15, -ancho * 1.1, ancho * 1.1, 10, "madera", t, tapa=True)
    for i in range(rayos):
        a = 2 * math.pi * i / rayos
        d = Vector((math.cos(a), math.sin(a), 0))
        cil_eje(P, d * r * 0.15, d * r * 0.86, 0.012, 0.009, 6, "madera", K.tono(rng, 0.9, 0.05), tapa=False)
    transformar(P, n0, Matrix.Rotation(math.pi / 2, 4, "Y"))


def gallardete(P, x, y, z0, h, rng, ancho=0.2, alto=0.12):
    """Asta con un gallardete del equipo que flamea hacia +x."""
    cil_eje(P, (x, y, z0), (x, y, z0 + h), 0.012, 0.009, 6, "madera", K.tono(rng, 0.85, 0.05))
    nx = 6
    arriba, abajo = [], []
    for i in range(nx + 1):
        s = i / nx
        ond = 0.02 * math.sin(s * 5.0 + 0.6) * s
        aa = alto * (1 - 0.6 * s)
        arriba.append(P.v((x + 0.01 + ancho * s, y + ond, z0 + h - 0.01)))
        abajo.append(P.v((x + 0.01 + ancho * s, y + ond, z0 + h - 0.01 - aa)))
    for i in range(nx):
        P.cara([abajo[i], abajo[i + 1], arriba[i + 1], arriba[i]], "equipo", (0.95, 0.95, 0.95), True)


def pano_colgado(P, a, b, z, caida, rng, sup="equipo"):
    """Paño que cuelga de una viga de `a` a `b` (puntos xy), con pliegues; dos caras."""
    n = 8
    a, b = Vector(a), Vector(b)
    arriba = [P.v((a.x + (b.x - a.x) * i / n, a.y + (b.y - a.y) * i / n, z)) for i in range(n + 1)]
    abajo = []
    for i in range(n + 1):
        s = i / n
        pl = 0.012 * math.sin(s * math.pi * 4)
        q = a + (b - a) * s
        d = (b - a).normalized()
        nrm = Vector((-d.y, d.x, 0))
        abajo.append(P.v((q.x + nrm.x * pl, q.y + nrm.y * pl, z - caida * (0.9 + 0.1 * math.sin(s * 9)))))
    for i in range(n):
        P.cara([abajo[i], abajo[i + 1], arriba[i + 1], arriba[i]], sup, (0.95, 0.95, 0.95), True)
        P.cara([arriba[i], arriba[i + 1], abajo[i + 1], abajo[i]], sup, (0.85, 0.85, 0.85), True)


# ------------------------------------------------------------------ Ariete

def ariete():
    rng = random.Random(1161)
    piezas = []
    C = K.Pieza("cuerpo")
    L, W = 0.78, 0.4          # medio largo y medio ancho del bastidor
    zc, zr = 0.3, 0.2         # alto del bastidor y de los ejes
    tm = lambda: K.tono(rng, 0.88, 0.07)  # noqa: E731
    for sx in (-1, 1):
        viga(C, (sx * W, -L, zc), (sx * W, L, zc), (0.09, 0.11), "madera", tm(), rng)
    for y in (-L + 0.05, 0.0, L - 0.05):
        viga(C, (-W - 0.04, y, zc + 0.02), (W + 0.04, y, zc + 0.02), (0.08, 0.08), "madera", tm(), rng)
    for y in (-0.5, 0.5):  # ejes
        cil_eje(C, (-W - 0.14, y, zr + 0.03), (W + 0.14, y, zr + 0.03), 0.035, 0.035, 8, "madera", tm())
    # Postes, soleras y cumbrera.
    # --- proceso 120 (T4) --- de lejos era una caja marrón: cumbrera más alta (se lee el lomo),
    # faldones que no tapan las ruedas, cueros claros y oscuros alternados con manchas, una faja
    # del equipo a lo largo de cada faldón y el tronco que asoma bien adelante con su cabeza.
    H_al, H_cu = 0.94, 1.46
    ALERO = 0.03              # cuánto sale el faldón más allá del bastidor (era 0,1: tapaba las ruedas)
    for sx in (-1, 1):
        for y in (-L + 0.04, -0.02, L - 0.04):
            viga(C, (sx * (W - 0.02), y, zc), (sx * (W - 0.02), y, H_al), (0.075, 0.075), "madera", tm(), rng)
            amarre(C, (sx * (W - 0.02), y, H_al - 0.04), 0.05, (0, 0, 1), rng)
        viga(C, (sx * (W - 0.02), -L - 0.04, H_al), (sx * (W - 0.02), L + 0.04, H_al), (0.08, 0.08), "madera", tm(), rng)
        # Riostras en cruz en el costado (de abajo de un poste a arriba del otro).
        viga(C, (sx * (W + 0.01), -L + 0.06, zc + 0.05), (sx * (W + 0.01), -0.04, H_al - 0.06), (0.04, 0.05), "madera", tm(), rng)
        viga(C, (sx * (W + 0.01), L - 0.06, zc + 0.05), (sx * (W + 0.01), 0.0, H_al - 0.06), (0.04, 0.05), "madera", tm(), rng)
    for y in (-L + 0.04, L - 0.04):  # cabriadas
        for sx in (-1, 1):
            viga(C, (sx * (W - 0.02), y, H_al), (0, y, H_cu), (0.06, 0.06), "madera", tm(), rng)
    viga(C, (0, -L - 0.08, H_cu), (0, L + 0.08, H_cu), (0.08, 0.08), "madera", tm(), rng)
    # Techo de cueros cosidos: dos faldones con comba, cada cuero con su tono, con grosor.
    cueros = 5
    for sx in (-1, 1):
        nu, nv = 10, 6
        for k in range(cueros):
            y0 = -L - 0.12 + (2 * L + 0.24) * k / cueros
            y1 = -L - 0.12 + (2 * L + 0.24) * (k + 1) / cueros + 0.02
            t = K.tono(rng, 1.08 if k % 2 == 0 else 0.78, 0.08, 0.06)
            filas = []
            for j in range(nv + 1):
                v = j / nv
                fila = []
                for i in range(nu + 1):
                    u = i / nu
                    x = sx * (0.02 + (W + ALERO) * v)
                    z = H_cu + 0.05 - (H_cu + 0.05 - H_al + 0.02) * v - 0.06 * v
                    y = y0 + (y1 - y0) * u
                    comba = 0.025 * math.sin(u * math.pi) * math.sin(v * math.pi)
                    z -= comba
                    fila.append(C.v((x, y, z)))
                filas.append(fila)
            for j in range(nv):
                for i in range(nu):
                    # Manchas del cuero crudo: cada parche con su tono (la piel no es pareja).
                    m = 0.84 + 0.3 * rng.random() if (i + j * 3 + k) % 4 == 0 else 1.0
                    tq = (min(1, t[0] * m), min(1, t[1] * m), min(1, t[2] * m))
                    f = C.cara([filas[j][i], filas[j][i + 1], filas[j + 1][i + 1], filas[j + 1][i]], "cuero", tq, True)
            # El borde de abajo deshilachado: tiras colgando.
            for i in range(0, nu, 2):
                p = filas[nv][i].co
                K.caja(C, (p.x + sx * 0.01, p.y, p.z - 0.04), (0.012, 0.035, 0.08), "cuero", t, bisel=0.002)
        # Costuras y sogas que atan el cuero: tiras finas a lo largo de la pendiente.
        for k in range(cueros + 1):
            y = -L - 0.12 + (2 * L + 0.24) * k / cueros
            cil_eje(C, (sx * 0.02, y, H_cu + 0.06), (sx * (W + ALERO + 0.02), y, H_al - 0.03), 0.011, 0.011, 5, "cuerda", K.tono(rng, 0.6, 0.06), tapa=False)
        # Faja del equipo a lo largo del faldón (se ve desde la cámara del juego), sobre el cuero.
        v0, v1 = 0.5, 0.7
        nu2 = 16
        fa, fb = [], []
        for i in range(nu2 + 1):
            y = -L - 0.1 + (2 * L + 0.2) * i / nu2
            pts = []
            for v in (v0, v1):
                x = sx * (0.02 + (W + ALERO) * v)
                z = H_cu + 0.05 - (H_cu + 0.05 - H_al + 0.02) * v - 0.06 * v + 0.018
                pts.append(C.v((x, y, z)))
            fa.append(pts[0])
            fb.append(pts[1])
        for i in range(nu2):
            q = [fa[i], fa[i + 1], fb[i + 1], fb[i]] if sx > 0 else [fb[i], fb[i + 1], fa[i + 1], fa[i]]
            C.cara(q, "equipo", (0.95, 0.95, 0.95), True)
        pano_colgado(C, (sx * (W + ALERO + 0.01), -0.45), (sx * (W + ALERO + 0.01), 0.2), H_al - 0.06, 0.16, rng)
    gallardete(C, 0.0, L, H_cu, 0.42, rng)
    # Asas de empuje atrás.
    for sx in (-1, 1):
        viga(C, (sx * (W - 0.1), L, zc + 0.04), (sx * (W - 0.1), L + 0.28, zc + 0.24), (0.04, 0.04), "madera", tm(), rng)
    piezas.append((C, (0, 0, 0)))
    # Ruedas.
    for i, (sx, y) in enumerate(((-1, -0.5), (1, -0.5), (-1, 0.5), (1, 0.5))):
        R = K.Pieza("rueda_%d" % i)
        rueda_tablas(R, 0.23, 0.08, rng)
        piezas.append((R, (sx * (W + 0.1), y, zr + 0.03)))
    # El tronco: cuelga de dos sogas desde la cumbrera; el pivote es la cumbrera.
    T = K.Pieza("tronco")
    zt = 0.66 - H_cu
    F = L + 0.3  # el tronco asoma adelante del techo (era L: quedaba debajo de los cueros)
    cil_eje(T, (0, L + 0.05, zt), (0, -F + 0.02, zt), 0.085, 0.1, 10, "madera", K.tono(rng, 0.78, 0.05), tapa=True, anillos=5, ruido=0.04, rng=rng)
    for y in (-F + 0.12, -L + 0.1, -0.25, 0.3, L - 0.05):  # zunchos
        cil_eje(T, (0, y - 0.015, zt), (0, y + 0.015, zt), 0.105, 0.105, 10, "hierro", (0.9, 0.9, 0.9), tapa=False)
    # La cabeza de hierro: un collar ancho y la punta roma (se lee de lejos).
    cil_eje(T, (0, -F + 0.02, zt), (0, -F - 0.16, zt), 0.125, 0.105, 12, "hierro", (0.85, 0.85, 0.85), tapa=True)
    cil_eje(T, (0, -F - 0.16, zt), (0, -F - 0.27, zt), 0.105, 0.05, 12, "hierro", (0.8, 0.8, 0.8), tapa=True)
    for y in (-0.32, 0.36):
        cil_eje(T, (0, y, 0.0), (0, y, zt + 0.08), 0.011, 0.011, 5, "cuerda", K.tono(rng, 0.85, 0.05), tapa=False)
        amarre(T, (0, y, zt), 0.1, (0, 1, 0), rng, 2)
    piezas.append((T, (0, 0, H_cu)))
    return piezas


# ------------------------------------------------------------------ Catapulta

def catapulta():
    rng = random.Random(1162)
    piezas = []
    C = K.Pieza("cuerpo")
    L, W = 0.62, 0.34
    zc, zr = 0.27, 0.17
    tm = lambda: K.tono(rng, 0.88, 0.07)  # noqa: E731
    for sx in (-1, 1):
        viga(C, (sx * W, -L, zc), (sx * W, L, zc), (0.1, 0.12), "madera", tm(), rng)
    for y in (-L + 0.05, -0.1, 0.32, L - 0.05):
        viga(C, (-W - 0.05, y, zc + 0.01), (W + 0.05, y, zc + 0.01), (0.08, 0.09), "madera", tm(), rng)
    for y in (-0.42, 0.42):
        cil_eje(C, (-W - 0.1, y, zr), (W + 0.1, y, zr), 0.032, 0.032, 8, "madera", tm())
    # Los montantes del tope (adelante) con sus tornapuntas.
    yt, Ht = -0.22, 0.95
    for sx in (-1, 1):
        viga(C, (sx * (W - 0.02), yt, zc), (sx * (W - 0.02), yt, Ht), (0.08, 0.08), "madera", tm(), rng)
        viga(C, (sx * (W - 0.02), yt + 0.42, zc + 0.04), (sx * (W - 0.02), yt + 0.03, Ht - 0.1), (0.05, 0.06), "madera", tm(), rng)
        viga(C, (sx * (W - 0.02), -L + 0.02, zc + 0.04), (sx * (W - 0.02), yt - 0.03, Ht - 0.2), (0.05, 0.06), "madera", tm(), rng)
        amarre(C, (sx * (W - 0.02), yt, Ht - 0.1), 0.05, (0, 0, 1), rng)
    viga(C, (-W - 0.06, yt, Ht), (W + 0.06, yt, Ht), (0.1, 0.1), "madera", tm(), rng)
    # Tope acolchado: un rollo de cuero atado sobre el travesaño.
    cil_eje(C, (-0.2, yt + 0.06, Ht - 0.02), (0.2, yt + 0.06, Ht - 0.02), 0.06, 0.06, 10, "cuero", K.tono(rng, 0.9, 0.08), tapa=True, anillos=3, ruido=0.06, rng=rng)
    for x in (-0.14, 0.0, 0.14):
        amarre(C, (x, yt + 0.06, Ht - 0.02), 0.065, (1, 0, 0), rng, 2)
    # El haz de sogas retorcidas entre los largueros (donde gira el brazo).
    yp, zp = 0.32, zc + 0.08
    cil_eje(C, (-W + 0.04, yp, zp), (W - 0.04, yp, zp), 0.085, 0.085, 12, "cuerda", K.tono(rng, 0.85, 0.06), tapa=True, anillos=6, ruido=0.08, rng=rng)
    for sx in (-1, 1):  # cabrestantes de hierro a los costados
        cil_eje(C, (sx * (W + 0.04), yp, zp), (sx * (W + 0.1), yp, zp), 0.07, 0.07, 10, "hierro", (0.85, 0.85, 0.85))
        viga(C, (sx * (W + 0.07), yp - 0.09, zp), (sx * (W + 0.07), yp + 0.09, zp), (0.03, 0.03), "hierro", (0.8, 0.8, 0.8), rng, bisel=0.004)
    # Torno de atrás con sus manivelas y la soga al brazo.
    yw, zw = L - 0.1, zc + 0.12
    cil_eje(C, (-W + 0.06, yw, zw), (W - 0.06, yw, zw), 0.05, 0.05, 10, "madera", tm(), anillos=2)
    cil_eje(C, (-0.12, yw, zw), (0.12, yw, zw), 0.062, 0.062, 10, "cuerda", K.tono(rng, 0.85, 0.06), tapa=False, anillos=3)
    for sx in (-1, 1):
        for a in range(4):
            ang = a * math.pi / 2 + 0.3
            d = Vector((0, math.cos(ang), math.sin(ang)))
            o = Vector((sx * (W - 0.02), yw, zw))
            cil_eje(C, o, o + d * 0.16, 0.012, 0.012, 5, "madera", tm(), tapa=True)
    gallardete(C, W + 0.02, L - 0.02, zc, 0.75, rng, ancho=0.18, alto=0.1)
    pano_colgado(C, (-W - 0.06, yt - 0.06), (W + 0.06, yt - 0.06), Ht - 0.02, 0.16, rng)
    piezas.append((C, (0, 0, 0)))
    for i, (sx, y) in enumerate(((-1, -0.42), (1, -0.42), (-1, 0.42), (1, 0.42))):
        R = K.Pieza("rueda_%d" % i)
        rueda_tablas(R, 0.17, 0.065, rng)
        piezas.append((R, (sx * (W + 0.07), y, zr)))
    # El brazo: pivote en el haz; armado en reposo, tendido hacia atrás y un poco alzado.
    B = K.Pieza("brazo")
    largo = 0.78
    ang = math.radians(12)  # sobre la horizontal, hacia +y (atrás)
    d = Vector((0, math.cos(ang), math.sin(ang)))
    viga(B, -d * 0.06, d * largo, (0.07, 0.08), "madera", K.tono(rng, 0.85, 0.05), rng)
    for f in (0.25, 0.55):
        amarre(B, d * largo * f, 0.05, d, rng, 2)
    # La cuchara: cuenco de cuero con aros, y la piedra adentro.
    cc = d * (largo + 0.04) + Vector((0, 0, 0.04))
    n0 = len(B.bm.verts)
    K.cilindro(B, (0, 0), 0.06, 0.1, -0.03, 0.04, 12, "cuero", K.tono(rng, 0.9, 0.06), tapa=False, anillos=2)
    K.cilindro(B, (0, 0), 0.055, 0.055, -0.03, -0.028, 12, "cuero", K.tono(rng, 0.8, 0.06), tapa=True)
    K.cilindro(B, (0, 0), 0.102, 0.102, 0.034, 0.046, 12, "hierro", (0.85, 0.85, 0.85), tapa=False)
    transformar(B, n0, Matrix.Translation(cc))
    n0 = len(B.bm.verts)
    K.cilindro(B, (0, 0), 0.06, 0.06, -0.05, 0.05, 8, "piedra", K.tono(rng, 0.9, 0.05), tapa=True, anillos=2, ruido=0.12, rng=rng)
    transformar(B, n0, Matrix.Translation(cc + Vector((0, 0, 0.03))))
    piezas.append((B, (0, yp, zp)))
    return piezas


# ------------------------------------------------------------------ Cañón

def canon():
    rng = random.Random(1163)
    piezas = []
    C = K.Pieza("cuerpo")
    zr, r = 0.26, 0.26
    tm = lambda: K.tono(rng, 0.88, 0.07)  # noqa: E731
    cil_eje(C, (-0.3, 0.0, zr), (0.3, 0.0, zr), 0.04, 0.04, 8, "madera", tm())
    for sx in (-1, 1):  # gualderas: del eje al suelo atrás (la contera)
        viga(C, (sx * 0.11, -0.12, zr + 0.06), (sx * 0.08, 0.72, 0.06), (0.05, 0.12), "madera", tm(), rng)
        for y in (0.0, 0.35):
            K.caja(C, (sx * 0.11 + sx * 0.026, y, zr + 0.06 - 0.25 * (y + 0.12) / 0.84), (0.006, 0.05, 0.13), "hierro", (0.85, 0.85, 0.85), bisel=0.002)
    for y in (0.12, 0.45):
        viga(C, (-0.11, y, zr + 0.01 - 0.25 * y), (0.11, y, zr + 0.01 - 0.25 * y), (0.05, 0.05), "madera", tm(), rng)
    K.caja(C, (0.0, 0.73, 0.06), (0.2, 0.08, 0.06), "madera", tm(), bisel=0.008)
    # Espeque (palanca para apuntar) apoyado en la contera.
    viga(C, (0.0, 0.7, 0.1), (0.05, 1.0, 0.42), (0.03, 0.03), "madera", tm(), rng)
    # Cajón de munición con balas y paño del equipo.
    K.caja(C, (0.3, 0.55, 0.08), (0.2, 0.16, 0.16), "tablas", tm(), bisel=0.008)
    for i in range(3):
        n0 = len(C.bm.verts)
        K.cilindro(C, (0, 0), 0.035, 0.035, -0.035, 0.035, 8, "hierro", (0.8, 0.8, 0.8), tapa=True, anillos=2)
        transformar(C, n0, Matrix.Translation((0.26 + i * 0.04, 0.55, 0.2)))
    pano_colgado(C, (0.2, 0.465), (0.4, 0.465), 0.16, 0.1, rng)
    gallardete(C, -0.3, 0.6, 0.0, 0.7, rng, ancho=0.16, alto=0.09)
    piezas.append((C, (0, 0, 0)))
    for i, sx in enumerate((-1, 1)):
        R = K.Pieza("rueda_%d" % i)
        rueda_rayos(R, r, 0.05, rng)
        piezas.append((R, (sx * 0.24, 0.0, zr)))
    # El caño: pivote en los muñones; el frente a -y, un poco alzado.
    T = K.Pieza("cano")
    ang = math.radians(6)
    d = Vector((0, -math.cos(ang), math.sin(ang)))
    a = -d * 0.28
    b = d * 0.62
    cil_eje(T, a, b, 0.075, 0.055, 14, "cano", (0.95, 0.95, 0.95), tapa=True, anillos=6)
    for f in (0.0, 0.35, 0.7, 0.98):  # refuerzos y la boca
        p = a + (b - a) * f
        rr = 0.075 + (0.055 - 0.075) * f + 0.012
        cil_eje(T, p - d * 0.02, p + d * 0.02, rr, rr, 14, "cano_aro", (0.9, 0.9, 0.9), tapa=False)
    cil_eje(T, a, a - d * 0.05, 0.05, 0.03, 10, "cano_aro", (0.85, 0.85, 0.85), tapa=True)  # cascabel
    cil_eje(T, (-0.11, 0, 0), (0.11, 0, 0), 0.025, 0.025, 8, "cano_aro", (0.85, 0.85, 0.85))  # muñones
    n0 = len(T.bm.verts)
    K.cilindro(T, (0, 0), 0.04, 0.04, -0.003, 0.003, 12, "oscuro", (1, 1, 1), tapa=True)
    transformar(T, n0, Matrix.Translation(b + d * 0.002) @ Vector((0, 0, 1)).rotation_difference(d).to_matrix().to_4x4())
    piezas.append((T, (0, -0.02, zr + 0.1)))
    return piezas


MODELOS = {"ariete": ariete, "catapulta": catapulta, "canon": canon}


def main():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    nombres = list(MODELOS.keys())
    vista_dir = None
    for a in args:
        if a.startswith("--modelo="):
            nombres = a.split("=", 1)[1].split(",")
        if a.startswith("--vista="):
            vista_dir = a.split("=", 1)[1]
    os.makedirs(SALIDA, exist_ok=True)
    for nombre in nombres:
        K.limpiar()
        obs = []
        tris = 0
        for (P, loc) in MODELOS[nombre]():
            # La oclusión se hornea con la pieza puesta en su lugar (el suelo a z = 0).
            M = Matrix.Translation(loc)
            transformar(P, 0, M)
            K.hornear_ao(P, dist=0.15, fuerza=0.8)
            transformar(P, 0, M.inverted())
            ob = K.a_objeto(P)
            ob.location = loc
            obs.append(ob)
            tris += sum(len(p.vertices) - 2 for p in ob.data.polygons)
        if vista_dir:
            os.makedirs(vista_dir, exist_ok=True)
            K.vista(os.path.join(vista_dir, "asedio_%s.png" % nombre), obs)
        ruta = os.path.join(SALIDA, nombre + ".glb")
        K.exportar(ruta)
        print("ASEDIO %s: %d triángulos, %s" % (nombre, tris, ruta))


if __name__ == "__main__":
    main()
