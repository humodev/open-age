"""Estandartes de tela (proceso/121-estandartes-y-emblema; C-163: «la bandera del centro es malísima
comparada con lo que tiene el AoE como parte del modelo»).

    blender -b --factory-startup -P tools/murallas/estandartes.py -- [--vista=dir]

Tres piezas de tela con su vara o su asta, que el juego pone **sobre el modelo** (colgadas del frente,
en el techo o en la esquina), no un mástil suelto:

  colgante   el paño colgado de una vara contra el muro del frente, con sus dos cordones al clavo
  pendon     el paño colgado de un travesaño en lo alto de un asta (en el techo o al lado de la puerta)
  bandera    la bandera de asta: el paño sujeto al asta por un lado (los demás edificios de producción
             y lo alto de los centros)

La forma es la misma en los seis pueblos; **la tela es de cada uno** (tools/murallas/telas.py: los
tintes, las guardas, los flecos, los dientes o la punta) y el sombreado del juego le pone el color del
equipo donde dice la máscara, el emblema del jugador y el viento (src/game/shaders/estandarte.gdshader).
El remate del asta es una perilla lisa: ni cruz, ni media luna, ni rueda (proceso/58).

Unidades: casillas del juego. Ejes de Blender: x a lo ancho, el frente mira a -y (en el GLB, +z), z
arriba. El paño está en el plano xz, de una sola cara (el juego lo dibuja de los dos lados), con UV:
u a lo ancho de la tela y v desde donde se sujeta (la vara o el asta) hacia el borde libre: el viento
mueve más lo que está más lejos. En la bandera de asta la tela va girada (el lado de arriba de la
tela junto al asta). Un GLB: assets/generados/estandartes/estandartes.glb, un objeto por pieza.
"""
import math
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit_murallas as K  # noqa: E402

from mathutils import Vector  # noqa: E402

SALIDA = os.path.join(K.REPO, "assets", "generados", "estandartes")
ANCHO, ALTO = 0.9, 1.35  # la tela, 256 × 384 (2:3)


class PiezaUV(K.Pieza):
    def __init__(self, nombre):
        super().__init__(nombre)
        self.uv = self.bm.loops.layers.uv.new("UVMap")

    def cara_uv(self, vs, uvs, sup="tela"):
        f = self.cara(vs, sup, (1, 1, 1), True)
        if f is not None:
            for lo, uv in zip(f.loops, uvs):
                lo[self.uv].uv = uv
        return f


def palo(P, a, b, r0, r1, sup, t=(0.9, 0.9, 0.9), lados=8):
    a, b = Vector(a), Vector(b)
    n0 = len(P.bm.verts)
    K.cilindro(P, (0, 0), r0, r1, 0.0, (b - a).length, lados, sup, t, tapa=True)
    q = Vector((0, 0, 1)).rotation_difference((b - a).normalized())
    P.bm.verts.ensure_lookup_table()
    for i in range(n0, len(P.bm.verts)):
        v = P.bm.verts[i]
        v.co = q @ v.co + a


def perilla(P, x, y, z, r, sup="hierro"):
    """Remate liso del asta o de la vara: una perilla (sin cruz ni media luna)."""
    K.cilindro(P, (x, y), r * 0.6, r, z, z + r * 0.8, 10, sup, (0.95, 0.95, 0.95), tapa=False)
    K.cilindro(P, (x, y), r, r * 0.2, z + r * 0.8, z + r * 2.2, 10, sup, (1, 1, 1), tapa=True)


def pano(P, filas, cols, punto):
    """Paño de (cols × filas) cuadros; punto(u, v) -> (x, y, z) con u a lo ancho de la tela y v
    desde donde se sujeta."""
    vs = [[P.v(punto(i / cols, k / filas)) for i in range(cols + 1)] for k in range(filas + 1)]
    for k in range(filas):
        for i in range(cols):
            q = [vs[k][i], vs[k + 1][i], vs[k + 1][i + 1], vs[k][i + 1]]
            uv = [(i / cols, 1 - k / filas), (i / cols, 1 - (k + 1) / filas), ((i + 1) / cols, 1 - (k + 1) / filas),
                  ((i + 1) / cols, 1 - k / filas)]
            # glTF da vuelta la v (en Godot, v = 0 arriba): se escribe 1 - v para que llegue v.
            P.cara_uv(q, uv)


def pliegue(u, v, amp=0.035):
    """Ondas quietas de la tela colgada: más hondas abajo."""
    return amp * math.sin(u * math.pi * 3.0 + 0.6) * (0.35 + 0.65 * v)


def colgante():
    P = PiezaUV("colgante")
    w, h = ANCHO, ALTO
    pano(P, 12, 6, lambda u, v: (-w / 2 + w * u, pliegue(u, v) - 0.02, -h * v - 0.03))
    palo(P, (-w / 2 - 0.08, -0.02, 0), (w / 2 + 0.08, -0.02, 0), 0.028, 0.028, "asta")
    for s in (-1, 1):
        perilla(P, s * (w / 2 + 0.1), -0.02, -0.03, 0.035)
        # cordón al clavo del muro
        palo(P, (s * (w / 2 + 0.02), -0.02, 0.0), (0, 0.0, 0.32), 0.009, 0.009, "cuerda", lados=4)
    K.caja(P, (0, 0.0, 0.33), (0.06, 0.04, 0.06), "hierro", (0.85, 0.85, 0.85), bisel=0.01)
    return P


def pendon():
    P = PiezaUV("pendon")
    w, h = ANCHO * 0.66, ALTO * 0.66
    alto = 2.2
    palo(P, (0, 0, 0), (0, 0, alto), 0.04, 0.03, "asta")
    perilla(P, 0, 0, alto, 0.045)
    zt = alto - 0.12
    palo(P, (-w / 2 - 0.06, -0.05, zt), (w / 2 + 0.06, -0.05, zt), 0.022, 0.022, "asta")
    for s in (-1, 1):
        perilla(P, s * (w / 2 + 0.08), -0.05, zt - 0.03, 0.026)
        palo(P, (0, -0.02, alto - 0.02), (s * w / 2, -0.05, zt), 0.007, 0.007, "cuerda", lados=4)
    pano(P, 10, 5, lambda u, v: (-w / 2 + w * u, pliegue(u, v, 0.025) - 0.07, zt - h * v - 0.02))
    return P


def bandera():
    P = PiezaUV("bandera")
    largo, ancho = ALTO * 0.8, ANCHO * 0.8  # a lo largo del asta va el ancho de la tela
    alto = 2.3
    palo(P, (0, 0, 0), (0, 0, alto), 0.04, 0.028, "asta")
    perilla(P, 0, 0, alto, 0.045)
    zt = alto - 0.08

    def punto(u, v):
        # u: a lo largo del asta (de arriba abajo); v: desde el asta hacia afuera
        caida = 0.10 * v * v  # la punta cae un poco
        return (0.035 + largo * v, 0.05 * math.sin(v * math.pi * 2.2) * v, zt - ancho * u - caida)
    pano(P, 12, 6, punto)
    for z in (zt, zt - ancho):
        K.cilindro(P, (0, 0), 0.05, 0.05, z - 0.03, z + 0.01, 8, "cuerda", (0.8, 0.8, 0.8), tapa=False)
    return P


PIEZAS = {"colgante": colgante, "pendon": pendon, "bandera": bandera}


def exportar(ruta):
    bpy.ops.export_scene.gltf(filepath=ruta, export_format="GLB", export_yup=True, export_apply=False,
                              export_vertex_color="ACTIVE", export_normals=True, export_materials="EXPORT",
                              export_texcoords=True, use_selection=False)


def main():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    vista_dir = None
    for a in args:
        if a.startswith("--vista="):
            vista_dir = a.split("=", 1)[1]
    os.makedirs(SALIDA, exist_ok=True)
    K.limpiar()
    obs = []
    for nombre, fn in PIEZAS.items():
        P = fn()
        K.hornear_ao(P, dist=0.2, fuerza=0.5, suelo=False)
        ob = K.a_objeto(P)
        obs.append(ob)
        print("PIEZA %s: %d triángulos" % (nombre, sum(len(p.vertices) - 2 for p in ob.data.polygons)))
    ruta = os.path.join(SALIDA, "estandartes.glb")
    exportar(ruta)
    print("GLB", ruta)
    if vista_dir:
        os.makedirs(vista_dir, exist_ok=True)
        for i, ob in enumerate(obs):
            ob.location.x = i * 2.0
            ob.location.z = 1.6 if ob.name == "colgante" else 0.0
        K.vista(os.path.join(vista_dir, "estandartes.png"), obs)


if __name__ == "__main__":
    main()
