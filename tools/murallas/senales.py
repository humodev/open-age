"""Kit de señales de papel (proceso/118-siluetas; docs/diseno/33 §3.2, la gramática de siluetas).

    blender -b --factory-startup -P tools/murallas/senales.py -- [--vista=dir]

Un objeto chico, de forma fija, que dice qué hace el edificio: **la misma forma en los seis pueblos**,
con el material de cada uno (la piel va en el juego, por superficie: data/arte_siluetas.json →
pieles.<pueblo>). Va siempre al frente del edificio (hacia la cámara de juego), salvo el mástil, que
va atrás al centro, y se tiene que ver a la distancia de juego: por eso es más grande que el natural,
como en el AoE4.

  mastil       el centro: mástil alto con el estandarte colgado del equipo, riendas y la base de piedras
  fogon        el centro: el fogón de la plaza delantera (piedras, leños, brasas)
  armero       el cuartel: caballete con lanzas apoyadas y tres escudos colgados
  dianas       el campo de tiro: dos dianas de anillos sobre caballetes, con flechas clavadas
  cerco        el establo: esquina de cerco, bebedero con agua y pesebre con forraje
  grua         el taller: la cabria en A con su torno, la roldana, la viga colgada y troncos labrados
  pila_madera  la leñera: troncos apilados con el corte claro
  pila_piedra  la mina: bloques de piedra
  pila_grano   el granero: costales, canastos llenos y una vasija
  pila_mixta   el depósito que recibe todo: un poco de cada cosa

Nada sagrado: el estandarte es **el del juego** (el color del equipo), no un emblema de nadie; ni
cruces, ni rewe, ni bai sema, ni imágenes (proceso/58).

Unidades: **casillas del juego** (una persona mide 0,625). Ejes de Blender: x a lo ancho, el frente
mira a -y (en el GLB, +z), z arriba; suelo en z = 0. Las superficies tienen nombre (asta, escudo,
diana_clara…) y el color por esquina lleva el tono × la oclusión horneada; el color de cada
superficie y su capa de material los pone el juego (src/game/senales.gd). Los LOD los genera el
importador de Godot. Un GLB: assets/generados/senales/senales.glb, un objeto por señal.
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_murallas as K  # noqa: E402
import arquitectura_2 as A2  # noqa: E402

from mathutils import Vector  # noqa: E402

SALIDA = os.path.join(K.REPO, "assets", "generados", "senales")


def palo(P, a, b, r0, r1, sup, t, lados=7, tapa=True, anillos=1, ruido=0.0, rng=None):
    """Cilindro de a hasta b (cualquier dirección)."""
    a, b = Vector(a), Vector(b)
    n0 = len(P.bm.verts)
    L = (b - a).length
    K.cilindro(P, (0, 0), r0, r1, 0.0, L, lados, sup, t, tapa=tapa, anillos=anillos, ruido=ruido, rng=rng)
    d = (b - a).normalized()
    q = Vector((0, 0, 1)).rotation_difference(d)
    P.bm.verts.ensure_lookup_table()
    for i in range(n0, len(P.bm.verts)):
        v = P.bm.verts[i]
        v.co = q @ v.co + a


def girar_x(P, n0, ang, piv=(0, 0, 0)):
    """Gira en x (inclina hacia atrás) lo armado desde n0, alrededor de piv."""
    P.bm.verts.ensure_lookup_table()
    c, s = math.cos(ang), math.sin(ang)
    px, py, pz = piv
    for i in range(n0, len(P.bm.verts)):
        v = P.bm.verts[i]
        y, z = v.co.y - py, v.co.z - pz
        v.co = Vector((v.co.x, py + y * c - z * s, pz + y * s + z * c))


def disco(P, cx, cy, cz, r0, r1, sup, t, lados=24, normal_y=-1):
    """Anillo plano (o disco si r0 = 0) en el plano xz, mirando a normal_y."""
    vs0, vs1 = [], []
    for i in range(lados):
        a = 2 * math.pi * i / lados
        vs1.append(P.v((cx + math.cos(a) * r1, cy, cz + math.sin(a) * r1)))
        if r0 > 0:
            vs0.append(P.v((cx + math.cos(a) * r0, cy, cz + math.sin(a) * r0)))
    if r0 <= 0:
        f = P.cara(vs1 if normal_y > 0 else vs1[::-1], sup, t, False)
        if f is not None:
            f.normal_update()
            if f.normal.y * normal_y < 0:
                f.normal_flip()
        return
    for i in range(lados):
        j = (i + 1) % lados
        f = P.cara([vs0[i], vs0[j], vs1[j], vs1[i]], sup, t, False)
        if f is not None:
            f.normal_update()
            if f.normal.y * normal_y < 0:
                f.normal_flip()


def tela_colgada(P, x0, x1, ztop, alto, y, rng, sup="equipo", puntas=True, onda=0.03):
    """Paño colgado de una vara (de x0 a x1, desde ztop hacia abajo), con dos caras y el pie en dos
    puntas (cola de golondrina), apenas ondeado en y."""
    nx, nz = 6, 6
    filas = []
    for k in range(nz + 1):
        f = k / nz
        fila = []
        for i in range(nx + 1):
            s = i / nx
            x = x0 + (x1 - x0) * s
            z = ztop - alto * f
            if puntas and k == nz:
                z += alto * 0.22 * (1.0 - abs(s - 0.5) * 2.0)  # muesca al medio del pie
            yy = y + onda * math.sin(s * 3.0 + f * 2.0) * f
            fila.append(P.v((x, yy, z)))
        filas.append(fila)
    for k in range(nz):
        for i in range(nx):
            q = [filas[k][i], filas[k][i + 1], filas[k + 1][i + 1], filas[k + 1][i]]
            sh = 0.97 - 0.12 * (k / nz)
            P.cara(q, sup, (sh, sh, sh), True)
            P.cara(q[::-1], sup, (sh * 0.85, sh * 0.85, sh * 0.85), True)


def soga(P, a, b, r=0.008, comba=0.0, n=6):
    a, b = Vector(a), Vector(b)
    prev = a
    for i in range(1, n + 1):
        f = i / n
        p = a.lerp(b, f) - Vector((0, 0, comba * 4 * f * (1 - f)))
        palo(P, prev, p, r, r, "cuerda", (0.85, 0.85, 0.85), lados=4, tapa=False)
        prev = p


def piedras_anillo(P, rng, cx, cy, r, n, tam, sup="piedra"):
    for i in range(n):
        a = 2 * math.pi * i / n + rng.uniform(-0.1, 0.1)
        K.caja(P, (cx + math.cos(a) * r, cy + math.sin(a) * r, tam * 0.4), (tam * 1.2, tam, tam * 0.85), sup, K.tono(rng, 0.85, 0.12),
               bisel=tam * 0.25, giro=a, rng=rng, tosco=tam * 0.12, suave=True)


def tronco_x(P, rng, x, y, z, largo, r, giro=0.0, sup="madera", corte=True):
    """Tronco acostado a lo largo de x (girado `giro` en z), con el corte claro en las puntas."""
    n0 = len(P.bm.verts)
    K.cilindro(P, (0, 0), r, r * 0.94, -largo / 2, largo / 2, 8, sup, K.tono(rng, 0.85, 0.1), tapa=False, anillos=2, ruido=0.06, rng=rng)
    if corte:
        for zz, s in ((-largo / 2, -1), (largo / 2, 1)):
            vs = [P.v((math.cos(2 * math.pi * i / 8) * r * 0.97, math.sin(2 * math.pi * i / 8) * r * 0.97, zz)) for i in range(8)]
            f = P.cara(vs if s > 0 else vs[::-1], "corte", K.tono(rng, 1.0, 0.06), False)
            if f is not None:
                f.normal_update()
                if f.normal.z * s < 0:
                    f.normal_flip()
    A2.acostar(P, n0, giro, x, y, z + r * 0.92)


# ------------------------------------------------------------------ Señales

def mastil():
    """El centro: mástil alto atrás al centro con el estandarte colgado (el color del equipo)."""
    P = K.Pieza("mastil")
    rng = random.Random(1181)
    H = 4.3
    # Base: un montón de piedras alrededor del pie y una cuña de madera.
    piedras_anillo(P, rng, 0.0, 0.0, 0.2, 9, 0.11)
    piedras_anillo(P, rng, 0.0, 0.0, 0.11, 6, 0.09)
    K.cilindro(P, (0, 0), 0.075, 0.07, 0.0, 0.32, 8, "piedra", K.tono(rng, 0.8, 0.05), tapa=True)
    # El mástil, un poco más fino arriba, con dos zunchos de cuerda.
    K.cilindro(P, (0, 0), 0.055, 0.04, 0.0, H, 8, "asta", K.tono(rng, 0.85, 0.04), tapa=True, anillos=4, ruido=0.04, rng=rng)
    for z in (1.2, 2.6):
        K.cilindro(P, (0, 0), 0.06, 0.06, z, z + 0.06, 8, "cuerda", (0.8, 0.8, 0.8), tapa=False)
    K.cilindro(P, (0, 0), 0.05, 0.0, H, H + 0.16, 6, "asta", (0.7, 0.7, 0.7), tapa=False)
    # La verga y el estandarte colgado al frente (-y): grande, de lejos es la señal.
    zt = H - 0.28
    palo(P, (-0.62, -0.07, zt), (0.62, -0.07, zt), 0.03, 0.03, "asta", K.tono(rng, 0.8, 0.04), lados=6)
    for s in (-1, 1):
        K.cilindro(P, (s * 0.62, -0.07), 0.04, 0.0, zt - 0.02, zt + 0.06, 5, "asta", (0.7, 0.7, 0.7), tapa=False)
    tela_colgada(P, -0.56, 0.56, zt - 0.03, 1.55, -0.1, rng)
    # Faja de borde (tela natural) arriba del paño.
    K.caja(P, (0.0, -0.1, zt - 0.05), (1.14, 0.03, 0.08), "tela", (0.9, 0.9, 0.9), bisel=0.01)
    # Riendas a cuatro estacas.
    for (sx, sy) in ((-1, 1), (1, 1), (-1, -1), (1, -1)):
        b = (sx * 0.95, sy * 0.8, 0.0)
        soga(P, (0, 0, H * 0.78), b, r=0.009)
        K.cilindro(P, (b[0], b[1]), 0.025, 0.02, 0.0, 0.14, 5, "madera", K.tono(rng, 0.8, 0.08), tapa=True)
    return P


def fogon():
    """El fogón de la plaza delantera del centro."""
    P = K.Pieza("fogon")
    rng = random.Random(1182)
    piedras_anillo(P, rng, 0.0, 0.0, 0.24, 11, 0.09)
    for k in range(4):
        tronco_x(P, rng, 0.0, 0.0, 0.02, 0.38, 0.035, giro=k * 0.8 + 0.3)
    K.cilindro(P, (0, 0), 0.16, 0.0, 0.0, 0.06, 9, "brasa", (1, 1, 1), tapa=False)
    # Leña de repuesto al costado.
    for i in range(3):
        tronco_x(P, rng, 0.42, -0.05 + i * 0.07, 0.0, 0.34, 0.033, giro=1.5)
    return P


def escudo(P, rng, x, y, z, r, incl=0.25):
    """Escudo redondo colgado (cara de cuero o fibra, borde y umbo), mirando al frente (-y)."""
    n0 = len(P.bm.verts)
    lados = 18
    # Cara abombada.
    filas = []
    for k in range(4):
        f = k / 3
        rr = r * math.cos(f * math.pi / 2 * 0.9)
        yy = -0.03 * math.sin(f * math.pi / 2)
        filas.append([P.v((math.cos(2 * math.pi * i / lados) * rr, yy, math.sin(2 * math.pi * i / lados) * rr)) for i in range(lados)])
    for k in range(3):
        for i in range(lados):
            j = (i + 1) % lados
            f = P.cara([filas[k][i], filas[k][j], filas[k + 1][j], filas[k + 1][i]], "escudo", K.tono(rng, 0.95, 0.04), True)
            if f is not None:
                f.normal_update()
                if f.normal.y > 0:
                    f.normal_flip()
    f = P.cara(filas[3], "escudo", K.tono(rng, 0.95, 0.04), False)
    if f is not None:
        f.normal_update()
        if f.normal.y > 0:
            f.normal_flip()
    # Dorso, borde y umbo.
    disco(P, 0, 0.012, 0, 0, r, "escudo_borde", (0.7, 0.7, 0.7), lados=lados, normal_y=1)
    disco(P, 0, -0.004, 0, r * 0.86, r * 1.04, "escudo_borde", (0.9, 0.9, 0.9), lados=lados, normal_y=-1)
    palo(P, (0, -0.02, 0), (0, -0.075, 0), r * 0.2, r * 0.1, "escudo_borde", (0.95, 0.95, 0.95), lados=8)
    girar_x(P, n0, -incl)
    A2.mover(P, n0, x, y, z)


def lanza_apoyada(P, rng, x, y_pie, y_top, z_top, largo_extra=0.25):
    """Lanza con el regatón en el suelo (y_pie) apoyada en la vara (y_top, z_top); sobresale arriba."""
    a = Vector((x + rng.uniform(-0.02, 0.02), y_pie, 0.0))
    b = Vector((x, y_top, z_top))
    d = (b - a).normalized()
    c = b + d * largo_extra
    palo(P, a, c, 0.018, 0.014, "asta", K.tono(rng, 0.9, 0.06), lados=5, tapa=False, anillos=2)
    palo(P, c, c + d * 0.16, 0.022, 0.0, "hierro", (0.9, 0.9, 0.9), lados=4, tapa=False)


def armero():
    """El cuartel: caballete de armas con las lanzas **cruzadas en aspa** (la forma que se lee de lejos:
    líneas en abanico, nunca discos) y dos escudos chicos apoyados a los pies, de canto, del color del
    cuero. Proceso 118, segunda vuelta: los tres escudos colgados al frente se leían como dianas."""
    P = K.Pieza("armero")
    rng = random.Random(1183)
    W = 1.3
    # Dos pies en A y la vara de arriba.
    for s in (-1, 1):
        x = s * W / 2
        palo(P, (x, -0.18, 0.0), (x, 0.0, 1.0), 0.038, 0.032, "madera", K.tono(rng, 0.8, 0.08))
        palo(P, (x, 0.18, 0.0), (x, 0.0, 1.0), 0.038, 0.032, "madera", K.tono(rng, 0.8, 0.08))
    palo(P, (-W / 2 - 0.1, 0.0, 0.96), (W / 2 + 0.1, 0.0, 0.96), 0.034, 0.034, "madera", K.tono(rng, 0.75, 0.06), lados=6)
    # Lanzas en aspa: de a pares, cruzadas sobre la vara, sobresaliendo mucho arriba.
    for i in range(5):
        xc = -W / 2 + 0.16 + i * (W - 0.32) / 4
        for d in (-1, 1):
            a = Vector((xc - d * 0.3, -0.12, 0.0))
            b = Vector((xc, 0.0, 0.96))
            dd = (b - a).normalized()
            c = b + dd * 0.62
            palo(P, a, c, 0.02, 0.016, "asta", K.tono(rng, 0.9, 0.06), lados=5, tapa=False, anillos=2)
            palo(P, c, c + dd * 0.2, 0.026, 0.0, "hierro", (0.9, 0.9, 0.9), lados=4, tapa=False)
    # Dos escudos chicos apoyados de canto a los pies, en los extremos (no de frente: no son dianas).
    for s in (-1, 1):
        n0 = len(P.bm.verts)
        escudo(P, rng, 0.0, 0.0, 0.0, 0.17, incl=0.0)
        A2.mover(P, n0, 0.0, 0.0, 0.0, giro=s * 1.35)
        girar_x(P, n0, 0.0)
        A2.mover(P, n0, s * (W / 2 + 0.2), -0.05, 0.17)
    return P


def diana(P, rng, x, y, giro):
    """Diana de anillos sobre un caballete de tres patas, inclinada hacia atrás para que se vea
    desde arriba, con flechas clavadas."""
    n0 = len(P.bm.verts)
    R = 0.36
    zc = 0.62
    # Respaldo de paja (grueso) y los anillos pintados al frente.
    K.cilindro(P, (0, 0), R, R, -0.06, 0.04, 20, "paja", K.tono(rng, 0.95, 0.04), tapa=True, anillos=1)
    m = len(P.bm.verts)
    P.bm.verts.ensure_lookup_table()
    for i in range(n0, m):
        v = P.bm.verts[i]
        v.co = Vector((v.co.x, v.co.z, v.co.y + zc))  # el cilindro queda con su eje en y
    for k, (r0, r1, sup) in enumerate(((R * 0.78, R * 1.0, "diana_clara"), (R * 0.56, R * 0.78, "diana_oscura"),
                                       (R * 0.3, R * 0.56, "diana_clara"), (0.0, R * 0.3, "diana_oscura"))):
        disco(P, 0, -0.065 - 0.002 * k, zc, r0, r1, sup, (1, 1, 1), lados=20, normal_y=-1)
    # Flechas clavadas.
    for (dx, dz, a) in ((0.08, 0.06, 0.2), (-0.12, -0.1, -0.3), (0.16, -0.18, 0.5)):
        p = Vector((dx, -0.06, zc + dz))
        q = p + Vector((math.sin(a) * 0.08, -0.36, 0.05))
        palo(P, p, q, 0.008, 0.008, "asta", (0.9, 0.9, 0.9), lados=4, tapa=False)
        K.caja(P, (q.x, q.y + 0.03, q.z), (0.004, 0.07, 0.035), "tela", (0.95, 0.95, 0.95), bisel=0.0)
    # Inclinada hacia atrás alrededor del centro.
    girar_x(P, n0, math.radians(-38), (0, 0, zc))
    # Caballete: dos patas adelante y una atrás.
    for s in (-1, 1):
        palo(P, (s * 0.26, -0.12, 0.0), (s * 0.1, 0.12, zc + 0.12), 0.026, 0.022, "madera", K.tono(rng, 0.8, 0.08))
    palo(P, (0.0, 0.5, 0.0), (0.0, 0.16, zc + 0.16), 0.026, 0.022, "madera", K.tono(rng, 0.8, 0.08))
    A2.mover(P, n0, x, y, 0.0, giro)


def dianas():
    """El campo de tiro: dos dianas en el patio, con un fardo de paja y flechas de repuesto."""
    P = K.Pieza("dianas")
    rng = random.Random(1184)
    diana(P, rng, -0.5, 0.0, 0.12)
    diana(P, rng, 0.55, 0.12, -0.18)
    # Un fardo de paja de práctica entre las dos.
    n0 = len(P.bm.verts)
    K.caja(P, (0.0, 0.0, 0.0), (0.42, 0.28, 0.24), "paja", K.tono(rng, 0.92, 0.04), bisel=0.05, rng=rng, tosco=0.01, suave=True)
    for x in (-0.1, 0.1):
        K.caja(P, (x, 0.0, 0.0), (0.02, 0.3, 0.26), "cuerda", (0.75, 0.75, 0.75), bisel=0.005)
    A2.mover(P, n0, 0.05, 0.36, 0.12)
    return P


def cerco():
    """El establo: esquina de cerco de palos y trancas, bebedero con agua y pesebre con forraje."""
    P = K.Pieza("cerco")
    rng = random.Random(1185)
    # Cerco en L: frente (a lo largo de x) y costado izquierdo (a lo largo de y).
    tramos = [((-0.85, -0.1), (0.85, -0.1)), ((-0.85, -0.1), (-0.85, 0.85))]
    for (a, b) in tramos:
        L = math.dist(a, b)
        n = max(2, int(L / 0.42) + 1)
        for i in range(n):
            f = i / (n - 1)
            x, y = a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f
            K.cilindro(P, (x + rng.uniform(-0.01, 0.01), y), 0.035, 0.03, 0.0, 0.62 + rng.uniform(-0.03, 0.03), 7, "madera", K.tono(rng, 0.8, 0.1), tapa=True, anillos=2, ruido=0.06, rng=rng)
        for z in (0.28, 0.52):
            palo(P, (a[0], a[1], z), (b[0], b[1], z + rng.uniform(-0.03, 0.03)), 0.022, 0.02, "madera", K.tono(rng, 0.75, 0.08), lados=6)
    # Bebedero: un tronco ahuecado sobre dos calzas, con el agua.
    bx, by = 0.3, 0.32
    K.caja(P, (bx, by, 0.2), (0.86, 0.3, 0.06), "tablas", K.tono(rng, 0.8, 0.06), bisel=0.01)
    for (dx, dy, sx, sy) in ((0, -0.13, 0.86, 0.04), (0, 0.13, 0.86, 0.04), (-0.41, 0, 0.04, 0.3), (0.41, 0, 0.04, 0.3)):
        K.caja(P, (bx + dx, by + dy, 0.27), (sx, sy, 0.16), "tablas", K.tono(rng, 0.8, 0.06), bisel=0.008)
    K.caja(P, (bx, by, 0.31), (0.78, 0.22, 0.01), "agua", (1, 1, 1), bisel=0.0)
    for dx in (-0.3, 0.3):
        K.caja(P, (bx + dx, by, 0.09), (0.08, 0.34, 0.18), "madera", K.tono(rng, 0.75, 0.08), bisel=0.02)
    # Pesebre: rejilla en V sobre cuatro patas, con el forraje que asoma.
    px, py = -0.42, 0.42
    for (dx, dy) in ((-0.22, -0.12), (0.22, -0.12), (-0.22, 0.12), (0.22, 0.12)):
        K.cilindro(P, (px + dx, py + dy), 0.025, 0.025, 0.0, 0.5, 6, "madera", K.tono(rng, 0.8, 0.08), tapa=True)
    for i in range(7):
        x = px - 0.2 + i * 0.4 / 6
        palo(P, (x, py - 0.04, 0.3), (x, py - 0.2, 0.58), 0.012, 0.012, "madera", (0.8, 0.8, 0.8), lados=4)
        palo(P, (x, py + 0.04, 0.3), (x, py + 0.2, 0.58), 0.012, 0.012, "madera", (0.8, 0.8, 0.8), lados=4)
    K.caja(P, (px, py, 0.5), (0.44, 0.3, 0.2), "paja", K.tono(rng, 0.9, 0.05), bisel=0.08, rng=rng, tosco=0.03, suave=True)
    # Montura (cuero) sobre la tranca del frente.
    K.caja(P, (0.35, -0.1, 0.56), (0.2, 0.16, 0.08), "escudo", K.tono(rng, 0.8, 0.05), bisel=0.03, suave=True)
    return P


def grua():
    """El taller: la cabria en A con el torno, la roldana arriba, la viga colgada y troncos labrados."""
    P = K.Pieza("grua")
    rng = random.Random(1186)
    top = Vector((0.0, 0.05, 1.95))
    pies = [Vector((-0.55, -0.12, 0.0)), Vector((0.55, -0.12, 0.0)), Vector((0.0, 0.75, 0.0))]
    for p in pies:
        palo(P, p, top + (top - p).normalized() * 0.1, 0.045, 0.035, "madera", K.tono(rng, 0.8, 0.08), lados=7, anillos=2, ruido=0.04, rng=rng)
    # Travesaño del torno entre las patas del frente, con el tambor y las manijas.
    z = 0.48
    pa = pies[0].lerp(top, z / top.z)
    pb = pies[1].lerp(top, z / top.z)
    palo(P, pa, pb, 0.03, 0.03, "madera", K.tono(rng, 0.75, 0.06), lados=6)
    palo(P, pa.lerp(pb, 0.3), pa.lerp(pb, 0.7), 0.075, 0.075, "madera", K.tono(rng, 0.8, 0.06), lados=10)
    for f in (0.12, 0.88):
        c = pa.lerp(pb, f)
        palo(P, c + Vector((0, 0.0, -0.17)), c + Vector((0, 0.0, 0.17)), 0.016, 0.016, "madera", (0.7, 0.7, 0.7), lados=4)
    # Amarre arriba y la roldana.
    K.cilindro(P, (top.x, top.y), 0.07, 0.07, top.z - 0.08, top.z + 0.04, 8, "cuerda", (0.8, 0.8, 0.8), tapa=True)
    palo(P, top + Vector((-0.04, -0.1, -0.12)), top + Vector((0.04, -0.1, -0.12)), 0.06, 0.06, "madera", (0.75, 0.75, 0.75), lados=10)
    # La soga: del torno sube a la roldana y baja a la viga colgada.
    soga(P, pa.lerp(pb, 0.5) + Vector((0, -0.07, 0)), top + Vector((0, -0.13, -0.15)), r=0.012, n=2)
    zv = 0.82
    soga(P, top + Vector((0, -0.16, -0.14)), (0.0, -0.18, zv + 0.12), r=0.012, n=2)
    soga(P, (0.0, -0.18, zv + 0.12), (-0.25, -0.18, zv + 0.03), r=0.01, n=1)
    soga(P, (0.0, -0.18, zv + 0.12), (0.25, -0.18, zv + 0.03), r=0.01, n=1)
    K.caja(P, (0.0, -0.18, zv), (0.75, 0.13, 0.13), "tablas", K.tono(rng, 0.85, 0.05), bisel=0.015)
    # Troncos labrados en el suelo (escuadrados) y una piedra en bruto.
    for i, (x, y, g) in enumerate(((0.75, 0.2, 1.45), (0.9, 0.1, 1.62), (0.82, 0.18, 1.55))):
        K.caja(P, (x, y, 0.07 + (0.12 if i == 2 else 0.0)), (0.13, 0.85, 0.12), "tablas", K.tono(rng, 0.85, 0.06), bisel=0.012, giro=g - 1.57)
    K.caja(P, (-0.75, 0.15, 0.12), (0.3, 0.26, 0.24), "piedra", K.tono(rng, 0.85, 0.06), bisel=0.03, rng=rng, tosco=0.02)
    return P


def pila_madera(P=None, rng=None, dx=0.0, dy=0.0, n=(4, 3, 2), largo=1.05, r=0.1):
    """La leñera: troncos apilados en capas, con el corte claro al frente y dos estacas."""
    propia = P is None
    if propia:
        P = K.Pieza("pila_madera")
        rng = random.Random(1187)
    z = 0.0
    for k, cnt in enumerate(n):
        for i in range(cnt):
            # Los troncos van de adelante atrás (a lo largo de y): el corte claro mira a la cámara.
            xo = (i - (cnt - 1) / 2) * r * 2.02
            tronco_x(P, rng, dx + xo, dy + rng.uniform(-0.04, 0.04), z, largo + rng.uniform(-0.08, 0.06), r * rng.uniform(0.9, 1.08), giro=math.pi / 2 + rng.uniform(-0.05, 0.05))
        z += r * 1.72
    if propia:
        for s in (-1, 1):
            K.cilindro(P, (dx + s * (n[0] / 2 * r * 2.05 + 0.05), dy + s * 0.08), 0.03, 0.025, 0.0, 0.55, 6, "madera", K.tono(rng, 0.8, 0.08), tapa=True)
        # Hacha clavada en un tocón.
        K.cilindro(P, (dx + 0.7, dy - 0.25), 0.17, 0.16, 0.0, 0.2, 10, "madera", K.tono(rng, 0.8, 0.08), tapa=False)
        vs = [P.v((dx + 0.7 + math.cos(2 * math.pi * i / 10) * 0.16, dy - 0.25 + math.sin(2 * math.pi * i / 10) * 0.16, 0.2)) for i in range(10)]
        P.cara(vs, "corte", (1, 1, 1), False)
        palo(P, (dx + 0.7, dy - 0.25, 0.2), (dx + 0.62, dy - 0.45, 0.5), 0.018, 0.016, "asta", (0.85, 0.85, 0.85), lados=5)
        K.caja(P, (dx + 0.72, dy - 0.22, 0.24), (0.04, 0.14, 0.1), "hierro", (0.9, 0.9, 0.9), bisel=0.01, giro=0.3)
    return P


def pila_piedra(P=None, rng=None, dx=0.0, dy=0.0, n=14):
    """La mina: bloques de piedra en bruto amontonados."""
    propia = P is None
    if propia:
        P = K.Pieza("pila_piedra")
        rng = random.Random(1188)
    for i in range(n):
        a = rng.uniform(0, 2 * math.pi)
        rr = rng.uniform(0.0, 0.42) if i < n - 4 else rng.uniform(0.0, 0.16)
        s = rng.uniform(0.18, 0.3)
        zb = 0.0 if i < n - 4 else 0.18
        K.caja(P, (dx + math.cos(a) * rr * 1.3, dy + math.sin(a) * rr, zb + s * 0.4), (s * 1.2, s, s * 0.85), "piedra", K.tono(rng, 0.9, 0.12),
               bisel=s * 0.2, giro=rng.uniform(0, 3), rng=rng, tosco=s * 0.1, suave=True)
    if propia:
        # Pico y canasto de acarreo.
        palo(P, (0.62, -0.2, 0.0), (0.5, -0.32, 0.62), 0.018, 0.016, "asta", (0.85, 0.85, 0.85), lados=5)
        K.caja(P, (0.5, -0.32, 0.62), (0.3, 0.04, 0.04), "hierro", (0.9, 0.9, 0.9), bisel=0.01, giro=0.5)
        K.cilindro(P, (-0.62, -0.25), 0.15, 0.2, 0.0, 0.26, 12, "cesto", K.tono(rng, 0.9, 0.05), tapa=False, anillos=2)
        K.cilindro(P, (-0.62, -0.25), 0.18, 0.05, 0.22, 0.3, 10, "piedra", K.tono(rng, 0.85, 0.08), tapa=True)
    return P


def costal(P, rng, x, y, z, giro=0.0, s=1.0):
    K.caja(P, (x, y, z + 0.13 * s), (0.3 * s, 0.22 * s, 0.26 * s), "tela", K.tono(rng, 0.92, 0.06), bisel=0.09 * s, giro=giro, rng=rng, tosco=0.015 * s, suave=True)
    K.cilindro(P, (x, y), 0.05 * s, 0.03 * s, z + 0.24 * s, z + 0.32 * s, 6, "tela", K.tono(rng, 0.85, 0.06), tapa=True)
    K.cilindro(P, (x, y), 0.04 * s, 0.04 * s, z + 0.25 * s, z + 0.27 * s, 6, "cuerda", (0.8, 0.8, 0.8), tapa=False)


def canasto(P, rng, x, y, r=0.2, h=0.28):
    K.cilindro(P, (x, y), r * 0.8, r, 0.0, h, 14, "cesto", K.tono(rng, 0.9, 0.05), tapa=False, anillos=3)
    K.cilindro(P, (x, y), r * 0.97, r * 0.3, h - 0.03, h + r * 0.45, 12, "grano", K.tono(rng, 0.95, 0.05), tapa=True)


def pila_grano(P=None, rng=None, dx=0.0, dy=0.0):
    """El granero: costales, canastos llenos y una vasija."""
    propia = P is None
    if propia:
        P = K.Pieza("pila_grano")
        rng = random.Random(1189)
    for (x, y, z, g) in ((-0.3, 0.1, 0.0, 0.2), (0.02, 0.14, 0.0, -0.1), (0.34, 0.08, 0.0, 0.3), (-0.14, 0.14, 0.26, 0.1), (0.18, 0.12, 0.26, -0.2)):
        costal(P, rng, dx + x, dy + y, z, g)
    canasto(P, rng, dx - 0.5, dy - 0.25)
    canasto(P, rng, dx + 0.05, dy - 0.3, r=0.17, h=0.24)
    if propia:
        # Vasija de barro.
        K.cilindro(P, (dx + 0.52, dy - 0.22), 0.1, 0.17, 0.0, 0.18, 12, "barro", K.tono(rng, 0.9, 0.05), tapa=False, anillos=2)
        K.cilindro(P, (dx + 0.52, dy - 0.22), 0.17, 0.08, 0.18, 0.36, 12, "barro", K.tono(rng, 0.9, 0.05), tapa=False, anillos=2)
        K.cilindro(P, (dx + 0.52, dy - 0.22), 0.08, 0.09, 0.36, 0.42, 12, "barro", K.tono(rng, 0.85, 0.05), tapa=True)
    return P


def pila_mixta():
    """El depósito que recibe todo (los rivales de la IA): troncos, piedras y costales."""
    P = K.Pieza("pila_mixta")
    rng = random.Random(1190)
    pila_madera(P, rng, dx=-0.45, dy=0.05, n=(3, 2), largo=0.8, r=0.09)
    pila_piedra(P, rng, dx=0.45, dy=0.1, n=8)
    costal(P, rng, 0.0, -0.3, 0.0, 0.2)
    costal(P, rng, 0.22, -0.34, 0.0, -0.3, s=0.9)
    canasto(P, rng, -0.22, -0.38, r=0.15, h=0.22)
    return P


SENALES = {"mastil": mastil, "fogon": fogon, "armero": armero, "dianas": dianas, "cerco": cerco, "grua": grua,
           "pila_madera": pila_madera, "pila_piedra": pila_piedra, "pila_grano": pila_grano, "pila_mixta": pila_mixta}


def main():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    vista_dir = None
    for a in args:
        if a.startswith("--vista="):
            vista_dir = a.split("=", 1)[1]
    os.makedirs(SALIDA, exist_ok=True)
    K.limpiar()
    obs = []
    x = 0.0
    for nombre, fn in SENALES.items():
        P = fn()
        K.hornear_ao(P, dist=0.35, fuerza=0.8)
        ob = K.a_objeto(P, x=0.0)
        obs.append(ob)
        tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
        print("SENAL %s: %d triángulos" % (nombre, tris))
    ruta = os.path.join(SALIDA, "senales.glb")
    K.exportar(ruta)
    print("GLB", ruta)
    if vista_dir:
        os.makedirs(vista_dir, exist_ok=True)
        for i, ob in enumerate(obs):
            ob.location.x = i * 2.6
        K.vista(os.path.join(vista_dir, "senales.png"), obs)


if __name__ == "__main__":
    main()
