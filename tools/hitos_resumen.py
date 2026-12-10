#!/usr/bin/env python3
# proceso/87: cuánto se elige cada hito y cuánto gana quien lo elige.
#   python3 tools/hitos_resumen.py SALIDA_TORNEO.txt          (líneas de tests/torneo.gd con «hitos a,b | c,d»)
#   python3 tools/hitos_resumen.py PARTIDAS.jsonl             (tools/torneo_estilos.gd: también por estilo)
# Gana: el ganador de la partida (en el torneo del hito, también por puntos).
import collections, json, re, sys

sys.path.insert(0, ".")
civ_hitos = {}
for civ in ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]:
    d = json.load(open("data/civs/%s.json" % civ))
    civ_hitos[civ] = [list(p) for p in d["hitos"]]

games = []  # (civ, estilo, [hitos], gano)
f = sys.argv[1]
if f.endswith(".jsonl"):
    for l in open(f):
        g = json.loads(l)
        for pid in range(2):
            games.append((g["civs"][pid], g["estilos"][pid], g.get("hitos", [[], []])[pid], g["ganador"] == pid))
else:
    for l in open(f):
        m = re.match(r"(\w+)\s+vs\s+(\w+)\s+terreno=\S+\s+\S+\s+ganador:\s+\(?(\w+).*hitos (.*) \| (.*)$", l.rstrip("\n"))
        if not m:
            continue
        a, b, w, ha, hb = m.groups()
        games.append((a, "", [x for x in ha.split(",") if x], w == a))
        games.append((b, "", [x for x in hb.split(",") if x], w == b))

pick = collections.Counter()
win = collections.Counter()
reach = collections.Counter()
for civ, est, hs, won in games:
    for h in hs:
        pick[(civ, h)] += 1
        win[(civ, h)] += 1 if won else 0
    for i in range(len(hs)):
        reach[(civ, i)] += 1

print("| Pueblo | Edad | Opción A | elegida | gana | Opción B | elegida | gana |")
print("|---|---|---|---|---|---|---|---|")
low = 0
for civ, pares in civ_hitos.items():
    for i, par in enumerate(pares):
        n = reach[(civ, i)]
        cells = []
        for h in par:
            k = pick[(civ, h)]
            pct = 100 * k // n if n else 0
            if n and pct < 25:
                low += 1
            cells += [h, "%d %% (%d/%d)" % (pct, k, n), ("%d %%" % (100 * win[(civ, h)] // k)) if k else "—"]
        print("| %s | %s | %s |" % (civ, ["II", "III", "IV"][i], " | ".join(cells)))
print("\nOpciones elegidas menos del 25 %%: %d" % low)

if any(e for _, e, _, _ in games):
    print("\n| Estilo | Hitos distintos elegidos | Partidas | Plan de los hitos (economía/guerra/defensa/mapa) |")
    print("|---|---|---|---|")
    estr = {}
    for civ in civ_hitos:
        d = json.load(open("data/civs/%s.json" % civ))
        for par in d["hitos"]:
            for h in par:
                estr[(civ, h)] = d["edificios_nuevos"][h].get("estrategia", "?")
    by = collections.defaultdict(list)
    for civ, est, hs, won in games:
        by[est].append((civ, hs))
    for est in sorted(by):
        seen = set()
        c = collections.Counter()
        for civ, hs in by[est]:
            for h in hs:
                seen.add((civ, h))
                c[estr.get((civ, h), "?")] += 1
        tot = sum(c.values()) or 1
        print("| %s | %d | %d | %s |" % (est, len(seen), len(by[est]), " / ".join("%d %%" % (100 * c[k] // tot) for k in ["economia", "militar", "defensa", "mapa"])))
