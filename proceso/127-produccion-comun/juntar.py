#!/usr/bin/env python3
"""Proceso 127: arma un registro con las partidas de BASE, cambiando las de un registro dirigido (`--civ=`) por las
del mismo cruce, semilla y mapa. Sirve porque las partidas son deterministas: si un cambio de datos toca solo a un
pueblo, las demás partidas no cambian (`mismas.py` lo confirma).
Uso: python3 proceso/127-produccion-comun/juntar.py BASE.jsonl DIRIGIDO.jsonl > SALIDA.jsonl"""
import json
import sys


def load(p):
    return [json.loads(l) for l in open(p) if l.strip().startswith("{")]


D = {(tuple(r["civs"]), r["semilla"], r["terreno"]): r for r in load(sys.argv[2])}
n = 0
for r in load(sys.argv[1]):
    k = (tuple(r["civs"]), r["semilla"], r["terreno"])
    if k in D:
        r = D[k]
        n += 1
    print(json.dumps(r, ensure_ascii=False))
print("cambiadas: %d" % n, file=sys.stderr)
