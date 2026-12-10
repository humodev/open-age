#!/usr/bin/env python3
"""Arma data/fuentes_assets.json → fuentes con las texturas y los modelos de proceso/93.

Una sola lista de verdad: qué se baja, de dónde, con qué licencia y qué archivo del juego sale.
El audio lo agrega tools/audio/grabados.py (misma lista, entradas de tipo "audio").
"""
import json
import os
import urllib.request


def autor_ph(aid, defecto):
    """El autor real, de la API de Poly Haven (info/<id> → authors)."""
    import time
    for intento in range(4):
        try:
            req = urllib.request.Request("https://api.polyhaven.com/info/" + aid, headers={"User-Agent": "raices-asset-fetch/1.0"})
            with urllib.request.urlopen(req, timeout=30) as r:
                return ", ".join(json.load(r).get("authors", {}).keys()) or defecto
        except Exception as e:
            print("autor: reintento", aid, e)
            time.sleep(3 + 3 * intento)
    return defecto + " [verificar]"

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PH = "https://polyhaven.com/a/"
ACG = "https://ambientcg.com/view?id="

# clase del material -> (sitio, id, autor)
TEXTURAS = {
    "piedra_ajustada": ("polyhaven", "japanese_stone_wall", "Rico Cilliers"),
    "piedra_tosca": ("polyhaven", "stone_wall", "Rob Tuytel"),
    "adobe": ("polyhaven", "clay_block_wall", "Rob Tuytel"),
    "barro": ("polyhaven", "clay_plaster", "Rob Tuytel"),
    "revoque": ("polyhaven", "white_plaster_rough_01", "Rob Tuytel"),
    "paja": ("polyhaven", "reed_roof_04", "Rob Tuytel"),
    "palma": ("polyhaven", "thatch_roof_angled", "Rob Tuytel"),
    "madera": ("polyhaven", "rough_wood", "Rob Tuytel"),
    "troncos": ("polyhaven", "wood_trunk_wall", "Rob Tuytel"),
    "cana": ("polyhaven", "bamboo_wall", "Rob Tuytel"),
    "bambu": ("polyhaven", "bamboo_wall_02", "Rob Tuytel"),
    "teja": ("polyhaven", "clay_roof_tiles_02", "Rob Tuytel"),
    "tela": ("ambientcg", "Fabric030", "Lennart Demes (ambientCG)"),
}

# utilería -> (id de Poly Haven, autor)
MODELOS = {
    "cesto": ("wicker_basket_02", "Rico Cilliers"),
    "canasto": ("wicker_basket_01", "Rico Cilliers"),
    "vasija": ("planter_pot_clay", "Rico Cilliers"),
    "cuenco": ("wooden_bowl_01", "Rico Cilliers"),
    "batea": ("carved_wooden_plate", "Rico Cilliers"),
    "tronco": ("dead_tree_trunk_02", "Rico Cilliers"),
    "toconcillo": ("tree_stump_01", "Rico Cilliers"),
    "ramas": ("dry_branches_medium_01", "Rico Cilliers"),
    "astillas": ("bark_debris_01", "Rico Cilliers"),
    "fogon": ("stone_fire_pit", "Rico Cilliers"),
    "batata": ("sweet_potato", "Rico Cilliers"),
    "bananas": ("bananas", "Rico Cilliers"),
    "losa": ("rock_07", "Rico Cilliers"),
}


def main():
    path = os.path.join(REPO, "data", "fuentes_assets.json")
    d = json.load(open(path))
    otras = [f for f in d["fuentes"] if f.get("tipo") not in ("textura", "modelo")]
    out = []
    for clase, (sitio, aid, autor) in TEXTURAS.items():
        out.append({
            "tipo": "textura", "id": aid, "sitio": "Poly Haven" if sitio == "polyhaven" else "ambientCG",
            "autor": autor_ph(aid, autor) if sitio == "polyhaven" else autor, "licencia": "CC0-1.0", "url": (PH if sitio == "polyhaven" else ACG) + aid,
            "usa": ["assets/generados/materiales/%s.jpg" % clase], "clase": clase,
            "bajar": "polyhaven_textura" if sitio == "polyhaven" else "ambientcg",
        })
    for nombre, (aid, autor) in MODELOS.items():
        out.append({
            "tipo": "modelo", "id": aid, "sitio": "Poly Haven", "autor": autor_ph(aid, autor), "licencia": "CC0-1.0",
            "url": PH + aid, "usa": ["assets/generados/utileria/utileria.json#%s" % nombre,
                                     "assets/generados/utileria/atlas.jpg"],
            "utileria": nombre, "bajar": "polyhaven_modelo",
        })
    d["fuentes"] = out + otras
    with open(path, "w") as f:
        json.dump(d, f, ensure_ascii=False, indent=1)
        f.write("\n")
    print(len(out), "texturas y modelos")


if __name__ == "__main__":
    main()
