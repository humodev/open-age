#!/usr/bin/env python3
"""Baja las fuentes CC0 de los materiales de los edificios y de la utilería (proceso/93).

Poly Haven (texturas 1K: color y normal OpenGL; modelos gltf 1K) y ambientCG (zip 1K-JPG).
Todo queda fuera de git, en /home/humodev/_01_Projects/raices_assets/. Las listas salen de
data/fuentes_assets.json (lo que el juego usa) para que la fuente y lo bajado no se separen.
"""
import json
import os
import sys
import urllib.request
import zipfile

RAIZ = "/home/humodev/_01_Projects/raices_assets"
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def bajar(url, dest):
    if os.path.exists(dest) and os.path.getsize(dest) > 0:
        return
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    req = urllib.request.Request(url, headers=UA)
    with urllib.request.urlopen(req, timeout=120) as r, open(dest, "wb") as f:
        f.write(r.read())
    print("bajado", dest, os.path.getsize(dest))


UA = {"User-Agent": "raices-asset-fetch/1.0 (python-urllib)"}  # la API de Poly Haven pide un agente propio


def api(pid):
    with urllib.request.urlopen(urllib.request.Request("https://api.polyhaven.com/files/" + pid, headers=UA), timeout=60) as r:
        return json.load(r)


def polyhaven_tex(pid, dest_dir):
    d = api(pid)
    for k in ("Diffuse", "nor_gl"):
        u = d[k]["1k"]["jpg"]["url"]
        bajar(u, os.path.join(dest_dir, os.path.basename(u)))


def polyhaven_modelo(pid, dest_dir):
    d = api(pid)
    g = d["gltf"]["1k"]["gltf"]
    base = os.path.join(dest_dir, pid)
    bajar(g["url"], os.path.join(base, os.path.basename(g["url"])))
    for rel, inc in g.get("include", {}).items():
        bajar(inc["url"], os.path.join(base, rel))


def ambientcg(aid, dest_dir):
    z = os.path.join(dest_dir, aid + ".zip")
    bajar("https://ambientcg.com/get?file=%s_1K-JPG.zip" % aid, z)
    with zipfile.ZipFile(z) as zf:
        zf.extractall(os.path.join(dest_dir, aid))


def main():
    fuentes = json.load(open(os.path.join(REPO, "data", "fuentes_assets.json")))
    que = sys.argv[1] if len(sys.argv) > 1 else "todo"
    for it in fuentes["fuentes"]:
        if it.get("bajar") is None:
            continue
        tipo = it["bajar"]
        if que != "todo" and not tipo.startswith(que):
            continue
        try:
            if tipo == "polyhaven_textura":
                polyhaven_tex(it["id"], os.path.join(RAIZ, "texturas"))
            elif tipo == "polyhaven_modelo":
                polyhaven_modelo(it["id"], os.path.join(RAIZ, "props"))
            elif tipo == "ambientcg":
                ambientcg(it["id"], os.path.join(RAIZ, "texturas"))
        except Exception as e:  # una que falla no corta las demás: queda para bajar a mano
            print("FALLA", it["id"], e)


if __name__ == "__main__":
    main()
