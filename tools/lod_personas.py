"""Niveles de detalle (LOD) de una persona riggeada de Meshy (proceso/70-rendimiento-y-red).

    blender --background --python tools/lod_personas.py -- entrada.glb salida_base [tri1 tri2 ...]

Por cada número de triángulos escribe `<salida_base>_lod<N>.glb` (N = 1, 2…): la misma malla
diezmada (colapso de aristas), con su esqueleto, sus pesos y sus UV, sin animaciones, sin
material y sin textura (el juego usa la textura y la máscara del modelo entero, que comparten
el atlas UV). El esqueleto queda igual: la misma piel por nombre de hueso sirve para los tres.
"""
import sys
import bmesh
import bpy

argv = sys.argv[sys.argv.index("--") + 1:]
src, base = argv[0], argv[1]
niveles = [int(x) for x in argv[2:]] or [5000, 1800]


def tris_de(ob):
    return sum(len(p.vertices) - 2 for p in ob.data.polygons)


def diezmar(ob, tris):
    size = max(ob.dimensions) or 1.0
    # Soldar las costuras de UV (Meshy parte los vértices ahí): sin esto el colapso no las cruza
    # y la figura queda en astillas. Las UV viven en los rincones (loops): no se pierden.
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=size * 1e-4)
    bm.to_mesh(ob.data)
    bm.free()
    last = None
    for _ in range(30):
        n = tris_de(ob)
        if n <= tris * 1.1 or (last is not None and n > last * 0.97):
            break
        last = n
        mod = ob.modifiers.new("diezmar", "DECIMATE")
        mod.ratio = max(tris / n, 0.3)
        mod.use_collapse_triangulate = True
        mod.use_symmetry = False
        bpy.context.view_layer.objects.active = ob
        # El diezmado va antes que la armadura: si no, Blender no deja aplicarlo.
        while ob.modifiers.find(mod.name) > 0:
            bpy.ops.object.modifier_move_up(modifier=mod.name)
        bpy.ops.object.modifier_apply(modifier=mod.name)
    return tris_de(ob)


for i, tris in enumerate(niveles):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=src)
    for ob in list(bpy.context.scene.objects):
        if ob.type == "MESH":
            antes = tris_de(ob)
            despues = diezmar(ob, tris)
            print("LOD%d %s: %d -> %d triangulos" % (i + 1, ob.name, antes, despues))
    for a in list(bpy.data.actions):
        bpy.data.actions.remove(a)
    dst = "%s_lod%d.glb" % (base, i + 1)
    bpy.ops.export_scene.gltf(
        filepath=dst, export_format="GLB", export_image_format="NONE", export_animations=False,
        export_skins=True, export_materials="NONE",
    )
    print("escrito", dst)
