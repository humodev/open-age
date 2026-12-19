#!/usr/bin/env python3
"""Proceso 127: quién entrena qué en los seis pueblos, antes (un commit) y ahora (los datos del disco).

  python3 proceso/127-produccion-comun/quien_entrena.py [COMMIT]   (por defecto f59836d4, el main de antes)

Por papel del núcleo común (cuartel, campo de tiro, establo, taller) y por los edificios propios que entrenan
tropa: el nombre del pueblo, la edad, el costo y las unidades. Solo lee.
"""
import json
import subprocess
import sys

CIVS = ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]
PAPEL = {"cuartel": "cuartel", "campo_tiro": "campo de tiro", "establo": "establo", "corral": "establo",
         "kraal": "establo", "taller": "taller", "mocambo": "(mocambo)", "lof": "(lof)"}


def leer(rev, path):
    if rev is None:
        return json.load(open(path, encoding="utf-8"))
    return json.loads(subprocess.check_output(["git", "show", "%s:%s" % (rev, path)]))


def tabla(rev):
    E = leer(rev, "data/edificios.json")
    U = leer(rev, "data/unidades.json")
    out = {}
    for c in CIVS:
        d = leer(rev, "data/civs/%s.json" % c)
        ed = {k: dict(v) for k, v in E.items() if isinstance(v, dict)}
        for k in d.get("sin_edificios", []):
            ed.pop(k, None)
        for k, v in d.get("edificios", {}).items():
            if isinstance(v, dict) and k in ed:
                ed[k].update(v)
        for k, v in d.get("edificios_nuevos", {}).items():
            ed[k] = dict(v)
        for k, v in d.get("produce", {}).items():
            if k in ed:
                ed[k]["produce"] = v
        cons = d.get("construye", U["aldeano"]["construye"])
        un = dict(U)
        un.update(d.get("unidades_nuevas", {}))
        fila = {}
        for t in PAPEL:
            if t in cons and t in ed and ed[t].get("produce"):
                b = ed[t]
                tropa = [u for u in b["produce"] if un.get(u, {}).get("funcion") in ("choque", "distancia", "linea", "asedio")]
                if not tropa:
                    continue
                fila[t] = "%s (%s, %s) — %s" % (b.get("nombre", t), "I II III IV".split()[int(b.get("edad_min", 1)) - 1],
                                                 "+".join("%d %s" % (v, k[:3]) for k, v in b.get("costo", {}).items()), ", ".join(tropa))
        out[c] = fila
    return out


antes = tabla(sys.argv[1] if len(sys.argv) > 1 else "f59836d4")
ahora = tabla(None)
for c in CIVS:
    print("## %s" % c)
    for t in PAPEL:
        a, b = antes[c].get(t, "—"), ahora[c].get(t, "—")
        if a == "—" and b == "—":
            continue
        print("  %-11s antes: %s" % (t, a))
        if a != b:
            print("  %-11s ahora: %s" % ("", b))
