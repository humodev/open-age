#!/usr/bin/env python3
"""Agrega a data/fuentes_assets.json las fuentes de los sonidos grabados (proceso/93).

Lee el índice de OpenGameArt que deja oga_bajar.py (licencia y autor verificados en la página) y
las dos grabaciones de Wikimedia Commons (licencia leída de la API al bajarlas), y anota qué
archivos de assets/audio/grabado/ salen de cada una.
"""
import json
import os

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OGA = "/home/humodev/_01_Projects/raices_assets/audio/oga/oga_fuentes.json"
G = "assets/audio/grabado/"

USA = {
    "20-sword-sound-effects-attacks-and-clashes": ["golpe_metal_1..4", "pelea_bucle"],
    "medieval-sound-effects-weapon-impacts": ["golpe_madera_1..3", "pelea_bucle"],
    "3-melee-sounds": ["golpe_cuerpo_1"],
    "100-cc0-sfx": ["golpe_cuerpo_2", "golpe_cuerpo_3"],
    "100-cc0-metal-and-wood-sfx": ["derrumbe_1", "derrumbe_2", "trabajo_martillo_bucle"],
    "swishes-sound-pack": ["tiro_flecha_1..3"],
    "male-gruntyelling-sounds": ["esfuerzo_1..6", "carga_1", "carga_2", "pelea_bucle"],
    "35-wooden-crackshitsdestructions": ["derrumbe_1", "derrumbe_2"],
    "fire-crackling": ["derrumbe_1", "derrumbe_2"],
    "horse-trotting": ["galope_bucle"],
    "tree-chop-fall-thud": ["trabajo_hacha_bucle"],
    "saw-or-wood-impact": ["trabajo_martillo_bucle"],
    "shovel-sound": ["trabajo_azada_bucle"],
    "breaking-rock": ["trabajo_pico_bucle"],
    "ambient-bird-sounds": ["ambiente_monte_loop"],
    "crickets-ambient-noise-loopable": ["ambiente_sabana_loop"],
}
# --- proceso/113 --- foley de las órdenes, la unidad que sale, la entrega y la muerte sin gritos
# (tools/audio/jugo.py → assets/audio/jugo/).
J = "assets/audio/jugo/"
USA_JUGO = {
    "rpg-sound-pack": ["orden_mover_1..3", "orden_atacar_1..3", "orden_juntar_1", "aparece_1", "aparece_2", "entrega_1", "entrega_2"],
    "100-cc0-metal-and-wood-sfx": ["orden_juntar_2", "orden_construir_1", "orden_construir_2", "orden_refugio_2"],
    "100-cc0-sfx": ["orden_refugio_1", "aparece_1", "aparece_2", "caida_2", "caida_3"],
    "68-workshop-sounds": ["caida_1", "arma_madera_1", "arma_madera_2", "arma_metal_1", "arma_metal_2"],
}
COMMONS = [
    {"id": "Elephant voice - trumpeting.ogg", "autor": "தகவலுழவன் (Wikimedia Commons)", "licencia": "CC0-1.0",
     "url": "https://commons.wikimedia.org/wiki/File:Elephant_voice_-_trumpeting.ogg", "usa": ["barrito_1", "barrito_2"]},
    {"id": "Night Chorus of Frogs and Toads in Niger Delta.ogg", "autor": "ElemePodcast (Wikimedia Commons)", "licencia": "CC-BY-4.0",
     "url": "https://commons.wikimedia.org/wiki/File:Night_Chorus_of_Frogs_and_Toads_in_Niger_Delta.ogg", "usa": ["ambiente_ranas_loop"],
     "atribucion": "«Night Chorus of Frogs and Toads in Niger Delta», ElemePodcast, Wikimedia Commons, CC BY 4.0. Recortada, en bucle y normalizada."},
]


def main():
    p = os.path.join(REPO, "data", "fuentes_assets.json")
    d = json.load(open(p))
    d["fuentes"] = [f for f in d["fuentes"] if f.get("tipo") != "audio"]
    oga = json.load(open(OGA))
    for slug, usa in USA.items():
        o = oga[slug]
        nota = "doble licencia en OpenGameArt (CC0 u OGA-BY 3.0): se usa la CC0" if slug == "male-gruntyelling-sounds" else ""
        e = {"tipo": "audio", "id": slug, "sitio": "OpenGameArt", "autor": o["autor"], "licencia": "CC0-1.0",
             "url": o["url"], "usa": [G + u + ".ogg" for u in usa], "bajar": None}
        if nota:
            e["nota"] = nota
        d["fuentes"].append(e)
    for slug, usa in USA_JUGO.items():
        o = oga[slug]
        prev = next((f for f in d["fuentes"] if f.get("tipo") == "audio" and f["id"] == slug), None)
        rutas = [J + u + ".ogg" for u in usa]
        if prev is not None:
            prev["usa"] += rutas
        else:
            d["fuentes"].append({"tipo": "audio", "id": slug, "sitio": "OpenGameArt", "autor": o["autor"], "licencia": "CC0-1.0",
                                 "url": o["url"], "usa": rutas, "bajar": None})
    for c in COMMONS:
        e = {"tipo": "audio", "id": c["id"], "sitio": "Wikimedia Commons", "autor": c["autor"], "licencia": c["licencia"],
             "url": c["url"], "usa": [G + u + ".ogg" for u in c["usa"]], "bajar": None}
        if "atribucion" in c:
            e["atribucion"] = c["atribucion"]
        d["fuentes"].append(e)
    d["licencias"]["CC-BY-4.0"] = "https://creativecommons.org/licenses/by/4.0/"
    d["licencias"]["OpenGameArt"] = "https://opengameart.org (licencia de cada página, verificada al bajar)"
    with open(p, "w") as f:
        json.dump(d, f, ensure_ascii=False, indent=1)
        f.write("\n")
    print(len(d["fuentes"]), "fuentes")


if __name__ == "__main__":
    main()
