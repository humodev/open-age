#!/usr/bin/env python3
"""Baja grabaciones de Wikimedia Commons (proceso/93) con su licencia y autor verificados.

Una sola consulta a la API por los metadatos (licencia corta, autor, url del archivo) y la bajada
directa. Solo acepta CC0, dominio público y CC BY (no CC BY-SA: el «compartir igual» no sirve para
el juego). Deja commons_fuentes.json al lado para los créditos.
"""
import html
import json
import os
import re
import time
import urllib.parse
import urllib.error
import urllib.request

RAIZ = "/home/humodev/_01_Projects/raices_assets/audio/commons"
UA = {"User-Agent": "raices-asset-fetch/1.0 (python-urllib)"}
ARCHIVOS = [
    "Elephant voice - trumpeting.ogg",
    "Wiehern.ogg",
    "Six Horses Galloping By.ogg",
    "Night Chorus of Frogs and Toads in Niger Delta.ogg",
]
ACEPTADAS = ("CC0", "Public domain", "CC BY 4.0", "CC BY 3.0")


def limpio(s):
    return html.unescape(re.sub(r"<[^>]+>", "", s or "")).strip()


def main():
    os.makedirs(RAIZ, exist_ok=True)
    q = urllib.parse.urlencode({"action": "query", "format": "json", "titles": "|".join("File:" + a for a in ARCHIVOS),
                                "prop": "imageinfo", "iiprop": "url|extmetadata",
                                "iiextmetadatafilter": "LicenseShortName|Artist|Credit|LicenseUrl"})
    r = json.load(urllib.request.urlopen(urllib.request.Request("https://commons.wikimedia.org/w/api.php?" + q, headers=UA), timeout=60))
    out = {}
    for p in r["query"]["pages"].values():
        ii = p["imageinfo"][0]
        md = ii.get("extmetadata", {})
        lic = md.get("LicenseShortName", {}).get("value", "")
        nombre = p["title"][5:]
        if lic not in ACEPTADAS:
            print("NO", nombre, lic)
            continue
        dest = os.path.join(RAIZ, nombre)
        for intento in range(5):
            if os.path.exists(dest):
                break
            try:
                open(dest, "wb").write(urllib.request.urlopen(urllib.request.Request(ii["url"], headers=UA), timeout=120).read())
            except urllib.error.HTTPError as e:
                if e.code != 429:
                    raise
                print("  429: espero", 30 * (intento + 1), "s")
                time.sleep(30 * (intento + 1))
        time.sleep(5)
        out[nombre] = {"url": ii["descriptionurl"], "archivo": ii["url"], "licencia": lic,
                       "licencia_url": md.get("LicenseUrl", {}).get("value", ""),
                       "autor": limpio(md.get("Artist", {}).get("value", ""))[:200]}
        print(nombre, "|", lic, "|", out[nombre]["autor"][:80])
    json.dump(out, open(os.path.join(RAIZ, "commons_fuentes.json"), "w"), ensure_ascii=False, indent=1)


if __name__ == "__main__":
    main()
