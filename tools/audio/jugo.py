#!/usr/bin/env python3
"""Sonidos de respuesta y «jugo» (proceso/113-respuesta-y-jugo).

Foley corto y SIN palabras, de las bajadas CC0 de OpenGameArt que ya están fuera de git
(/home/humodev/_01_Projects/raices_assets/audio/oga/, licencia verificada por oga_bajar.py en cada
página): tela y cuero, el aire de un arma, herramientas, una tabla que se golpea, una puerta, cuentas
que suenan, golpes sordos contra la tierra y un arma que cae. Salen en assets/audio/jugo/:

- orden_<acción>_N: la capa de foley de cada orden (mover, atacar, juntar, construir, refugio), debajo
  del instrumento del pueblo (data/audio.json → momentos.orden), que sigue diciendo de quién es;
- aparece_N: una unidad que sale del edificio (con su nubecita de polvo);
- entrega_N: el aldeano que descarga en el depósito (muy bajo, con espera entre dos);
- caida_N y arma_<material>_N: la muerte sin gritos: el cuerpo que cae y el arma que se suelta.

Misma mezcla que tools/audio/grabados.py (sonoridad por categoría con el ebur128 de ffmpeg, pico bajo
−1 dBFS). Medidas en tools/audio/medidas_jugo.json. Semillas fijas: sale igual cada vez.
"""
import json
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import grabados as g  # noqa: E402

g.SAL = os.path.join(g.REPO, "assets", "audio", "jugo")
# Sonoridad meta (LUFS). La orden y la entrega son de la interfaz: quedan bajo el instrumento del
# pueblo (los sintetizados de la orden miden −20 a −22, tools/audio/medidas.json). La caída, cerca de
# los golpes (−20,5), para que se oiga la baja sin tapar la pelea.
g.META.update({"orden": -24.0, "aparece": -24.0, "entrega": -27.0, "caida": -21.0, "arma": -23.0})

RPG = "oga/rpg-sound-pack/x/RPG Sound Pack/"
TALLER = "oga/68-workshop-sounds/x/workshop/workshop - "
CC0 = "oga/100-cc0-sfx/x/"
MW = "oga/100-cc0-metal-and-wood-sfx/x/"


def corto(rel, largo=0.45, ent=0.002, sal=0.06):
    x = g.recortar(g.cargar(rel))
    return g.fundir(x[:int(largo * g.SR)], ent, sal)


def mezcla(*partes):
    """[(señal, t_s, ganancia)] en un lienzo del largo justo."""
    largo = max(t + len(s) / g.SR for s, t, _ in partes) + 0.02
    return g.capas(largo, list(partes))


def main():
    med = []
    # --- órdenes: tela y cuero (mover), el aire del arma (atacar), herramienta (juntar), tabla
    # golpeada (construir y reparar), puerta de madera (refugio y subir) ---
    for i, f in enumerate(["inventory/cloth.wav", "inventory/cloth-heavy.wav", "inventory/armor-light.wav"]):
        med.append(g.guardar("orden_mover_%d" % (i + 1), corto(RPG + f, 0.4), "orden"))
    swings = ["battle/swing.wav", "battle/swing2.wav", "battle/swing3.wav"]
    for i, f in enumerate(swings):
        tela = g.tono(corto(RPG + "inventory/cloth-heavy.wav", 0.3), 1.1)
        med.append(g.guardar("orden_atacar_%d" % (i + 1), mezcla((tela, 0.0, 0.5), (corto(RPG + f, 0.3), 0.04, 1.0)), "orden"))
    for i, f in enumerate([RPG + "inventory/wood-small.wav", MW + "tools_02.ogg"]):
        med.append(g.guardar("orden_juntar_%d" % (i + 1), corto(f, 0.4), "orden"))
    for i, f in enumerate(["wood_hammer_01.ogg", "wood_hammer_02.ogg"]):
        med.append(g.guardar("orden_construir_%d" % (i + 1), corto(MW + f, 0.35), "orden"))
    for i, f in enumerate([CC0 + "door_close_03.ogg", MW + "wood_close_01.ogg"]):
        med.append(g.guardar("orden_refugio_%d" % (i + 1), corto(f, 0.45), "orden"))
    # --- una unidad que sale: tela pesada y un paso sordo ---
    paso = g.paso_bajo(corto(CC0 + "hit_01.ogg", 0.25), 700.0)
    med.append(g.guardar("aparece_1", mezcla((g.tono(corto(RPG + "inventory/cloth-heavy.wav", 0.4), 0.92), 0.0, 1.0), (paso, 0.08, 0.6)), "aparece"))
    med.append(g.guardar("aparece_2", mezcla((corto(RPG + "inventory/armor-light.wav", 0.4), 0.0, 0.9), (paso, 0.05, 0.6)), "aparece"))
    # --- la entrega en el depósito: cuentas y una tablita, cortas ---
    med.append(g.guardar("entrega_1", corto(RPG + "inventory/beads.wav", 0.3), "entrega"))
    med.append(g.guardar("entrega_2", g.tono(corto(RPG + "inventory/wood-small.wav", 0.25), 1.15), "entrega"))
    # --- la muerte sin gritos: el cuerpo que cae en la tierra (sordo) y el arma que se suelta ---
    for i, (f, fc) in enumerate([(TALLER + "thuds.wav", 900.0), (CC0 + "slam_04.ogg", 650.0), (CC0 + "hit_02.ogg", 550.0)]):
        x = g.golpe_fuerte(g.cargar(f), 0.01, 0.4)
        med.append(g.guardar("caida_%d" % (i + 1), g.fundir(g.tono(g.paso_bajo(x, fc), 0.85), 0.002, 0.12), "caida"))
    for i, f in enumerate([TALLER + "wood clatter.wav", TALLER + "wood clap.wav"]):
        med.append(g.guardar("arma_madera_%d" % (i + 1), corto(f, 0.6), "arma"))
    for i, f in enumerate([TALLER + "metal drop 2.wav", TALLER + "metal drop.wav"]):
        med.append(g.guardar("arma_metal_%d" % (i + 1), corto(f, 0.7), "arma"))
    json.dump(med, open(os.path.join(g.REPO, "tools", "audio", "medidas_jugo.json"), "w"), ensure_ascii=False, indent=1)
    print("total", sum(m["bytes"] for m in med) // 1024, "KB en", len(med), "archivos")


if __name__ == "__main__":
    main()
