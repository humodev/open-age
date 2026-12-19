"""Piezas de papel de las tropas (proceso/131-tropas-y-poder).

    blender -b --factory-startup -P tools/tropas/piezas_tropa.py

La gramática de siluetas de `proceso/118`, ahora en la gente: una forma por PAPEL, igual en los seis
pueblos, que se lee a la distancia del juego y en grises. El juego las cuelga de los huesos de los
esqueletos que ya hay (KayKit y los soldados de Meshy con nuestro rig, `proceso/62`) y les pone el
color de cada pieza (src/game/tropa_animada.gd; data/arte_animaciones.json → legibilidad.kit):

  escudo_grande_*   choque: escudo redondo grande y abombado (borde, cara del equipo, umbo)
  escudo_alto_*     choque: escudo alto, ovalado, con lomo (cuero o palma; cara del equipo)
  pica_*            lancero: asta larga (dos alturas de la persona), hoja de hoja de sauce y
                    un collar atado bajo la hoja (del color del equipo)
  arco_largo_*      distancia: arco grande de dos curvas con su cuerda
  macana_grande     choque a dos manos: garrote ancho de madera dura (guaraníes, mapuches)
  cresta_*          choque: cresta de plumas de adelante atrás sobre la cabeza (del equipo)
  penacho_*         montado: penacho alto de tres plumas (del equipo)
  borla             montado y lancero: la borla atada bajo la punta

Nada sagrado: ni el yvyra'i ni la mbaraka, ni el jeguaka (las plumas guaraníes van de color
natural, no del equipo), ni la mascaypacha inca, ni cruces ni tabot (proceso/58 y 77).

Convenciones (las de las piezas de src/game/tropa_animada.gd, en el GLB con y arriba):
- armas de la mano: el mango por +y desde el puño (origen), el filo hacia +x. En Blender: +Z, +X.
- escudos (antebrazo izquierdo): la cara mira a +z del hueso. En Blender: -Y. Centro en el origen.
- arco (mano izquierda): las palas por ±z, la curva hacia +x. En Blender: ∓Y, +X.
- cresta y penacho (cabeza): la base en el origen, para arriba (+Z); la cresta de adelante atrás
  (±z del juego, ∓Y de Blender).
Medidas en metros de la plantilla (una persona de KayKit mide ~1 m). Pocos triángulos: van en
cientos de soldados (los LOD los arma el importador de Godot).

Salida: assets/generados/tropas/piezas_tropa.glb, un objeto por pieza y color.
"""
import math
import os

import bmesh
import bpy
from mathutils import Matrix, Vector

REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
SALIDA = os.path.join(REPO, "assets", "generados", "tropas")


def limpiar():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def objeto(nombre, bm, suave=True):
    me = bpy.data.meshes.new(nombre)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = suave
    ob = bpy.data.objects.new(nombre, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def disco_abombado(bm, r, alto, n=16, anillos=3, grosor=0.012, eje=Matrix.Identity(4)):
    """Lente cerrada: una cara abombada hacia +Z (alto en el centro) y otra plana atrás, de radio r."""
    frente = []
    atras = []
    for k in range(anillos + 1):
        t = k / anillos
        rr = r * t
        z = alto * (1 - t * t)
        fila_f = []
        fila_a = []
        for i in range(n if k > 0 else 1):
            a = 2 * math.pi * i / n
            fila_f.append(bm.verts.new(eje @ Vector((rr * math.cos(a), rr * math.sin(a), grosor * 0.5 + z))))
            fila_a.append(bm.verts.new(eje @ Vector((rr * math.cos(a), rr * math.sin(a), -grosor * 0.5 - z * 0.35))))
        frente.append(fila_f)
        atras.append(fila_a)
    for filas, inv in ((frente, False), (atras, True)):
        for k in range(anillos):
            a0 = filas[k]
            a1 = filas[k + 1]
            for i in range(n):
                j = (i + 1) % n
                if k == 0:
                    vs = [a0[0], a1[i], a1[j]]
                else:
                    vs = [a0[i], a1[i], a1[j], a0[j]]
                bm.faces.new(list(reversed(vs)) if inv else vs)
    # canto
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new([frente[-1][j], frente[-1][i], atras[-1][i], atras[-1][j]])


def anillo(bm, r0, r1, z0, z1, n=16, eje=Matrix.Identity(4), sy=1.0):
    """Aro (borde de escudo): de radio r0 a r1, de z0 a z1 (eje Z); sy estira en y (óvalos)."""
    capas = []
    for (rr, zz) in ((r0, z0), (r1, z0), (r1, z1), (r0, z1)):
        capas.append([bm.verts.new(eje @ Vector((rr * math.cos(2 * math.pi * i / n), sy * rr * math.sin(2 * math.pi * i / n), zz))) for i in range(n)])
    for c in range(4):
        a = capas[c]
        b = capas[(c + 1) % 4]
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new([a[i], a[j], b[j], b[i]])


def cilindro(bm, a, b, r0, r1, n=6, tapas=True):
    a = Vector(a)
    b = Vector(b)
    d = (b - a)
    q = Vector((0, 0, 1)).rotation_difference(d.normalized())
    L = d.length
    va = [bm.verts.new(a + q @ Vector((r0 * math.cos(2 * math.pi * i / n), r0 * math.sin(2 * math.pi * i / n), 0))) for i in range(n)]
    vb = [bm.verts.new(a + q @ Vector((r1 * math.cos(2 * math.pi * i / n), r1 * math.sin(2 * math.pi * i / n), L))) for i in range(n)]
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new([va[i], va[j], vb[j], vb[i]])
    if tapas:
        if r0 > 0:
            bm.faces.new(list(reversed(va)))
        if r1 > 0:
            bm.faces.new(vb)


def hoja(bm, base, largo, ancho, grosor, eje_x=Vector((1, 0, 0)), eje_up=Vector((0, 0, 1)), puntos=6):
    """Hoja plana con perfil de hoja de sauce (punta de lanza o pluma), de base hacia eje_up."""
    base = Vector(base)
    eje_z = eje_x.cross(eje_up).normalized()
    izq = []
    der = []
    for k in range(puntos + 1):
        t = k / puntos
        w = ancho * math.sin(math.pi * min(1.0, t * 1.15)) * (1 - t) ** 0.35 if t < 1 else 0
        p = base + eje_up * (largo * t)
        izq.append((p - eje_x * w * 0.5))
        der.append((p + eje_x * w * 0.5))
    f = [bm.verts.new(p + eje_z * grosor * 0.5) for p in izq] + [bm.verts.new(p + eje_z * grosor * 0.5) for p in reversed(der)]
    b = [bm.verts.new(p - eje_z * grosor * 0.5) for p in izq] + [bm.verts.new(p - eje_z * grosor * 0.5) for p in reversed(der)]
    n = len(f)
    bm.faces.new(f)
    bm.faces.new(list(reversed(b)))
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new([f[j], f[i], b[i], b[j]])


# Ejes del escudo: la cara mira a -Y de Blender (+z del juego).
CARA = Matrix.Rotation(math.radians(90), 4, "X")  # +Z local → -Y


def escudo_grande():
    R = 0.2
    bm = bmesh.new()
    anillo(bm, R * 0.86, R, -0.014, 0.03, n=20, eje=CARA)
    objeto("escudo_grande_borde", bm)
    bm = bmesh.new()
    disco_abombado(bm, R * 0.88, 0.035, n=20, anillos=3, eje=CARA)
    objeto("escudo_grande_cara", bm)
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=8, v_segments=5, radius=0.038, matrix=CARA @ Matrix.Translation((0, 0, 0.045)) @ Matrix.Diagonal((1, 1, 0.6, 1)))
    objeto("escudo_grande_umbo", bm)


def escudo_alto():
    """Ovalado y alto (0,24 × 0,46), con el lomo vertical de madera."""
    R = 0.12
    S = 1.9
    bm = bmesh.new()
    anillo(bm, R * 0.84, R, -0.012, 0.024, n=20, eje=CARA, sy=S)
    objeto("escudo_alto_borde", bm)
    bm = bmesh.new()
    disco_abombado(bm, R * 0.86, 0.03, n=20, anillos=3, eje=CARA @ Matrix.Diagonal((1, S, 1, 1)))
    objeto("escudo_alto_cara", bm)
    bm = bmesh.new()
    cilindro(bm, (0, -0.045, -R * S * 0.95), (0, -0.045, R * S * 0.95), 0.014, 0.014, n=6)
    objeto("escudo_alto_lomo", bm)


def pica():
    """Asta de 2 m desde 0,45 m detrás del puño, hoja de 0,2 m y collar bajo la hoja."""
    bm = bmesh.new()
    cilindro(bm, (0, 0, -0.45), (0, 0, 1.6), 0.012, 0.01, n=6)
    objeto("pica_asta", bm)
    bm = bmesh.new()
    hoja(bm, (0, 0, 1.58), 0.24, 0.07, 0.014)
    hoja(bm, (0, 0, 1.58), 0.24, 0.035, 0.03, eje_x=Vector((0, 1, 0)))  # nervio
    objeto("pica_punta", bm, suave=False)
    bm = bmesh.new()
    cilindro(bm, (0, 0, 1.44), (0, 0, 1.56), 0.034, 0.02, n=8)
    cilindro(bm, (0, 0, 1.36), (0, 0, 1.45), 0.012, 0.036, n=8)
    objeto("pica_borla", bm)


def arco_largo():
    """Arco de 1,1 m con dos curvas (palas por ∓Y, curva hacia +X) y la cuerda."""
    bm = bmesh.new()
    L = 0.55
    pts = []
    n = 8
    for k in range(-n, n + 1):
        t = k / n
        # recurvado: hacia +x en el medio de cada pala, la punta vuelve hacia -x
        x = 0.17 * (abs(t) ** 1.5) - 0.07 * (abs(t) ** 6)
        pts.append(Vector((x, -t * L, 0)))
    for i in range(len(pts) - 1):
        t = abs((i + 0.5) / n - 1)
        r = 0.02 - 0.009 * t
        cilindro(bm, pts[i], pts[i + 1], r, r, n=5, tapas=False)
    objeto("arco_largo_palas", bm)
    bm = bmesh.new()
    cilindro(bm, pts[0], pts[-1], 0.0035, 0.0035, n=4)
    objeto("arco_largo_cuerda", bm)


def macana_grande():
    """Garrote ancho: mango de 0,4 m y pala de 0,45 × 0,11 con filos y punta."""
    bm = bmesh.new()
    cilindro(bm, (0, 0, -0.1), (0, 0, 0.34), 0.016, 0.02, n=6)
    pts = [(-0.03, 0.3), (-0.06, 0.45), (-0.065, 0.66), (-0.035, 0.8), (0.0, 0.84), (0.035, 0.8), (0.065, 0.66), (0.06, 0.45), (0.03, 0.3)]
    g = 0.028
    f = [bm.verts.new((x, g, z)) for x, z in pts]
    b = [bm.verts.new((x, -g, z)) for x, z in pts]
    m = len(pts)
    bm.faces.new(f)
    bm.faces.new(list(reversed(b)))
    for i in range(m):
        j = (i + 1) % m
        bm.faces.new([f[j], f[i], b[i], b[j]])
    objeto("macana_grande", bm, suave=False)


def cresta():
    """Cresta de adelante atrás: nueve plumas en abanico sobre una base, de 0,2 m de alto."""
    bm = bmesh.new()
    n = 9
    for i in range(n):
        a = math.radians(-62 + 124 * i / (n - 1))
        up = Vector((0, -math.sin(a), math.cos(a)))
        hoja(bm, up * 0.01, 0.2 - 0.05 * abs(a) / math.radians(62), 0.05, 0.012, eje_x=Vector((0, math.cos(a), math.sin(a))).cross(up).normalized().cross(up) if False else Vector((0, math.cos(a), math.sin(a))), eje_up=up, puntos=4)
    objeto("cresta_plumas", bm)
    bm = bmesh.new()
    cilindro(bm, (0, 0.06, 0.0), (0, -0.06, 0.0), 0.022, 0.022, n=6)
    objeto("cresta_base", bm)


def penacho():
    """Tres plumas altas (0,3 m) un poco abiertas y un nudo en la base."""
    bm = bmesh.new()
    for i, a in enumerate((-14, 0, 14)):
        r = math.radians(a)
        up = Vector((math.sin(r), 0.12, math.cos(r))).normalized()
        hoja(bm, (0, 0, 0.01), 0.3 if a == 0 else 0.25, 0.055, 0.012, eje_x=Vector((math.cos(r), 0, -math.sin(r))), eje_up=up, puntos=5)
    objeto("penacho_plumas", bm)
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=6, v_segments=4, radius=0.024)
    objeto("penacho_nudo", bm)


def main():
    limpiar()
    escudo_grande()
    escudo_alto()
    pica()
    arco_largo()
    macana_grande()
    cresta()
    penacho()
    os.makedirs(SALIDA, exist_ok=True)
    ruta = os.path.join(SALIDA, "piezas_tropa.glb")
    bpy.ops.export_scene.gltf(filepath=ruta, export_format="GLB", export_apply=True, export_materials="NONE",
                              export_normals=True, export_texcoords=False, export_yup=True)
    tris = 0
    for ob in bpy.context.scene.objects:
        me = ob.data
        me.calc_loop_triangles()
        tris += len(me.loop_triangles)
        print("pieza %-22s %4d triángulos" % (ob.name, len(me.loop_triangles)))
    print("piezas_tropa.glb:", ruta, tris, "triángulos")


main()
