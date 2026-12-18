#!/usr/bin/env python3
"""Proceso 117: tabla de cruces (gana fila contra columna) de un registro de torneo, con --civ= para una fila.
  python3 proceso/117-ruido-y-ritmo/cruces.py REG.jsonl[.gz] [--civ=guaranies]
"""
import collections, gzip, json, sys

args = [a for a in sys.argv[1:] if not a.startswith("--")]
opt = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
op = gzip.open if args[0].endswith(".gz") else open
G = [json.loads(l) for l in op(args[0], "rt") if l.strip().startswith("{")]
W = collections.defaultdict(lambda: [0, 0])
X = collections.defaultdict(list)
for g in G:
    for p in range(2):
        a, b = g["j"][p]["civ"], g["j"][1 - p]["civ"]
        W[(a, b)][1] += 1
        W[(a, b)][0] += 1 if g["fin"]["ganador"] == p else 0
        j = g["j"][p]
        X[(a, b)].append((j["aldeanos"][9] if len(j["aldeanos"]) > 9 else 0, sum(j["ejercito"][9].values()) if len(j["ejercito"]) > 9 else 0, j["aldeanos_que_mato"], g["j"][1 - p]["aldeanos_que_mato"]))
civs = sorted({k[0] for k in W})
rows = [opt["civ"]] if opt.get("civ") else civs
print("%-13s" % "" + "".join("%-14s" % c[:12] for c in civs))
for a in rows:
    print("%-13s" % a + "".join(("%2d/%-2d        " % tuple(W[(a, b)]) if W[(a, b)][1] else "  —           ") for b in civs))
if opt.get("civ"):
    a = opt["civ"]
    for b in civs:
        xs = X[(a, b)]
        if xs:
            n = len(xs)
            print("  vs %-12s ald10 %.0f · ej10 %.0f · mata %.1f · le matan %.1f" % (b, sum(x[0] for x in xs) / n, sum(x[1] for x in xs) / n, sum(x[2] for x in xs) / n, sum(x[3] for x in xs) / n))
