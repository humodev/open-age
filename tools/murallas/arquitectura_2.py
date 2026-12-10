"""Segunda tanda de edificios hechos a mano en Blender (proceso/100, «Segunda tanda»).

    blender -b --factory-startup -P tools/murallas/arquitectura_2.py -- [--modelo=ollantaytambo,fasil] [--vista=dir]

Mismas piezas que tools/murallas/arquitectura.py y el kit de murallas (piedra biselada, revoque
gastado, oclusión horneada en el color por vértice, superficies con nombre que el juego pinta con
las capas de material real). Cada modelo es ancho y bajo, para la huella que le toca (4×4), y
lo sagrado va sin la superficie «equipo».

  ollantaytambo   la maravilla inca: andenes de pirca con la escalera, la portada trapezoidal, el
                  muro de los seis monolitos rosados (sagrado, sin color), bloques sin terminar y
                  dos salas de pirca con techo de ichu (cortinas del equipo en las puertas)
  fasil           el castillo de Fasilädäs (Gondar): dos pisos de piedra parda, torres redondas
                  con cúpula en las esquinas, la torre cuadrada alta, almenas, ventanas en arco,
                  toldos y gallardete del equipo
  toqui_ruka      la ruka grande del toqui con el techo de paja hasta el suelo, y los
                  lanceros: varas de colihue en caballetes con banderolas del equipo
  weichan         el campo del gran weichan: ramada redonda de postes con techo cónico de paja,
                  ruedo de troncos para sentarse alrededor del fogón y el anillo de lanzas de
                  colihue con banderolas del equipo
  harar_mezquita  mezquita de Harar: sala encalada de techo plano con pretil y gárgolas de
                  madera, puerta en arco, alminar cuadrado; sin color del equipo y sin símbolos
                  (sagrada)
Ejes: x a lo largo, el frente mira a -y, z arriba; suelo en z = 0. Lado mayor ≈ 1.
"""
import math
import os
import random
import sys

from mathutils import Vector, noise

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_murallas as K  # noqa: E402
import arquitectura as A  # noqa: E402

PIRCA = {"aparejo": "pirca", "piedra_cm": [2.2, 3.8], "junta_cm": 0.3, "bisel_cm": 0.35, "abombado_cm": 0.35, "rustico": 0.9}
FINA = {"aparejo": "poligonal", "piedra_cm": [2.6, 4.0], "junta_cm": 0.12, "bisel_cm": 0.4, "abombado_cm": 0.4, "rustico": 0.08}
PARDA = {"aparejo": "tosca", "piedra_cm": [1.5, 2.5], "junta_cm": 0.22, "bisel_cm": 0.26, "abombado_cm": 0.22, "rustico": 0.7}
HARAR = {"aparejo": "pirca", "piedra_cm": [1.5, 2.6], "junta_cm": 0.22, "bisel_cm": 0.24, "abombado_cm": 0.2, "rustico": 0.7, "revoque_pct": 86}
ROSA = (1.0, 0.8, 0.74)  # la riolita rosada de los monolitos (multiplica el color de la piedra)


# ------------------------------------------------------------------ Ayudas

def mover(P, n0, dx=0.0, dy=0.0, dz=0.0, giro=0.0):
    """Gira en z y traslada lo que se armó desde el vértice n0."""
    P.bm.verts.ensure_lookup_table()
    c, s = math.cos(giro), math.sin(giro)
    for i in range(n0, len(P.bm.verts)):
        v = P.bm.verts[i]
        x, y, z = v.co
        v.co = Vector((x * c - y * s + dx, x * s + y * c + dy, z + dz))


def acostar(P, n0, giro=0.0, dx=0.0, dy=0.0, dz=0.0):
    """Lo armado en vertical (a lo largo de z) queda acostado a lo largo de x, girado en z."""
    P.bm.verts.ensure_lookup_table()
    fs = set()
    for i in range(n0, len(P.bm.verts)):
        v = P.bm.verts[i]
        x, y, z = v.co
        v.co = Vector((z, y, -x))
        fs.update(v.link_faces)
    mover(P, n0, dx, dy, dz, giro)


def caja_muros(P, rec, rng, cx, cy, ancho, fondo, z0, z1, vanos_frente=(), vanos_costado=(), vanos_fondo=(), sup="piedra", pct=None, semilla=0, tapa=True, jambas="piedra", tapa_sup="tierra"):
    """Cuatro caras de mampostería alrededor de (cx, cy), el frente a -y, con vanos por cara."""
    caras = [
        ((cx - ancho / 2, cy - fondo / 2, 0), (1, 0, 0), (0, -1, 0), ancho, vanos_frente),
        ((cx + ancho / 2, cy + fondo / 2, 0), (-1, 0, 0), (0, 1, 0), ancho, vanos_fondo),
        ((cx + ancho / 2, cy - fondo / 2, 0), (0, 1, 0), (1, 0, 0), fondo, vanos_costado),
        ((cx - ancho / 2, cy + fondo / 2, 0), (0, -1, 0), (-1, 0, 0), fondo, vanos_costado),
    ]
    for k, (o, eu, en, L, vs) in enumerate(caras):
        m = A.mapa_cara(o, eu, en)
        A.pared(P, rec, rng, m, 0.0, L, z0, z1, vanos=vs, pct=pct, sup=sup, semilla=semilla + k * 3.3)
        for (a, b, za, zb, r) in vs:
            A.jamba(P, m, a, b, za, zb, 0.03, jambas, (0.75, 0.75, 0.75), arco=r)
            # Fondo oscuro del vano (el interior).
            c = m((a + b) / 2, (za + zb) / 2, -0.03)
            w = b - a
            hz = zb - za + r
            K.caja(P, (c.x, c.y, za + hz / 2), (w if abs(eu[0]) > 0.5 else 0.004, 0.004 if abs(eu[0]) > 0.5 else w, hz), "oscuro", (1, 1, 1), bisel=0.0)
    if tapa:
        K._plano(P, (cx - ancho / 2, cy - fondo / 2, z1), (cx + ancho / 2, cy - fondo / 2, z1), (cx + ancho / 2, cy + fondo / 2, z1), (cx - ancho / 2, cy + fondo / 2, z1), tapa_sup, (0.8, 0.8, 0.8), Vector((0, 0, 1)))
    return caras


def torre_redonda(P, rec, rng, cx, cy, r, z0, H, sup="piedra", pct=None, semilla=0):
    C = 2 * math.pi * r
    def mapa(u, z, d):
        a = u / r
        return Vector((cx + math.cos(a) * (r + d), cy + math.sin(a) * (r + d), z))
    if (pct if pct is not None else rec.get("revoque_pct", 0)) > 0:
        A.pared(P, rec, rng, mapa, 0.0, C, z0, H, pct=pct, sup=sup, semilla=semilla)
    else:
        K.cara_muro(P, rec, rng, mapa, 0.0, z0, C, H, envolver=True, sup_piedra=sup, pct=0, semilla=semilla)
        dn = -(rec["bisel_cm"] / 100.0 * 0.7 + 0.004)
        lados = 20
        for i in range(lados):
            u0, u1 = C * i / lados, C * (i + 1) / lados
            f = P.cara([P.v(mapa(u0, z0, dn)), P.v(mapa(u1, z0, dn)), P.v(mapa(u1, H, dn)), P.v(mapa(u0, H, dn))], "junta", (0.75, 0.75, 0.75), False)
            K._mirar(f, mapa, (u0 + u1) / 2, z0)


def cupula(P, cx, cy, r, z0, sup, t, alto=1.0, lados=16, pico=True):
    """Cúpula de media esfera (alto: proporción de la altura) con un remate liso."""
    n = 6
    filas = []
    for k in range(n + 1):
        a = (math.pi / 2) * k / n
        rr = r * math.cos(a)
        z = z0 + r * alto * math.sin(a)
        if k == n:
            filas.append([P.v((cx, cy, z))])
            continue
        filas.append([P.v((cx + math.cos(2 * math.pi * i / lados) * rr, cy + math.sin(2 * math.pi * i / lados) * rr, z)) for i in range(lados)])
    for k in range(n):
        for i in range(lados):
            j = (i + 1) % lados
            if k == n - 1:
                f = P.cara([filas[k][i], filas[k][j], filas[n][0]], sup, t, True)
            else:
                f = P.cara([filas[k][i], filas[k][j], filas[k + 1][j], filas[k + 1][i]], sup, t, True)
            if f is not None:
                f.normal_update()
                c = f.calc_center_median()
                if f.normal.dot(c - Vector((cx, cy, z0))) < 0:
                    f.normal_flip()
    if pico:
        K.cilindro(P, (cx, cy), r * 0.08, r * 0.02, z0 + r * alto - 0.004, z0 + r * alto + r * 0.35, 6, "piedra", (0.8, 0.8, 0.8), tapa=True)


def bandera(P, x, y, z0, h, rng, ancho=0.06, alto=0.035):
    """Mástil con un gallardete del equipo que flamea hacia +x."""
    K.cilindro(P, (x, y), 0.004, 0.003, z0, z0 + h, 5, "tablas", (0.6, 0.6, 0.6), tapa=True)
    nx = 5
    arriba, abajo = [], []
    for i in range(nx + 1):
        s = i / nx
        ondas = 0.008 * math.sin(s * 5.0 + 0.6) * s
        aa = alto * (1 - 0.65 * s)
        arriba.append(P.v((x + 0.004 + ancho * s, y + ondas, z0 + h - 0.004)))
        abajo.append(P.v((x + 0.004 + ancho * s, y + ondas, z0 + h - 0.004 - aa)))
    for i in range(nx):
        P.cara([abajo[i], abajo[i + 1], arriba[i + 1], arriba[i]], "equipo", (0.95, 0.95, 0.95), True)
        P.cara([arriba[i], arriba[i + 1], abajo[i + 1], abajo[i]], "equipo", (0.85, 0.85, 0.85), True)


def banderola(P, x, y, z, rng, largo=0.04):
    """Banderola chica del equipo en la punta de una lanza (triángulo con ondas, dos caras)."""
    a = rng.uniform(0, math.tau)
    d = Vector((math.cos(a), math.sin(a), 0))
    p0 = Vector((x, y, z))
    p1 = Vector((x, y, z - 0.03))
    p2 = p0 + d * largo + Vector((0, 0, -0.012))
    m = (p0 + p2) / 2 + Vector((-d.y, d.x, 0)) * 0.006
    vs = [P.v(p0), P.v(m), P.v(p2), P.v(p1)]
    P.cara(vs, "equipo", (0.95, 0.95, 0.95), True)
    P.cara([P.v(p1), P.v(p2), P.v(m), P.v(p0)], "equipo", (0.85, 0.85, 0.85), True)


def lanza(P, x, y, h, rng, incl=(0.0, 0.0), pendon=True):
    """Lanza de colihue (caña con nudos) con la moharra de hierro; incl: punta corrida (dx, dy)."""
    n0 = len(P.bm.verts)
    K.cilindro(P, (0, 0), 0.0045, 0.0036, 0.0, h, 5, "cana", K.tono(rng, 0.9, 0.08), tapa=False, anillos=3)
    K.cilindro(P, (0, 0), 0.0028, 0.0, h, h + 0.022, 4, "hierro", (0.9, 0.9, 0.9), tapa=False)
    P.bm.verts.ensure_lookup_table()
    for i in range(n0, len(P.bm.verts)):
        v = P.bm.verts[i]
        f = v.co.z / (h + 0.022)
        v.co.x += x + incl[0] * f
        v.co.y += y + incl[1] * f
    if pendon:
        banderola(P, x + incl[0] * (h - 0.01) / (h + 0.022), y + incl[1] * (h - 0.01) / (h + 0.022), h - 0.006, rng)


def tronco(P, x, y, z, largo, r, giro, rng, sup="madera"):
    """Tronco acostado (para sentarse, o la leña), con el corte claro en las puntas."""
    n0 = len(P.bm.verts)
    t = K.tono(rng, 0.85, 0.1)
    K.cilindro(P, (0, 0), r, r * 0.95, -largo / 2, largo / 2, 7, sup, t, tapa=True, anillos=2, ruido=0.08, rng=rng)
    acostar(P, n0, giro, x, y, z + r * 0.9)


# ------------------------------------------------------------------ Ollantaytambo

def sala_ichu(P, rng, ancho, fondo, alto, equipo=True):
    """Sala inca de pirca con una o dos puertas trapezoidales y techo de ichu a cuatro aguas,
    armada en el origen (el frente a -y)."""
    caja_muros(P, PIRCA, rng, 0.0, 0.0, ancho, fondo, -0.01, alto, semilla=rng.random() * 9)
    puertas = [0.0] if ancho < 0.2 else [-ancho * 0.22, ancho * 0.22]
    for u in puertas:
        per = [(-0.022, 0.0), (0.022, 0.0), (0.016, 0.085), (-0.016, 0.085)]
        n0 = len(P.bm.verts)
        K.prisma(P, per, -0.006, 0.003, "oscuro", (1, 1, 1), bisel=0.0)
        mover(P, n0, u, -fondo / 2, 0.0)
        K.caja(P, (u, -fondo / 2 - 0.004, 0.092), (0.056, 0.016, 0.014), "piedra", K.tono(rng, 0.95, 0.04), bisel=0.004, rng=rng, tosco=0.001, suave=True)
        if equipo:
            # Cortina de lana del equipo, recogida a un costado.
            n0 = len(P.bm.verts)
            K.pano(P, u + 0.004, fondo / 2 + 0.002, 0.082, 0.03, 0.06, rng)
            K._espejo_y(P, n0)
    A.paja(P, ancho, fondo, alto - 0.006, math.radians(52), 0.03, rng, grosor=0.035)


def ollantaytambo():
    """La maravilla inca en 4×4: andenes de pirca, la escalera, el templo de los monolitos."""
    P = K.Pieza("modelo")
    rng = random.Random(6006)
    n_and, h_and, paso = 5, 0.07, 0.082
    fondo_y = 0.46
    anchos = [0.98 - 0.045 * k for k in range(n_and)]
    ys = [-0.45 + paso * k for k in range(n_and)]
    for k in range(n_and):
        W, y0 = anchos[k], ys[k]
        zb, zt = k * h_and - (0.012 if k == 0 else 0.0), (k + 1) * h_and
        # Frente del andén (pirca), costados (desde el andén de abajo) y el fondo liso.
        A.pared(P, PIRCA, rng, A.mapa_cara((-W / 2, y0, 0), (1, 0, 0), (0, -1, 0)), 0.0, W, zb, zt, pct=0, semilla=k * 1.7)
        for s in (-1, 1):
            o = (s * W / 2, y0 if s > 0 else fondo_y, 0)
            A.pared(P, PIRCA, rng, A.mapa_cara(o, (0, s, 0), (s, 0, 0)), 0.0, fondo_y - y0, zb, zt, pct=0, semilla=k * 2.9 + s)
        K._plano(P, (-W / 2, fondo_y, zb), (W / 2, fondo_y, zb), (W / 2, fondo_y, zt), (-W / 2, fondo_y, zt), "piedra", (0.7, 0.7, 0.7), Vector((0, 1, 0)))
        # Lajas de remate en el borde y la tierra de cultivo arriba (en U alrededor del andén de arriba).
        u = -W / 2
        while u < W / 2 - 0.01:
            w = rng.uniform(0.035, 0.06)
            b = min(W / 2, u + w)
            K.caja(P, ((u + b) / 2, y0 + 0.008, zt + 0.004), (b - u - 0.003, 0.024, 0.01), "piedra", K.tono(rng, 0.92, 0.1), bisel=0.003, rng=rng, tosco=0.0015, suave=True)
            u = b
        tierra = K.tono(rng, 0.95, 0.06)
        if k + 1 < n_and:
            W2, y1 = anchos[k + 1], ys[k + 1]
            quads = [(-W / 2, y0 + 0.02, W / 2, y1), (-W / 2, y1, -W2 / 2, fondo_y), (W2 / 2, y1, W / 2, fondo_y)]
        else:
            quads = [(-W / 2, y0 + 0.02, W / 2, fondo_y)]
        for (x0, ya, x1, yb) in quads:
            nx, ny = max(1, int((x1 - x0) / 0.06)), max(1, int((yb - ya) / 0.06))
            for i in range(nx):
                for j in range(ny):
                    xa, xb = x0 + (x1 - x0) * i / nx, x0 + (x1 - x0) * (i + 1) / nx
                    yA, yB = ya + (yb - ya) * j / ny, ya + (yb - ya) * (j + 1) / ny
                    vs = [P.v((xx, yy, zt + 0.003 + 0.004 * noise.noise(Vector((xx * 17, yy * 17, k))))) for (xx, yy) in ((xa, yA), (xb, yA), (xb, yB), (xa, yB))]
                    P.cara(vs, "tierra", (tierra[0] * (0.9 + 0.1 * noise.noise(Vector((xa * 9, yA * 9, 2.0)))), tierra[1], tierra[2]), True)
        # La escalera de piedra al medio, que sale del frente del andén.
        pasos = 4
        for i in range(pasos):
            zt_i = k * h_and + (i + 1) * h_and / pasos
            yy0 = y0 - 0.06 + i * 0.06 / pasos
            K.caja(P, (0.0, (yy0 + y0) / 2, (k * h_and + zt_i) / 2 - 0.004), (0.085, y0 - yy0, zt_i - k * h_and + 0.008), "piedra", K.tono(rng, 0.9, 0.08), bisel=0.004, rng=rng, tosco=0.0015, suave=True)
        for s in (-1, 1):
            K.caja(P, (s * 0.05, y0 - 0.03, k * h_and + h_and * 0.55), (0.014, 0.064, h_and * 1.1), "piedra", K.tono(rng, 0.85, 0.08), bisel=0.004, rng=rng, tosco=0.002, suave=True)
    zt = n_and * h_and
    yt = ys[-1]
    # Portada trapezoidal de piedra fina arriba de la escalera (jambas monolíticas y dintel).
    for s in (-1, 1):
        n0 = len(P.bm.verts)
        K.prisma(P, [(0.0, 0.0), (0.024, 0.0), (0.02 - 0.012, 0.115), (-0.012, 0.115)], -0.016, 0.016, "piedra", K.tono(rng, 0.98, 0.03), bisel=0.003)
        if s < 0:
            P.bm.verts.ensure_lookup_table()
            for i in range(n0, len(P.bm.verts)):
                P.bm.verts[i].co.x = -P.bm.verts[i].co.x
            for f in {f for i in range(n0, len(P.bm.verts)) for f in P.bm.verts[i].link_faces}:
                f.normal_flip()
        mover(P, n0, s * 0.036, yt + 0.06, zt)
    K.caja(P, (0.0, yt + 0.06, zt + 0.125), (0.1, 0.036, 0.022), "piedra", K.tono(rng, 0.98, 0.03), bisel=0.004)
    # El templo: zócalo de piedra fina y el muro de los seis monolitos con las lajas entre ellos.
    yM = 0.25
    A.pared(P, FINA, rng, A.mapa_cara((-0.25, yM - 0.04, 0), (1, 0, 0), (0, -1, 0)), 0.0, 0.5, zt - 0.005, zt + 0.035, pct=0, semilla=41)
    K.caja(P, (0.0, yM + 0.01, zt + 0.015), (0.5, 0.1, 0.04), "junta", (0.6, 0.6, 0.6), bisel=0.0)
    x = -0.235
    for i, (w, h) in enumerate(((0.068, 0.17), (0.074, 0.19), (0.082, 0.2), (0.078, 0.195), (0.07, 0.18), (0.066, 0.165))):
        t = K.tono(rng, 1.0, 0.04)
        t = (t[0] * ROSA[0], t[1] * ROSA[1], t[2] * ROSA[2])
        K.caja(P, (x + w / 2, yM, zt + 0.035 + h / 2), (w, 0.055, h), "piedra", t, bisel=0.007, rng=rng, tosco=0.0015, suave=True)
        # Las protuberancias de tallado al pie (las que quedaron sin quitar).
        K.caja(P, (x + w / 2, yM - 0.03, zt + 0.06), (0.012, 0.01, 0.01), "piedra", t, bisel=0.003)
        x += w
        if i < 5:
            K.caja(P, (x + 0.004, yM + 0.004, zt + 0.035 + h / 2 - 0.006), (0.008, 0.05, h - 0.012), "piedra", (t[0] * 0.92, t[1] * 0.88, t[2] * 0.86), bisel=0.002)
            x += 0.008
    # Bloques sin terminar (las «piedras cansadas») en la plataforma y en un andén.
    for (bx, by, bz, sx, sy, sz, g) in ((0.2, 0.02, zt, 0.09, 0.05, 0.045, 0.3), (-0.26, 0.05, zt, 0.07, 0.06, 0.05, -0.5), (0.32, 0.17, zt, 0.06, 0.05, 0.04, 1.1),
                                        (0.36, ys[2] + 0.03, 3 * h_and, 0.08, 0.045, 0.04, 0.2), (-0.38, ys[1] + 0.035, 2 * h_and, 0.06, 0.05, 0.035, -0.3)):
        t = K.tono(rng, 0.95, 0.05)
        K.caja(P, (bx, by, bz + sz / 2), (sx, sy, sz), "piedra", (t[0] * ROSA[0], t[1] * ROSA[1], t[2] * ROSA[2]), bisel=0.008, giro=g, rng=rng, tosco=0.004, suave=True)
    # Dos salas de pirca con techo de ichu a los costados de la plataforma (sin lo sagrado).
    for s in (-1, 1):
        n0 = len(P.bm.verts)
        sala_ichu(P, rng, 0.16, 0.12, 0.085, equipo=True)
        mover(P, n0, s * 0.32, 0.34, zt, giro=0.0)
    return P


# ------------------------------------------------------------------ Fasil Gəbbi



def fasil():
    P = K.Pieza("modelo")
    rng = random.Random(7007)
    ancho, fondo = 0.5, 0.3
    H1, H2 = 0.13, 0.25          # entrepiso y techo
    v_frente = [(0.06, 0.1, 0.035, 0.085, 0.02), (0.4, 0.44, 0.035, 0.085, 0.02),
                (0.06, 0.1, H1 + 0.035, H1 + 0.075, 0.02), (0.15, 0.19, H1 + 0.035, H1 + 0.075, 0.02),
                (0.31, 0.35, H1 + 0.035, H1 + 0.075, 0.02), (0.4, 0.44, H1 + 0.035, H1 + 0.075, 0.02),
                (0.22, 0.28, 0.0, 0.085, 0.03)]
    v_costado = [(0.08, 0.12, H1 + 0.035, H1 + 0.075, 0.02), (0.18, 0.22, H1 + 0.035, H1 + 0.075, 0.02), (0.13, 0.17, 0.035, 0.085, 0.02)]
    caja_muros(P, PARDA, rng, 0.0, 0.0, ancho, fondo, -0.01, H2, vanos_frente=v_frente, vanos_costado=v_costado,
               vanos_fondo=[(0.1, 0.14, H1 + 0.035, H1 + 0.075, 0.02), (0.36, 0.4, H1 + 0.035, H1 + 0.075, 0.02)], semilla=3)
    mf = A.mapa_cara((-ancho / 2, -fondo / 2, 0), (1, 0, 0), (0, -1, 0))
    A.puerta_tablas(P, mf, 0.22, 0.28, 0.0, 0.085, rng, fondo=0.02, arco=0.03)
    # Impostas: la faja de piedra clara del entrepiso y la cornisa.
    for (z, h) in ((H1, 0.012), (H2, 0.016)):
        for (cx, cy, sx, sy) in ((0, -fondo / 2 - 0.004, ancho + 0.01, 0.012), (0, fondo / 2 + 0.004, ancho + 0.01, 0.012), (-ancho / 2 - 0.004, 0, 0.012, fondo + 0.01), (ancho / 2 + 0.004, 0, 0.012, fondo + 0.01)):
            K.caja(P, (cx, cy, z), (sx, sy, h), "piedra", K.tono(rng, 1.12, 0.03), bisel=0.003)
    # Arcos de piedra clara sobre las ventanas del frente.
    for (a, b, za, zb, r) in v_frente:
        cu = (a + b) / 2
        p = mf(cu, zb + r * 0.75, 0.004)
        K.caja(P, (p.x, p.y, p.z), (b - a + 0.014, 0.008, 0.01), "piedra", K.tono(rng, 1.15, 0.03), bisel=0.002)
    # Almenas toscas en el pretil.
    def almenas(x0, y0, x1, y1, z):
        L = math.hypot(x1 - x0, y1 - y0)
        n = max(2, int(L / 0.034))
        for i in range(n):
            f = (i + 0.5) / n
            K.caja(P, (x0 + (x1 - x0) * f, y0 + (y1 - y0) * f, z + 0.014), (0.017, 0.017, 0.026), "piedra", K.tono(rng, 0.95, 0.1), bisel=0.003, rng=rng, tosco=0.0015, suave=True)
    for (x0, y0, x1, y1) in ((-ancho / 2, -fondo / 2, ancho / 2, -fondo / 2), (-ancho / 2, fondo / 2, ancho / 2, fondo / 2), (-ancho / 2, -fondo / 2, -ancho / 2, fondo / 2), (ancho / 2, -fondo / 2, ancho / 2, fondo / 2)):
        almenas(x0, y0, x1, y1, H2 + 0.008)
    # Torres redondas con cúpula en las esquinas (la de atrás a la derecha es la torre cuadrada).
    rt = 0.05
    for (sx, sy) in ((-1, -1), (1, -1), (-1, 1)):
        cx, cy = sx * ancho / 2, sy * fondo / 2
        Ht = H2 + 0.05
        torre_redonda(P, PARDA, rng, cx, cy, rt, -0.01, Ht, semilla=sx * 3 + sy)
        K.cilindro(P, (cx, cy), rt + 0.008, rt + 0.008, Ht - 0.004, Ht + 0.01, 16, "piedra", K.tono(rng, 1.1, 0.03), tapa=True)
        cupula(P, cx, cy, rt * 0.86, Ht + 0.01, "revoque", K.tono(rng, 0.95, 0.04), alto=1.05)
        for k in range(3):
            a = math.atan2(sy, sx) + (k - 1) * 0.9
            p = Vector((cx + math.cos(a) * (rt + 0.002), cy + math.sin(a) * (rt + 0.002), H1 + 0.06))
            K.caja(P, (p.x, p.y, p.z), (0.014, 0.014, 0.04), "oscuro", (1, 1, 1), bisel=0.0, giro=a)
    # La torre cuadrada alta (el mirador de Fasilädäs) con su pretil almenado.
    tx, ty, tl, Ht = ancho / 2 - 0.05, fondo / 2 - 0.05, 0.14, 0.44
    caja_muros(P, PARDA, rng, tx, ty, tl, tl, H2 - 0.01, Ht,
               vanos_frente=[(0.05, 0.09, H2 + 0.06, H2 + 0.1, 0.02)], vanos_costado=[(0.05, 0.09, H2 + 0.06, H2 + 0.1, 0.02), (0.05, 0.09, H2 + 0.13, H2 + 0.16, 0.0)], semilla=8)
    K.caja(P, (tx, ty, Ht), (tl + 0.016, tl + 0.016, 0.014), "piedra", K.tono(rng, 1.1, 0.03), bisel=0.003)
    for (x0, y0, x1, y1) in ((tx - tl / 2, ty - tl / 2, tx + tl / 2, ty - tl / 2), (tx - tl / 2, ty + tl / 2, tx + tl / 2, ty + tl / 2), (tx - tl / 2, ty - tl / 2, tx - tl / 2, ty + tl / 2), (tx + tl / 2, ty - tl / 2, tx + tl / 2, ty + tl / 2)):
        almenas(x0, y0, x1, y1, Ht + 0.006)
    # El techo plano de la sala y su terraza (losa con grosor).
    K.caja(P, (-0.03, 0.0, H2 + 0.004), (ancho - 0.02, fondo - 0.02, 0.01), "tierra", (0.85, 0.85, 0.85), bisel=0.0)
    # Toldos del equipo sobre dos ventanas del piso alto y un gallardete en la torre.
    for u in (0.17, 0.33):
        A.toldo(P, -ancho / 2 + u, -fondo / 2 - 0.004, H1 + 0.095, 0.06, 0.03, rng)
    bandera(P, tx, ty, Ht + 0.01, 0.12, rng, ancho=0.07, alto=0.04)
    # Escalera exterior al piso alto (de piedra) en el costado izquierdo.
    for i in range(6):
        K.caja(P, (-ancho / 2 - 0.03, -0.1 + i * 0.03, (i + 1) * 0.022 / 2), (0.05, 0.03, (i + 1) * 0.022), "piedra", K.tono(rng, 0.9, 0.08), bisel=0.003, rng=rng, tosco=0.001, suave=True)
    return P


# ------------------------------------------------------------------ Mapuches

def ruka(P, rng, a, b, H, puerta=True):
    """Ruka oval con el techo de paja hasta el suelo, en hileras escalonadas, cumbrera redondeada,
    el borde deshilachado y la puerta baja al frente (-y), en el origen."""
    lados, filas = 28, 9
    t0 = K.tono(rng, 0.95, 0.04)
    anillos = []
    for k in range(filas + 1):
        s = k / filas
        # Perfil: casi vertical al pie, redondeado arriba (la cumbrera algo alargada en x).
        r = math.cos(s * math.pi / 2) ** 0.75
        hil = 1.0 + 0.035 * (1 - (s * 5) % 1.0) * (1 - s)   # hileras de paja escalonadas
        z = H * math.sin(s * math.pi / 2) ** 0.9 + (0.0 if k else -0.004)
        fila = []
        for i in range(lados):
            th = 2 * math.pi * i / lados
            cx = math.cos(th) * (a * r * hil + 0.25 * a * s * (1 - s))
            cy = math.sin(th) * b * r * hil
            if k == 0:
                z_i = 0.004 + 0.008 * noise.noise(Vector((cx * 21, cy * 21, 3.0)))
                cx *= 1.03
                cy *= 1.03
            else:
                z_i = z
            fila.append(P.v((cx, cy, z_i)))
        anillos.append(fila)
    for k in range(filas):
        for i in range(lados):
            j = (i + 1) % lados
            sh = 0.75 + 0.25 * (k / filas)
            f = P.cara([anillos[k][i], anillos[k][j], anillos[k + 1][j], anillos[k + 1][i]], "paja", (t0[0] * sh, t0[1] * sh, t0[2] * sh), True)
            if f is not None:
                f.normal_update()
                c = f.calc_center_median()
                if f.normal.dot(Vector((c.x, c.y, c.z - H * 0.3))) < 0:
                    f.normal_flip()
    # Fleco del borde: mechones colgando hacia afuera.
    for i in range(0, lados, 1):
        th = 2 * math.pi * (i + 0.5) / lados
        x, y = math.cos(th) * a * 1.04, math.sin(th) * b * 1.04
        K.caja(P, (x, y, 0.012), (0.018, 0.012, 0.02), "paja", (t0[0] * 0.7, t0[1] * 0.7, t0[2] * 0.7), bisel=0.004, giro=th + math.pi / 2, rng=rng, tosco=0.003, suave=True)
    # Cumbrera atada con varas y las dos aberturas del humo en las puntas.
    K.caja(P, (0, 0, H + 0.004), (a * 0.5, 0.02, 0.014), "paja", (t0[0] * 0.8, t0[1] * 0.8, t0[2] * 0.75), bisel=0.005)
    for s in (-1, 1):
        K.caja(P, (s * a * 0.26, 0, H - 0.006), (0.012, 0.016, 0.012), "oscuro", (1, 1, 1), bisel=0.0)
    if puerta:
        K.caja(P, (0, -b * 0.97, 0.04), (0.05, 0.03, 0.08), "oscuro", (1, 1, 1), bisel=0.0)
        # Alero de la puerta (paja) y dos horcones.
        K.caja(P, (0, -b * 1.0 - 0.012, 0.088), (0.08, 0.05, 0.014), "paja", (t0[0] * 0.85, t0[1] * 0.85, t0[2] * 0.8), bisel=0.005, rng=rng, tosco=0.002, suave=True)
        for s in (-1, 1):
            K.cilindro(P, (s * 0.034, -b - 0.03), 0.0045, 0.004, 0.0, 0.084, 6, "madera", K.tono(rng, 0.85, 0.1), tapa=True)


def caballete_lanzas(P, rng, x, y, giro, n=7):
    """Dos horcones con una vara atravesada y las lanzas de colihue apoyadas (con banderolas)."""
    n0 = len(P.bm.verts)
    L = 0.02 * n + 0.04
    for s in (-1, 1):
        K.cilindro(P, (s * L / 2, 0), 0.005, 0.0045, 0.0, 0.12, 6, "madera", K.tono(rng, 0.85, 0.1), tapa=True)
        for d in (-1, 1):
            K.cilindro(P, (s * L / 2 + d * 0.005, 0), 0.003, 0.003, 0.11, 0.135, 5, "madera", K.tono(rng, 0.85, 0.1), tapa=True)
    m = len(P.bm.verts)
    K.cilindro(P, (0, 0), 0.0035, 0.0035, -L / 2 - 0.01, L / 2 + 0.01, 6, "madera", K.tono(rng, 0.8, 0.1), tapa=True)
    acostar(P, m, 0.0, 0.0, 0.0, 0.118)
    for i in range(n):
        u = -L / 2 + 0.02 + i * (L - 0.04) / max(1, n - 1)
        lanza(P, u + rng.uniform(-0.004, 0.004), 0.035, 0.34, rng, incl=(rng.uniform(-0.01, 0.01), -0.11), pendon=(i % 2 == 0))
    mover(P, n0, x, y, 0.0, giro)


def toqui_ruka():
    """Malón del toqui: la ruka grande del toqui, los caballetes de lanzas y el fogón de afuera."""
    P = K.Pieza("modelo")
    rng = random.Random(8008)
    n0 = len(P.bm.verts)
    ruka(P, rng, 0.36, 0.24, 0.34)
    mover(P, n0, -0.06, 0.1, 0.0)
    caballete_lanzas(P, rng, 0.3, -0.2, 0.35, n=7)
    caballete_lanzas(P, rng, -0.3, -0.3, -0.25, n=6)
    # Monturas y pellones sobre una vara (cuero) y leña.
    for i in range(3):
        K.caja(P, (0.3 + i * 0.045, 0.26, 0.05), (0.035, 0.05, 0.02), "cuerda", K.tono(rng, 0.7, 0.1), bisel=0.006, rng=rng, tosco=0.002, suave=True)
    tronco(P, 0.36, 0.26, 0.0, 0.18, 0.006, 0.0, rng)
    for (x, y, g) in ((0.02, -0.3, 0.3), (0.06, -0.29, -0.5), (0.04, -0.32, 1.4)):
        tronco(P, x, y, 0.0, 0.08, 0.008, g, rng)
    for i in range(7):
        a = 2 * math.pi * i / 7
        K.caja(P, (0.04 + math.cos(a) * 0.035, -0.3 + math.sin(a) * 0.035, 0.006), (0.016, 0.014, 0.012), "piedra", K.tono(rng, 0.85, 0.1), bisel=0.004, rng=rng, tosco=0.002, suave=True)
    return P


def weichan():
    """El campo del gran weichan: ramada de postes con techo cónico de paja, ruedo de troncos,
    fogón y el anillo de lanzas de colihue (banderolas del equipo)."""
    P = K.Pieza("modelo")
    rng = random.Random(9009)
    R, n_post, z_al, z_ap = 0.26, 12, 0.17, 0.4
    for i in range(n_post):
        a = 2 * math.pi * (i + 0.5) / n_post
        K.cilindro(P, (math.cos(a) * R, math.sin(a) * R), 0.008, 0.007, 0.0, z_al + 0.01, 7, "madera", K.tono(rng, 0.85, 0.12), tapa=True, anillos=2, ruido=0.06, rng=rng)
    # Techo cónico de paja con grosor y borde deshilachado.
    lados = 24
    t0 = K.tono(rng, 0.95, 0.04)
    ra = R + 0.06
    bajo, alto, cum = [], [], P.v((0, 0, z_ap + 0.02))
    for i in range(lados):
        a = 2 * math.pi * i / lados
        k = 1.0 + 0.05 * noise.noise(Vector((math.cos(a) * 5, math.sin(a) * 5, 1.0)))
        bajo.append(P.v((math.cos(a) * ra * k, math.sin(a) * ra * k, z_al - 0.012 + 0.006 * noise.noise(Vector((a * 3, 0, 2.0))))))
        alto.append(P.v((math.cos(a) * ra * 0.97, math.sin(a) * ra * 0.97, z_al + 0.02)))
    for i in range(lados):
        j = (i + 1) % lados
        for (q, tt) in (([bajo[i], bajo[j], alto[j], alto[i]], 0.7), ([alto[i], alto[j], cum], 1.0)):
            f = P.cara(q, "paja", (t0[0] * tt, t0[1] * tt, t0[2] * tt), True)
            if f is not None:
                f.normal_update()
                c = f.calc_center_median()
                if f.normal.dot(Vector((c.x, c.y, 0.3))) < 0:
                    f.normal_flip()
        f = P.cara([bajo[j], bajo[i], P.v((0, 0, z_al + 0.04))], "paja", (0.35, 0.33, 0.3), False)
        if f is not None:
            f.normal_update()
            if f.normal.z > 0:
                f.normal_flip()
    K.cilindro(P, (0, 0), 0.016, 0.006, z_ap, z_ap + 0.05, 8, "paja", (t0[0] * 0.8, t0[1] * 0.8, t0[2] * 0.75), tapa=True)
    # Ruedo de troncos alrededor del fogón, bajo la ramada.
    for i in range(7):
        a = 2 * math.pi * i / 7 + 0.2
        tronco(P, math.cos(a) * 0.12, math.sin(a) * 0.12, 0.0, 0.08, 0.011, a + math.pi / 2, rng)
    for i in range(8):
        a = 2 * math.pi * i / 8
        K.caja(P, (math.cos(a) * 0.035, math.sin(a) * 0.035, 0.006), (0.016, 0.014, 0.012), "piedra", K.tono(rng, 0.85, 0.1), bisel=0.004, rng=rng, tosco=0.002, suave=True)
    for g in (0.2, 1.3, 2.4):
        tronco(P, 0.0, 0.0, 0.004, 0.05, 0.005, g, rng)
    K.caja(P, (0, 0, 0.004), (0.035, 0.035, 0.004), "oscuro", (1, 1, 1), bisel=0.0)
    # El anillo de lanzas de colihue clavadas, con banderolas en una de cada dos.
    n_l = 22
    for i in range(n_l):
        a = 2 * math.pi * i / n_l + rng.uniform(-0.04, 0.04)
        rr = 0.43 + rng.uniform(-0.012, 0.012)
        lanza(P, math.cos(a) * rr, math.sin(a) * rr, rng.uniform(0.36, 0.42), rng, incl=(rng.uniform(-0.012, 0.012), rng.uniform(-0.012, 0.012)), pendon=(i % 2 == 0))
    # Monturas y leña al costado.
    for (x, y, g) in ((0.36, 0.31, 0.4), (0.39, 0.29, 0.2)):
        tronco(P, x, y, 0.0, 0.1, 0.008, g, rng)
    return P


# ------------------------------------------------------------------ Harar

def harar_mezquita():
    """Mezquita de Harar: sala encalada de techo plano con pretil, puerta en arco, ventanas con
    postigo, gárgolas de madera y el alminar cuadrado. Sagrada: sin color del equipo ni símbolos."""
    P = K.Pieza("modelo")
    rng = random.Random(1111)
    ancho, fondo, H = 0.46, 0.32, 0.17
    v_f = [(0.2, 0.26, 0.0, 0.1, 0.03), (0.06, 0.1, 0.06, 0.12, 0.0), (0.36, 0.4, 0.06, 0.12, 0.0)]
    v_c = [(0.08, 0.12, 0.06, 0.12, 0.0), (0.2, 0.24, 0.06, 0.12, 0.0)]
    caja_muros(P, HARAR, rng, 0.0, 0.0, ancho, fondo, -0.01, H, vanos_frente=v_f, vanos_costado=v_c, semilla=13, jambas="revoque")
    mf = A.mapa_cara((-ancho / 2, -fondo / 2, 0), (1, 0, 0), (0, -1, 0))
    A.puerta_tablas(P, mf, 0.2, 0.26, 0.0, 0.1, rng, fondo=0.02, arco=0.03)
    for (a, b, za, zb, r) in v_f[1:]:
        for s in (-1, 1):  # postigos de madera abiertos
            u = a - 0.012 if s < 0 else b + 0.012
            p = mf(u, (za + zb) / 2, 0.004)
            K.caja(P, (p.x, p.y, p.z), (0.02, 0.005, zb - za), "tablas", K.tono(rng, 0.8, 0.1), bisel=0.001)
    # Pretil y gárgolas de madera.
    for (cx, cy, sx, sy) in ((0, -fondo / 2 + 0.008, ancho, 0.016), (0, fondo / 2 - 0.008, ancho, 0.016), (-ancho / 2 + 0.008, 0, 0.016, fondo), (ancho / 2 - 0.008, 0, 0.016, fondo)):
        K.caja(P, (cx, cy, H + 0.012), (sx + 0.006, sy + 0.006, 0.026), "revoque", K.tono(rng, 1.0, 0.03), bisel=0.004, rng=rng, tosco=0.001, suave=True)
    for u in (-0.15, 0.0, 0.15):
        K.cilindro(P, (u, -fondo / 2 + 0.02), 0.004, 0.004, -0.02, 0.03, 5, "tablas", (0.6, 0.6, 0.6), tapa=True)
        n0 = len(P.bm.verts) - 10
        acostar(P, n0, math.pi / 2, u, -fondo / 2, H + 0.004)
    # Alminar cuadrado, encalado, con la galería y el remate cerrado.
    mx, my, ml, Hm = -ancho / 2 + 0.045, -fondo / 2 + 0.045, 0.075, 0.36
    caja_muros(P, HARAR, rng, mx, my, ml, ml, H - 0.01, Hm, vanos_frente=[(0.025, 0.05, H + 0.08, H + 0.12, 0.012)], vanos_costado=[(0.025, 0.05, H + 0.08, H + 0.12, 0.012)], semilla=17, jambas="revoque")
    K.caja(P, (mx, my, Hm + 0.008), (ml + 0.03, ml + 0.03, 0.016), "revoque", K.tono(rng, 1.0, 0.03), bisel=0.004)
    for (cx, cy, sx, sy) in ((mx, my - ml / 2 - 0.012, ml + 0.03, 0.006), (mx, my + ml / 2 + 0.012, ml + 0.03, 0.006), (mx - ml / 2 - 0.012, my, 0.006, ml + 0.03), (mx + ml / 2 + 0.012, my, 0.006, ml + 0.03)):
        K.caja(P, (cx, cy, Hm + 0.03), (sx, sy, 0.03), "revoque", K.tono(rng, 1.0, 0.03), bisel=0.002)
    caja_muros(P, HARAR, rng, mx, my, 0.045, 0.045, Hm + 0.016, Hm + 0.07, semilla=19, pct=95, jambas="revoque")
    cupula(P, mx, my, 0.026, Hm + 0.07, "revoque", K.tono(rng, 1.0, 0.03), alto=1.1, lados=12, pico=False)
    K.cilindro(P, (mx, my), 0.0025, 0.0015, Hm + 0.095, Hm + 0.125, 5, "hierro", (0.9, 0.9, 0.9), tapa=True)
    # Escalón de piedra en la puerta y el patio de abluciones (una pila baja).
    K.caja(P, (0.0, -fondo / 2 - 0.025, 0.006), (0.1, 0.04, 0.012), "piedra", K.tono(rng, 0.85, 0.06), bisel=0.003, rng=rng, tosco=0.001)
    K.caja(P, (0.16, -fondo / 2 - 0.06, 0.012), (0.07, 0.04, 0.024), "revoque", K.tono(rng, 0.95, 0.04), bisel=0.004)
    K.caja(P, (0.16, -fondo / 2 - 0.06, 0.023), (0.056, 0.026, 0.004), "oscuro", (1, 1, 1), bisel=0.0)
    return P


def hastiales_pirca(P, rec, rng, ancho, fondo, alto, zc, semilla=0):
    """Hastiales de piedra en los costados (techo con la cumbrera a lo largo de x)."""
    for s in (-1, 1):
        m = A.mapa_cara((s * ancho / 2, -s * fondo / 2, 0), (0, s, 0), (s, 0, 0))
        k = (zc - alto) / (fondo / 2)
        extra = [(-k, 1, alto), (k, 1, alto + k * fondo)]
        A.pared(P, rec, rng, m, 0.0, fondo, alto - 0.002, zc, pct=0, extra=extra, semilla=semilla + s)


def paja_dos_aguas(P, L, w, z0, pend, sale, rng, grosor=0.03, sup="paja"):
    """Techo de ichu a dos aguas (cumbrera a lo largo de x), grueso, con el borde deshilachado y
    la cumbrera atada; sale un poco sobre los hastiales."""
    zc = z0 + (w / 2 + sale) * math.tan(pend)
    t = K.tono(rng, 0.95, 0.04)
    nx = max(4, int(L / 0.05))
    x0, x1 = -L / 2 - sale * 0.6, L / 2 + sale * 0.6
    for s in (-1, 1):
        def Q(x, f, d):
            y = s * (w / 2 + sale) * f
            z = zc - (w / 2 + sale) * f * math.tan(pend) + d
            if f >= 0.999:
                z += 0.008 * noise.noise(Vector((x * 23, s * 3.0, 1.0)))
            return Vector((x, y, z))
        for i in range(nx):
            xa, xb = x0 + (x1 - x0) * i / nx, x0 + (x1 - x0) * (i + 1) / nx
            for (fa, fb, sh) in ((0.0, 0.5, 1.0), (0.5, 1.0, 0.9)):
                f = P.cara([P.v(Q(xa, fa, grosor)), P.v(Q(xb, fa, grosor)), P.v(Q(xb, fb, grosor)), P.v(Q(xa, fb, grosor))], sup, (t[0] * sh, t[1] * sh, t[2] * sh), True)
                if f is not None:
                    f.normal_update()
                    if f.normal.z < 0:
                        f.normal_flip()
            # Canto del alero (el grosor) y la cara de abajo.
            f = P.cara([P.v(Q(xa, 1.0, grosor)), P.v(Q(xb, 1.0, grosor)), P.v(Q(xb, 1.0, -0.004)), P.v(Q(xa, 1.0, -0.004))], sup, (t[0] * 0.6, t[1] * 0.6, t[2] * 0.55), True)
            if f is not None:
                f.normal_update()
                if f.normal.y * s < 0:
                    f.normal_flip()
            f = P.cara([P.v(Q(xa, 0.0, 0.0)), P.v(Q(xb, 0.0, 0.0)), P.v(Q(xb, 1.0, -0.004)), P.v(Q(xa, 1.0, -0.004))], sup, (0.35, 0.33, 0.3), False)
            if f is not None:
                f.normal_update()
                if f.normal.z > 0:
                    f.normal_flip()
        # Canto en los hastiales.
        for xx, sx in ((x0, -1), (x1, 1)):
            f = P.cara([P.v(Q(xx, 0.0, grosor)), P.v(Q(xx, 1.0, grosor)), P.v(Q(xx, 1.0, -0.004)), P.v(Q(xx, 0.0, 0.0))], sup, (t[0] * 0.6, t[1] * 0.6, t[2] * 0.55), True)
            if f is not None:
                f.normal_update()
                if f.normal.x * sx < 0:
                    f.normal_flip()
    K.caja(P, (0, 0, zc + grosor + 0.006), (x1 - x0 + 0.01, 0.03, 0.02), sup, (t[0] * 0.75, t[1] * 0.75, t[2] * 0.7), bisel=0.008)
    for x in [x0 + (x1 - x0) * (i + 0.5) / 6 for i in range(6)]:
        K.caja(P, (x, 0, zc + grosor + 0.012), (0.008, 0.034, 0.012), "cuerda", (0.7, 0.7, 0.7), bisel=0.002)
    return zc


def kallanka():
    """Kallanka: el galpón largo inca de pirca, sin ventanas, con varias puertas trapezoidales al
    frente, hastiales de piedra y techo de ichu a dos aguas, grueso. Cortinas del equipo."""
    P = K.Pieza("modelo")
    rng = random.Random(1212)
    ancho, fondo, alto = 0.96, 0.3, 0.13
    caja_muros(P, PIRCA, rng, 0.0, 0.0, ancho, fondo, -0.01, alto, semilla=5, tapa=False)
    for u in (-0.33, -0.11, 0.11, 0.33):
        per = [(-0.026, 0.0), (0.026, 0.0), (0.018, 0.1), (-0.018, 0.1)]
        n0 = len(P.bm.verts)
        K.prisma(P, per, -0.006, 0.003, "oscuro", (1, 1, 1), bisel=0.0)
        mover(P, n0, u, -fondo / 2, 0.0)
        K.caja(P, (u, -fondo / 2 - 0.004, 0.108), (0.064, 0.018, 0.016), "piedra", K.tono(rng, 0.95, 0.04), bisel=0.004, rng=rng, tosco=0.001, suave=True)
        if u in (-0.11, 0.33):
            n0 = len(P.bm.verts)
            K.pano(P, u + 0.004, fondo / 2 + 0.002, 0.095, 0.034, 0.07, rng)
            K._espejo_y(P, n0)
    # Hornacinas trapezoidales en los hastiales.
    for s in (-1, 1):
        per = [(-0.018, 0.0), (0.018, 0.0), (0.012, 0.05), (-0.012, 0.05)]
        n0 = len(P.bm.verts)
        K.prisma(P, per, -0.005, 0.002, "oscuro", (1, 1, 1), bisel=0.0)
        mover(P, n0, 0.0, -s * ancho / 2, 0.06, giro=s * math.pi / 2)
    zc = (alto + (fondo / 2) * math.tan(math.radians(50)))
    hastiales_pirca(P, PIRCA, rng, ancho, fondo, alto, zc, semilla=9)
    paja_dos_aguas(P, ancho, fondo, alto - 0.004, math.radians(50), 0.035, rng, grosor=0.032)
    return P


def harar_casa():
    """Casa de Harar (gey ga'ar): piedra revocada de ocre claro, dos cuerpos de techo plano con
    pretil y vigas que asoman, puerta de tablas con el toldo del equipo y ventanas chicas."""
    P = K.Pieza("modelo")
    rng = random.Random(1313)
    rec = dict(HARAR)
    rec["revoque_pct"] = 80
    ancho, fondo, H = 0.4, 0.3, 0.16
    v_f = [(0.08, 0.14, 0.0, 0.11, 0.0), (0.26, 0.3, 0.07, 0.11, 0.0)]
    caja_muros(P, rec, rng, 0.0, 0.0, ancho, fondo, -0.01, H, vanos_frente=v_f, vanos_costado=[(0.13, 0.17, 0.07, 0.11, 0.0)], semilla=23, jambas="revoque")
    mf = A.mapa_cara((-ancho / 2, -fondo / 2, 0), (1, 0, 0), (0, -1, 0))
    A.puerta_tablas(P, mf, 0.08, 0.14, 0.0, 0.11, rng, fondo=0.02)
    A.ventana_reja(P, mf, 0.26, 0.3, 0.07, 0.11, rng)
    # Cuerpo alto atrás (el segundo piso, más chico) con su ventana.
    caja_muros(P, rec, rng, 0.07, 0.05, 0.2, 0.16, H - 0.01, H + 0.1, vanos_frente=[(0.08, 0.12, H + 0.035, H + 0.075, 0.0)], semilla=29, jambas="revoque")
    for (cx, cy, ax, fy, z) in ((0.0, 0.0, ancho, fondo, H), (0.07, 0.05, 0.2, 0.16, H + 0.1)):
        for (x, y, sx, sy) in ((cx, cy - fy / 2 + 0.007, ax, 0.014), (cx, cy + fy / 2 - 0.007, ax, 0.014), (cx - ax / 2 + 0.007, cy, 0.014, fy), (cx + ax / 2 - 0.007, cy, 0.014, fy)):
            K.caja(P, (x, y, z + 0.01), (sx + 0.004, sy + 0.004, 0.022), "revoque", K.tono(rng, 0.98, 0.03), bisel=0.004, rng=rng, tosco=0.001, suave=True)
        # Vigas que asoman bajo el pretil.
        for i in range(6):
            x = cx - ax / 2 + (i + 0.5) * ax / 6
            K.caja(P, (x, cy - fy / 2 - 0.006, z - 0.012), (0.008, 0.016, 0.008), "tablas", K.tono(rng, 0.7, 0.1), bisel=0.001)
    A.toldo(P, -ancho / 2 + 0.11, -fondo / 2, 0.135, 0.09, 0.05, rng)
    # Escalón, cántaros y una pila de leña.
    K.caja(P, (-ancho / 2 + 0.11, -fondo / 2 - 0.02, 0.006), (0.08, 0.035, 0.012), "piedra", K.tono(rng, 0.85, 0.06), bisel=0.003, rng=rng, tosco=0.001)
    for (x, y) in ((0.16, -fondo / 2 - 0.03), (0.185, -fondo / 2 - 0.022)):
        K.cilindro(P, (x, y), 0.012, 0.008, 0.0, 0.035, 8, "ladrillo", (0.75, 0.6, 0.5), tapa=True, anillos=2)
    return P


def pom_torre():
    """Torre de Ayutthaya: la torre de ladrillo encalado del kit (bai sema, revoque gastado, paños
    del equipo) sobre un zócalo, con un pabellón de vigía de madera y techo de dos aguas en dos
    tramos de teja oscura (el rojo es del equipo). Medidas del kit (metros)."""
    M = K.Muro("ladrillo")
    M.torre_extra = 0.35  # más baja que la de las murallas: es una torre suelta de 2×2
    P = M.torre()
    P.nombre = "modelo"
    rng = random.Random(1414)
    r = max(M.hb + 0.08, 0.4)
    H = M.A + M.torre_extra
    # Zócalo de ladrillo visto al pie.
    K.caja(P, (0, 0, 0.06), (2 * r + 0.16, 2 * r + 0.16, 0.16), "ladrillo", K.tono(rng, 0.85, 0.06), bisel=0.02, rng=rng, tosco=0.004)
    # Pabellón de vigía: cuatro postes, baranda y el techo de teja oscura en dos tramos.
    z0 = H + 0.06
    s = r * 0.62
    for (x, y) in ((-s, -s), (s, -s), (s, s), (-s, s)):
        K.cilindro(P, (x, y), 0.035, 0.032, z0, z0 + 0.62, 8, "tablas", K.tono(rng, 0.75, 0.08), tapa=False)
    for (cx, cy, sx, sy) in ((0, -s, 2 * s, 0.04), (0, s, 2 * s, 0.04), (-s, 0, 0.04, 2 * s), (s, 0, 0.04, 2 * s)):
        K.caja(P, (cx, cy, z0 + 0.2), (sx, sy, 0.04), "tablas", K.tono(rng, 0.7, 0.06), bisel=0.008)
        K.caja(P, (cx, cy, z0 + 0.64), (sx + 0.1, sy + 0.1, 0.06), "tablas", K.tono(rng, 0.7, 0.06), bisel=0.01)
    for (zb, w, hgt) in ((z0 + 0.66, s + 0.32, 0.32), (z0 + 0.92, s + 0.12, 0.34)):
        n0 = len(P.bm.verts)
        zc = A.tejado(P, 2 * s + 0.1, 2 * w - 0.2, zb, math.atan2(hgt, w), 0.1, rng, tablas=True)
        # Puntas curvas del alero (chofa) en la cumbrera.
        for xx in (-(s + 0.1), s + 0.1):
            K.cilindro(P, (xx, 0), 0.03, 0.008, zc, zc + 0.2, 5, "tablas", (0.55, 0.55, 0.55), tapa=True, curva=lambda f, xx=xx: (math.copysign(0.08, xx) * f * f, 0.0))
    return P


def birmana_casa():
    """Casa birmana sobre pilotes: postes de teca, piso de tablas, paredes de esterilla de caña
    tejida con el marco de madera, techo de paja a dos aguas empinado (pardo, nunca azul: el azul es
    de un equipo), galería con baranda, escalera y el toldo del equipo en la puerta."""
    P = K.Pieza("modelo")
    rng = random.Random(1515)
    ancho, fondo, zp, alto = 0.5, 0.34, 0.12, 0.17
    # Pilotes y vigas.
    for x in (-0.23, -0.08, 0.08, 0.23):
        for y in (-0.15, 0.0, 0.15):
            K.cilindro(P, (x, y), 0.011, 0.01, 0.0, zp + 0.01, 7, "madera", K.tono(rng, 0.8, 0.1), tapa=True, anillos=2, ruido=0.05, rng=rng)
    for y in (-0.15, 0.0, 0.15):
        K.caja(P, (0, y, zp - 0.006), (ancho + 0.02, 0.018, 0.016), "tablas", K.tono(rng, 0.7, 0.08), bisel=0.003)
    # Piso de tablas con la galería al frente.
    for i in range(14):
        y = -fondo / 2 - 0.09 + (i + 0.5) * (fondo + 0.09) / 14
        K.caja(P, (0, y, zp + 0.004), (ancho + 0.03, (fondo + 0.09) / 14 - 0.002, 0.01), "tablas", K.tono(rng, 0.8, 0.12), bisel=0.001)
    # Paredes de esterilla: paños de caña tejida entre montantes.
    m_u = [-ancho / 2, -0.12, 0.0, 0.12, ancho / 2]
    for (o, eu, en, L, us) in (((-ancho / 2, -fondo / 2), (1, 0), (0, -1), ancho, m_u), ((ancho / 2, fondo / 2), (-1, 0), (0, 1), ancho, m_u),
                               ((ancho / 2, -fondo / 2), (0, 1), (1, 0), fondo, None), ((-ancho / 2, fondo / 2), (0, -1), (-1, 0), fondo, None)):
        m = A.mapa_cara((o[0], o[1], 0), (eu[0], eu[1], 0), (en[0], en[1], 0))
        cortes = [0.0, L / 3, 2 * L / 3, L]
        for k in range(3):
            a, b = cortes[k], cortes[k + 1]
            puerta = (L == ancho and en[1] < 0 and k == 1)
            for j in range(6):
                z0 = zp + 0.01 + j * alto / 6
                z1 = z0 + alto / 6 - 0.002
                if puerta and z1 < zp + 0.13:
                    continue
                t = K.tono(rng, 0.95 if j % 2 else 0.85, 0.05)
                K._plano(P, m(a + 0.004, z0, 0.004 if j % 2 else 0.0), m(b - 0.004, z0, 0.004 if j % 2 else 0.0), m(b - 0.004, z1, 0.0 if j % 2 else 0.004), m(a + 0.004, z1, 0.0 if j % 2 else 0.004), "cana", t, m(0, 0, 1) - m(0, 0, 0))
            if puerta:
                c = m((a + b) / 2, zp + 0.065, -0.02)
                K.caja(P, (c.x, c.y, c.z), (b - a - 0.01, 0.004, 0.11), "oscuro", (1, 1, 1), bisel=0.0)
            for u in (a, b):
                c = m(u, zp + alto / 2, 0.006)
                K.caja(P, (c.x, c.y, c.z), (0.014, 0.014, alto + 0.01), "tablas", K.tono(rng, 0.7, 0.08), bisel=0.002)
        for zz in (zp + 0.012, zp + alto):
            c = m(L / 2, zz, 0.008)
            K.caja(P, (c.x, c.y, c.z), (L + 0.02 if abs(eu[0]) else 0.014, 0.014 if abs(eu[0]) else L + 0.02, 0.014), "tablas", K.tono(rng, 0.7, 0.08), bisel=0.002)
    # Baranda de la galería y la escalera.
    for x in (-0.24, -0.12, 0.12, 0.24):
        K.cilindro(P, (x, -fondo / 2 - 0.085), 0.004, 0.004, zp, zp + 0.06, 5, "tablas", (0.7, 0.7, 0.7), tapa=True)
    for s in (-1, 1):
        K.caja(P, (s * 0.18, -fondo / 2 - 0.085, zp + 0.06), (0.14, 0.01, 0.008), "tablas", (0.7, 0.7, 0.7), bisel=0.002)
    for i in range(5):
        K.caja(P, (0, -fondo / 2 - 0.1 - (5 - i) * 0.02, zp * (i + 1) / 6), (0.08, 0.018, 0.008), "tablas", K.tono(rng, 0.75, 0.08), bisel=0.002)
    for s in (-1, 1):
        n0 = len(P.bm.verts)
        K.caja(P, (0, 0, 0), (0.01, 0.13, 0.01), "tablas", (0.65, 0.65, 0.65), bisel=0.002)
        P.bm.verts.ensure_lookup_table()
        a = math.atan2(zp, 0.11)
        for k in range(n0, len(P.bm.verts)):
            v = P.bm.verts[k]
            y, z = v.co.y, v.co.z
            v.co = Vector((v.co.x + s * 0.042, -fondo / 2 - 0.15 + y * math.cos(a) - z * math.sin(a), zp / 2 + y * math.sin(a) + z * math.cos(a)))
    # Techo de paja a dos aguas (cumbrera a lo largo de x), empinado, que cubre la galería.
    n0 = len(P.bm.verts)
    paja_dos_aguas(P, ancho + 0.04, fondo + 0.1, zp + alto, math.radians(42), 0.05, rng, grosor=0.03)
    mover(P, n0, 0.0, -0.045, 0.0)
    A.toldo(P, 0.0, -fondo / 2 - 0.09, zp + alto - 0.005, 0.12, 0.05, rng)
    return P


MODELOS = {
    "birmana_casa": birmana_casa,
    "pom_torre": pom_torre,
    "kallanka": kallanka,
    "harar_casa": harar_casa,
    "ollantaytambo": ollantaytambo,
    "fasil": fasil,
    "toqui_ruka": toqui_ruka,
    "weichan": weichan,
    "harar_mezquita": harar_mezquita,
}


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
    for nombre in nombres:
        K.limpiar()
        P = MODELOS[nombre]()
        K.hornear_ao(P, dist=0.3 if nombre == "pom_torre" else 0.1, fuerza=0.85)
        ob = K.a_objeto(P)
        tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
        if vista_dir:
            os.makedirs(vista_dir, exist_ok=True)
            K.vista(os.path.join(vista_dir, "arq_%s.png" % nombre), [ob])
        ruta = os.path.join(A.SALIDA, nombre + ".glb")
        K.exportar(ruta)
        print("ARQ %s: %d triángulos, %s" % (nombre, tris, ruta))


if __name__ == "__main__":
    main()
