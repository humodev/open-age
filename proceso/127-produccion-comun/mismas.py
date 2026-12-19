#!/usr/bin/env python3
"""Proceso 127: ¿las partidas de dos registros con el mismo cruce, semilla y mapa terminan igual?
Uso: python3 proceso/127-produccion-comun/mismas.py A.jsonl[.gz] B.jsonl[.gz]"""
import gzip
import json
import sys


def load(p):
    op = gzip.open if p.endswith(".gz") else open
    return [json.loads(l) for l in op(p, "rt") if l.strip().startswith("{")]


A = {(tuple(r["civs"]), r["semilla"], r["terreno"]): r for r in load(sys.argv[1])}
same = diff = 0
for r in load(sys.argv[2]):
    k = (tuple(r["civs"]), r["semilla"], r["terreno"])
    if k not in A:
        continue
    a = A[k]["fin"]
    if a["ganador"] == r["fin"]["ganador"] and a["s"] == r["fin"]["s"]:
        same += 1
    else:
        diff += 1
        print(k, "A:", a["ganador"], a["s"], "B:", r["fin"]["ganador"], r["fin"]["s"])
print("iguales", same, "distintas", diff)
