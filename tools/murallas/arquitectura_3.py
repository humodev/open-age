"""Tercera tanda de edificios hechos a mano en Blender (proceso/116-sin-maquetas).

    blender -b --factory-startup -P tools/murallas/arquitectura_3.py -- [--modelo=etiopia_centro] [--vista=dir]

Mismas piezas que tools/murallas/arquitectura_2.py (piedra parda biselada, oclusión horneada,
superficies con nombre que el juego pinta con las capas de material real).

  etiopia_centro  el centro etíope de la edad IV (la corte en Gondar). Sigue la gramática de
                  siluetas de docs/diseno/33 §3.2 para el centro: una masa central (la sala de
                  piedra parda de dos pisos, con ventanas en arco, el balcón de madera y una cúpula
                  encalada baja, sin almenas ni torres: no es un anillo de fortaleza), dos anexos
                  bajos y simétricos (tukul de piedra con techo cónico de paja), la plaza delantera
                  con el fogón y el **mástil alto con el estandarte del equipo** atrás al centro.
                  Reemplaza a «la caja blanca con cúpulas» (CivMeshes + HitosMeshes.castillo).
                  proceso/118: se leía como torre (chico y alto); en el juego lo reemplaza la sala
                  ancha de tools/murallas/arquitectura_4.py (etiopia_centro_sala), por
                  data/arte_siluetas.json → reemplazos. Este queda como estaba.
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

PARDA = A2.PARDA


def tukul(P, rng, cx, cy, r, h, alto_techo):
    """Anexo redondo: muro bajo de piedra parda, puerta al frente, techo cónico de paja con alero."""
    A2.torre_redonda(P, PARDA, rng, cx, cy, r, -0.01, h, semilla=cx * 7 + cy)
    n0 = len(P.bm.verts)
    K.prisma(P, [(-0.018, 0.0), (0.018, 0.0), (0.018, 0.06), (-0.018, 0.06)], -0.004, 0.004, "oscuro", (1, 1, 1), bisel=0.0)
    A2.mover(P, n0, cx, cy - r - 0.002, 0.0)
    # Paja en dos hileras (la de abajo sale más) y el remate.
    t = K.tono(rng, 0.95, 0.05)
    K.cilindro(P, (cx, cy), r + 0.035, r * 0.55, h - 0.004, h + alto_techo * 0.45, 18, "paja", t, tapa=False, anillos=2, ruido=0.03, rng=rng)
    K.cilindro(P, (cx, cy), r * 0.62, 0.006, h + alto_techo * 0.4, h + alto_techo, 18, "paja", K.tono(rng, 0.92, 0.05), tapa=False, anillos=3, ruido=0.03, rng=rng)
    K.cilindro(P, (cx, cy), 0.007, 0.003, h + alto_techo - 0.01, h + alto_techo + 0.05, 5, "tablas", (0.6, 0.6, 0.6), tapa=True)


def etiopia_centro():
    P = K.Pieza("modelo")
    rng = random.Random(11603)
    # Zócalo de piedra con escalones al frente (la plaza queda delante, en el recinto).
    K.caja(P, (0.0, 0.05, 0.012), (1.04, 0.52, 0.03), "piedra", K.tono(rng, 0.85, 0.04), bisel=0.006, rng=rng, tosco=0.001)
    for i in range(3):
        K.caja(P, (0.0, -0.2 - 0.025 * i, 0.012 - 0.006 * i), (0.2 + 0.04 * i, 0.03, 0.03 - 0.008 * i), "piedra", K.tono(rng, 0.9, 0.05), bisel=0.004)
    # La sala: dos pisos de piedra parda.
    ancho, fondo = 0.58, 0.34
    cy = 0.06
    H1, H2 = 0.19, 0.37
    z0 = 0.026
    v_frente = [(0.06, 0.11, z0 + 0.05, z0 + 0.12, 0.025), (0.47, 0.52, z0 + 0.05, z0 + 0.12, 0.025),
                (0.06, 0.11, H1 + 0.05, H1 + 0.115, 0.025), (0.18, 0.23, H1 + 0.05, H1 + 0.115, 0.025),
                (0.35, 0.4, H1 + 0.05, H1 + 0.115, 0.025), (0.47, 0.52, H1 + 0.05, H1 + 0.115, 0.025),
                (0.255, 0.325, z0, z0 + 0.125, 0.035)]
    v_costado = [(0.13, 0.18, H1 + 0.05, H1 + 0.115, 0.025), (0.13, 0.18, z0 + 0.05, z0 + 0.12, 0.025)]
    A2.caja_muros(P, PARDA, rng, 0.0, cy, ancho, fondo, z0 - 0.01, H2, vanos_frente=v_frente, vanos_costado=v_costado,
                  vanos_fondo=[(0.14, 0.19, H1 + 0.05, H1 + 0.115, 0.025), (0.39, 0.44, H1 + 0.05, H1 + 0.115, 0.025)], semilla=5)
    mf = A.mapa_cara((-ancho / 2, cy - fondo / 2, 0), (1, 0, 0), (0, -1, 0))
    A.puerta_tablas(P, mf, 0.255, 0.325, z0, z0 + 0.125, rng, fondo=0.02, arco=0.035)
    # Impostas claras (entrepiso y cornisa) y arcos de piedra clara sobre las ventanas.
    for (z, h) in ((H1, 0.012), (H2, 0.018)):
        for (x, y, sx, sy) in ((0, cy - fondo / 2 - 0.004, ancho + 0.012, 0.012), (0, cy + fondo / 2 + 0.004, ancho + 0.012, 0.012),
                               (-ancho / 2 - 0.004, cy, 0.012, fondo + 0.012), (ancho / 2 + 0.004, cy, 0.012, fondo + 0.012)):
            K.caja(P, (x, y, z), (sx, sy, h), "piedra", K.tono(rng, 1.15, 0.03), bisel=0.003)
    for (a, b, za, zb, r) in v_frente:
        p = mf((a + b) / 2, zb + r * 0.75, 0.004)
        K.caja(P, (p.x, p.y, p.z), (b - a + 0.014, 0.008, 0.01), "piedra", K.tono(rng, 1.15, 0.03), bisel=0.002)
    # Techo plano con pretil liso (sin almenas: no es una fortaleza).
    K.caja(P, (0.0, cy, H2 + 0.004), (ancho - 0.01, fondo - 0.01, 0.012), "tierra", (0.85, 0.85, 0.85), bisel=0.0)
    for (x, y, sx, sy) in ((0, cy - fondo / 2, ancho, 0.014), (0, cy + fondo / 2, ancho, 0.014), (-ancho / 2, cy, 0.014, fondo), (ancho / 2, cy, 0.014, fondo)):
        K.caja(P, (x, y, H2 + 0.022), (sx, sy, 0.024), "piedra", K.tono(rng, 1.05, 0.04), bisel=0.003)
    # La cúpula encalada sobre un tambor bajo, al centro: la masa más alta de la sala.
    K.cilindro(P, (0.0, cy), 0.1, 0.1, H2, H2 + 0.06, 20, "revoque", K.tono(rng, 0.95, 0.03), tapa=True)
    K.cilindro(P, (0.0, cy), 0.11, 0.11, H2 + 0.056, H2 + 0.068, 20, "piedra", K.tono(rng, 1.12, 0.03), tapa=True)
    A2.cupula(P, 0.0, cy, 0.095, H2 + 0.066, "revoque", K.tono(rng, 0.97, 0.03), alto=1.0, lados=20)
    # Balcón de madera del piso alto (la galería de las audiencias), con toldo del equipo.
    yb = cy - fondo / 2 - 0.04
    K.caja(P, (0.0, yb, H1 + 0.006), (0.26, 0.08, 0.012), "tablas", K.tono(rng, 0.85, 0.05), bisel=0.002)
    for x in (-0.125, -0.06, 0.06, 0.125):
        K.cilindro(P, (x, yb - 0.035), 0.005, 0.005, z0, H1, 6, "tablas", K.tono(rng, 0.8, 0.05), tapa=True)
    for i in range(14):
        x = -0.125 + 0.25 * i / 13
        K.caja(P, (x, yb - 0.038, H1 + 0.03), (0.004, 0.004, 0.04), "tablas", K.tono(rng, 0.8, 0.05), bisel=0.0)
    K.caja(P, (0.0, yb - 0.038, H1 + 0.05), (0.26, 0.006, 0.006), "tablas", K.tono(rng, 0.8, 0.05), bisel=0.0)
    A.toldo(P, 0.0, yb - 0.04, H1 + 0.1, 0.27, 0.05, rng)
    # Anexos bajos y simétricos.
    for sx in (-1, 1):
        tukul(P, rng, sx * 0.42, 0.07, 0.095, 0.12, 0.15)
    # Fogón de la plaza delantera: piedras en anillo, leños y brasas.
    fx, fy = 0.0, -0.34
    for i in range(9):
        a = 2 * math.pi * i / 9
        K.caja(P, (fx + math.cos(a) * 0.035, fy + math.sin(a) * 0.035, 0.006), (0.016, 0.014, 0.012), "piedra", K.tono(rng, 0.85, 0.1), bisel=0.003, rng=rng, tosco=0.001, giro=a)
    for k in range(3):
        A2.tronco(P, fx, fy, 0.004, 0.06, 0.007, k * 1.05, rng)
    K.cilindro(P, (fx, fy), 0.022, 0.0, 0.004, 0.02, 7, "oscuro", (1, 1, 1), tapa=False)
    # El mástil alto atrás al centro con el estandarte del equipo (la señal del centro, §3.2).
    mx, my = 0.0, cy + fondo / 2 + 0.06
    K.cilindro(P, (mx, my), 0.012, 0.016, 0.0, 0.03, 8, "piedra", (0.85, 0.85, 0.85), tapa=True)
    K.cilindro(P, (mx, my), 0.008, 0.006, 0.03, 0.98, 7, "tablas", K.tono(rng, 0.75, 0.04), tapa=True, anillos=3)
    K.caja(P, (mx, my, 0.92), (0.1, 0.006, 0.006), "tablas", K.tono(rng, 0.75, 0.04), bisel=0.0)
    A2.bandera(P, mx, my, 0.66, 0.32, rng, ancho=0.22, alto=0.13)
    K.cilindro(P, (mx, my), 0.0, 0.012, 0.98, 1.02, 6, "hierro", (0.9, 0.9, 0.9), tapa=False)
    # Riendas del mástil.
    for sx in (-1, 1):
        n0 = len(P.bm.verts)
        K.cilindro(P, (0, 0), 0.0016, 0.0016, 0.0, 1.0, 4, "cuerda", (0.8, 0.8, 0.8), tapa=False)
        P.bm.verts.ensure_lookup_table()
        a = (mx, my, 0.86)
        b = (mx + sx * 0.14, my + 0.06, 0.0)
        for i in range(n0, len(P.bm.verts)):
            v = P.bm.verts[i]
            f = v.co.z
            v.co.x += a[0] + (b[0] - a[0]) * f
            v.co.y += a[1] + (b[1] - a[1]) * f
            v.co.z = a[2] + (b[2] - a[2]) * f
    return P


MODELOS = {"etiopia_centro": etiopia_centro}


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
        K.hornear_ao(P, dist=0.1, fuerza=0.85)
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
