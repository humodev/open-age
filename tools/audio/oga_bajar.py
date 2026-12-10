#!/usr/bin/env python3
"""Baja paquetes de sonido CC0 de OpenGameArt (proceso/93) a /home/humodev/_01_Projects/raices_assets/audio/oga/.

Por cada página: verifica que la licencia del campo «License(s)» sea CC0 (si no, no baja nada),
lee el autor y baja los archivos adjuntos. Escribe oga_fuentes.json (página, autor, licencia,
archivos) al lado, que tools/audio/grabados.py usa para los créditos.
Uso: python3 tools/audio/oga_bajar.py <slug> [<slug> ...]
"""
import json
import os
import re
import sys
import time
import urllib.request

RAIZ = "/home/humodev/_01_Projects/raices_assets/audio/oga"
UA = {"User-Agent": "raices-asset-fetch/1.0 (python-urllib)"}


def get(u):
    return urllib.request.urlopen(urllib.request.Request(u, headers=UA), timeout=120).read()


def main():
    os.makedirs(RAIZ, exist_ok=True)
    idx_p = os.path.join(RAIZ, "oga_fuentes.json")
    idx = json.load(open(idx_p)) if os.path.exists(idx_p) else {}
    for slug in sys.argv[1:]:
        url = "https://opengameart.org/content/" + slug
        html = get(url).decode("utf8", "ignore")
        lic_block = re.search(r'field-name-field-art-licenses(.*?)</div></div></div>', html, re.S)
        lics = re.findall(r'licenses/([a-z0-9-]+)', lic_block.group(1)) if lic_block else []
        lic_txt = re.findall(r'>([^<>]*(?:CC0|CC-BY[^<]*|GPL[^<]*|OGA-BY[^<]*))<', lic_block.group(1)) if lic_block else []
        autor = re.search(r"field-name-author-submitter.*?<a href=\"/users/[^\"]+\">([^<]+)</a>", html, re.S)
        titulo = re.search(r'<h2>([^<]+)</h2>', html) or re.search(r'<title>([^<|]+)', html)
        files = sorted(set(re.findall(r'href="(https://opengameart.org/sites/default/files/[^"]+)"', html)))
        files = [f for f in files if not re.search(r'\.(png|jpe?g|gif)$', f, re.I)]
        # Con varias licencias, OpenGameArt deja elegir cualquiera: alcanza con que una sea CC0.
        es_cc0 = any("cc0" in l.lower() for l in lics + lic_txt)
        print(slug, "| licencias:", lics or lic_txt, "| autor:", autor.group(1) if autor else "?", "| archivos:", len(files))
        if not es_cc0:
            print("  sin CC0: no se baja")
            continue
        d = os.path.join(RAIZ, slug)
        os.makedirs(d, exist_ok=True)
        for f in files:
            dest = os.path.join(d, urllib.request.unquote(os.path.basename(f)))
            if not os.path.exists(dest):
                open(dest, "wb").write(get(f))
        idx[slug] = {"url": url, "autor": autor.group(1) if autor else "?", "licencia": "CC0-1.0",
                     "titulo": titulo.group(1).strip() if titulo else slug, "archivos": [os.path.basename(f) for f in files]}
        time.sleep(1.0)
    json.dump(idx, open(idx_p, "w"), ensure_ascii=False, indent=1)


if __name__ == "__main__":
    main()
