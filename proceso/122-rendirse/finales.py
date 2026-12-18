#!/usr/bin/env python3
"""Proceso 122: cómo terminan las partidas de un registro (tools/diversidad.gd), cuánto duran y quién se rinde.
Uso: python3 proceso/122-rendirse/finales.py a.jsonl[.gz] [b.jsonl ...]"""
import collections
import gzip
import json
import statistics as st
import sys


def load(p):
    op = gzip.open if p.endswith(".gz") else open
    return [json.loads(l) for l in op(p, "rt") if l.strip()]


def mm(s):
    s = int(s)
    return "%d:%02d" % (s // 60, s % 60)


def kind(r):
    c = r["fin"]["como"]
    if c in ("reloj", "puntaje", "tiempo", ""):
        return "reloj"
    return c


def pct(a, b):
    return "%d/%d = %d %%" % (a, b, round(100 * a / b)) if b else "-"


def main():
    for p in sys.argv[1:]:
        R = load(p)
        n = len(R)
        c = collections.Counter(kind(r) for r in R)
        d = sorted(r["fin"]["s"] for r in R)
        print("=== %s: %d partidas" % (p, n))
        print("Finales: " + " · ".join("%s %d (%d %%)" % (k, v, round(100 * v / n)) for k, v in c.most_common()))
        print("Duración: mediana %s (Q1 %s, Q3 %s), máx %s" % (mm(st.median(d)), mm(d[n // 4]), mm(d[3 * n // 4]), mm(d[-1])))
        for k in c:
            xs = sorted(r["fin"]["s"] for r in R if kind(r) == k)
            print("  %-10s mediana %s (Q1 %s, Q3 %s)" % (k, mm(st.median(xs)), mm(xs[len(xs) // 4]), mm(xs[3 * len(xs) // 4])))
        print("  terminan antes del " + " · ".join("%d: %d %%" % (lim, round(100 * sum(x < lim * 60 for x in d) / n)) for lim in (20, 30, 40, 45, 60)))
        rs = [r for r in R if r["fin"]["como"] == "rendicion" and r["fin"]["ganador"] in (0, 1)]
        if rs:
            def back(r, key):
                w = r["fin"]["ganador"]
                return r["fin"][key][1 - w] < r["fin"][key][w]
            print("Se rinde el que va atrás en el puntaje: %s; con menos edad: %s"
                  % (pct(sum(back(r, "puntaje") for r in rs), len(rs)), pct(sum(back(r, "edades") for r in rs), len(rs))))
            pod = [r for r in rs if "poder" in r["fin"]]
            if pod:
                print("Poder del que se rinde sobre el del ganador (mediana): %d %%" % st.median(
                    100 * r["fin"]["poder"][1 - r["fin"]["ganador"]] // max(1, r["fin"]["poder"][r["fin"]["ganador"]]) for r in pod))
        # «Más poder gana»: el de más poder al final (si el registro lo trae)
        pw = [r for r in R if "poder" in r["fin"] and r["fin"]["ganador"] in (0, 1) and r["fin"]["poder"][0] != r["fin"]["poder"][1]]
        if pw:
            ok = sum(1 for r in pw if (r["fin"]["poder"][0] > r["fin"]["poder"][1]) == (r["fin"]["ganador"] == 0))
            print("Gana el de más poder al final: %s" % pct(ok, len(pw)))
        row = []
        for m in (10, 15, 20):
            ok = n2 = 0
            for r in R:
                if r["fin"]["ganador"] not in (0, 1) or len(r["j"][0].get("poder", [])) <= m:
                    continue
                a, b = r["j"][0]["poder"][m], r["j"][1]["poder"][m]
                if a != b:
                    n2 += 1
                    ok += (a > b) == (r["fin"]["ganador"] == 0)
            if n2:
                row.append("al %d: %s" % (m, pct(ok, n2)))
        if row:
            print("Gana el de más poder " + " · ".join(row))
        row = []
        for m in (10, 15, 20):
            ok = n2 = 0
            for r in R:
                if r["fin"]["ganador"] not in (0, 1) or len(r["j"][0]["ejercito"]) <= m or len(r["j"][1]["ejercito"]) <= m:
                    continue
                a, b = sum(r["j"][0]["ejercito"][m].values()), sum(r["j"][1]["ejercito"][m].values())
                if a != b:
                    n2 += 1
                    ok += (a > b) == (r["fin"]["ganador"] == 0)
            if n2:
                row.append("al %d: %s" % (m, pct(ok, n2)))
        print("Gana el de más tropa (cantidad) " + " · ".join(row))
        # Cuando el más chico gana: ¿tenía más poder? (el matiz del autor)
        ok = n2 = 0
        for r in R:
            w = r["fin"]["ganador"]
            if w not in (0, 1) or len(r["j"][0].get("poder_ejercito", [])) <= 15:
                continue
            a = [sum(r["j"][i]["ejercito"][15].values()) for i in (0, 1)]
            pe = [r["j"][i]["poder_ejercito"][15] for i in (0, 1)]
            if a[w] < a[1 - w]:
                n2 += 1
                ok += pe[w] > pe[1 - w]
        if n2:
            print("Ganó con menos tropa al minuto 15: %d partidas; con más poder de ejército en ese minuto: %s" % (n2, pct(ok, n2)))
        # El de más ejército (máximo) y el de más edad al final, para comparar con 117
        for nm, f in (("más ejército (máx.)", lambda r, p: r["j"][p]["ejercito_max"]), ("más edad al final", lambda r, p: r["fin"]["edades"][p])):
            ok = n2 = 0
            for r in R:
                w = r["fin"]["ganador"]
                if w not in (0, 1) or f(r, 0) == f(r, 1):
                    continue
                n2 += 1
                ok += (f(r, 0) > f(r, 1)) == (w == 0)
            print("Gana el de %s: %s" % (nm, pct(ok, n2)))
        lid = [r for r in R if r["fin"]["ganador"] in (0, 1) and r["lider"]["lider_15"] >= 0 and r["fin"]["s"] >= 900]
        print("Remontadas (atrás en el puntaje al 15, gana): %s" % pct(sum(r["lider"]["remontada"] for r in lid), len(lid)))
        if rs:
            print("Rendición por causa: %s" % dict(collections.Counter(r.get("rendicion", {}).get("causa", "?") for r in rs)))
        print()


if __name__ == "__main__":
    main()
