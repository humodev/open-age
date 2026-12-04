#!/usr/bin/env python3
"""Texturas de hojas para la vegetación de tarjetas (proceso/78-realismo-2).

    python3 tools/vegetacion_texturas.py generar [clave ...]   FLUX local (ComfyUI aislado)
    python3 tools/vegetacion_texturas.py armar                 recorte y atlas
    python3 tools/vegetacion_texturas.py corteza               cortezas de Poly Haven (CC0)

generar: por cada textura de data/arte_vegetacion.json → texturas, cuatro ramitas aisladas sobre
negro con FLUX schnell (tools/generar_local.py), en /home/humodev/_01_Projects/raices_realismo2/hojas
(fuera del repositorio). Arranca ComfyUI una vez con arrancar_aislado.sh y lo apaga al final.

armar: recorta cada imagen contra el negro (alfa por el valor, borde suave), corre el color hacia
afuera para que los mipmaps no hagan halo oscuro y arma un atlas de 2 × 2 de 512 px por textura en
assets/generados/vegetacion/<clave>.webp (RGBA, con pérdida).

corteza: baja cuatro cortezas de 1K de Poly Haven (CC0) y arma assets/generados/vegetacion/
corteza.jpg (2 × 2 de 512) y corteza_n.jpg (sus normales).
"""
import json
import subprocess
import sys
import time
import urllib.request
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

REPO = Path(__file__).resolve().parent.parent
FUERA = Path("/home/humodev/_01_Projects/raices_realismo2")
CRUDO = FUERA / "hojas"
SALIDA = REPO / "assets/generados/vegetacion"
CELDA = 512
SEMILLAS = [11, 12, 13, 14]
CORTEZAS = ["bark_brown_02", "pine_bark", "palm_tree_bark", "bark_platanus"]


def datos():
    return json.loads((REPO / "data/arte_vegetacion.json").read_text())


def generar(claves):
    sys.path.insert(0, str(REPO / "tools"))
    import arte_gouache as ag
    d = datos()
    tex = d["texturas"]
    claves = claves or [k for k in tex if not k.startswith("_")]
    falta = []
    for k in claves:
        for s in SEMILLAS:
            img = CRUDO / f"{k}_{s}.png"
            if not img.exists():
                falta.append((k, s))
    print(len(falta), "imágenes por hacer", flush=True)
    if not falta:
        return
    CRUDO.mkdir(parents=True, exist_ok=True)
    ag.comfy_arrancar()
    for u in ag._scopes():
        subprocess.run(["systemctl", "--user", "set-property", "--runtime", u, "MemoryHigh=infinity"],
                       capture_output=True)
    try:
        for k, s in falta:
            prompt = d["prompt_comun"].replace("{planta}", tex[k]["prompt"])
            t0 = time.time()
            r = subprocess.run([ag.PY, str(REPO / "tools/generar_local.py"), prompt, "--modelo", "flux",
                                "--semilla", str(s), "--ancho", "768", "--alto", "768",
                                "--salida", str(CRUDO / k)], capture_output=True, text=True)
            ok = (CRUDO / f"{k}_{s}.png").exists()
            print(f"{k}_{s}: {'ok' if ok else 'FALLÓ'} {time.time() - t0:.0f} s", flush=True)
            if not ok:
                print(r.stderr[-500:], flush=True)
    finally:
        if not ag.comfy_apagar():
            sys.exit("ComfyUI sigue vivo")


def alinear(im, umbral):
    """Gira la imagen para que el eje largo de la hoja quede horizontal, con el pecíolo (la punta
    con menos hoja) a la izquierda: la fronda de palmera se estira a lo largo de la tarjeta."""
    a = np.asarray(im).astype(np.float32) / 255.0
    ys, xs = np.where(a.max(axis=2) > umbral + 0.05)
    if len(xs) < 50:
        return im
    c = np.cov(np.vstack([xs - xs.mean(), ys - ys.mean()]))
    w, v = np.linalg.eigh(c)
    eje = v[:, np.argmax(w)]
    ang = np.degrees(np.arctan2(eje[1], eje[0]))
    im = im.rotate(ang, resample=Image.BICUBIC, expand=True)
    a = np.asarray(im).astype(np.float32) / 255.0
    m = a.max(axis=2) > umbral + 0.05
    cols = m.sum(axis=0)
    xs = np.where(cols > 0)[0]
    if len(xs) and cols[xs[0]:xs[0] + len(xs) // 4].sum() > cols[xs[-1] - len(xs) // 4:xs[-1] + 1].sum():
        im = im.transpose(Image.FLIP_LEFT_RIGHT)
    return im


def recortar(path, umbral, suave, alin=False):
    im = Image.open(path).convert("RGB")
    if alin:
        im = alinear(im, umbral)
    a = np.asarray(im).astype(np.float32) / 255.0
    v = a.max(axis=2)
    alfa = np.clip((v - umbral) / suave, 0.0, 1.0)
    # Sin manchas sueltas: un poco de apertura (mínimo y máximo) sobre el alfa.
    am = Image.fromarray((alfa * 255).astype(np.uint8)).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(3))
    alfa = np.asarray(am).astype(np.float32) / 255.0
    # Recorte al contenido, cuadrado, con margen.
    ys, xs = np.where(alfa > 0.5)
    if len(xs) == 0:
        return None
    cx, cy = (xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2
    lado = max(xs.max() - xs.min(), ys.max() - ys.min()) * 1.04 + 4
    box = (int(cx - lado / 2), int(cy - lado / 2), int(cx + lado / 2), int(cy + lado / 2))
    if alin:  # la fronda ocupa toda la celda: se estira a lo ancho de la tarjeta
        box = (int(xs.min()) - 2, int(ys.min()) - 2, int(xs.max()) + 3, int(ys.max()) + 3)
    rgba = np.dstack([a, alfa])
    out = Image.fromarray((rgba * 255).astype(np.uint8), "RGBA").crop(box).resize((CELDA, CELDA), Image.LANCZOS)
    return sangrar(out)


def sangrar(im):
    """Corre el color de lo opaco hacia lo transparente (sin halo oscuro al bajar de mipmap)."""
    a = np.asarray(im).astype(np.float32) / 255.0
    rgb = a[..., :3].copy()
    alfa = a[..., 3]
    hecho = alfa > 0.5
    for _ in range(24):
        if hecho.all():
            break
        acc = np.zeros_like(rgb)
        n = np.zeros(alfa.shape, np.float32)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            rr = np.roll(np.roll(rgb, dy, 0), dx, 1)
            hh = np.roll(np.roll(hecho, dy, 0), dx, 1)
            acc += rr * hh[..., None]
            n += hh
        nuevo = (~hecho) & (n > 0)
        rgb[nuevo] = acc[nuevo] / n[nuevo][:, None]
        hecho = hecho | nuevo
    rgb[~hecho] = rgb[hecho].mean(0) if hecho.any() else 0.3
    return Image.fromarray((np.dstack([rgb, alfa]) * 255).astype(np.uint8), "RGBA")


def armar():
    d = datos()
    SALIDA.mkdir(parents=True, exist_ok=True)
    for k, t in d["texturas"].items():
        if k.startswith("_"):
            continue
        atlas = Image.new("RGBA", (CELDA * 2, CELDA * 2))
        n = 0
        for i, s in enumerate(SEMILLAS):
            p = CRUDO / f"{k}_{s}.png"
            if not p.exists():
                continue
            c = recortar(p, t.get("umbral", 0.07), t.get("suave", 0.08), t.get("alinear", False))
            if c is None:
                continue
            atlas.paste(c, ((n % 2) * CELDA, (n // 2) * CELDA))
            n += 1
        if n == 0:
            print(k, "sin imágenes")
            continue
        if n < 4:  # si falta alguna, se repiten las que hay
            for j in range(n, 4):
                atlas.paste(atlas.crop(((j % n % 2) * CELDA, (j % n // 2) * CELDA, (j % n % 2 + 1) * CELDA, (j % n // 2 + 1) * CELDA)),
                            ((j % 2) * CELDA, (j // 2) * CELDA))
        atlas.save(SALIDA / f"{k}.webp", quality=88, alpha_quality=92, method=5)
        print(k, n, f"{(SALIDA / f'{k}.webp').stat().st_size / 1e3:.0f} KB")


def corteza():
    SALIDA.mkdir(parents=True, exist_ok=True)
    dst = FUERA / "corteza"
    dst.mkdir(parents=True, exist_ok=True)
    col = Image.new("RGB", (CELDA * 2, CELDA * 2))
    nor = Image.new("RGB", (CELDA * 2, CELDA * 2))
    for i, pid in enumerate(CORTEZAS):
        for m, im_out in (("diff", col), ("nor_gl", nor)):
            p = dst / f"{pid}_{m}_1k.jpg"
            if not p.exists():
                url = f"https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/{pid}/{pid}_{m}_1k.jpg"
                urllib.request.urlretrieve(url, p)
            im = Image.open(p).convert("RGB").resize((CELDA, CELDA), Image.LANCZOS)
            im_out.paste(im, ((i % 2) * CELDA, (i // 2) * CELDA))
    col.save(SALIDA / "corteza.jpg", quality=86)
    nor.save(SALIDA / "corteza_n.jpg", quality=90)
    print("corteza:", ", ".join(CORTEZAS))


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "generar":
        generar(sys.argv[2:])
    elif cmd == "armar":
        armar()
    elif cmd == "corteza":
        corteza()
    else:
        print(__doc__)
