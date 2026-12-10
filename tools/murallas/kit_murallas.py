"""Kit modular de murallas y empalizadas (proceso/100-modelos-mejores), en Blender, sin Meshy.

    blender -b --factory-startup -P tools/murallas/kit_murallas.py -- [--estilo=pirca,amba] [--vista=dir]

Cada estilo sale piedra por piedra (o palo por palo) con bmesh: aparejo de pirca, piedra ajustada
poligonal (Voronoi), piedra parda achatada, sillares en hiladas o ladrillo; biselado, abombado,
juntas hundidas, talud, revoque gastado que deja ver la piedra o el ladrillo, remates por pueblo
(lajas, almenas, bai sema, redondas), puertas con hojas de tablas y herrajes, torres y paños del
equipo. La oclusión ambiental se hornea por vértice (rayos contra la pieza y el suelo) y se
multiplica por el tono de cada piedra en el color por vértice. Godot genera los LOD al importar.

Salida: assets/generados/murallas/<estilo>.glb con una malla por pieza:
  tramo_<v>    medio tramo: x de 0 a 0,5 (del centro de la casilla al borde)
  diag_<v>     medio tramo en diagonal: x de 0 a 0,7071
  nudo         pilar de esquina, T y punta (centrado)
  puerta       puerta a lo largo de x, de -0,5 a 0,5
  torre        torre (centrada)            [solo piedra]
Los recintos (src/game/recintos.gd) usan los mismos tramos, nudos, puertas y torres escalados.
Ejes: x a lo largo, y de costado (grosor), z arriba (Godot: x, -z, y). Suelo en z = 0.
Medidas: data/arte_edades.json → muros y data/arte_piezas.json; recetas: data/arte_kit_murallas.json.
"""
import json
import math
import os
import random
import sys

import bmesh
import bpy
from mathutils import Vector, noise
from mathutils.bvhtree import BVHTree

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SALIDA = os.path.join(REPO, "assets", "generados", "murallas")


def leer(p):
    return json.load(open(os.path.join(REPO, "data", p)))


KIT = leer("arte_kit_murallas.json")
EDADES = leer("arte_edades.json")["muros"]
PIEZAS = leer("arte_piezas.json")
SURF = list(KIT["superficies"].keys())


# ------------------------------------------------------------------ Geometría 2D

def area(p):
    a = 0.0
    for i in range(len(p)):
        x0, y0 = p[i]
        x1, y1 = p[(i + 1) % len(p)]
        a += x0 * y1 - x1 * y0
    return a / 2.0


def centro(p):
    a = area(p)
    if abs(a) < 1e-9:
        return (sum(q[0] for q in p) / len(p), sum(q[1] for q in p) / len(p))
    cx = cy = 0.0
    for i in range(len(p)):
        x0, y0 = p[i]
        x1, y1 = p[(i + 1) % len(p)]
        k = x0 * y1 - x1 * y0
        cx += (x0 + x1) * k
        cy += (y0 + y1) * k
    return (cx / (6 * a), cy / (6 * a))


def recortar(p, a, b, c):
    """Lo que queda de p con a*x + b*y <= c (Sutherland–Hodgman)."""
    out = []
    n = len(p)
    for i in range(n):
        P = p[i]
        Q = p[(i + 1) % n]
        dp = a * P[0] + b * P[1] - c
        dq = a * Q[0] + b * Q[1] - c
        if dp <= 0:
            out.append(P)
        if (dp < 0 < dq) or (dq < 0 < dp):
            t = dp / (dp - dq)
            out.append((P[0] + (Q[0] - P[0]) * t, P[1] + (Q[1] - P[1]) * t))
    return out


def rect(x0, y0, x1, y1):
    return [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]


def adentro(p, d):
    """Polígono convexo corrido d hacia adentro (intersección de semiplanos); None si se cierra."""
    if area(p) < 0:
        p = p[::-1]
    n = len(p)
    if n < 3:
        return None
    q = list(p)
    for i in range(n):
        x0, y0 = p[i]
        x1, y1 = p[(i + 1) % n]
        dx, dy = x1 - x0, y1 - y0
        L = math.hypot(dx, dy)
        if L < 1e-7:
            continue
        nx, ny = -dy / L, dx / L  # normal hacia adentro (antihorario)
        # queda nx*x + ny*y >= nx*x0 + ny*y0 + d  ->  -nx*x - ny*y <= -(...)
        q = recortar(q, -nx, -ny, -(nx * x0 + ny * y0 + d))
        if len(q) < 3:
            return None
    if area(q) <= 1e-7:
        return None
    return q


def proyectar(p0, p1):
    """Un vértice en p1 por cada vértice de p0: el rayo del centro de p0 a cada vértice, cortado
    en el borde de p1 (así los anillos de la piedra tienen la misma cantidad de vértices)."""
    c = centro(p0)
    out = []
    n = len(p1)
    for q in p0:
        dx, dy = q[0] - c[0], q[1] - c[1]
        L = math.hypot(dx, dy)
        if L < 1e-7:
            out.append(c)
            continue
        dx, dy = dx / L, dy / L
        best = None
        for i in range(n):
            ax, ay = p1[i]
            bx, by = p1[(i + 1) % n]
            ex, ey = bx - ax, by - ay
            den = dx * ey - dy * ex
            if abs(den) < 1e-10:
                continue
            t = ((ax - c[0]) * ey - (ay - c[1]) * ex) / den
            u = ((ax - c[0]) * dy - (ay - c[1]) * dx) / den
            if t > 0 and -1e-6 <= u <= 1 + 1e-6:
                best = t if best is None else min(best, t)
        if best is None:
            best = L * 0.6
        best = min(best, L)
        out.append((c[0] + dx * best, c[1] + dy * best))
    return out


def voronoi(semillas, dominio, radio):
    """Celdas de Voronoi de las semillas recortadas al dominio (lista de semiplanos a,b,c)."""
    celdas = []
    for i, s in enumerate(semillas):
        x0 = min(q[0] for q in dominio["caja"]) - 1
        x1 = max(q[0] for q in dominio["caja"]) + 1
        p = rect(s[0] - radio * 2, s[1] - radio * 2, s[0] + radio * 2, s[1] + radio * 2)
        for j, t in enumerate(semillas):
            if i == j:
                continue
            dx, dy = t[0] - s[0], t[1] - s[1]
            if abs(dx) > radio * 3 or abs(dy) > radio * 3:
                continue
            mx, my = (s[0] + t[0]) / 2, (s[1] + t[1]) / 2
            p = recortar(p, dx, dy, dx * mx + dy * my)
            if len(p) < 3:
                break
        if len(p) < 3:
            continue
        for a, b, c in dominio["planos"]:
            p = recortar(p, a, b, c)
            if len(p) < 3:
                break
        if len(p) >= 3 and area(p) > 2e-5:
            celdas.append(p)
    return celdas


def dominio_rect(u0, z0, u1, z1, extra=()):
    return {"caja": rect(u0, z0, u1, z1), "planos": [(-1, 0, -u0), (1, 0, u1), (0, -1, -z0), (0, 1, z1)] + list(extra)}


def aparejo(rec, rng, u0, z0, u1, z1, extra=(), envolver=False):
    """Las piedras (polígonos en u, z) de una cara según la receta del estilo."""
    s_top, s_bot = rec["piedra_cm"][0] / 100.0, rec["piedra_cm"][1] / 100.0
    tipo = rec["aparejo"]
    dom = dominio_rect(u0, z0, u1, z1, extra)
    W = u1 - u0
    if tipo in ("hiladas", "ladrillo"):
        alto = s_top if tipo == "ladrillo" else s_top
        largo = s_bot
        out = []
        z = z0
        fila = 0
        while z < z1 - 1e-4:
            h = alto * (1.0 if tipo == "ladrillo" else rng.uniform(0.8, 1.15))
            h = min(h, z1 - z)
            if z1 - (z + h) < alto * 0.35:
                h = z1 - z
            u = u0 - (largo * (0.5 if fila % 2 else 0.0) if tipo == "ladrillo" else rng.uniform(0, largo))
            if envolver:
                u = u0
            while u < u1 - 1e-4:
                w = largo * (1.0 if tipo == "ladrillo" else rng.uniform(0.7, 1.5))
                a = max(u, u0)
                b = min(u + w, u1)
                if b - a > 0.02:
                    p = rect(a, z, b, z + h)
                    for pa, pb, pc in dom["planos"][4:]:
                        p = recortar(p, pa, pb, pc)
                        if len(p) < 3:
                            break
                    if len(p) >= 3 and area(p) > 2e-5:
                        out.append(p)
                u += w
            z += h
            fila += 1
        return out
    # Piedra de campo, ajustada o parda: Voronoi con semillas por filas (más grandes al pie).
    aniso = 1.7 if tipo == "tosca" else (1.15 if tipo == "pirca" else 1.0)
    jit = 0.42 if tipo != "poligonal" else 0.36
    semillas = []
    z = z0 - s_bot * 0.3
    fila = 0
    while z < z1 + s_top:
        t = min(1.0, max(0.0, (z - z0) / max(z1 - z0, 0.01)))
        s = s_bot + (s_top - s_bot) * t
        paso_u = s * aniso
        u = u0 - paso_u * (0.5 * (fila % 2)) - (paso_u if not envolver else 0.0)
        fin = u1 + (paso_u if not envolver else 0.0)
        while u < fin:
            semillas.append((u + rng.uniform(-jit, jit) * paso_u, z + rng.uniform(-jit, jit) * s * 0.8))
            u += paso_u * rng.uniform(0.85, 1.15)
        z += s * rng.uniform(0.8, 0.95)
        fila += 1
    if envolver:  # la cara de una torre redonda: las semillas siguen del otro lado
        semillas = semillas + [(q[0] + W, q[1]) for q in semillas] + [(q[0] - W, q[1]) for q in semillas]
    return voronoi(semillas, dom, s_bot * 1.4)


# ------------------------------------------------------------------ Armado

class Pieza:
    """Una malla con superficies por nombre y color por esquina (tono × oclusión)."""

    def __init__(self, nombre):
        self.nombre = nombre
        self.bm = bmesh.new()
        self.col = self.bm.loops.layers.float_color.new("Col")
        self.mats = []

    def mat(self, nombre):
        if nombre not in self.mats:
            self.mats.append(nombre)
        return self.mats.index(nombre)

    def cara(self, vs, sup, tono, suave=True):
        try:
            f = self.bm.faces.new(vs)
        except ValueError:
            return None
        f.material_index = self.mat(sup)
        f.smooth = suave
        for lo in f.loops:
            lo[self.col] = (tono[0], tono[1], tono[2], 1.0)
        return f

    def v(self, co):
        return self.bm.verts.new(co)


def tono(rng, base=1.0, var=0.12, calido=0.03):
    k = base * (1.0 + rng.uniform(-var, var))
    w = rng.uniform(-calido, calido)
    return (min(1, k * (1 + w)), min(1, k), min(1, k * (1 - w)))


def piedra(P, poly, mapa, rec, rng, sup="piedra", t=None, fondo=0.07, abombar=1.0):
    """Una piedra: el polígono (u, z) de la cara, biselado y abombado, hacia afuera según `mapa`.
    mapa(u, z, d) -> Vector (d: hacia afuera de la cara)."""
    junta = rec["junta_cm"] / 100.0
    bisel = rec["bisel_cm"] / 100.0
    bulto = rec["abombado_cm"] / 100.0 * abombar
    rus = rec.get("rustico", 0.5)
    p0 = adentro(poly, junta / 2.0)
    if p0 is None:
        return
    tam = math.sqrt(abs(area(p0)))
    b = min(bisel, tam * 0.3)
    c = centro(p0)
    i1 = adentro(p0, b)
    if i1 is None:
        p1 = [(c[0] + (q[0] - c[0]) * 0.6, c[1] + (q[1] - c[1]) * 0.6) for q in p0]
    else:
        p1 = proyectar(p0, i1)
    i2 = adentro(i1, tam * 0.22) if (tam > 0.07 and i1 is not None) else None
    p2 = proyectar(p0, i2) if i2 is not None else None
    t = t or tono(rng)
    rec_d = -(b * 0.7 + 0.004)
    off = rng.uniform(-1, 1) * rus * 0.012
    tu, tz = rng.uniform(-1, 1) * rus * 0.08, rng.uniform(-1, 1) * rus * 0.08
    def d_en(q, base):
        return base + off + (q[0] - c[0]) * tu + (q[1] - c[1]) * tz + rng.uniform(-1, 1) * rus * 0.004
    r_back = [P.v(mapa(q[0], q[1], -fondo)) for q in p0]
    r0 = [P.v(mapa(q[0], q[1], rec_d)) for q in p0]
    j1 = [(q[0] + rng.uniform(-1, 1) * rus * 0.006, q[1] + rng.uniform(-1, 1) * rus * 0.006) for q in p1]
    r1 = [P.v(mapa(q[0], q[1], d_en(q, 0.0))) for q in j1]
    caras = []
    n0 = len(p0)
    # p0 y p1 pueden tener distinta cantidad de vértices (adentro() saca lados chicos): se unen
    # por el ángulo alrededor del centro.
    def ang(q):
        return math.atan2(q[1] - c[1], q[0] - c[0])
    for i in range(n0):
        caras.append(P.cara([r_back[i], r_back[(i + 1) % n0], r0[(i + 1) % n0], r0[i]], sup, t, False))
    _anillo(P, r0, p0, r1, j1, ang, sup, t, caras)
    if p2 is not None and len(p2) >= 3:
        r2 = [P.v(mapa(q[0], q[1], d_en(q, bulto * 0.72))) for q in p2]
        _anillo(P, r1, j1, r2, p2, ang, sup, t, caras)
        top, ptop = r2, p2
    else:
        top, ptop = r1, j1
    cc = P.v(mapa(c[0], c[1], d_en(c, bulto)))
    for i in range(len(top)):
        caras.append(P.cara([top[i], top[(i + 1) % len(top)], cc], sup, t))
    # Que miren hacia afuera.
    ref = (mapa(c[0], c[1], 1.0) - mapa(c[0], c[1], 0.0))
    fc = [f for f in caras if f is not None]
    if fc:
        f = fc[-1]
        f.normal_update()
        if f.normal.dot(ref) < 0:
            for f in fc:
                f.normal_flip()


def _anillo(P, ra, pa, rb, pb, ang, sup, t, caras):
    """Une dos anillos concéntricos (pueden tener distinta cantidad de vértices)."""
    na, nb = len(ra), len(rb)
    if na == nb:
        # Alinea el comienzo por ángulo.
        a0 = ang(pa[0])
        k = min(range(nb), key=lambda j: abs((ang(pb[j]) - a0 + math.pi) % (2 * math.pi) - math.pi))
        for i in range(na):
            caras.append(P.cara([ra[i], ra[(i + 1) % na], rb[(i + 1 + k) % nb], rb[(i + k) % nb]], sup, t))
        return
    # Distinta cantidad: triángulos por ángulo (cinta).
    ea = sorted([(ang(pa[i]) % (2 * math.pi), 0, i) for i in range(na)] + [(ang(pb[j]) % (2 * math.pi), 1, j) for j in range(nb)])
    ia = next(e[2] for e in ea if e[1] == 0)
    ib = next(e[2] for e in ea if e[1] == 1)
    seq = ea[ea.index(next(e for e in ea if e[1] == 0)):] + ea[:ea.index(next(e for e in ea if e[1] == 0))]
    ca, cb = seq[0][2], ib
    # punto de b más cercano en ángulo al primero de a
    cb = min(range(nb), key=lambda j: abs((ang(pb[j]) - ang(pa[ca]) + math.pi) % (2 * math.pi) - math.pi))
    pasos_a = pasos_b = 0
    while pasos_a < na or pasos_b < nb:
        na_ = (ca + 1) % na
        nb_ = (cb + 1) % nb
        da = (ang(pa[na_]) - ang(pa[ca])) % (2 * math.pi)
        db = (ang(pb[nb_]) - ang(pb[cb])) % (2 * math.pi)
        if pasos_b >= nb or (pasos_a < na and da <= db):
            caras.append(P.cara([ra[ca], ra[na_], rb[cb]], sup, t))
            ca = na_
            pasos_a += 1
        else:
            caras.append(P.cara([ra[ca], rb[nb_], rb[cb]], sup, t))
            cb = nb_
            pasos_b += 1


def caja(P, c, s, sup, t, bisel=0.01, giro=0.0, rng=None, tosco=0.0, suave=False):
    """Caja biselada de centro c y medidas s (x, y, z), girada `giro` en z."""
    bm2 = bmesh.new()
    bmesh.ops.create_cube(bm2, size=1.0)
    for v in bm2.verts:
        v.co = Vector((v.co.x * s[0], v.co.y * s[1], v.co.z * s[2]))
    if bisel > 0:
        bmesh.ops.bevel(bm2, geom=list(bm2.edges), offset=min(bisel, min(s) * 0.45), segments=1, affect="EDGES", profile=0.5)
    cg, sg = math.cos(giro), math.sin(giro)
    mapa = {}
    for v in bm2.verts:
        x, y, z = v.co
        if rng is not None and tosco > 0:
            x += rng.uniform(-1, 1) * tosco
            y += rng.uniform(-1, 1) * tosco
            z += rng.uniform(-1, 1) * tosco
        mapa[v] = P.v((c[0] + x * cg - y * sg, c[1] + x * sg + y * cg, c[2] + z))
    for f in bm2.faces:
        P.cara([mapa[v] for v in f.verts], sup, t, suave)
    bm2.free()


def prisma(P, perfil, y0, y1, sup, t, bisel=0.008, x=0.0, eje="y"):
    """Perfil (u, z) extruido de y0 a y1 (o de costado si eje == 'x'), con bisel en el frente."""
    def M(u, z, y):
        return Vector((x + u, y, z)) if eje == "y" else Vector((y, x + u, z))
    if area(perfil) < 0:
        perfil = perfil[::-1]
    p1 = adentro(perfil, bisel) or perfil
    for (ya, yb, s) in ((y1, y1 + bisel, 1), (y0, y0 - bisel, -1)):
        ra = [P.v(M(q[0], q[1], ya)) for q in perfil]
        rb = [P.v(M(q[0], q[1], yb)) for q in p1]
        caras = []
        _anillo(P, ra, perfil, rb, p1, lambda q, c=centro(perfil): math.atan2(q[1] - c[1], q[0] - c[0]), sup, t, caras)
        f = P.cara(rb if s > 0 else rb[::-1], sup, t, False)
        for g in caras:
            if g is not None:
                g.smooth = False
                g.normal_update()
                if (g.normal.y if eje == "y" else g.normal.x) * s < 0:
                    g.normal_flip()
        if f is not None:
            f.normal_update()
            if (f.normal.y if eje == "y" else f.normal.x) * s < 0:
                f.normal_flip()
    n = len(perfil)
    for i in range(n):
        a, b = perfil[i], perfil[(i + 1) % n]
        f = P.cara([P.v(M(a[0], a[1], y0)), P.v(M(b[0], b[1], y0)), P.v(M(b[0], b[1], y1)), P.v(M(a[0], a[1], y1))], sup, t, False)
        if f is not None:
            f.normal_update()
            cx, cz = centro(perfil)
            mx, mz = (a[0] + b[0]) / 2 - cx, (a[1] + b[1]) / 2 - cz
            out = Vector((mx, 0, mz)) if eje == "y" else Vector((0, mx, mz))
            if f.normal.dot(out) < 0:
                f.normal_flip()


def cilindro(P, base, r0, r1, z0, z1, lados, sup, t, tapa=True, giro=0.0, suave=True, anillos=1, ruido=0.0, rng=None, curva=None):
    """Cilindro (o cono) vertical con anillos intermedios y ruido de corteza."""
    filas = []
    for k in range(anillos + 1):
        f = k / anillos
        z = z0 + (z1 - z0) * f
        r = r0 + (r1 - r0) * f
        cx, cy = base[0], base[1]
        if curva is not None:
            dx, dy = curva(f)
            cx += dx
            cy += dy
        fila = []
        for i in range(lados):
            a = giro + 2 * math.pi * i / lados
            rr = r * (1.0 + (rng.uniform(-1, 1) * ruido if rng else 0.0))
            fila.append(P.v((cx + math.cos(a) * rr, cy + math.sin(a) * rr, z)))
        filas.append(fila)
    for k in range(anillos):
        for i in range(lados):
            P.cara([filas[k][i], filas[k][(i + 1) % lados], filas[k + 1][(i + 1) % lados], filas[k + 1][i]], sup, t, suave)
    if tapa:
        P.cara(filas[-1], sup, t, False)
    return filas


# ------------------------------------------------------------------ Revoque

def revoque(P, mapa, u0, z0, u1, z1, pct, rng, semilla, celda=0.06, grosor=0.014, tono_r=(1, 1, 1), sucio=True):
    """Piel de revoque sobre una cara, con huecos donde se cayó (devuelve la función 'hueco(u,z)').
    Grilla con los vértices compartidos y corridos con ruido: el borde de los huecos queda
    irregular, no en escalones."""
    nu = max(1, int(round((u1 - u0) / celda)))
    nz = max(1, int(round((z1 - z0) / celda)))
    du, dz = (u1 - u0) / nu, (z1 - z0) / nz
    def m(u, z):
        n = noise.noise(Vector((u * 3.2 + semilla * 3.1, z * 3.2, semilla * 0.7))) + 0.45 * noise.noise(Vector((u * 9 + semilla, z * 9, 1.3)))
        # Más caído al pie (la humedad que sube) y en el borde de arriba.
        n += 0.6 * max(0.0, 1.0 - (z - z0) / 0.45) + 0.25 * max(0.0, (z - (z1 - 0.12)) / 0.12)
        return n
    vals = sorted(m(u0 + (i + 0.5) * du, z0 + (j + 0.5) * dz) for j in range(nz) for i in range(nu))
    umbral = vals[min(len(vals) - 1, int(len(vals) * pct / 100.0))]
    hueco = [[m(u0 + (i + 0.5) * du, z0 + (j + 0.5) * dz) > umbral for i in range(nu)] for j in range(nz)]
    def J(i, j):
        u = u0 + i * du
        z = z0 + j * dz
        if 0 < i < nu:
            u += noise.noise(Vector((i * 0.71 + semilla, j * 0.37, 5.1))) * du * 0.9
        if 0 < j < nz:
            z += noise.noise(Vector((i * 0.43, j * 0.83 + semilla, 7.3))) * dz * 0.9
        return u, z
    arriba, abajo = {}, {}
    def VA(i, j):
        if (i, j) not in arriba:
            u, z = J(i, j)
            arriba[(i, j)] = P.v(mapa(u, z, grosor + rng.uniform(-0.002, 0.002)))
        return arriba[(i, j)]
    def VB(i, j):
        if (i, j) not in abajo:
            u, z = J(i, j)
            abajo[(i, j)] = P.v(mapa(u, z, -0.004))
        return abajo[(i, j)]
    def T(u, z, borde=False):
        k = 1.0
        if sucio:
            k *= 0.7 + 0.3 * min(1.0, max(0.0, (z - z0) / 0.55))  # humedad al pie
            k *= 1.0 - 0.14 * max(0.0, noise.noise(Vector((u * 7.0 + semilla, 0.3, 2.0)))) * min(1.0, max(0.0, (z - z0) / (z1 - z0)))  # chorreado
            k *= 1.0 - 0.06 * noise.noise(Vector((u * 2.0, z * 2.0, semilla)))
        if borde:
            k *= 0.8
        return (tono_r[0] * k, tono_r[1] * k, tono_r[2] * k)
    def lleno(i, j):
        return 0 <= i < nu and 0 <= j < nz and not hueco[j][i]
    for j in range(nz):
        for i in range(nu):
            if hueco[j][i]:
                continue
            uc, zc = u0 + (i + 0.5) * du, z0 + (j + 0.5) * dz
            f = P.cara([VA(i, j), VA(i + 1, j), VA(i + 1, j + 1), VA(i, j + 1)], "revoque", T(uc, zc), False)
            _mirar(f, mapa, uc, zc)
            # Canto del revoque donde se cayó el vecino.
            for (di, dj, a, b) in ((-1, 0, (i, j), (i, j + 1)), (1, 0, (i + 1, j), (i + 1, j + 1)), (0, -1, (i, j), (i + 1, j)), (0, 1, (i, j + 1), (i + 1, j + 1))):
                ii, jj = i + di, j + dj
                if 0 <= ii < nu and 0 <= jj < nz and hueco[jj][ii]:
                    g = P.cara([VB(*a), VB(*b), VA(*b), VA(*a)], "revoque", T(uc, zc, True), False)
                    if g is not None:
                        g.normal_update()
                        cen = (VA(*a).co + VA(*b).co) / 2
                        ref = mapa(u0 + (ii + 0.5) * du, z0 + (jj + 0.5) * dz, grosor) - cen
                        if g.normal.dot(ref) < 0:
                            g.normal_flip()
    def es_hueco(u, z, margen=0.03):
        for (uu, zz) in ((u, z), (u - margen, z), (u + margen, z), (u, z - margen), (u, z + margen)):
            i = int((uu - u0) / du)
            j = int((zz - z0) / dz)
            if 0 <= i < nu and 0 <= j < nz and hueco[j][i]:
                return True
            if j < 0 or j >= nz:
                return True
        return False
    return es_hueco


def _mirar(f, mapa, u, z):
    if f is None:
        return
    f.normal_update()
    ref = mapa(u, z, 1.0) - mapa(u, z, 0.0)
    if f.normal.dot(ref) < 0:
        f.normal_flip()


# ------------------------------------------------------------------ Caras de muro

def cara_muro(P, rec, rng, mapa, u0, z0, u1, z1, extra=(), envolver=False, sup_piedra=None, pct=None, semilla=0):
    """Una cara de mampostería: piedras (y revoque gastado si la receta lo pide)."""
    sup_piedra = sup_piedra or ("ladrillo" if rec["aparejo"] == "ladrillo" else "piedra")
    pct = rec.get("revoque_pct", 0) if pct is None else pct
    hueco = None
    if pct > 0:
        tr = (1.0, 1.0, 1.0)
        sobre = rec["abombado_cm"] / 100.0 + rec.get("rustico", 0.5) * 0.02
        hueco = revoque(P, lambda u, z, d: mapa(u, z, d + sobre), u0, max(z0, -0.03), u1, z1, pct, rng, semilla + rng.random() * 10, tono_r=tr)
    for poly in aparejo(rec, rng, u0, z0, u1, z1, extra, envolver):
        if hueco is not None:
            c = centro(poly)
            if not any(hueco(q[0], q[1]) for q in poly + [c]):
                continue
        k = 0.88 if sup_piedra == "ladrillo" else 0.9
        piedra(P, poly, mapa, rec, rng, sup_piedra, tono(rng, k, 0.14 if rec["aparejo"] != "poligonal" else 0.08))


def nucleo(P, mapa_fn, u0, u1, z0, z1, sup="junta", t=(0.8, 0.8, 0.8)):
    """Cara lisa detrás de las piedras (la junta que se ve entre ellas)."""
    f = P.cara([P.v(mapa_fn(u0, z0)), P.v(mapa_fn(u1, z0)), P.v(mapa_fn(u1, z1)), P.v(mapa_fn(u0, z1))], sup, t, False)
    return f


# ------------------------------------------------------------------ Estilos de piedra

class Muro:
    def __init__(self, estilo):
        self.estilo = estilo
        self.rec = dict(KIT["estilos"][estilo])
        e = EDADES.get(estilo, EDADES.get("pirca" if estilo == "fina" else "sillar"))
        m = PIEZAS["muros"].get(estilo, PIEZAS["muros"]["pirca" if estilo == "fina" else "sillar"])
        self.A = e["alto_cm"] / 100.0
        self.hb = m["grosor_cm"][0] / 200.0
        self.ht = m["grosor_cm"][1] / 200.0
        self.S = m["hundido_cm"] / 100.0
        self.paso = m.get("almena_paso_cm", 25) / 100.0
        self.vano = m["puerta"]["vano_cm"] / 200.0
        self.torre_extra = m.get("torre_extra_cm", 120) / 100.0
        self.rng = random.Random(self.rec["semilla"])

    def grueso(self, z):
        """Medio grosor a la altura z (con talud; abajo del suelo sigue la misma pendiente)."""
        return self.hb + (self.ht - self.hb) * (z / self.A)

    def lienzo(self, P, x0, x1, A=None, caras=(1, -1), remate=True, z_pie=None):
        A = A or self.A
        z0 = -0.05
        for s in caras:
            def mapa(u, z, d, s=s):
                return Vector((u, s * (self.grueso(z) + d), z))
            cara_muro(P, self.rec, self.rng, mapa, x0, z0, x1, A, semilla=s * 7 + x0 * 3)
            # Núcleo hundido: lo que se ve en las juntas.
            jr = self.rec["junta_cm"] / 100.0
            dn = -(self.rec["bisel_cm"] / 100.0 * 0.7 + 0.006 + (0.004 if jr < 0.01 else 0.0))
            f = nucleo(P, lambda u, z, s=s: Vector((u, s * (self.grueso(z) + dn), z)), x0, x1, -self.S, A)
            _mirar(f, lambda u, z, d, s=s: Vector((u, s * (self.grueso(z) + d), z)), x0, 0)
        if remate:
            self.coronar(P, x0, x1, A)

    def coronar(self, P, x0, x1, A, ancho=None, giro_y=None):
        """Remate a lo largo de x de x0 a x1 sobre z = A."""
        ht = ancho if ancho is not None else self.grueso(A)
        rng = self.rng
        rec = self.rec
        tipo = rec["remate"]
        plaster = rec.get("revoque_pct", 0) > 0
        sup_r = "revoque" if plaster else ("ladrillo" if rec["aparejo"] == "ladrillo" else "piedra")
        # Adarve: losas o enlucido arriba.
        if tipo in ("lajas", "ninguno"):
            # Coronamiento de lajas irregulares (piedra de campo puesta de plano), un poco salidas.
            sale = 0.018 if tipo == "lajas" else 0.0
            rtop = dict(rec)
            rtop["aparejo"] = "pirca" if tipo == "lajas" else "poligonal"
            rtop["piedra_cm"] = [16, 22] if tipo == "lajas" else [20, 30]
            rtop["abombado_cm"] = rec["abombado_cm"] * 0.6
            def mapa(u, v, d):
                return Vector((u, v, A + 0.035 + d))
            for poly in aparejo(rtop, rng, x0, -ht - sale, x1, ht + sale):
                piedra(P, poly, mapa, rtop, rng, "piedra", tono(rng, 0.95, 0.12), fondo=0.07)
            f = P.cara([P.v((x0, -ht, A + 0.005)), P.v((x1, -ht, A + 0.005)), P.v((x1, ht, A + 0.005)), P.v((x0, ht, A + 0.005))], "junta", (0.7, 0.7, 0.7), False)
            if f is not None:
                f.normal_update()
                if f.normal.z < 0:
                    f.normal_flip()
            return
        # Piso del adarve.
        tp = (0.95, 0.95, 0.95) if plaster else tono(rng, 0.85, 0.05)
        sup_p = "revoque" if plaster else "junta"
        f = P.cara([P.v((x0, -ht, A)), P.v((x1, -ht, A)), P.v((x1, ht, A)), P.v((x0, ht, A))], sup_p, tp, False)
        if f is not None:
            f.normal_update()
            if f.normal.z < 0:
                f.normal_flip()
        par = 0.1 if tipo != "hoja" else 0.09  # grosor del parapeto
        h_par = 0.06
        # Parapeto bajo continuo a los dos lados y almenas encima.
        for s in (1, -1):
            yc = s * (ht - par / 2)
            caja(P, ((x0 + x1) / 2, yc, A + h_par / 2), (x1 - x0, par, h_par), sup_r, tono(rng, 0.95 if plaster else 0.9, 0.04), bisel=0.006)
            k = max(1, int(round((x1 - x0) / self.paso)))
            for j in range(k):
                xc = x0 + (j + 0.5) * (x1 - x0) / k
                if tipo == "almenas":
                    caja(P, (xc, yc, A + h_par + 0.07), (0.13, par, 0.14), sup_r, tono(rng, 0.92, 0.1), bisel=0.01, rng=rng, tosco=0.002)
                    caja(P, (xc, yc, A + h_par + 0.15), (0.15, par + 0.02, 0.025), sup_r, tono(rng, 0.98, 0.05), bisel=0.006)
                elif tipo == "almenas_toscas":
                    h = rng.uniform(0.1, 0.15)
                    for q in range(2):
                        caja(P, (xc + rng.uniform(-0.01, 0.01), yc, A + h_par + h * (q + 0.5) / 2), (0.13 - q * 0.015, par + 0.01, h / 2 - 0.004), "piedra",
                             tono(rng, 0.9, 0.14), bisel=0.014, rng=rng, tosco=0.008, suave=True)
                elif tipo == "hoja":
                    perfil = hoja_perfil(0.115, 0.075, 0.15)
                    prisma(P, perfil, yc - par / 2, yc + par / 2, sup_r, tono(rng, 0.98, 0.03), bisel=0.006, x=xc)
                    _subir(P, len(perfil), A + h_par)
                elif tipo == "redonda":
                    perfil = redonda_perfil(0.12, 0.06)
                    prisma(P, perfil, yc - par / 2, yc + par / 2, sup_r, tono(rng, 0.98, 0.03), bisel=0.008, x=xc)
                    _subir(P, len(perfil), A + h_par)

    # --- piezas
    def tramo(self, nombre, L, v):
        P = Pieza(nombre)
        self.rng = random.Random(self.rec["semilla"] * 100 + v * 7 + int(L * 1000))
        self.lienzo(P, 0.0, L)
        return P

    def nudo(self):
        P = Pieza("nudo")
        self.rng = random.Random(self.rec["semilla"] * 100 + 91)
        r = self.hb + 0.015
        self.caja_mamposteria(P, r, r * (self.ht / self.hb), self.A + 0.02, extra_top=True)
        return P

    def caja_mamposteria(self, P, r0, r1, H, extra_top=True, envolver_redonda=False):
        """Prisma de base cuadrada (r0 al pie, r1 arriba) con mampostería en las cuatro caras."""
        for k in range(4):
            a = k * math.pi / 2
            ex, ey = math.cos(a), math.sin(a)      # normal de la cara
            tx, ty = -ey, ex                      # a lo largo
            def rz(z):
                return r0 + (r1 - r0) * z / H
            def mapa(u, z, d, ex=ex, ey=ey, tx=tx, ty=ty):
                r = rz(z) + d
                return Vector((ex * r + tx * u, ey * r + ty * u, z))
            # La cara se achica con el talud: semiplanos inclinados (|u| <= rz(z)).
            dr = (r1 - r0) / H
            extra = [(1, -dr, r0), (-1, -dr, r0)]
            cara_muro(P, self.rec, self.rng, mapa, -r0, -0.05, r0, H, extra=extra, semilla=k * 5)
            dn = -(self.rec["bisel_cm"] / 100.0 * 0.7 + 0.006)
            f = P.cara([P.v(mapa(-r0 - dn, -self.S, dn)), P.v(mapa(r0 + dn, -self.S, dn)), P.v(mapa(r1 + dn, H, dn)), P.v(mapa(-r1 - dn, H, dn))], "junta", (0.8, 0.8, 0.8), False)
            _mirar(f, mapa, 0, 0)
        # Tapa.
        f = P.cara([P.v((-r1, -r1, H)), P.v((r1, -r1, H)), P.v((r1, r1, H)), P.v((-r1, r1, H))], "junta", (0.85, 0.85, 0.85), False)
        if f is not None:
            f.normal_update()
            if f.normal.z < 0:
                f.normal_flip()
        if extra_top:
            if self.rec["remate"] in ("lajas", "ninguno"):
                caja(P, (0, 0, H + 0.035), (2 * r1 + 0.04, 2 * r1 + 0.04, 0.06), "piedra", tono(self.rng, 0.92, 0.08), bisel=0.012, rng=self.rng, tosco=0.004, suave=True)
            else:
                for k in range(4):
                    a = k * math.pi / 2
                    self.coronar_rotado(P, a, r1, H)

    def coronar_rotado(self, P, a, r, H):
        """Un lado del remate de una caja (para el nudo y la torre cuadrada)."""
        n0 = len(P.bm.verts)
        tipo = self.rec["remate"]
        plaster = self.rec.get("revoque_pct", 0) > 0
        sup_r = "revoque" if plaster else ("ladrillo" if self.rec["aparejo"] == "ladrillo" else "piedra")
        par = 0.1
        caja(P, (0, r - par / 2, H + 0.03), (2 * r, par, 0.06), sup_r, tono(self.rng, 0.94, 0.04), bisel=0.006)
        k = max(1, int(round(2 * r / self.paso)))
        for j in range(k):
            xc = -r + (j + 0.5) * 2 * r / k
            yc = r - par / 2
            if tipo == "almenas":
                caja(P, (xc, yc, H + 0.13), (0.13, par, 0.14), sup_r, tono(self.rng, 0.92, 0.1), bisel=0.01)
                caja(P, (xc, yc, H + 0.21), (0.15, par + 0.02, 0.025), sup_r, tono(self.rng, 0.98, 0.05), bisel=0.006)
            elif tipo == "almenas_toscas":
                caja(P, (xc, yc, H + 0.12), (0.13, par + 0.01, 0.12), "piedra", tono(self.rng, 0.9, 0.14), bisel=0.016, rng=self.rng, tosco=0.008, suave=True)
            elif tipo == "hoja":
                perfil = hoja_perfil(0.115, 0.075, 0.15)
                prisma(P, perfil, yc - par / 2, yc + par / 2, sup_r, tono(self.rng, 0.98, 0.03), bisel=0.006, x=xc)
                _subir(P, len(perfil), H + 0.06)
            elif tipo == "redonda":
                perfil = redonda_perfil(0.12, 0.06)
                prisma(P, perfil, yc - par / 2, yc + par / 2, sup_r, tono(self.rng, 0.98, 0.03), bisel=0.008, x=xc)
                _subir(P, len(perfil), H + 0.06)
        ca, sa = math.cos(a), math.sin(a)
        P.bm.verts.ensure_lookup_table()
        for i in range(n0, len(P.bm.verts)):
            v = P.bm.verts[i]
            x, y = v.co.x, v.co.y
            v.co.x, v.co.y = x * ca - y * sa, x * sa + y * ca

    def torre(self):
        P = Pieza("torre")
        self.rng = random.Random(self.rec["semilla"] * 100 + 77)
        r = max(self.hb + 0.08, 0.4)
        H = self.A + self.torre_extra
        rt = r * 0.93
        if self.rec["torre"] == "redonda":
            self.torre_redonda(P, r, rt, H)
        else:
            self.caja_mamposteria(P, r, rt, H, extra_top=False)
            # Cornisa saliente y remate.
            caja(P, (0, 0, H + 0.03), (2 * rt + 0.1, 2 * rt + 0.1, 0.06), "revoque" if self.rec.get("revoque_pct", 0) else "piedra", tono(self.rng, 0.95, 0.04), bisel=0.012)
            if self.rec["remate"] in ("lajas", "ninguno"):
                # Inca: parapeto liso de lajas, sin almenas.
                for k in range(4):
                    a = k * math.pi / 2
                    n0 = len(P.bm.verts)
                    u = -rt - 0.05
                    while u < rt + 0.05 - 0.02:
                        w = self.rng.uniform(0.12, 0.2)
                        b = min(rt + 0.05, u + w)
                        caja(P, ((u + b) / 2, rt - 0.01, H + 0.1), (b - u - 0.006, 0.11, 0.08), "piedra", tono(self.rng, 0.9, 0.12), bisel=0.012, rng=self.rng, tosco=0.005, suave=True)
                        u = b
                    _girar(P, n0, a)
            else:
                for k in range(4):
                    self.coronar_rotado(P, k * math.pi / 2, rt + 0.05, H + 0.06)
        self.torre_detalles(P, r, rt, H)
        return P

    def torre_redonda(self, P, r, rt, H):
        C = 2 * math.pi * r
        def mapa(u, z, d):
            rr = r + (rt - r) * z / H + d
            a = u / r
            return Vector((math.cos(a) * rr, math.sin(a) * rr, z))
        cara_muro(P, self.rec, self.rng, mapa, 0.0, -0.05, C, H, envolver=True, semilla=3)
        dn = -(self.rec["bisel_cm"] / 100.0 * 0.7 + 0.006)
        lados = 24
        for i in range(lados):
            u0, u1 = C * i / lados, C * (i + 1) / lados
            f = P.cara([P.v(mapa(u0, -self.S, dn)), P.v(mapa(u1, -self.S, dn)), P.v(mapa(u1, H, dn)), P.v(mapa(u0, H, dn))], "junta", (0.8, 0.8, 0.8), False)
            _mirar(f, mapa, (u0 + u1) / 2, 0)
        plaster = self.rec.get("revoque_pct", 0) > 0
        sup_r = "revoque" if plaster else "piedra"
        # Cornisa y piso.
        cilindro(P, (0, 0), rt + 0.06, rt + 0.06, H - 0.01, H + 0.06, 24, sup_r, tono(self.rng, 0.95, 0.03), tapa=True, suave=True)
        # Almenas alrededor.
        n = 10
        for i in range(n):
            a = 2 * math.pi * (i + 0.5) / n
            n0 = len(P.bm.verts)
            if self.rec["remate"] == "redonda":
                perfil = redonda_perfil(0.12, 0.06)
                prisma(P, perfil, -0.05, 0.05, sup_r, tono(self.rng, 0.98, 0.03), bisel=0.008, x=0.0, eje="x")
                _subir(P, len(perfil), H + 0.06)
            else:
                caja(P, (0, 0, H + 0.06 + 0.07), (0.1, 0.13, 0.14), "piedra", tono(self.rng, 0.9, 0.14), bisel=0.016, rng=self.rng, tosco=0.007, suave=True)
            P.bm.verts.ensure_lookup_table()
            ca, sa = math.cos(a), math.sin(a)
            for k in range(n0, len(P.bm.verts)):
                v = P.bm.verts[k]
                x, y = v.co.x + rt + 0.01, v.co.y
                v.co.x, v.co.y = x * ca - y * sa, x * sa + y * ca

    def torre_detalles(self, P, r, rt, H):
        """Saeteras (o hornacinas trapezoidales en lo inca) y paños del equipo en las cuatro caras."""
        inca = self.rec["puerta"] == "trapecio"
        redonda = self.rec["torre"] == "redonda"
        pz = PIEZAS["torre_paño"]
        ancho, alto = pz["ancho_cm"] / 100.0 * 1.25, pz["alto_cm"] / 100.0 * 1.35
        for k in range(4):
            a = k * math.pi / 2 + (math.pi / 4 if redonda else 0.0)
            n0 = len(P.bm.verts)
            rr = (r + (rt - r) * 0.7) + 0.02
            if inca:
                perfil = [(-0.05, 0), (0.05, 0), (0.035, 0.17), (-0.035, 0.17)]
            else:
                perfil = [(-0.022, 0), (0.022, 0), (0.022, 0.2), (0, 0.23), (-0.022, 0.2)]
            prisma(P, perfil, rr - 0.03, rr, "oscuro", (1, 1, 1), bisel=0.0, x=0.12 if not redonda else 0.0)
            _subir(P, len(perfil), H * 0.62)
            if k % 2 == 0 or not redonda:
                rp = rt + (0.07 if not redonda else 0.08)
                pano(P, -0.1 if not redonda else 0.13, rp, H - 0.02, ancho, alto, self.rng)
            _girar(P, n0, a - math.pi / 2)

    def puerta(self):
        P = Pieza("puerta")
        self.rng = random.Random(self.rec["semilla"] * 100 + 55)
        rec = self.rec
        w0 = self.vano
        tipo = rec["puerta"]
        top = self.A + 0.28
        hb, ht = self.hb + 0.03, self.ht + 0.03
        def gr(z):
            return hb + (ht - hb) * z / top
        y_din = self.A * 0.72
        w1 = w0 * (0.72 if tipo == "trapecio" else 1.0)
        rarc = w0
        z_arr = y_din - rarc * 0.9 if tipo == "arco" else y_din
        # Abertura: dentro(u, z) y semiplanos que la recortan en las piedras del borde.
        def dentro(u, z):
            if z < -0.04:
                return False
            if tipo == "arco":
                if z <= z_arr:
                    return abs(u) < w0
                return u * u + (z - z_arr) ** 2 < rarc * rarc
            ww = w0 + (w1 - w0) * max(0.0, min(1.0, z / y_din))
            return abs(u) < ww and z < y_din
        for s in (1, -1):
            def mapa(u, z, d, s=s):
                return Vector((u, s * (gr(z) + d), z))
            polys = aparejo(rec, self.rng, -0.5, -0.05, 0.5, top)
            hueco = None
            if rec.get("revoque_pct", 0) > 0:
                hueco = revoque_con_vano(P, mapa, rec, self.rng, dentro, top, s)
            for poly in polys:
                c = centro(poly)
                if dentro(c[0], c[1]):
                    continue
                poly = recortar_vano(poly, dentro, tipo, w0, w1, y_din, z_arr, rarc)
                if poly is None:
                    continue
                if hueco is not None and not any(hueco(q[0], q[1]) for q in poly + [centro(poly)]):
                    continue
                piedra(P, poly, mapa, rec, self.rng, "ladrillo" if rec["aparejo"] == "ladrillo" else "piedra", tono(self.rng, 0.9, 0.13))
            dn = -(rec["bisel_cm"] / 100.0 * 0.7 + 0.006)
            # Núcleo de las jambas y del tímpano (sin tapar el vano).
            for (ua, ub, za, zb) in ((-0.5, -w0, -self.S, top), (w0, 0.5, -self.S, top), (-w0, w0, y_din if tipo != "arco" else z_arr + rarc * 0.75, top)):
                f = nucleo(P, lambda u, z, s=s: Vector((u, s * (gr(z) + dn), z)), ua, ub, za, zb)
                _mirar(f, mapa, (ua + ub) / 2, (za + zb) / 2)
        # Intradós (las caras de adentro del vano), dintel y hojas.
        sup_i = "revoque" if rec.get("revoque_pct", 0) else "piedra"
        ti = tono(self.rng, 0.82, 0.03)
        if tipo == "arco":
            for sx in (-1, 1):
                _plano(P, (sx * w0, -gr(0), -0.05), (sx * w0, gr(0), -0.05), (sx * w0, gr(z_arr), z_arr), (sx * w0, -gr(z_arr), z_arr), sup_i, ti, Vector((-sx, 0, 0)))
            n = 10
            for i in range(n):
                a0, a1 = math.pi * i / n, math.pi * (i + 1) / n
                p0 = (rarc * math.cos(a0), z_arr + rarc * math.sin(a0))
                p1 = (rarc * math.cos(a1), z_arr + rarc * math.sin(a1))
                g = gr(z_arr + rarc)
                _plano(P, (p0[0], -g, p0[1]), (p0[0], g, p0[1]), (p1[0], g, p1[1]), (p1[0], -g, p1[1]), sup_i, ti, Vector((-math.cos((a0 + a1) / 2), 0, -math.sin((a0 + a1) / 2))))
                # Dovelas: anillo de piedras alrededor del arco, en las dos caras.
                for s in (1, -1):
                    am = (a0 + a1) / 2
                    cx, cz = (rarc + 0.045) * math.cos(am), z_arr + (rarc + 0.045) * math.sin(am)
                    n1 = len(P.bm.verts)
                    caja(P, (0, 0, 0), (0.085, 0.03, 2 * rarc * math.sin(math.pi / n / 2) * 1.12), "revoque" if rec.get("revoque_pct", 0) > 60 else ("ladrillo" if rec["aparejo"] == "ladrillo" else "piedra"),
                         tono(self.rng, 0.95, 0.06), bisel=0.008)
                    P.bm.verts.ensure_lookup_table()
                    cg, sg = math.cos(am), math.sin(am)
                    for k in range(n1, len(P.bm.verts)):
                        v = P.bm.verts[k]
                        x, y, z = v.co.x, v.co.y, v.co.z
                        # x: radial, z: tangencial
                        v.co = Vector((cx + x * cg - z * sg, s * (gr(cz) + 0.012) + y, cz + x * sg + z * cg))
        else:
            for sx in (-1, 1):
                _plano(P, (sx * w0, -gr(0), -0.05), (sx * w0, gr(0), -0.05), (sx * w1, gr(y_din), y_din), (sx * w1, -gr(y_din), y_din), sup_i, ti, Vector((-sx, 0, 0)))
            # Dintel: un monolito (inca) o una viga.
            if tipo == "trapecio":
                caja(P, (0, 0, y_din + 0.05), (2 * w1 + 0.16, 2 * gr(y_din) + 0.02, 0.1), "piedra", tono(self.rng, 0.95, 0.04), bisel=0.015, rng=self.rng, tosco=0.003, suave=True)
            else:
                caja(P, (0, 0, y_din + 0.035), (2 * w0 + 0.14, 2 * gr(y_din) + 0.02, 0.07), "tablas", (0.75, 0.75, 0.75), bisel=0.008)
        # Hojas de tablas con herrajes (cerradas, al medio del grosor).
        tablas = max(4, int(round(2 * w0 / 0.06)))
        for j in range(tablas):
            u0 = -w0 + j * 2 * w0 / tablas
            u1 = u0 + 2 * w0 / tablas
            um = (u0 + u1) / 2
            if tipo == "arco":
                zt = z_arr + math.sqrt(max(0.0, rarc * rarc - um * um)) - 0.01
            elif tipo == "trapecio":
                zt = y_din - 0.01
                if abs(um) > w1:
                    continue
            else:
                zt = y_din - 0.005
            caja(P, (um, 0, (zt - 0.05) / 2), (u1 - u0 - 0.004, 0.045, zt + 0.05), "tablas", tono(self.rng, 0.82, 0.12), bisel=0.004)
        for zz in (0.12, y_din * 0.55):
            for s in (1, -1):
                caja(P, (0, s * 0.026, zz), (2 * w1 - 0.02, 0.008, 0.03), "hierro", (0.9, 0.9, 0.9), bisel=0.002)
                for u in (-w1 * 0.6, -w1 * 0.2, w1 * 0.2, w1 * 0.6):
                    caja(P, (u, s * 0.032, zz), (0.014, 0.008, 0.014), "hierro", (1, 1, 1), bisel=0.003)
        # Remate y paños del equipo en las dos caras.
        if rec["remate"] in ("lajas", "ninguno"):
            u = -0.5
            while u < 0.5 - 0.02:
                w = self.rng.uniform(0.14, 0.24)
                b = min(0.5, u + w)
                caja(P, ((u + b) / 2, 0, top + 0.035), (b - u - 0.006, 2 * gr(top) + 0.05, 0.07), "piedra", tono(self.rng, 0.92, 0.1), bisel=0.012, rng=self.rng, tosco=0.004, suave=True)
                u = b
        else:
            self.coronar(P, -0.5, 0.5, top, ancho=gr(top))
        pz = PIEZAS["torre_paño"]
        for s in (1, -1):
            for sx in (-1, 1):
                n0 = len(P.bm.verts)
                pano(P, sx * (w0 + 0.5) / 2, gr(top * 0.9) + 0.012, top - 0.03, pz["ancho_cm"] / 100.0 * 1.1, pz["alto_cm"] / 100.0 * 1.4, self.rng)
                if s < 0:
                    _espejo_y(P, n0)
        return P


def revoque_con_vano(P, mapa, rec, rng, dentro, top, s):
    """Revoque de la cara de la puerta (sin tapar el vano)."""
    pct = rec.get("revoque_pct", 0)
    sobre = rec["abombado_cm"] / 100.0 + rec.get("rustico", 0.5) * 0.02
    hueco = revoque(P, lambda u, z, d: mapa(u, z, d + sobre), -0.5, -0.03, 0.5, top, pct, rng, 17 + s)
    # Borra las caras del revoque que caen en el vano.
    P.bm.faces.ensure_lookup_table()
    quitar = []
    for f in P.bm.faces:
        if f.material_index != P.mat("revoque"):
            continue
        c = f.calc_center_median()
        if (c.y > 0) == (s > 0) and dentro(c.x, c.z):
            quitar.append(f)
    bmesh.ops.delete(P.bm, geom=quitar, context="FACES")
    return lambda u, z: hueco(u, z) or dentro(u, z)


def recortar_vano(poly, dentro, tipo, w0, w1, y_din, z_arr, rarc):
    """Recorta una piedra del borde del vano (aproximado: por la tangente del arco o los lados)."""
    if not any(dentro(q[0], q[1]) for q in poly):
        return poly
    c = centro(poly)
    p = poly
    if tipo == "arco" and c[1] > z_arr:
        dx, dz = c[0], c[1] - z_arr
        L = math.hypot(dx, dz) or 1.0
        nx, nz = dx / L, dz / L
        # queda lo de afuera del círculo: n·(q - centro) >= rarc
        p = recortar(p, -nx, -nz, -(rarc + nz * z_arr))
    else:
        if abs(c[0]) >= w0 * 0.5:
            sx = 1 if c[0] > 0 else -1
            p = recortar(p, -sx, 0, -w0)
        else:
            p = recortar(p, 0, -1, -y_din)
    if len(p) < 3 or area(p) < 3e-5:
        return None
    return p


def _plano(P, a, b, c, d, sup, t, normal):
    f = P.cara([P.v(a), P.v(b), P.v(c), P.v(d)], sup, t, False)
    if f is not None:
        f.normal_update()
        if f.normal.dot(normal) < 0:
            f.normal_flip()


def _subir(P, n_perfil, dz):
    """Sube lo último que armó prisma() (n_perfil vértices por anillo) dz en z."""
    P.bm.verts.ensure_lookup_table()
    cant = n_perfil * 4 + 2 * n_perfil * 2
    # prisma crea: 2 tapas × (perfil + interior) + costados (4 por lado) — se suben todos los
    # vértices nuevos desde la marca.
    for v in P.bm.verts[len(P.bm.verts) - _ultimos(P):]:
        v.co.z += dz


_MARCA = {}


def _ultimos(P):
    return len(P.bm.verts) - _MARCA.get(id(P), 0)


def _girar(P, n0, a):
    P.bm.verts.ensure_lookup_table()
    ca, sa = math.cos(a), math.sin(a)
    for i in range(n0, len(P.bm.verts)):
        v = P.bm.verts[i]
        x, y = v.co.x, v.co.y
        v.co.x, v.co.y = x * ca - y * sa, x * sa + y * ca


def _espejo_y(P, n0):
    P.bm.verts.ensure_lookup_table()
    fs = set()
    for i in range(n0, len(P.bm.verts)):
        v = P.bm.verts[i]
        v.co.y = -v.co.y
        fs.update(v.link_faces)
    for f in fs:
        f.normal_flip()


def hoja_perfil(w, h0, h1):
    """Bai sema: base recta y punta de hoja (curva convexa hasta el ápice)."""
    p = [(-w / 2, 0), (w / 2, 0), (w / 2, h0)]
    n = 5
    for i in range(1, n):
        t = i / n
        x = w / 2 * (1 - t) ** 0.8
        z = h0 + h1 * (1 - (1 - t) ** 1.6)
        p.append((x, z))
    p.append((0, h0 + h1))
    for i in range(n - 1, 0, -1):
        t = i / n
        x = -w / 2 * (1 - t) ** 0.8
        z = h0 + h1 * (1 - (1 - t) ** 1.6)
        p.append((x, z))
    p.append((-w / 2, h0))
    return p


def redonda_perfil(w, h0):
    p = [(-w / 2, 0), (w / 2, 0), (w / 2, h0)]
    n = 7
    for i in range(1, n):
        a = math.pi * i / n
        p.append((w / 2 * math.cos(a), h0 + w / 2 * math.sin(a)))
    p.append((-w / 2, h0))
    return p


def pano(P, u, y, z_top, ancho, alto, rng):
    """Paño del equipo colgado de una vara, con ondas y la punta en V; mira hacia +y."""
    tabl = (0.7, 0.7, 0.7)
    caja(P, (u, y + 0.012, z_top + 0.012), (ancho + 0.05, 0.02, 0.02), "tablas", tabl, bisel=0.004)
    nx, nz = 4, 5
    filas = []
    for j in range(nz + 1):
        t = j / nz
        fila = []
        for i in range(nx + 1):
            s = i / nx
            x = u - ancho / 2 + ancho * s
            zz = z_top - alto * 0.8 * t
            if j == nz:
                zz -= alto * 0.2 * (1 - abs(s - 0.5) * 2)
            dy = 0.012 * math.sin(s * math.pi * 2 + t * 1.5) * t + 0.01
            fila.append(P.v((x, y + 0.02 + dy, zz)))
        filas.append(fila)
    for j in range(nz):
        for i in range(nx):
            k = 1.0 - 0.15 * (j / nz)
            f = P.cara([filas[j][i], filas[j + 1][i], filas[j + 1][i + 1], filas[j][i + 1]], "equipo", (k, k, k), True)
            if f is not None:
                f.normal_update()
                if f.normal.y < 0:
                    f.normal_flip()


# prisma() y caja() marcan desde dónde subir/girar: se envuelven para dejar la marca.
_prisma_orig = prisma


def prisma(P, perfil, *a, **k):  # noqa: F811
    _MARCA[id(P)] = len(P.bm.verts)
    return _prisma_orig(P, perfil, *a, **k)


# ------------------------------------------------------------------ Empalizadas

class Empalizada:
    def __init__(self, estilo):
        self.estilo = estilo
        self.st = PIEZAS["empalizadas"][estilo]
        self.kit = KIT["empalizadas"][estilo]
        self.pu = PIEZAS["empalizadas"]["puerta"]
        self.rng = random.Random(self.kit["semilla"])
        self.sup = self.kit["superficie"]

    def poste(self, P, x, y, r, h, rng, punta=None, tipo=None):
        tipo = tipo or self.kit["poste"]
        punta = self.st.get("punta", True) if punta is None else punta
        t = tono(rng, 0.88, 0.14, 0.05)
        lean = (0.0, 0.0)
        if tipo == "palo":
            lean = (rng.uniform(-1, 1) * 0.035, rng.uniform(-1, 1) * 0.035)
        curva = (lambda f, l=lean, w=rng.uniform(0, 6): (l[0] * f + 0.012 * math.sin(f * 3 + w), l[1] * f + 0.012 * math.cos(f * 2.5 + w))) if tipo == "palo" else (lambda f, l=lean: (l[0] * f, l[1] * f))
        lados = 8 if tipo != "palo" else 7
        giro = rng.uniform(0, 1)
        if tipo == "tacuara":
            # Caña con nudos cada ~25 cm y el corte en bisel arriba.
            nudos = max(2, int(h / 0.25))
            z = -0.25
            for k in range(nudos + 1):
                z1 = min(h, -0.25 + (h + 0.25) * (k + 1) / (nudos + 1))
                cilindro(P, (x, y), r, r * 0.97, z, z1 - 0.012, lados, self.sup, t, tapa=False, giro=giro)
                cilindro(P, (x, y), r * 1.08, r * 1.08, z1 - 0.012, z1, lados, self.sup, (t[0] * 0.8, t[1] * 0.8, t[2] * 0.7), tapa=False, giro=giro)
                z = z1
            # Corte en bisel: tapa inclinada.
            vs = []
            for i in range(lados):
                a = giro + 2 * math.pi * i / lados
                vs.append(P.v((x + math.cos(a) * r, y + math.sin(a) * r, h + (math.cos(a) + 1) * r * (1.8 if punta else 0.3))))
            fila = [P.v((x + math.cos(giro + 2 * math.pi * i / lados) * r, y + math.sin(giro + 2 * math.pi * i / lados) * r, h)) for i in range(lados)]
            for i in range(lados):
                P.cara([fila[i], fila[(i + 1) % lados], vs[(i + 1) % lados], vs[i]], self.sup, t, True)
            P.cara(vs, self.sup, (min(1, t[0] * 1.25), min(1, t[1] * 1.2), min(1, t[2] * 1.0)), False)
            return
        filas = cilindro(P, (x, y), r, r * 0.9, -0.3, h, lados, self.sup, t, tapa=False, giro=giro, anillos=5, ruido=0.08, rng=rng, curva=curva)
        top = filas[-1]
        cx = x + curva(1.0)[0]
        cy = y + curva(1.0)[1]
        claro = (min(1, t[0] * 1.35), min(1, t[1] * 1.28), min(1, t[2] * 1.15))  # madera fresca del corte
        if punta:
            ag = r * 2.4 * rng.uniform(0.8, 1.2)
            mid = []
            for i in range(lados):
                a = giro + 2 * math.pi * i / lados + rng.uniform(-0.15, 0.15)
                rr = r * 0.9 * rng.uniform(0.35, 0.55)
                mid.append(P.v((cx + math.cos(a) * rr, cy + math.sin(a) * rr, h + ag * rng.uniform(0.45, 0.6))))
            ap = P.v((cx + rng.uniform(-1, 1) * r * 0.2, cy + rng.uniform(-1, 1) * r * 0.2, h + ag))
            for i in range(lados):
                P.cara([top[i], top[(i + 1) % lados], mid[(i + 1) % lados], mid[i]], self.sup, claro, False)
                P.cara([mid[i], mid[(i + 1) % lados], ap], self.sup, claro, False)
        else:
            # Corte recto algo inclinado: la cara de la veta.
            P.cara(top, self.sup, claro, False)

    def atadura(self, P, x0, x1, y, z, r, rng, cuerda=True):
        """Varilla o soga horizontal a lo largo de la fila."""
        n = 6
        filas = []
        for k in range(2):
            xx = x0 if k == 0 else x1
            fila = []
            for i in range(n):
                a = 2 * math.pi * i / n
                fila.append(P.v((xx, y + math.cos(a) * r, z + math.sin(a) * r + (rng.uniform(-0.01, 0.01) if k else 0))))
            filas.append(fila)
        t = tono(rng, 0.8, 0.08)
        for i in range(n):
            f = P.cara([filas[0][i], filas[1][i], filas[1][(i + 1) % n], filas[0][(i + 1) % n]], "cuerda" if cuerda else self.sup, t, True)
            if f is not None:
                f.normal_update()
                c = (filas[0][i].co + filas[1][(i + 1) % n].co) / 2
                if f.normal.dot(Vector((0, c.y - y, c.z - z))) < 0:
                    f.normal_flip()

    def terraplen(self, P, x0, x1, rng, ancho=0.42, alto=0.1):
        perfil = [(-ancho, -0.02), (-ancho * 0.52, alto * 0.7), (0, alto), (ancho * 0.52, alto * 0.7), (ancho, -0.02)]
        pasos = max(2, int((x1 - x0) / 0.1))
        filas = []
        for i in range(pasos + 1):
            x = x0 + (x1 - x0) * i / pasos
            fila = []
            for (yy, zz) in perfil:
                zz2 = zz + (noise.noise(Vector((x * 7, yy * 7, 0.5))) * 0.015 if 0 < abs(yy) < ancho else 0)
                fila.append(P.v((x, yy, zz2)))
            filas.append(fila)
        for i in range(pasos):
            for k in range(len(perfil) - 1):
                tt = 0.85 + 0.15 * rng.random()
                f = P.cara([filas[i][k], filas[i + 1][k], filas[i + 1][k + 1], filas[i][k + 1]], "tierra", (tt, tt, tt), True)
                if f is not None:
                    f.normal_update()
                    if f.normal.z < 0:
                        f.normal_flip()

    def fila_postes(self, P, x0, x1, rng):
        st = self.st
        r = st["radio_cm"] / 100.0
        paso = st["paso_cm"] / 100.0
        alto = st["alto_cm"] / 100.0
        desp = st.get("desparejo_pct", 10) / 100.0
        filas = st.get("filas", 1)
        sep = st.get("separacion_cm", 30) / 100.0
        L = x1 - x0
        k = max(1, int(round(L / paso)))
        if st.get("terraplen"):
            self.terraplen(P, x0, x1, rng, ancho=0.42 + (sep / 2 if filas > 1 else 0))
        for f in range(filas):
            y = (f - (filas - 1) * 0.5) * sep
            for j in range(k):
                x = x0 + (j + 0.5) * L / k
                h = alto * (1.0 + desp * rng.uniform(-1, 1))
                self.poste(P, x + rng.uniform(-0.008, 0.008), y + rng.uniform(-0.012, 0.012), r * rng.uniform(0.85, 1.15), h, rng)
            for pct in st.get("atado_pct", [40]):
                z = pct / 100.0 * alto
                for s in (1, -1):
                    self.atadura(P, x0, x1, y + s * (r + 0.012), z + rng.uniform(-0.02, 0.02), 0.011 if self.kit["poste"] != "palo" else 0.02, rng, cuerda=self.kit["poste"] != "palo")
        if st.get("estrepes"):
            ks = max(1, int(round(L / 0.2)))
            for j in range(ks):
                x = x0 + (j + 0.5) * L / ks
                for s in (1, -1):
                    n0 = len(P.bm.verts)
                    yb = s * (0.17 + 0.07 * rng.random())
                    cilindro(P, (0, 0), 0.016, 0.0, -0.05, 0.17, 4, self.sup, tono(rng, 0.8, 0.1), tapa=False, suave=False)
                    P.bm.verts.ensure_lookup_table()
                    inc = 0.75 * s
                    for i in range(n0, len(P.bm.verts)):
                        v = P.bm.verts[i]
                        z = v.co.z
                        v.co = Vector((x + v.co.x, yb + v.co.y + inc * max(0.0, z), z * 0.8))

    def tramo(self, nombre, L, v):
        P = Pieza(nombre)
        rng = random.Random(self.kit["semilla"] * 100 + v * 7 + int(L * 1000))
        self.fila_postes(P, 0.0, L, rng)
        return P

    def nudo(self):
        P = Pieza("nudo")
        rng = random.Random(self.kit["semilla"] * 100 + 91)
        r = self.st["radio_cm"] / 100.0 * 1.5
        filas = self.st.get("filas", 1)
        sep = self.st.get("separacion_cm", 30) / 100.0
        for f in range(filas):
            y = (f - (filas - 1) * 0.5) * sep
            self.poste(P, 0.0, y, r, self.st["alto_cm"] / 100.0 * 1.04, rng)
        if self.st.get("terraplen"):
            n0 = len(P.bm.verts)
            self.terraplen(P, -0.25, 0.25, rng, ancho=0.42 + (sep / 2 if filas > 1 else 0))
        return P

    def puerta(self):
        P = Pieza("puerta")
        rng = random.Random(self.kit["semilla"] * 100 + 55)
        pu = self.pu
        w0 = pu["vano_cm"] / 200.0
        rp = pu["poste_radio_cm"] / 100.0
        alto = self.st["alto_cm"] / 100.0
        top = alto + pu["extra_cm"] / 100.0
        filas = self.st.get("filas", 1)
        sep = self.st.get("separacion_cm", 30) / 100.0
        for s in (-1, 1):
            x = s * (w0 + rp * 0.5)
            for f in range(filas):
                y = (f - (filas - 1) * 0.5) * sep
                self.poste(P, x, y, rp, top, rng, punta=self.st.get("punta", True), tipo="palo" if self.kit["poste"] == "palo" else "tronco")
            a, b = sorted((s * 0.5, s * (w0 + rp * 1.6)))
            self.fila_postes(P, a, b, rng)
        # Travesaño (un tronco acostado) y hoja de tablas con dos travesaños y la riostra.
        y_tr = top - 0.16
        n0 = len(P.bm.verts)
        cilindro(P, (0, 0), rp * 0.6, rp * 0.6, -(w0 + rp * 2.0), (w0 + rp * 2.0), 8, "madera", tono(rng, 0.85, 0.05), tapa=True, anillos=3, ruido=0.05, rng=rng)
        P.bm.verts.ensure_lookup_table()
        for i in range(n0, len(P.bm.verts)):
            v = P.bm.verts[i]
            x, y, z = v.co
            v.co = Vector((z, y, y_tr + x * 0.0 + (v.co.x)))
        tablas = max(4, int(round(2 * w0 / 0.07)))
        for j in range(tablas):
            u0 = -w0 + j * 2 * w0 / tablas
            u1 = u0 + 2 * w0 / tablas
            zt = y_tr - 0.06 - 0.03 * rng.random()
            caja(P, ((u0 + u1) / 2, 0, (zt - 0.05) / 2), (u1 - u0 - 0.006, 0.04, zt + 0.05), "tablas", tono(rng, 0.85, 0.12), bisel=0.005)
        for zz in (0.18, y_tr * 0.7):
            for s in (1, -1):
                caja(P, (0, s * 0.03, zz), (2 * w0 - 0.03, 0.02, 0.06), "tablas", tono(rng, 0.75, 0.05), bisel=0.005)
        for s in (1, -1):
            n1 = len(P.bm.verts)
            L = math.hypot(2 * w0 - 0.08, y_tr * 0.52)
            caja(P, (0, 0, 0), (L, 0.018, 0.055), "tablas", tono(rng, 0.72, 0.05), bisel=0.004)
            ang = math.atan2(y_tr * 0.52, 2 * w0 - 0.08)
            P.bm.verts.ensure_lookup_table()
            for i in range(n1, len(P.bm.verts)):
                v = P.bm.verts[i]
                x, y, z = v.co
                v.co = Vector((x * math.cos(ang) - z * math.sin(ang), s * 0.03 + y, (0.18 + y_tr * 0.7) / 2 + x * math.sin(ang) + z * math.cos(ang)))
        # Paños del equipo colgados del travesaño, en las dos caras.
        pz = PIEZAS["torre_paño"]
        for s in (1, -1):
            n0 = len(P.bm.verts)
            pano(P, 0.0, rp * 0.6 + 0.01, y_tr - 0.02, pz["ancho_cm"] / 100.0 * 1.5, pz["alto_cm"] / 100.0 * 1.3, rng)
            if s < 0:
                _espejo_y(P, n0)
        return P


# ------------------------------------------------------------------ Oclusión, materiales, salida

DIRS = []


def _dirs(n=24):
    if DIRS:
        return DIRS
    g = math.pi * (3 - math.sqrt(5))
    for i in range(n):
        z = 1 - (i + 0.5) / n          # hemisferio, más rayos cerca de la normal
        r = math.sqrt(max(0.0, 1 - z * z))
        DIRS.append(Vector((math.cos(g * i) * r, math.sin(g * i) * r, z)))
    return DIRS


def hornear_ao(P, dist=0.3, fuerza=0.9, suelo=True):
    bm = P.bm
    bm.verts.index_update()
    bm.normal_update()
    tmp = bm.copy()
    if suelo:
        a = tmp.verts.new((-3, -3, 0))
        b = tmp.verts.new((3, -3, 0))
        c = tmp.verts.new((3, 3, 0))
        d = tmp.verts.new((-3, 3, 0))
        tmp.faces.new((a, b, c, d))
    tree = BVHTree.FromBMesh(tmp)
    tmp.free()
    ds = _dirs()
    ao = {}
    for v in bm.verts:
        n = v.normal if v.normal.length > 0.1 else Vector((0, 0, 1))
        if v.co.z < -0.02:
            ao[v.index] = 0.35
            continue
        # base ortonormal
        t = n.orthogonal().normalized()
        b2 = n.cross(t)
        o = v.co + n * 0.004
        hits = 0.0
        for d in ds:
            w = t * d.x + b2 * d.y + n * d.z
            loc, nor, idx, dd = tree.ray_cast(o, w, dist)
            if loc is not None:
                hits += 1.0 - dd / dist * 0.5
        ao[v.index] = max(0.25, 1.0 - fuerza * hits / len(ds))
    bm.verts.index_update()
    for f in bm.faces:
        for lo in f.loops:
            c = lo[P.col]
            k = ao[lo.vert.index]
            lo[P.col] = (c[0] * k, c[1] * k, c[2] * k, 1.0)


def material(nombre):
    m = bpy.data.materials.get(nombre)
    if m is None:
        m = bpy.data.materials.new(nombre)
        m.use_nodes = True
        nt = m.node_tree
        bsdf = nt.nodes.get("Principled BSDF")
        ca = nt.nodes.new("ShaderNodeVertexColor")
        ca.layer_name = "Col"
        nt.links.new(ca.outputs["Color"], bsdf.inputs["Base Color"])
    return m


def a_objeto(P, x=0.0, y=0.0):
    me = bpy.data.meshes.new(P.nombre)
    bmesh.ops.remove_doubles(P.bm, verts=list(P.bm.verts), dist=0.0005)
    P.bm.to_mesh(me)
    for nombre in P.mats:
        me.materials.append(material(nombre))
    if "Col" in me.color_attributes:
        me.color_attributes.active_color = me.color_attributes["Col"]
    ob = bpy.data.objects.new(P.nombre, me)
    ob.location = (x, y, 0)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def limpiar():
    for ob in list(bpy.data.objects):
        bpy.data.objects.remove(ob)
    for me in list(bpy.data.meshes):
        bpy.data.meshes.remove(me)


def exportar(ruta):
    bpy.ops.export_scene.gltf(filepath=ruta, export_format="GLB", export_yup=True, export_apply=False,
                              export_vertex_color="ACTIVE", export_normals=True, export_materials="EXPORT",
                              export_texcoords=False, use_selection=False)


def vista(ruta, objs):
    """Render rápido de control (Workbench con el color por vértice)."""
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_WORKBENCH"
    sc.display.shading.light = "STUDIO"
    sc.display.shading.color_type = "VERTEX"
    sc.display.shading.show_shadows = True
    sc.display.shading.show_cavity = False
    sc.render.resolution_x, sc.render.resolution_y = 1600, 700
    xs = [o.location.x for o in objs]
    cx = (min(xs) + max(xs)) / 2
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    sc.collection.objects.link(cam)
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = max(xs) - min(xs) + 2.0
    cam.location = (cx, -6.0, 4.0)
    cam.rotation_euler = (math.radians(60), 0, 0)
    sc.camera = cam
    me = bpy.data.meshes.new("suelo")
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=40)
    bm.to_mesh(me)
    sc.collection.objects.link(bpy.data.objects.new("suelo", me))
    sc.render.filepath = ruta
    bpy.ops.render.render(write_still=True)
    for n in ("cam", "suelo"):
        bpy.data.objects.remove(bpy.data.objects[n])


def estilo_piedra(nombre):
    M = Muro(nombre)
    V = KIT.get("variantes", 3)
    piezas = []
    for v in range(V):
        piezas.append(M.tramo("tramo_%d" % v, 0.5, v))
        piezas.append(M.tramo("diag_%d" % v, 0.7071, v))
    piezas.append(M.nudo())
    piezas.append(M.puerta())
    piezas.append(M.torre())
    return piezas


def estilo_palos(nombre):
    E = Empalizada(nombre)
    V = KIT.get("variantes", 3)
    piezas = []
    for v in range(V):
        piezas.append(E.tramo("tramo_%d" % v, 0.5, v))
        piezas.append(E.tramo("diag_%d" % v, 0.7071, v))
    piezas.append(E.nudo())
    piezas.append(E.puerta())
    return piezas


def main():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    estilos = list(KIT["estilos"].keys()) + list(KIT["empalizadas"].keys())
    vista_dir = None
    for a in args:
        if a.startswith("--estilo="):
            estilos = a.split("=", 1)[1].split(",")
        if a.startswith("--vista="):
            vista_dir = a.split("=", 1)[1]
    os.makedirs(SALIDA, exist_ok=True)
    for e in estilos:
        limpiar()
        piezas = estilo_piedra(e) if e in KIT["estilos"] else estilo_palos(e)
        objs = []
        x = 0.0
        tris = 0
        for P in piezas:
            hornear_ao(P)
            ob = a_objeto(P, x, 0.0)
            tris += sum(len(p.vertices) - 2 for p in ob.data.polygons)
            objs.append(ob)
            x += 1.6
        if vista_dir:
            os.makedirs(vista_dir, exist_ok=True)
            vista(os.path.join(vista_dir, "kit_%s.png" % e), objs)
        for ob in objs:
            ob.location = (0, 0, 0)
        ruta = os.path.join(SALIDA, e + ".glb")
        exportar(ruta)
        print("KIT %s: %d piezas, %d triángulos, %s" % (e, len(objs), tris, ruta))


if __name__ == "__main__":
    main()
