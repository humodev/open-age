#!/usr/bin/env python3
"""Proceso 122: un pueblo por tramo de duración y por rival (registro de tools/diversidad.gd).
Uso: python3 proceso/122-rendirse/civ_tiempo.py a.jsonl[.gz] CIV"""
import collections
import gzip
import json
import sys

p, civ = sys.argv[1], sys.argv[2]
op = gzip.open if p.endswith(".gz") else open
R = [json.loads(l) for l in op(p, "rt") if l.strip()]
tr = collections.defaultdict(lambda: [0, 0])
riv = collections.defaultdict(lambda: [0, 0])
lid = [0, 0, 0]
for r in R:
    cs = [r["j"][0]["civ"], r["j"][1]["civ"]]
    if civ not in cs:
        continue
    me = cs.index(civ)
    w = r["fin"]["ganador"] == me
    m = r["fin"]["s"] // 60
    k = "<25" if m < 25 else ("25-35" if m < 35 else ("35-45" if m < 45 else "45+"))
    tr[k][0] += w
    tr[k][1] += 1
    riv[cs[1 - me]][0] += w
    riv[cs[1 - me]][1] += 1
    pz = r["j"][me]["puntaje"]
    po = r["j"][1 - me]["puntaje"]
    if len(pz) > 29:
        lid[2] += 1
        if pz[29] > po[29]:
            lid[0] += 1
            lid[1] += w
print(civ, "por duración:", {k: "%d/%d" % tuple(v) for k, v in sorted(tr.items())})
print(civ, "por rival:", {k: "%d/%d" % tuple(v) for k, v in sorted(riv.items())})
print(civ, "adelante en el puntaje al minuto 30: %d de %d que llegan; de esas gana %d" % (lid[0], lid[2], lid[1]))
