#!/usr/bin/env python3
"""Proceso 127: el perfil de un pueblo en un registro de torneo (tools/diversidad.gd), para buscar la causa.

  python3 proceso/127-produccion-comun/perfil.py REGISTRO.jsonl[.gz] [CIV]

Por pueblo (o solo CIV): % de victorias por tramo de duración y por rival, y al minuto 10, 15, 20, 25 y 30 la
mediana de aldeanos, ingreso por minuto, poder del ejército y su cociente contra el rival (>1: adelante),
la edad III y IV, y qué mezcla de tropa usa. Solo lee.
"""
import collections
import gzip
import json
import statistics as st
import sys

p = sys.argv[1]
solo = sys.argv[2] if len(sys.argv) > 2 else ""
op = gzip.open if p.endswith(".gz") else open
R = [json.loads(l) for l in op(p, "rt") if l.strip().startswith("{")]
civs = sorted({j["civ"] for r in R for j in r["j"]})


def med(xs):
    return st.median(xs) if xs else float("nan")


def mm(s):
    return "—" if s != s else "%d:%02d" % (int(s) // 60, int(s) % 60)


for civ in civs:
    if solo and civ != solo:
        continue
    tr = collections.defaultdict(lambda: [0, 0])
    riv = collections.defaultdict(lambda: [0, 0])
    at = {m: collections.defaultdict(list) for m in (10, 15, 20, 25, 30)}
    e3, e4 = [], []
    mez = collections.Counter()
    gw = [0, 0]
    for r in R:
        cs = [j["civ"] for j in r["j"]]
        if civ not in cs:
            continue
        me = cs.index(civ)
        yo, el = r["j"][me], r["j"][1 - me]
        w = r["fin"]["ganador"] == me
        gw[0] += w
        gw[1] += 1
        m = r["fin"]["s"] // 60
        k = "<25" if m < 25 else ("25-35" if m < 35 else ("35-45" if m < 45 else "45+"))
        tr[k][0] += w
        tr[k][1] += 1
        riv[cs[1 - me]][0] += w
        riv[cs[1 - me]][1] += 1
        es = yo.get("edades_s", [])
        if len(es) > 1 and es[1] > 0:
            e3.append(es[1])
        if len(es) > 2 and es[2] > 0:
            e4.append(es[2])
        mez[yo.get("plan", {}).get("mezcla", "?")] += 1
        for mi in at:
            i = mi - 1
            if len(yo.get("aldeanos", [])) > i and len(el.get("aldeanos", [])) > i:
                at[mi]["ald"].append(yo["aldeanos"][i])
                at[mi]["ing"].append(yo["ingreso_min"][i])
                pe, po = yo["poder_ejercito"][i], el["poder_ejercito"][i]
                at[mi]["ej"].append(pe)
                at[mi]["ej_r"].append((pe + 50) / (po + 50))
                at[mi]["pod_r"].append((yo["poder"][i] + 50) / (el["poder"][i] + 50))
                at[mi]["ing_r"].append((yo["ingreso_min"][i] + 50) / (el["ingreso_min"][i] + 50))
                at[mi]["n"].append(1)
    print("== %s  %d/%d = %d %%" % (civ, gw[0], gw[1], round(100 * gw[0] / max(1, gw[1]))))
    print("   por duración:", {k: "%d/%d" % tuple(v) for k, v in sorted(tr.items())})
    print("   por rival:   ", {k: "%d/%d" % tuple(v) for k, v in sorted(riv.items())})
    print("   III %s · IV %s · mezcla %s" % (mm(med(e3)), mm(med(e4)), dict(mez.most_common(4))))
    for mi, d in at.items():
        if not d["n"]:
            continue
        print("   min %2d (%3d): ald %4.0f · ingreso %5.0f (%.2f) · ejército %5.0f (%.2f) · poder %.2f" % (
            mi, len(d["n"]), med(d["ald"]), med(d["ing"]), med(d["ing_r"]), med(d["ej"]), med(d["ej_r"]), med(d["pod_r"])))
