"""Rocas de Poly Haven (CC0) diezmadas para el juego (proceso/78-realismo-2).

    blender --background --python tools/rocas_blender.py -- ENTRADA.gltf SALIDA.glb TRIANGULOS

Suelda los vértices, diezma con colapso de aristas hasta TRIANGULOS (las UV se conservan, así la
normal de 1K del escaneo sigue sirviendo sobre la malla baja), junta todo en un objeto, deja
solo el color y la normal (fuera la rugosidad: el juego usa un mate) y exporta GLB con las
texturas en JPEG. Rutas absolutas (Blender 5 falla con relativas tras read_factory_settings).
"""
import sys

import bpy

args = sys.argv[sys.argv.index("--") + 1:]
entrada, salida, tris = args[0], args[1], int(args[2])

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=entrada)
mallas = [o for o in bpy.context.scene.objects if o.type == "MESH"]
for o in bpy.context.scene.objects:
    o.select_set(o in mallas)
bpy.context.view_layer.objects.active = mallas[0]
if len(mallas) > 1:
    bpy.ops.object.join()
obj = bpy.context.view_layer.objects.active
bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
total = sum(len(p.vertices) - 2 for p in obj.data.polygons)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.remove_doubles(threshold=0.0005)
bpy.ops.object.mode_set(mode="OBJECT")
m = obj.modifiers.new("diezmar", "DECIMATE")
m.ratio = min(1.0, tris / max(total, 1))
m.use_collapse_triangulate = True
bpy.ops.object.modifier_apply(modifier=m.name)
final = sum(len(p.vertices) - 2 for p in obj.data.polygons)
for mat in obj.data.materials:
    if mat is None or not mat.use_nodes:
        continue
    bsdf = next((n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED"), None)
    if bsdf is None:
        continue
    for nombre in ("Roughness", "Metallic"):
        for l in list(bsdf.inputs[nombre].links):
            mat.node_tree.links.remove(l)
    bsdf.inputs["Roughness"].default_value = 0.9
    bsdf.inputs["Metallic"].default_value = 0.0
bpy.ops.export_scene.gltf(filepath=salida, export_format="GLB", export_image_format="JPEG",
                          export_jpeg_quality=88, use_selection=False, export_apply=True)
print(f"ROCA {entrada.split('/')[-1]}: {total} -> {final} triángulos -> {salida}")
