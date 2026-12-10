#!/usr/bin/env python3
"""--- mapas con pregunta --- (proceso/92) Torneo de estilos por mapa: % de victorias de cada estilo
en cada mapa, el que más gana, y cómo terminan. Uso: torneo_mapas_resumen.py estilos-*.jsonl"""
import collections, json, sys

per = collections.OrderedDict()
for path in sys.argv[1:]:
    for l in open(path):
        if not l.strip().startswith("{"):
            continue
        g = json.loads(l)
        per.setdefault(g.get("terreno", "?"), []).append(g)

styles = sorted({s for gs in per.values() for g in gs for s in g["estilos"]})
print("| Mapa | partidas | " + " | ".join(styles) + " | gana más | sitios / conquista / puntaje | min mediano |")
print("|---" * (len(styles) + 5) + "|")
best = {}
for m, gs in per.items():
    w = collections.Counter(); n = collections.Counter(); how = collections.Counter()
    for g in gs:
        for i, s in enumerate(g["estilos"]):
            n[s] += 1
            if g["ganador"] == i:
                w[s] += 1
        how[g["como"]] += 1
    pct = {s: (100 * w[s] // n[s]) if n[s] else -1 for s in styles}
    top = max(styles, key=lambda s: pct[s])
    best[m] = top
    mins = sorted(g["min"] for g in gs)
    print("| %s | %d | %s | **%s** | %d / %d / %d | %d |" % (
        m, len(gs), " | ".join(("%d %%" % pct[s]) if pct[s] >= 0 else "·" for s in styles), top,
        how["sitios"], how["conquista"], how["puntaje"], mins[len(mins) // 2] if mins else -1))
print()
print("Estilos distintos arriba: %d de %d mapas (%s)" % (len(set(best.values())), len(best), ", ".join("%s → %s" % kv for kv in best.items())))
