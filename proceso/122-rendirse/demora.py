#!/usr/bin/env python3
"""Proceso 122: cuánto tarda en rendirse desde que la partida «se ve» perdida en el poder (registro de
tools/diversidad.gd con `poder` por minuto). Para cada rendición: el primer minuto desde el que el poder del
que se rinde queda siempre debajo de X % del ganador, y cuántos minutos pasan hasta que se rinde.
Uso: python3 proceso/122-rendirse/demora.py a.jsonl[.gz] [--pct=40]"""
import gzip
import json
import statistics as st
import sys

pct = 40
files = []
for a in sys.argv[1:]:
    if a.startswith("--pct="):
        pct = int(a[6:])
    else:
        files.append(a)
for p in files:
    op = gzip.open if p.endswith(".gz") else open
    R = [json.loads(l) for l in op(p, "rt") if l.strip()]
    lags, firsts = [], []
    for r in R:
        if r["fin"]["como"] != "rendicion" or r["fin"]["ganador"] not in (0, 1):
            continue
        w = r["fin"]["ganador"]
        a, b = r["j"][1 - w].get("poder", []), r["j"][w].get("poder", [])
        n = min(len(a), len(b))
        first = None
        for m in range(n - 1, -1, -1):
            if a[m] * 100 < b[m] * pct:
                first = m
            else:
                break
        if first is not None:
            firsts.append(first)
            lags.append(r["fin"]["s"] / 60 - first)
    if lags:
        print("%s: %d rendiciones; debajo del %d %% desde el minuto %.0f (mediana); se rinde %.1f min después (mediana; Q1 %.1f, Q3 %.1f)"
              % (p, len(lags), pct, st.median(firsts), st.median(lags), sorted(lags)[len(lags) // 4], sorted(lags)[3 * len(lags) // 4]))
