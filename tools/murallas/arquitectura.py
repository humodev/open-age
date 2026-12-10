"""Edificios hechos a mano en Blender para lo que los modelos generativos no dan (proceso/100).

    blender -b --factory-startup -P tools/murallas/arquitectura.py -- [--modelo=colonial_casa,lalibela] [--vista=dir]

Usa las mismas piezas que el kit de murallas (tools/murallas/kit_murallas.py): piedras biseladas,
revoque gastado con el adobe o la piedra debajo, oclusión horneada en el color por vértice y
superficies con nombre (revoque, ladrillo, piedra, junta, teja, paja, tablas, hierro, oscuro,
equipo) que el juego pinta con las capas de material real (src/game/muralla_kit.gd).

  colonial_casa     casa encalada de adobe con techo de teja (canal y cobija), puerta de tablas,
                    ventanas con reja y el toldo del color del equipo (medidas del prop
                    `casa_colonial` de recintos.gd: 0,52 × 0,40, muro de 0,30)
  colonial_capilla  capilla encalada con espadaña, campana, contrafuertes y puerta en arco (sin
                    color del equipo; medidas del prop `capilla`: 0,38 × 0,62, muro de 0,40)
  colonial_almacen  almacén largo encalado, portón de dos hojas abierto, cajones y bolsas
  lalibela          iglesia en cruz griega tallada en la toba (Bete Giyorgis), con la roca
                    alrededor y el foso (sagrada: sin color del equipo)
  kancha_sala       sala de piedra ajustada poligonal con puertas y hornacinas trapezoidales y
                    techo de ichu empinado y grueso (el Qorikancha; sin color del equipo)
Ejes: x a lo largo, el frente mira a -y (Godot: +z), z arriba; suelo en z = 0.
"""
import math
import os
import random
import sys

import bmesh
from mathutils import Vector, noise

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_murallas as K  # noqa: E402

SALIDA = os.path.join(K.REPO, "assets", "generados", "arquitectura")


# ------------------------------------------------------------------ Paredes con vanos

def pared(P, rec, rng, mapa, u0, u1, z0, z1, vanos=(), pct=None, sup="ladrillo", semilla=0, extra=()):
    """Una cara de muro (aparejo con revoque gastado) con vanos rectangulares o de arco.
    vanos: (ua, ub, za, zb, arco) con arco = radio del medio punto arriba (0 = recto)."""
    def dentro(u, z):
        for (a, b, za, zb, r) in vanos:
            if a < u < b and za < z < zb:
                return True
            if r > 0 and za < z:
                cu = (a + b) / 2
                if (u - cu) ** 2 + (z - zb) ** 2 < r * r:
                    return True
        return False
    pct = rec.get("revoque_pct", 0) if pct is None else pct
    v_ini = len(P.bm.verts)
    hueco = None
    if pct > 0:
        sobre = rec["abombado_cm"] / 100.0 + rec.get("rustico", 0.5) * 0.02
        n0 = len(P.bm.faces)
        hueco = K.revoque(P, lambda u, z, d: mapa(u, z, d + sobre), u0, z0, u1, z1, pct, rng, semilla, celda=0.03 if (u1 - u0) < 1.5 else 0.06)
        P.bm.faces.ensure_lookup_table()
        quitar = [f for f in P.bm.faces[n0:] if _en_vano(f, mapa, dentro, u0, u1, z0, z1)]
        bmesh.ops.delete(P.bm, geom=quitar, context="FACES")
    for poly in K.aparejo(rec, rng, u0, z0, u1, z1, extra):
        c = K.centro(poly)
        if dentro(c[0], c[1]):
            continue
        if any(dentro(q[0], q[1]) for q in poly):
            # Recorta contra el lado más cercano del vano.
            for (a, b, za, zb, r) in vanos:
                if a - 0.05 < c[0] < b + 0.05 and za - 0.05 < c[1] < zb + r + 0.05:
                    if c[1] > zb and r == 0:
                        poly = K.recortar(poly, 0, -1, -zb)
                    elif c[0] < a:
                        poly = K.recortar(poly, 1, 0, a)
                    elif c[0] > b:
                        poly = K.recortar(poly, -1, 0, -b)
                    elif r > 0:
                        cu = (a + b) / 2
                        dx, dz = c[0] - cu, c[1] - zb
                        L = math.hypot(dx, dz) or 1
                        poly = K.recortar(poly, -dx / L, -dz / L, -(r + (dx / L) * cu + (dz / L) * zb))
                    if len(poly) < 3:
                        break
            if len(poly) < 3 or K.area(poly) < 2e-5:
                continue
        if hueco is not None and not any(hueco(q[0], q[1]) for q in poly + [K.centro(poly)]):
            continue
        K.piedra(P, poly, mapa, rec, rng, sup, K.tono(rng, 0.9, 0.12))
    # Núcleo (lo que se ve en las juntas y en el fondo de los huecos), sin tapar los vanos.
    dn = -(rec["bisel_cm"] / 100.0 * 0.7 + 0.006)
    franjas = sorted(set([u0, u1] + [v[0] for v in vanos] + [v[1] for v in vanos]))
    for i in range(len(franjas) - 1):
        a, b = franjas[i], franjas[i + 1]
        um = (a + b) / 2
        cortes = [(z0, z1)]
        for (va, vb, za, zb, r) in vanos:
            if va <= um <= vb:
                top = zb + (math.sqrt(max(0.0, r * r - (um - (va + vb) / 2) ** 2)) if r > 0 else 0.0)
                nuevos = []
                for (ca, cb) in cortes:
                    if cb <= za or ca >= top:
                        nuevos.append((ca, cb))
                    else:
                        if ca < za:
                            nuevos.append((ca, za))
                        if cb > top:
                            nuevos.append((top, cb))
                cortes = nuevos
        for (ca, cb) in cortes:
            f = K.nucleo(P, lambda u, z: mapa(u, z, dn), a, b, ca, cb)
            K._mirar(f, mapa, um, (ca + cb) / 2)
    if extra:
        # Hastiales: lo que pasa de los planos (revoque y núcleo) se baja hasta el plano.
        o = mapa(0, 0, 0)
        eu = mapa(1, 0, 0) - o
        ez = mapa(0, 1, 0) - o
        en = mapa(0, 0, 1) - o
        P.bm.verts.ensure_lookup_table()
        for i in range(v_ini, len(P.bm.verts)):
            v = P.bm.verts[i]
            d = v.co - o
            u = d.dot(eu) / eu.length_squared
            z = d.dot(ez) / ez.length_squared
            zt = min(((c - a_ * u) / b_) for (a_, b_, c) in extra if b_ > 0)
            if z > zt:
                v.co = v.co + ez * (zt - z) / ez.length_squared * ez.length_squared / ez.length_squared


def _en_vano(f, mapa, dentro, u0, u1, z0, z1):
    # El centro de la cara en (u, z): se busca por la grilla (sirve para caras planas).
    c = f.calc_center_median()
    o = mapa(0, 0, 0)
    eu = mapa(1, 0, 0) - o
    ez = mapa(0, 1, 0) - o
    d = c - o
    u = d.dot(eu) / max(eu.length_squared, 1e-9)
    z = d.dot(ez) / max(ez.length_squared, 1e-9)
    return dentro(u, z)


def mapa_cara(o, eu, en):
    """Cara plana: origen o, a lo largo eu, hacia afuera en (z arriba)."""
    o, eu, en = Vector(o), Vector(eu), Vector(en)
    return lambda u, z, d: o + eu * u + Vector((0, 0, z)) + en * d


def jamba(P, mapa, a, b, za, zb, fondo, sup, t, arco=0.0):
    """Las caras de adentro de un vano (mochetas, dintel o intradós del arco)."""
    for (u, s) in ((a, 1), (b, -1)):
        K._plano(P, mapa(u, za, 0.002), mapa(u, zb, 0.002), mapa(u, zb, -fondo), mapa(u, za, -fondo), sup, t, mapa(u + s, 0, 0) - mapa(u, 0, 0))
    if arco > 0:
        cu = (a + b) / 2
        n = 8
        for i in range(n):
            a0, a1 = math.pi * i / n, math.pi * (i + 1) / n
            p0 = (cu + arco * math.cos(a0), zb + arco * math.sin(a0))
            p1 = (cu + arco * math.cos(a1), zb + arco * math.sin(a1))
            am = (a0 + a1) / 2
            ref = mapa(cu, zb, 0) - mapa(cu + math.cos(am), zb + math.sin(am), 0)
            K._plano(P, mapa(p0[0], p0[1], 0.002), mapa(p1[0], p1[1], 0.002), mapa(p1[0], p1[1], -fondo), mapa(p0[0], p0[1], -fondo), sup, t, ref)
    else:
        K._plano(P, mapa(a, zb, 0.002), mapa(b, zb, 0.002), mapa(b, zb, -fondo), mapa(a, zb, -fondo), sup, t, mapa(0, -1, 0) - mapa(0, 0, 0))


# ------------------------------------------------------------------ Techos

def tejado(P, L, w, z0, pend, sale, rng, sup="teja", sobre_hastial=0.03, tablas=True):
    """Techo a dos aguas con la cumbrera a lo largo de x (de -L/2 a L/2), aleros de `sale`,
    tablazón con grosor y teja de canal y cobija (medias cañas alternadas)."""
    h = (w / 2 + sale) * math.tan(pend)
    zc = z0 + (w / 2) * math.tan(pend)
    x0, x1 = -L / 2 - sobre_hastial, L / 2 + sobre_hastial
    largo_f = (w / 2 + sale) / math.cos(pend)
    for s in (1, -1):
        # Tablazón: losa con grosor (se ve en el alero).
        def Pp(x, t, d):
            # t: 0 en la cumbrera, 1 en el alero; d: hacia afuera del faldón
            y = s * (t * (w / 2 + sale))
            z = zc - t * (w / 2 + sale) * math.tan(pend)
            n = Vector((0, s * math.sin(pend), math.cos(pend)))
            return Vector((x, y, z)) + n * d
        if tablas:
            g = 0.018
            caras = [
                (Pp(x0, 0, 0), Pp(x1, 0, 0), Pp(x1, 1, 0), Pp(x0, 1, 0)),
                (Pp(x0, 0, -g), Pp(x0, 1, -g), Pp(x1, 1, -g), Pp(x1, 0, -g)),
                (Pp(x0, 1, 0), Pp(x1, 1, 0), Pp(x1, 1, -g), Pp(x0, 1, -g)),
                (Pp(x0, 0, 0), Pp(x0, 1, 0), Pp(x0, 1, -g), Pp(x0, 0, -g)),
                (Pp(x1, 0, 0), Pp(x1, 0, -g), Pp(x1, 1, -g), Pp(x1, 1, 0)),
            ]
            for q in caras:
                f = P.cara([P.v(v) for v in q], "tablas", (0.6, 0.6, 0.6), False)
                if f is not None:
                    f.normal_update()
                    cen = sum(q, Vector()) / 4
                    if f.normal.dot(cen - Vector((0, 0, zc - 0.2))) < 0:
                        f.normal_flip()
        # Tejas: hileras de medias cañas a lo largo de la pendiente.
        paso = 0.032
        n = int((x1 - x0) / paso)
        for i in range(n):
            x = x0 + (i + 0.5) * (x1 - x0) / n
            cobija = i % 2 == 1
            r = paso * (0.62 if cobija else 0.58)
            lados = 5
            t_hil = rng.uniform(0.85, 1.05)
            tt = K.tono(rng, 0.92 * t_hil, 0.08, 0.05)
            filas = []
            pasos_t = 4
            for k in range(pasos_t + 1):
                t = k / pasos_t
                fila = []
                for j in range(lados + 1):
                    a = math.pi * j / lados
                    dx = math.cos(a) * r
                    dz = math.sin(a) * r * (1 if cobija else -0.55)
                    base = Pp(x + dx, t, 0.004 + (r * 0.55 if not cobija else 0.0) + (0.006 if cobija else 0))
                    n_ = Vector((0, s * math.sin(pend), math.cos(pend)))
                    fila.append(P.v(base + n_ * dz))
                filas.append(fila)
            for k in range(pasos_t):
                for j in range(lados):
                    f = P.cara([filas[k][j], filas[k][j + 1], filas[k + 1][j + 1], filas[k + 1][j]], sup, tt, True)
                    if f is not None:
                        f.normal_update()
                        if f.normal.z < 0:
                            f.normal_flip()
            # Boca de la teja en el alero (oscura).
            if cobija:
                f = P.cara(filas[-1], sup, (0.35, 0.35, 0.35), False)
    # Caballete: cobijas a lo largo de la cumbrera.
    K.cilindro(P, (0, 0), 0.022, 0.022, 0, 1, 6, sup, K.tono(rng, 0.8, 0.03), tapa=False)
    n0 = len(P.bm.verts) - 12
    P.bm.verts.ensure_lookup_table()
    for i in range(n0, len(P.bm.verts)):
        v = P.bm.verts[i]
        x, y, z = v.co
        v.co = Vector((x0 + (x1 - x0) * z, y, zc + 0.01 + x))
    return zc


def paja(P, L, w, z0, pend, sale, rng, grosor=0.05, hip=True, sup="paja"):
    """Techo de paja grueso (a cuatro aguas si hip), con el borde deshilachado."""
    zc = z0 + (w / 2 + sale) * math.tan(pend)
    rl = L / 2 + sale
    rw = w / 2 + sale
    cum = max(0.0, rl - rw) if hip else rl
    # Perfil: anillo del alero (abajo y arriba del grosor) y la cumbrera.
    def anillo(dz, ex):
        pts = []
        n = 6
        for (ax, ay, bx, by) in ((-rl, -rw, rl, -rw), (rl, -rw, rl, rw), (rl, rw, -rl, rw), (-rl, rw, -rl, -rw)):
            for i in range(n):
                t = i / n
                x = ax + (bx - ax) * t
                y = ay + (by - ay) * t
                k = 1.0 + ex * (0.5 + 0.5 * noise.noise(Vector((x * 9, y * 9, 1.0))))
                pts.append((x * k, y * k, z0 + dz + 0.012 * noise.noise(Vector((x * 13, y * 13, 2.0)))))
        return pts
    bajo = anillo(-grosor * 0.4, 0.03)
    alto = anillo(grosor * 0.6, 0.0)
    cumbre = []
    for (x, y, z) in alto:
        cx = max(-cum, min(cum, x))
        cumbre.append((cx, 0.0, zc + grosor * 0.6))
    rb = [P.v(p) for p in bajo]
    ra = [P.v(p) for p in alto]
    rc = [P.v(p) for p in cumbre]
    n = len(rb)
    t = K.tono(rng, 0.95, 0.04)
    tb = (t[0] * 0.55, t[1] * 0.55, t[2] * 0.55)
    for i in range(n):
        j = (i + 1) % n
        for (q, s, tt) in (([rb[i], rb[j], ra[j], ra[i]], 1, tb), ([ra[i], ra[j], rc[j], rc[i]], 1, t)):
            f = P.cara(q, sup, tt, True)
            if f is not None:
                f.normal_update()
                cen = f.calc_center_median()
                if f.normal.dot(Vector((cen.x, cen.y, 0.3))) < 0:
                    f.normal_flip()
    # Por debajo del alero.
    for i in range(n):
        j = (i + 1) % n
        f = P.cara([rb[i], rb[j], P.v((bajo[j][0] * 0.8, bajo[j][1] * 0.8, z0 + 0.02)), P.v((bajo[i][0] * 0.8, bajo[i][1] * 0.8, z0 + 0.02))], sup, (0.3, 0.3, 0.3), False)
        if f is not None:
            f.normal_update()
            if f.normal.z > 0:
                f.normal_flip()
    # Cumbrera atada.
    if cum > 0:
        K.caja(P, (0, 0, zc + grosor * 0.65), (2 * cum + 0.06, 0.05, 0.04), sup, (0.7, 0.7, 0.7), bisel=0.012)
    return zc


# ------------------------------------------------------------------ Casas coloniales

REV = {"aparejo": "ladrillo", "piedra_cm": [4.0, 10.0], "junta_cm": 0.5, "bisel_cm": 0.4, "abombado_cm": 0.2, "rustico": 0.15, "revoque_pct": 78}


def caja_casa(P, rng, ancho, fondo, alto, vanos_frente=(), vanos_costado=(), vanos_fondo=(), pct=78, semilla=0):
    """Cuatro paredes encaladas de adobe (frente a -y), con vanos por cara; zócalo de piedra."""
    rec = dict(REV)
    rec["revoque_pct"] = pct
    caras = [
        ((-ancho / 2, -fondo / 2, 0), (1, 0, 0), (0, -1, 0), ancho, vanos_frente),
        ((ancho / 2, fondo / 2, 0), (-1, 0, 0), (0, 1, 0), ancho, vanos_fondo),
        ((ancho / 2, -fondo / 2, 0), (0, 1, 0), (1, 0, 0), fondo, vanos_costado),
        ((-ancho / 2, fondo / 2, 0), (0, -1, 0), (-1, 0, 0), fondo, vanos_costado),
    ]
    for k, (o, eu, en, L, vs) in enumerate(caras):
        m = mapa_cara(o, eu, en)
        pared(P, rec, rng, m, 0.0, L, 0.0, alto, vanos=vs, semilla=semilla + k * 3.3)
        for (a, b, za, zb, r) in vs:
            jamba(P, m, a, b, za, zb, 0.035, "revoque", (0.78, 0.78, 0.78), arco=r)
    # Zócalo de piedra al pie y esquinas un poco salidas.
    for (o, eu, en, L, vs) in caras:
        m = mapa_cara(o, eu, en)
        u = 0.0
        while u < L - 0.005:
            w = min(L - u, rng.uniform(0.04, 0.07))
            if not any(a < u + w / 2 < b and za < 0.02 for (a, b, za, zb, r) in vs):
                c = m(u + w / 2, 0.02, 0.012)
                K.caja(P, (c.x, c.y, 0.018), (w - 0.004 if abs(eu[0]) > 0 else 0.03, 0.03 if abs(eu[0]) > 0 else w - 0.004, 0.04), "piedra", K.tono(rng, 0.85, 0.12), bisel=0.006, rng=rng, tosco=0.002, suave=True)
            u += w
    # Tapa de arriba (debajo del techo).
    K._plano(P, (-ancho / 2, -fondo / 2, alto), (ancho / 2, -fondo / 2, alto), (ancho / 2, fondo / 2, alto), (-ancho / 2, fondo / 2, alto), "junta", (0.5, 0.5, 0.5), Vector((0, 0, 1)))


def puerta_tablas(P, m, a, b, za, zb, rng, fondo=0.025, arco=0.0):
    tablas = max(3, int(round((b - a) / 0.022)))
    for j in range(tablas):
        u0 = a + j * (b - a) / tablas
        u1 = u0 + (b - a) / tablas
        um = (u0 + u1) / 2
        top = zb + (math.sqrt(max(0.0, arco * arco - (um - (a + b) / 2) ** 2)) if arco > 0 else 0.0)
        c = m(um, (za + top) / 2, -fondo)
        en = m(0, 0, 1) - m(0, 0, 0)
        eu = m(1, 0, 0) - m(0, 0, 0)
        sx = (u1 - u0 - 0.002) if abs(eu.x) > 0.5 else 0.012
        sy = 0.012 if abs(eu.x) > 0.5 else (u1 - u0 - 0.002)
        K.caja(P, (c.x, c.y, c.z), (sx, sy, top - za), "tablas", K.tono(rng, 0.8, 0.12), bisel=0.002)
    for zz in (za + 0.03, (za + zb) * 0.5 + 0.02):
        c = m((a + b) / 2, zz, -fondo + 0.008)
        eu = m(1, 0, 0) - m(0, 0, 0)
        sx = (b - a - 0.01) if abs(eu.x) > 0.5 else 0.004
        sy = 0.004 if abs(eu.x) > 0.5 else (b - a - 0.01)
        K.caja(P, (c.x, c.y, c.z), (sx, sy, 0.01), "hierro", (0.9, 0.9, 0.9), bisel=0.001)


def ventana_reja(P, m, a, b, za, zb, rng):
    """Ventana con reja de madera torneada y postigo; vano oscuro detrás."""
    c = m((a + b) / 2, (za + zb) / 2, -0.03)
    eu = m(1, 0, 0) - m(0, 0, 0)
    w = b - a
    K.caja(P, (c.x, c.y, c.z), (w if abs(eu.x) > 0.5 else 0.004, 0.004 if abs(eu.x) > 0.5 else w, zb - za), "oscuro", (1, 1, 1), bisel=0.0)
    for i in range(4):
        u = a + (i + 0.5) * w / 4
        p = m(u, za, -0.01)
        K.cilindro(P, (p.x, p.y), 0.0035, 0.0035, za, zb, 5, "tablas", (0.55, 0.55, 0.55), tapa=False)
    # Alféizar.
    p = m((a + b) / 2, za - 0.006, 0.006)
    K.caja(P, (p.x, p.y, p.z), (w + 0.02 if abs(eu.x) > 0.5 else 0.024, 0.024 if abs(eu.x) > 0.5 else w + 0.02, 0.012), "piedra", K.tono(rng, 0.9, 0.05), bisel=0.003)


def colonial_casa():
    P = K.Pieza("modelo")
    rng = random.Random(1001)
    ancho, fondo, alto = 0.52, 0.40, 0.30
    v_puerta = (ancho / 2 - 0.05, ancho / 2 + 0.05, 0.0, 0.2, 0.0)
    v_ven = [(0.07, 0.14, 0.135, 0.205, 0.0), (ancho - 0.14, ancho - 0.07, 0.135, 0.205, 0.0)]
    caja_casa(P, rng, ancho, fondo, alto, vanos_frente=[v_puerta] + v_ven, vanos_costado=[(fondo / 2 - 0.035, fondo / 2 + 0.035, 0.14, 0.2, 0.0)], semilla=1)
    mf = mapa_cara((-ancho / 2, -fondo / 2, 0), (1, 0, 0), (0, -1, 0))
    puerta_tablas(P, mf, v_puerta[0], v_puerta[1], 0.0, v_puerta[3], rng)
    for v in v_ven:
        ventana_reja(P, mf, v[0], v[1], v[2], v[3], rng)
    for s in (1, -1):
        ms = mapa_cara((s * ancho / 2, -s * fondo / 2, 0), (0, s, 0), (s, 0, 0))
        ventana_reja(P, ms, fondo / 2 - 0.035, fondo / 2 + 0.035, 0.14, 0.2, rng)
    # Dintel de madera sobre la puerta y escalón de piedra.
    K.caja(P, (0, -fondo / 2 - 0.004, 0.207), (0.13, 0.02, 0.016), "tablas", (0.6, 0.6, 0.6), bisel=0.003)
    K.caja(P, (0, -fondo / 2 - 0.03, 0.008), (0.14, 0.05, 0.016), "piedra", K.tono(rng, 0.85, 0.05), bisel=0.004, rng=rng, tosco=0.002)
    # Techo de teja: cumbrera a lo largo del fondo (hastiales al frente y atrás).
    n0 = len(P.bm.verts)
    zc = tejado(P, fondo, ancho, alto, math.radians(30), 0.045, rng)
    K._girar(P, n0, math.pi / 2)
    hastiales(P, ancho, fondo, alto, zc, rng)
    # Toldo del equipo sobre la puerta, con dos varas.
    toldo(P, 0.0, -fondo / 2, 0.235, 0.17, 0.1, rng)
    # Banco de piedra y un cántaro al costado de la puerta.
    K.caja(P, (-0.16, -fondo / 2 - 0.02, 0.018), (0.12, 0.035, 0.036), "piedra", K.tono(rng, 0.8, 0.05), bisel=0.006, rng=rng, tosco=0.002, suave=True)
    K.cilindro(P, (0.12, -fondo / 2 - 0.025), 0.016, 0.01, 0.0, 0.045, 8, "ladrillo", (0.75, 0.6, 0.5), tapa=True, anillos=2)
    return P


def hastiales(P, ancho, fondo, alto, zc, rng, rec=None):
    """Los dos hastiales (triángulos de la pared bajo el techo), encalados con el adobe debajo."""
    rec = dict(rec or REV)
    for s in (-1, 1):
        y = s * fondo / 2
        m = mapa_cara((-ancho / 2, y, 0), (1, 0, 0), (0, s, 0))
        k = (zc - alto) / (ancho / 2)
        extra = [(-k, 1, alto), (k, 1, alto + k * ancho)]  # z <= alto + k*u  y  z <= alto + k*(ancho-u)
        pared(P, rec, rng, m, 0.0, ancho, alto - 0.002, zc, pct=85, extra=extra, semilla=7 + s)


def toldo(P, x, y, z, ancho, sale, rng):
    """Toldo de tela del equipo, inclinado, con el borde en ondas, y dos varas."""
    nx, nt = 6, 3
    filas = []
    for k in range(nt + 1):
        t = k / nt
        fila = []
        for i in range(nx + 1):
            s = i / nx
            xx = x - ancho / 2 + ancho * s
            yy = y - sale * t
            zz = z - 0.05 * t - (0.012 * (1 - math.cos(s * nx * math.pi)) if k == nt else 0)
            fila.append(P.v((xx, yy, zz + 0.006 * math.sin(s * 9))))
        filas.append(fila)
    for k in range(nt):
        for i in range(nx):
            f = P.cara([filas[k][i], filas[k][i + 1], filas[k + 1][i + 1], filas[k + 1][i]], "equipo", (0.95, 0.95, 0.95), True)
            if f is not None:
                f.normal_update()
                if f.normal.z < 0:
                    f.normal_flip()
    for s in (-1, 1):
        K.cilindro(P, (x + s * ancho / 2, y - sale), 0.004, 0.004, 0.0, z - 0.05, 5, "tablas", (0.6, 0.6, 0.6), tapa=False)


def colonial_capilla():
    P = K.Pieza("modelo")
    rng = random.Random(2002)
    ancho, fondo, alto = 0.38, 0.62, 0.40
    v_p = (ancho / 2 - 0.055, ancho / 2 + 0.055, 0.0, 0.17, 0.055)
    caja_casa(P, rng, ancho, fondo, alto, vanos_frente=[v_p, (ancho / 2 - 0.025, ancho / 2 + 0.025, 0.29, 0.33, 0.025)],
              vanos_costado=[(0.18, 0.22, 0.24, 0.31, 0.02), (0.42, 0.46, 0.24, 0.31, 0.02)], pct=84, semilla=11)
    mf = mapa_cara((-ancho / 2, -fondo / 2, 0), (1, 0, 0), (0, -1, 0))
    puerta_tablas(P, mf, v_p[0], v_p[1], 0.0, v_p[3], rng, arco=v_p[4])
    # Contrafuertes en los costados.
    for s in (-1, 1):
        for yy in (-0.12, 0.12):
            K.caja(P, (s * (ancho / 2 + 0.025), yy, 0.13), (0.05, 0.06, 0.26), "revoque", (0.92, 0.92, 0.92), bisel=0.008)
            K.caja(P, (s * (ancho / 2 + 0.015), yy, 0.28), (0.03, 0.06, 0.06), "revoque", (0.9, 0.9, 0.9), bisel=0.008)
    n0 = len(P.bm.verts)
    zc = tejado(P, fondo, ancho, alto, math.radians(32), 0.04, rng)
    K._girar(P, n0, math.pi / 2)
    hastiales(P, ancho, fondo, alto, zc, rng)
    # Espadaña al frente: muro con dos ojos de campana, cornisa y una cruz chica de hierro.
    esp_w, esp_h = 0.2, 0.2
    ye = -fondo / 2 - 0.005
    m = mapa_cara((-esp_w / 2, ye - 0.02, 0), (1, 0, 0), (0, -1, 0))
    rec = dict(REV)
    rec["revoque_pct"] = 88
    vanos = [(0.03, 0.08, zc + 0.04, zc + 0.1, 0.025), (0.12, 0.17, zc + 0.04, zc + 0.1, 0.025)]
    k = 1.0
    pared(P, rec, rng, m, 0.0, esp_w, zc - 0.06, zc + esp_h, vanos=vanos, semilla=21)
    m2 = mapa_cara((esp_w / 2, ye + 0.02, 0), (-1, 0, 0), (0, 1, 0))
    pared(P, rec, rng, m2, 0.0, esp_w, zc - 0.06, zc + esp_h, vanos=[(esp_w - b, esp_w - a, za, zb, r) for (a, b, za, zb, r) in vanos], semilla=22)
    for (a, b, za, zb, r) in vanos:
        jamba(P, m, a, b, za, zb, 0.04, "revoque", (0.8, 0.8, 0.8), arco=r)
        cx = -esp_w / 2 + (a + b) / 2
        K.cilindro(P, (cx, ye), 0.006, 0.018, zb - 0.045, zb + 0.005, 8, "hierro", (0.85, 0.75, 0.5), tapa=True)
    for s in (-1, 1):
        K._plano(P, (s * esp_w / 2, ye - 0.02, zc - 0.06), (s * esp_w / 2, ye + 0.02, zc - 0.06), (s * esp_w / 2, ye + 0.02, zc + esp_h), (s * esp_w / 2, ye - 0.02, zc + esp_h), "revoque", (0.9, 0.9, 0.9), Vector((s, 0, 0)))
    K.caja(P, (0, ye, zc + esp_h + 0.01), (esp_w + 0.03, 0.055, 0.02), "revoque", (0.95, 0.95, 0.95), bisel=0.005)
    K.caja(P, (0, ye, zc + esp_h + 0.06), (0.008, 0.008, 0.08), "hierro", (0.9, 0.9, 0.9), bisel=0.001)
    K.caja(P, (0, ye, zc + esp_h + 0.075), (0.04, 0.008, 0.008), "hierro", (0.9, 0.9, 0.9), bisel=0.001)
    return P


def colonial_almacen():
    P = K.Pieza("modelo")
    rng = random.Random(3003)
    ancho, fondo, alto = 0.9, 0.5, 0.32
    v_p = (ancho / 2 - 0.1, ancho / 2 + 0.1, 0.0, 0.23, 0.0)
    caja_casa(P, rng, ancho, fondo, alto, vanos_frente=[v_p, (0.1, 0.16, 0.2, 0.25, 0.0), (ancho - 0.16, ancho - 0.1, 0.2, 0.25, 0.0)],
              vanos_costado=[(fondo / 2 - 0.03, fondo / 2 + 0.03, 0.2, 0.25, 0.0)], pct=72, semilla=31)
    mf = mapa_cara((-ancho / 2, -fondo / 2, 0), (1, 0, 0), (0, -1, 0))
    for v in ((0.1, 0.16, 0.2, 0.25), (ancho - 0.16, ancho - 0.1, 0.2, 0.25)):
        ventana_reja(P, mf, *v, rng)
    # Portón de dos hojas abierto hacia afuera (la bisagra en cada jamba).
    for s_ in (-1, 1):
        n0 = len(P.bm.verts)
        tablas = 4
        for j in range(tablas):
            u = (j + 0.5) * 0.1 / tablas
            K.caja(P, (u, 0, 0.115), (0.1 / tablas - 0.002, 0.012, 0.225), "tablas", K.tono(rng, 0.78, 0.12), bisel=0.002)
        for zz in (0.04, 0.18):
            K.caja(P, (0.05, -0.008, zz), (0.096, 0.004, 0.012), "hierro", (0.9, 0.9, 0.9), bisel=0.001)
        P.bm.verts.ensure_lookup_table()
        a = math.radians(70)
        d = Vector((-s_ * math.cos(a), -math.sin(a), 0))
        nrm = Vector((d.y, -d.x, 0))
        bis = Vector((s_ * 0.1, -fondo / 2 - 0.008, 0))
        for i2 in range(n0, len(P.bm.verts)):
            v = P.bm.verts[i2]
            x, y, z = v.co
            v.co = bis + d * x + nrm * y + Vector((0, 0, z))
    # Interior oscuro en el portón (se ve adentro).
    K.caja(P, (0, -fondo / 2 + 0.06, 0.12), (0.2, 0.004, 0.24), "oscuro", (1, 1, 1), bisel=0.0)
    K.caja(P, (0, -fondo / 2 - 0.006, 0.237), (0.24, 0.03, 0.018), "tablas", (0.6, 0.6, 0.6), bisel=0.003)
    n0 = len(P.bm.verts)
    zc = tejado(P, ancho, fondo, alto, math.radians(28), 0.05, rng)
    hastiales_x(P, ancho, fondo, alto, zc, rng)
    # Paño del equipo sobre el portón, cajones y bolsas al frente.
    n0 = len(P.bm.verts)
    K.pano(P, 0.0, fondo / 2 + 0.004, 0.3, 0.14, 0.09, rng)
    K._espejo_y(P, n0)
    for (x, y, sx, sy, sz) in ((0.28, -0.32, 0.07, 0.06, 0.05), (0.33, -0.3, 0.06, 0.06, 0.05), (0.3, -0.31, 0.06, 0.05, 0.045)):
        K.caja(P, (x, y, sz / 2 + (0.05 if (x, y) == (0.3, -0.31) else 0)), (sx, sy, sz), "tablas", K.tono(rng, 0.85, 0.1), bisel=0.004)
    for (x, y) in ((-0.3, -0.3), (-0.34, -0.31), (-0.32, -0.27)):
        K.cilindro(P, (x, y), 0.022, 0.018, 0.0, 0.05, 7, "cuerda", K.tono(rng, 0.9, 0.06), tapa=True, anillos=2, ruido=0.06, rng=rng)
    return P


def hastiales_x(P, ancho, fondo, alto, zc, rng):
    """Hastiales de un techo con la cumbrera a lo largo de x (en los costados)."""
    rec = dict(REV)
    for s in (-1, 1):
        m = mapa_cara((s * ancho / 2, -s * fondo / 2, 0), (0, s, 0), (s, 0, 0))
        k = (zc - alto) / (fondo / 2)
        extra = [(-k, 1, alto), (k, 1, alto + k * fondo)]
        pared(P, rec, rng, m, 0.0, fondo, alto - 0.002, zc, pct=85, extra=extra, semilla=9 + s)


# ------------------------------------------------------------------ Lalibela

def roca(P, pts, z0, z1, rng, sup="piedra", t=None, amp=0.012, paso=0.05, tapa=True, adentro=False):
    """Prisma de roca tallada: el contorno `pts` (antihorario) extruido de z0 a z1, con las caras
    subdivididas y movidas con ruido (marcas del tallado)."""
    t = t or K.tono(rng, 0.9, 0.05)
    n = len(pts)
    filas_z = max(2, int((z1 - z0) / paso))
    anillos = []
    for k in range(filas_z + 1):
        z = z0 + (z1 - z0) * k / filas_z
        fila = []
        for i in range(n):
            a = pts[i]
            b = pts[(i + 1) % n]
            L = math.hypot(b[0] - a[0], b[1] - a[1])
            m = max(1, int(L / paso))
            for j in range(m):
                f = j / m
                x = a[0] + (b[0] - a[0]) * f
                y = a[1] + (b[1] - a[1]) * f
                nx, ny = (b[1] - a[1]) / L, -(b[0] - a[0]) / L
                if adentro:
                    nx, ny = -nx, -ny
                d = amp * noise.noise(Vector((x * 11, y * 11, z * 11))) if 0 < k < filas_z else 0.0
                fila.append((x + nx * d, y + ny * d, z))
        anillos.append([P.v(p) for p in fila])
    m = len(anillos[0])
    for k in range(filas_z):
        for i in range(m):
            j = (i + 1) % m
            tt = (t[0] * (0.92 + 0.08 * k / filas_z), t[1] * (0.92 + 0.08 * k / filas_z), t[2] * (0.92 + 0.08 * k / filas_z))
            f = P.cara([anillos[k][i], anillos[k][j], anillos[k + 1][j], anillos[k + 1][i]], sup, tt, True)
            if f is not None:
                f.normal_update()
                c = f.calc_center_median()
                cx = sum(p[0] for p in pts) / n
                cy = sum(p[1] for p in pts) / n
                out = Vector((c.x - cx, c.y - cy, 0))
                if (f.normal.dot(out) < 0) != adentro:
                    f.normal_flip()
    if tapa:
        f = P.cara(anillos[-1], sup, t, False)
        if f is not None:
            f.normal_update()
            if f.normal.z < 0:
                f.normal_flip()
    return anillos


def cruz(b, L):
    """Contorno en cruz griega (brazo b, largo total L), antihorario."""
    h, w = L / 2, b / 2
    return [(-w, -h), (w, -h), (w, -w), (h, -w), (h, w), (w, w), (w, h), (-w, h), (-w, w), (-h, w), (-h, -w), (-w, -w)]


def lalibela():
    P = K.Pieza("modelo")
    rng = random.Random(4004)
    toba = (1.0, 1.0, 1.0)
    # La roca alrededor del foso: un anillo cuadrado de toba que sube del suelo (el foso queda
    # entre la roca y la iglesia, con la iglesia al ras de la roca).
    R, r, H = 0.52, 0.44, 0.3
    for (pts, adentro) in (([(-R, -R), (R, -R), (R, R), (-R, R)], False), ([(-r, -r), (-r, r), (r, r), (r, -r)][::-1], True)):
        roca(P, pts, -0.05, H, rng, t=(0.95, 0.95, 0.95), amp=0.01, tapa=False, adentro=adentro)
    # Arriba de la roca: superficie con ruido entre los dos cuadrados.
    paso = 0.04
    nn = int(2 * R / paso)
    for i in range(nn):
        for j in range(nn):
            x0, y0 = -R + i * paso, -R + j * paso
            x1, y1 = x0 + paso, y0 + paso
            if -r < x0 + paso / 2 < r and -r < y0 + paso / 2 < r:
                continue
            q = [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
            vs = []
            for (x, y) in q:
                borde = abs(abs(x) - R) < 1e-4 or abs(abs(y) - R) < 1e-4 or (abs(x) <= r + 1e-4 and abs(y) <= r + 1e-4)
                z = H + (0 if borde else 0.012 * noise.noise(Vector((x * 9, y * 9, 3.0))))
                vs.append(P.v((x, y, z)))
            P.cara(vs, "piedra", K.tono(rng, 0.97, 0.03), True)
    # Pasillo tallado (una boca oscura) en la pared del foso y escalones en una esquina.
    K.caja(P, (-r + 0.004, 0.18, 0.08), (0.01, 0.07, 0.13), "oscuro", (1, 1, 1), bisel=0.0)
    for k in range(5):
        K.caja(P, (r - 0.06, -r + 0.05 + k * 0.035, 0.03 + k * 0.055), (0.09, 0.04, 0.06), "piedra", (0.85, 0.85, 0.85), bisel=0.006, rng=rng, tosco=0.003, suave=True)
    # La iglesia: zócalo de tres escalones en cruz y el bloque en cruz.
    largo, brazo = 0.6, 0.22
    for k in range(3):
        cr = cruz(brazo + 0.09 - k * 0.03, largo + 0.09 - k * 0.03)
        roca(P, cr, -0.02 + k * 0.03, 0.01 + k * 0.03, rng, t=(0.85, 0.85, 0.85), amp=0.003, paso=0.03)
    zt = H - 0.01
    roca(P, cruz(brazo, largo), 0.09, zt, rng, t=(1.0, 1.0, 1.0), amp=0.0035, paso=0.04, tapa=False)
    # Techo: la cruz escalonada en relieve (tres cruces griegas, una dentro de otra) y el canto.
    f = P.cara([P.v((x, y, zt)) for (x, y) in cruz(brazo, largo)], "piedra", (1.0, 1.0, 1.0), False)
    if f is not None:
        f.normal_update()
        if f.normal.z < 0:
            f.normal_flip()
    for k in range(3):
        cr = cruz(brazo * (0.62 - k * 0.14), largo * (0.72 - k * 0.15))
        roca(P, cr, zt, zt + 0.012 * (k + 1), rng, t=(0.95, 0.95, 0.95), amp=0.0, paso=0.2)
    # Ventanas: dos hileras en cada cara de los brazos (abajo rectas, arriba con arco de punta
    # redondeada), el vano oscuro y su marco en relieve; y la puerta al oeste (frente).
    caras = []
    for (pts) in [cruz(brazo, largo)]:
        n = len(pts)
        for i in range(n):
            a, b = pts[i], pts[(i + 1) % n]
            L = math.hypot(b[0] - a[0], b[1] - a[1])
            caras.append((a, b, L))
    for (a, b, L) in caras:
        eu = Vector(((b[0] - a[0]) / L, (b[1] - a[1]) / L, 0))
        en = Vector((eu.y, -eu.x, 0))
        m = mapa_cara((a[0], a[1], 0), eu, en)
        if L > brazo * 0.9:
            # Cara del extremo de un brazo: dos ventanas arriba, una abajo (o la puerta).
            frente = abs(a[1] - b[1]) < 1e-6 and a[1] < 0
            for (uu, z0, z1) in ((L * 0.3, 0.2, 0.25), (L * 0.7, 0.2, 0.25)):
                ventana_lal(P, m, uu, z0, z1, 0.022)
            if frente:
                K.caja(P, tuple(m(L / 2, 0.15, -0.002)), (0.06, 0.01, 0.12), "oscuro", (1, 1, 1), bisel=0.0)
                K.caja(P, tuple(m(L / 2, 0.215, 0.004)), (0.08, 0.012, 0.012), "piedra", (0.9, 0.9, 0.9), bisel=0.003)
            else:
                ventana_lal(P, m, L / 2, 0.13, 0.17, 0.02)
        else:
            ventana_lal(P, m, L / 2, 0.2, 0.25, 0.02)
    return P


def ventana_lal(P, m, u, z0, z1, w):
    eu = m(1, 0, 0) - m(0, 0, 0)
    c = m(u, (z0 + z1) / 2, -0.002)
    sx, sy = (w, 0.008) if abs(eu.x) > 0.5 else (0.008, w)
    K.caja(P, (c.x, c.y, c.z), (sx, sy, z1 - z0), "oscuro", (1, 1, 1), bisel=0.0)
    c2 = m(u, z1 + 0.006, 0.003)
    K.caja(P, (c2.x, c2.y, c2.z), (sx + (0.012 if abs(eu.x) > 0.5 else 0), sy + (0.012 if abs(eu.x) <= 0.5 else 0), 0.01), "piedra", (0.92, 0.92, 0.92), bisel=0.002)
    c3 = m(u, z0 - 0.005, 0.003)
    K.caja(P, (c3.x, c3.y, c3.z), (sx + (0.012 if abs(eu.x) > 0.5 else 0), sy + (0.012 if abs(eu.x) <= 0.5 else 0), 0.008), "piedra", (0.92, 0.92, 0.92), bisel=0.002)


# ------------------------------------------------------------------ Kancha (Qorikancha)

FINA = {"aparejo": "poligonal", "piedra_cm": [5.5, 10.0], "junta_cm": 0.25, "bisel_cm": 0.9, "abombado_cm": 0.9, "rustico": 0.08}


def kancha_sala():
    P = K.Pieza("modelo")
    rng = random.Random(5005)
    ancho, fondo, alto = 1.0, 0.5, 0.34
    tal = 0.012  # talud
    vanos_f = []
    for u in (0.3, 0.7):
        vanos_f.append((u - 0.05, u + 0.05, 0.0, 0.22, 0.0))
    nichos = [(0.12, 0.17, 0.1, 0.2), (0.45, 0.55, 0.12, 0.2), (0.83, 0.88, 0.1, 0.2)]
    caras = [
        ((-ancho / 2, -fondo / 2, 0), (1, 0, 0), (0, -1, 0), ancho, vanos_f),
        ((ancho / 2, fondo / 2, 0), (-1, 0, 0), (0, 1, 0), ancho, []),
        ((ancho / 2, -fondo / 2, 0), (0, 1, 0), (1, 0, 0), fondo, []),
        ((-ancho / 2, fondo / 2, 0), (0, -1, 0), (-1, 0, 0), fondo, []),
    ]
    for k, (o, eu, en, L, vs) in enumerate(caras):
        base = mapa_cara(o, eu, en)
        m = lambda u, z, d, base=base: base(u, z, d - tal * z / alto)
        pared(P, FINA, rng, m, 0.0, L, 0.0, alto, vanos=[], pct=0, sup="piedra", semilla=k)
    # Puertas trapezoidales: un bloque de sombra trapezoidal hundido y el dintel monolítico.
    mf = mapa_cara((-ancho / 2, -fondo / 2, 0), (1, 0, 0), (0, -1, 0))
    for (a, b, za, zb, r) in vanos_f:
        cu = (a + b) / 2
        per = [(-0.05, 0.0), (0.05, 0.0), (0.036, 0.22), (-0.036, 0.22)]
        n0 = len(P.bm.verts)
        K.prisma(P, per, -0.012, 0.004, "oscuro", (1, 1, 1), bisel=0.0, x=0.0)
        P.bm.verts.ensure_lookup_table()
        for i in range(n0, len(P.bm.verts)):
            v = P.bm.verts[i]
            v.co = Vector((-ancho / 2 + cu + v.co.x, -fondo / 2 - v.co.y, v.co.z))
        K.caja(P, tuple(mf(cu, 0.24, 0.006)), (0.13, 0.03, 0.035), "piedra", (0.95, 0.95, 0.95), bisel=0.008, rng=rng, tosco=0.001, suave=True)
    for (a, b, za, zb) in nichos:
        for (o, eu, en, L, vs) in caras[1:2]:
            pass
        cu = (a + b) / 2
        per = [(-(b - a) / 2, 0.0), ((b - a) / 2, 0.0), ((b - a) * 0.36, zb - za), (-(b - a) * 0.36, zb - za)]
        n0 = len(P.bm.verts)
        K.prisma(P, per, -0.01, 0.003, "oscuro", (1, 1, 1), bisel=0.0)
        P.bm.verts.ensure_lookup_table()
        for i in range(n0, len(P.bm.verts)):
            v = P.bm.verts[i]
            v.co = Vector((ancho / 2 - cu - v.co.x, fondo / 2 + v.co.y, za + v.co.z))
    K._plano(P, (-ancho / 2, -fondo / 2, alto), (ancho / 2, -fondo / 2, alto), (ancho / 2, fondo / 2, alto), (-ancho / 2, fondo / 2, alto), "junta", (0.5, 0.5, 0.5), Vector((0, 0, 1)))
    # Techo de ichu: empinado (≈ 55°), grueso, a cuatro aguas, con el borde deshilachado.
    paja(P, ancho - 2 * tal, fondo - 2 * tal, alto - 0.01, math.radians(55), 0.06, rng, grosor=0.06)
    return P


MODELOS = {
    "colonial_casa": colonial_casa,
    "colonial_capilla": colonial_capilla,
    "colonial_almacen": colonial_almacen,
    "lalibela": lalibela,
    "kancha_sala": kancha_sala,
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
    os.makedirs(SALIDA, exist_ok=True)
    for nombre in nombres:
        K.limpiar()
        P = MODELOS[nombre]()
        K.hornear_ao(P, dist=0.12, fuerza=0.85)
        ob = K.a_objeto(P)
        tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
        if vista_dir:
            os.makedirs(vista_dir, exist_ok=True)
            K.vista(os.path.join(vista_dir, "arq_%s.png" % nombre), [ob])
        ruta = os.path.join(SALIDA, nombre + ".glb")
        K.exportar(ruta)
        print("ARQ %s: %d triángulos, %s" % (nombre, tris, ruta))


if __name__ == "__main__":
    main()
