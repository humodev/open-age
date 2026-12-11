#!/usr/bin/env python3
"""Proceso 117: compara registros de torneo (`--registro`, tools/diversidad.gd), antes y después.

  python3 proceso/117-ruido-y-ritmo/comparar.py ANTES.jsonl[.gz] [DESPUES.jsonl[.gz]] [--civ=guaranies]

Por pueblo (y por mapa), por estilo, hitos elegidos (Kraal real, Wat Mahathat), el ritmo (edad II, primera
escaramuza), aldeanos y ejército al minuto 5 y 8, y los predictores de tools/diversidad.py (de más
ejército, de más edad, remontadas). Gana el de `fin.ganador` (al reloj, el de más puntaje). Solo lee.
"""
import collections
import gzip
import os
import statistics
import sys

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "tools"))
import diversidad as dv  # noqa: E402


def load(p):
    import json
    op = gzip.open if p.endswith(".gz") else open
    return [json.loads(l) for l in op(p, "rt") if l.strip().startswith("{")]


def pc(a, b):
    return "%3d %% (%d/%d)" % (round(100 * a / b), a, b) if b else "—"


def mm(s):
    return "—" if s is None else "%d:%02d" % (s // 60, s % 60)


def med(xs):
    return statistics.median(xs) if xs else None


def army_n(e):
    return sum(e.values()) if isinstance(e, dict) else int(e or 0)


def summary(games, only=""):
    out = collections.OrderedDict()
    civ = collections.defaultdict(lambda: [0, 0])
    civ_map = collections.defaultdict(lambda: [0, 0])
    est = collections.defaultdict(lambda: [0, 0])
    hito = collections.defaultdict(lambda: [0, 0])
    age2 = collections.defaultdict(list)
    v5, v8, a5, a8 = (collections.defaultdict(list) for _ in range(4))
    for g in games:
        w = g["fin"]["ganador"]
        for p in range(2):
            j = g["j"][p]
            c = j["civ"]
            won = 1 if w == p else 0
            civ[c][0] += won; civ[c][1] += 1
            civ_map[(c, g.get("terreno", ""))][0] += won; civ_map[(c, g.get("terreno", ""))][1] += 1
            est[j["estilo"]][0] += won; est[j["estilo"]][1] += 1
            for h in j["hitos"]:
                hito[(c, h)][0] += won; hito[(c, h)][1] += 1
            if j["edades_s"][0] >= 0:
                age2[c].append(j["edades_s"][0]); age2["*"].append(j["edades_s"][0])
            for m, dv_, da in ((5, v5, a5), (8, v8, a8)):
                if len(j["aldeanos"]) >= m:
                    dv_[c].append(j["aldeanos"][m - 1]); dv_["*"].append(j["aldeanos"][m - 1])
                if len(j["ejercito"]) >= m:
                    da[c].append(army_n(j["ejercito"][m - 1])); da["*"].append(army_n(j["ejercito"][m - 1]))
    M = dv.metrics(games, {})
    out["partidas"] = len(games)
    out["civ"] = civ; out["civ_map"] = civ_map; out["est"] = est; out["hito"] = hito
    out["age2"] = age2; out["v5"] = v5; out["v8"] = v8; out["a5"] = a5; out["a8"] = a8
    out["M"] = M
    return out


def row_civ(S, c):
    w, n = S["civ"].get(c, [0, 0])
    maps = " · ".join("%s %s" % (t[:5], ("%d" % round(100 * S["civ_map"][(c, t)][0] / S["civ_map"][(c, t)][1])) if S["civ_map"][(c, t)][1] else "—")
                      for t in sorted({k[1] for k in S["civ_map"]}))
    return "%s  [%s]  II %s  ald5/8 %s/%s  ej5/8 %s/%s" % (
        pc(w, n), maps, mm(med(S["age2"][c])), med(S["v5"][c]), med(S["v8"][c]), med(S["a5"][c]), med(S["a8"][c]))


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    opt = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
    sets = []
    for a in args:
        g = load(a)
        if opt.get("civ"):
            g = [x for x in g if opt["civ"] in x["civs"]]
        sets.append((os.path.basename(a), summary(g)))
    civs = sorted({c for _, S in sets for c in S["civ"]})
    for name, S in sets:
        M = S["M"]
        print("=== %s · %d partidas" % (name, S["partidas"]))
        for c in civs:
            print("  %-13s %s" % (c, row_civ(S, c)))
        for e in sorted(S["est"]):
            print("  estilo %-11s %s" % (e, pc(*S["est"][e])))
        for k in (("ayutthaya", "kraal_real"), ("ayutthaya", "wat")):
            print("  hito %-23s %s" % ("/".join(k), pc(*S["hito"].get(k, [0, 0]))))
        pr = M["predictores"]
        print("  más ejército %s · más edad %s · remontadas %s" % (pc(*pr["mas_ejercito_max"]), pc(*pr["mas_edad_al_final"]), pc(*M["remontadas"])))
        r = {x["que"]: x for x in M["ritmo"]}
        print("  II %s (%s–%s) · III %s · IV %s · 1.ª escaramuza %s · 1.ª grande %s · decide %s" % (
            mm(r["Edad II"]["mediana"]), mm(r["Edad II"]["q1"]), mm(r["Edad II"]["q3"]), mm(r["Edad III"]["mediana"]),
            mm(r["Edad IV"]["mediana"]), mm(r["Primera escaramuza"]["mediana"]), mm(r["Primera pelea grande"]["mediana"]),
            mm(r["Pelea que decide"]["mediana"])))
        print("  ald5/8 %s/%s · ej5/8 %s/%s · finales %s · IDE plan %s" % (
            med(S["v5"]["*"]), med(S["v8"]["*"]), med(S["a5"]["*"]), med(S["a8"]["*"]), M["finales"], M["ide"]["plan"]["valor"]))


if __name__ == "__main__":
    main()
