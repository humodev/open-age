"""Mallas de la utilería (proceso/93). Correr con:

    blender --background --factory-startup --python tools/materiales/utileria_blender.py -- <salida.json>

Lee data/utileria.json → piezas. Los escaneos de Poly Haven (gltf 1K, bajados por bajar.py) se
juntan, se diezman a `tris` triángulos y se llevan a lado mayor 1 (el juego escala por `tam`).
Lo `hecho` se arma acá con primitivas de Blender (sacos, pila de troncos, mortero, batán,
piedras, cercos y la carreta) con UV de su textura de material. Sale un JSON intermedio con
posiciones (Y arriba), normales, UV propios y la imagen de cada pieza; tools/materiales/utileria.py
arma el atlas y el archivo final.
"""
import json
import math
import os
import random
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PROPS = "/home/humodev/_01_Projects/raices_assets/props"
TEX = "/home/humodev/_01_Projects/raices_assets/texturas"


def limpiar():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()
    for m in list(bpy.data.meshes):
        bpy.data.meshes.remove(m)


def unir(objs):
    objs = [o for o in objs if o.type == "MESH"]
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1:
        bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    return o


def diezmar(o, tris):
    n = sum(len(p.vertices) - 2 for p in o.data.polygons)
    if n > tris:
        m = o.modifiers.new("d", "DECIMATE")
        m.ratio = max(0.01, tris / n)
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier="d")


def exportar(o, imagen):
    """Triángulos con normal y UV por vértice (en Y arriba), lado mayor 1, apoyado en y = 0."""
    me = o.data
    me.calc_loop_triangles()
    uvl = me.uv_layers.active.data if me.uv_layers.active else None
    vs = [o.matrix_world @ v.co for v in me.vertices]
    mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
    mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    c = (mn + mx) / 2.0
    lado = max(mx.x - mn.x, mx.y - mn.y, mx.z - mn.z)
    pos, nor, uv = [], [], []
    rot = o.matrix_world.to_3x3()
    for tri in me.loop_triangles:
        for li, vi in zip(tri.loops, tri.vertices):
            p = (o.matrix_world @ me.vertices[vi].co - Vector((c.x, c.y, mn.z))) / lado
            n = (rot @ (me.corner_normals[li].vector if hasattr(me, "corner_normals") else tri.normal)).normalized()
            pos += [round(p.x, 4), round(p.z, 4), round(-p.y, 4)]
            nor += [round(n.x, 3), round(n.z, 3), round(-n.y, 3)]
            u = uvl[li].uv if uvl else (0.5, 0.5)
            uv += [round(u[0], 4), round(1.0 - u[1], 4)]
    return {"pos": pos, "nor": nor, "uv": uv, "imagen": imagen, "proporcion": [round((mx.x - mn.x) / lado, 3), round((mx.z - mn.z) / lado, 3), round((mx.y - mn.y) / lado, 3)]}


def escaneo(fuente, tris):
    limpiar()
    d = os.path.join(PROPS, fuente)
    gl = [f for f in os.listdir(d) if f.endswith(".gltf")][0]
    bpy.ops.import_scene.gltf(filepath=os.path.join(d, gl))
    o = unir(list(bpy.context.scene.objects))
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=0.0005)
    bpy.ops.object.mode_set(mode="OBJECT")
    diezmar(o, tris)
    return exportar(o, os.path.join(d, "textures", fuente + "_diff_1k.jpg"))


def textura_material(clase):
    f = json.load(open(os.path.join(REPO, "data", "fuentes_assets.json")))
    for it in f["fuentes"]:
        if it.get("clase") == clase:
            if it["sitio"] == "ambientCG":
                return os.path.join(TEX, it["id"], "%s_1K-JPG_Color.jpg" % it["id"])
            return os.path.join(TEX, "%s_diff_1k.jpg" % it["id"])
    raise KeyError(clase)


def cil(r, h, at, rot=None, seg=10, r2=None):
    bpy.ops.mesh.primitive_cone_add(vertices=seg, radius1=r, radius2=r if r2 is None else r2, depth=h, location=(0, 0, 0))
    o = bpy.context.active_object
    if rot is not None:
        o.rotation_euler = rot
    o.location = at
    return o


def hecho(tipo):
    limpiar()
    rnd = random.Random(7)
    obs = []
    if tipo == "saco":
        bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, radius=0.5, location=(0, 0, 0.42))
        o = bpy.context.active_object
        o.scale = (1.0, 0.85, 0.85)
        for v in o.data.vertices:  # cuello atado arriba, panza abajo
            if v.co.z > 0.25:
                v.co.x *= 0.45
                v.co.y *= 0.45
                v.co.z += 0.18
            v.co.x += rnd.uniform(-0.03, 0.03)
            v.co.y += rnd.uniform(-0.03, 0.03)
        obs.append(o)
    elif tipo == "pila":
        filas = [3, 2, 1]
        for f, n in enumerate(filas):
            for i in range(n):
                x = (i - (n - 1) / 2.0) * 0.26
                obs.append(cil(0.12 + rnd.uniform(-0.015, 0.015), 1.0, (x, 0, 0.12 + f * 0.21), rot=(math.pi / 2, 0, rnd.uniform(-0.06, 0.06))))
    elif tipo == "mortero":
        obs.append(cil(0.2, 0.45, (0, 0, 0.225), seg=12, r2=0.17))
        obs.append(cil(0.035, 0.9, (0.05, 0, 0.75), rot=(0, 0.15, 0), seg=6))
    elif tipo == "batan":
        bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 0.06))
        o = bpy.context.active_object
        o.scale = (0.9, 0.55, 0.12)
        obs.append(o)
        bpy.ops.mesh.primitive_uv_sphere_add(segments=10, ring_count=6, radius=0.14, location=(0.1, 0, 0.19))
        u = bpy.context.active_object
        u.scale = (1.4, 0.8, 0.5)
        obs.append(u)
    elif tipo == "piedras":
        for i in range(7):
            bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=rnd.uniform(0.1, 0.18), location=(rnd.uniform(-0.3, 0.3), rnd.uniform(-0.25, 0.25), 0.08 + (0.1 if i > 4 else 0)))
            o = bpy.context.active_object
            o.scale = (rnd.uniform(0.8, 1.3), rnd.uniform(0.8, 1.2), rnd.uniform(0.6, 0.9))
            obs.append(o)
    elif tipo in ("cerco", "cerco_cana"):
        if tipo == "cerco":
            for i in range(4):
                obs.append(cil(0.04, 0.7, (i * 0.45 - 0.675, 0, 0.35), seg=6))
            for z in (0.28, 0.55):
                obs.append(cil(0.03, 1.45, (0, 0, z), rot=(0, math.pi / 2, 0), seg=6))
        else:
            for i in range(22):
                h = rnd.uniform(0.6, 0.75)
                obs.append(cil(0.022, h, (i * 0.068 - 0.71, rnd.uniform(-0.01, 0.01), h / 2), seg=5))
            obs.append(cil(0.025, 1.5, (0, 0.03, 0.45), rot=(0, math.pi / 2, 0), seg=5))
    elif tipo == "carreta":
        bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 0, 0.55))
        o = bpy.context.active_object
        o.scale = (1.0, 0.6, 0.3)
        obs.append(o)
        for s in (-1, 1):
            obs.append(cil(0.38, 0.07, (0.0, s * 0.36, 0.38), rot=(math.pi / 2, 0, 0), seg=14))
        obs.append(cil(0.04, 1.3, (1.05, 0, 0.5), rot=(0, math.pi / 2 - 0.15, 0), seg=6))
    else:
        raise KeyError(tipo)
    o = unir(obs)
    # UV de caja para lo hecho: una textura de material, sin costuras a la vista desde arriba.
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.cube_project(cube_size=1.0)
    bpy.ops.object.mode_set(mode="OBJECT")
    return o


def main():
    salida = sys.argv[sys.argv.index("--") + 1]
    cfg = json.load(open(os.path.join(REPO, "data", "utileria.json")))
    out = {}
    for nombre, p in cfg["piezas"].items():
        if "fuente" in p:
            out[nombre] = escaneo(p["fuente"], int(p.get("tris", 500)))
        else:
            o = hecho(p["hecho"])
            out[nombre] = exportar(o, textura_material(p["textura"]))
            out[nombre]["textura"] = p["textura"]
        print("pieza", nombre, len(out[nombre]["pos"]) // 9, "triángulos")
    json.dump(out, open(salida, "w"))


main()
