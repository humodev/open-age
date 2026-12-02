#!/usr/bin/env python3
"""Regiones del cuerpo en el atlas de un modelo riggeado (proceso/77-legibilidad-soldados).

Al lado de la máscara del equipo (tools/mascara_equipo_3d.py: la ropa roja de la hoja), una imagen
chica (512 px) con dónde cae cada texel en el cuerpo en reposo, para que el shader
(src/game/shaders/equipo_3d.gdshader) limite el color del equipo a una parte (faja, tabardo,
falda) y pinte el resto de la ropa roja con un color de tela natural o con armadura, todo con los
números de data/arte_animaciones.json → legibilidad, sin volver a Blender:

  R: alto del texel en reposo (0 = pies, 1 = coronilla)
  G: peso del tronco (hips + spine + chest; 0 = brazos, piernas y cabeza)
  B: lado (0,5 = el centro; ±0,5 = medio alto hacia cada lado)

También imprime las medidas que usan las piezas (casco, capa, bolsa): la cabeza (centro, radio y
coronilla) y el ancho y la profundidad del pecho, en la escala del modelo (alto 1).

Sin Blender ni pygltflib: lee el GLB a mano. Rasteriza cada triángulo en el espacio UV con numpy.

  python3 tools/regiones_equipo.py modelo.glb modelo_regiones.png [--lado=1024] [--salida_lado=512]
"""
import json
import struct
import sys

import numpy as np
from PIL import Image

TRONCO = {"hips", "spine", "chest", "root"}
COMP = {5126: ("f", 4), 5121: ("B", 1), 5123: ("H", 2), 5125: ("I", 4)}
N_COMP = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}


def leer_glb(path):
    f = open(path, "rb").read()
    n = struct.unpack("<I", f[12:16])[0]
    j = json.loads(f[20:20 + n])
    off = 20 + n
    bl = struct.unpack("<I", f[off:off + 4])[0]
    binc = f[off + 8:off + 8 + bl]

    def acc(i):
        a = j["accessors"][i]
        bv = j["bufferViews"][a["bufferView"]]
        fmt, sz = COMP[a["componentType"]]
        k = N_COMP[a["type"]]
        start = bv.get("byteOffset", 0) + a.get("byteOffset", 0)
        stride = bv.get("byteStride", sz * k)
        out = np.empty((a["count"], k), dtype=np.float64)
        dt = np.dtype("<" + fmt)
        if stride == sz * k:
            out[:] = np.frombuffer(binc, dtype=dt, count=a["count"] * k, offset=start).reshape(-1, k)
        else:
            for c in range(a["count"]):
                out[c] = np.frombuffer(binc, dtype=dt, count=k, offset=start + c * stride)
        if a.get("normalized") and fmt != "f":
            out /= float(np.iinfo(dt).max)
        return out

    return j, acc


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    opts = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
    glb, salida = args[0], args[1]
    lado = int(opts.get("lado", 1024))
    j, acc = leer_glb(glb)
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    P = acc(at["POSITION"])
    UV = acc(at["TEXCOORD_0"])
    J = acc(at["JOINTS_0"]).astype(int)
    W = acc(at["WEIGHTS_0"])
    I = acc(prim["indices"]).astype(int).reshape(-1, 3)
    skin = j["skins"][0]
    nombres = [j["nodes"][n].get("name", "") for n in skin["joints"]]
    tronco = np.array([nm in TRONCO for nm in nombres])
    cabeza = np.array([nm == "head" for nm in nombres])
    y0, y1 = P[:, 1].min(), P[:, 1].max()
    alto = max(1e-6, y1 - y0)
    h = (P[:, 1] - y0) / alto
    x = P[:, 0] / alto
    wt = (W * tronco[J]).sum(1)
    wh = (W * cabeza[J]).sum(1)
    # Atributos por vértice: alto, tronco, lado.
    val = np.stack([h, wt, np.clip(0.5 + x, 0.0, 1.0)], 1)
    acc_img = np.zeros((lado, lado, 3))
    cuenta = np.zeros((lado, lado))
    uvp = UV * lado - 0.5  # glTF: v para abajo, igual que las filas de la imagen
    for tri in I:
        a, b, c = uvp[tri]
        xmin = int(max(0, np.floor(min(a[0], b[0], c[0]))))
        xmax = int(min(lado - 1, np.ceil(max(a[0], b[0], c[0]))))
        ymin = int(max(0, np.floor(min(a[1], b[1], c[1]))))
        ymax = int(min(lado - 1, np.ceil(max(a[1], b[1], c[1]))))
        if xmax < xmin or ymax < ymin:
            continue
        gx, gy = np.meshgrid(np.arange(xmin, xmax + 1), np.arange(ymin, ymax + 1))
        d = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if abs(d) < 1e-12:
            continue
        l1 = ((b[1] - c[1]) * (gx - c[0]) + (c[0] - b[0]) * (gy - c[1])) / d
        l2 = ((c[1] - a[1]) * (gx - c[0]) + (a[0] - c[0]) * (gy - c[1])) / d
        l3 = 1 - l1 - l2
        e = -0.5 / max(1.0, abs(d)) ** 0.5  # un poco de margen para no dejar agujeros en las costuras
        dentro = (l1 >= e) & (l2 >= e) & (l3 >= e)
        if not dentro.any():
            continue
        va, vb, vc = val[tri]
        v = l1[..., None] * va + l2[..., None] * vb + l3[..., None] * vc
        yy, xx = gy[dentro], gx[dentro]
        acc_img[yy, xx] += v[dentro]
        cuenta[yy, xx] += 1
    lleno = cuenta > 0
    img = np.zeros_like(acc_img)
    img[lleno] = acc_img[lleno] / cuenta[lleno][:, None]
    # Rellenar el margen vacío del atlas con el vecino (para el filtro y los mipmaps).
    for _ in range(12):
        if lleno.all():
            break
        suma = np.zeros_like(img)
        n = np.zeros(lleno.shape)
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            sl = np.roll(np.roll(img * lleno[..., None], dy, 0), dx, 1)
            sn = np.roll(np.roll(lleno, dy, 0), dx, 1)
            suma += sl
            n += sn
        nuevo = (~lleno) & (n > 0)
        img[nuevo] = suma[nuevo] / n[nuevo][:, None]
        lleno = lleno | nuevo
    reg = Image.fromarray(np.clip(img * 255 + 0.5, 0, 255).astype(np.uint8), "RGB")
    sal = int(opts.get("salida_lado", 512))
    if sal != lado:
        reg = reg.resize((sal, sal), Image.BOX)
    reg.save(salida, optimize=True)
    # Medidas (alto 1): cabeza y pecho.
    hd = wh > 0.9
    med = {}
    if hd.any():
        ph = P[hd] / alto
        ph[:, 1] = h[hd]
        c = (ph.max(0) + ph.min(0)) / 2
        med["cabeza"] = [round(float(c[0]), 4), round(float(c[1]), 4), round(float(c[2]), 4)]
        med["cabeza_r"] = round(float(max(ph[:, 0].max() - ph[:, 0].min(), ph[:, 2].max() - ph[:, 2].min()) / 2), 4)
        med["coronilla"] = round(float(ph[:, 1].max()), 4)
        med["cuello"] = round(float(ph[:, 1].min()), 4)
    for nom, (lo, hi) in {"pecho": (0.68, 0.74), "cintura": (0.52, 0.58)}.items():
        sel = (h > lo) & (h < hi) & (wt > 0.6)
        if sel.any():
            pp = P[sel] / alto
            med[nom] = [round(float(pp[:, 0].max() - pp[:, 0].min()) / 2, 4), round(float(pp[:, 2].max() - pp[:, 2].min()) / 2, 4), round(float(pp[:, 2].mean()), 4)]
    print(json.dumps(med))


if __name__ == "__main__":
    main()
