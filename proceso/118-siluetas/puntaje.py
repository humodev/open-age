#!/usr/bin/env python3
"""Puntaje de la prueba de lectura del proceso 118.

    python3 proceso/118-siluetas/puntaje.py <fase>

Compara las respuestas del jugador nuevo (pruebas/lectura_<fase>.json: {"01": {"papel": …}, …}) con
la clave (SCR118/clave_<fase>.json) y escribe pruebas/lectura_<fase>.md: aciertos por papel y por
pueblo, y cada error.
"""
import json
import os
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
SCR = Path(os.environ.get("SCR118", "/tmp/claude-1000/-mnt-games-01-Projects-open-age/481c6f08-db17-4268-bf0b-14788944cecc/scratchpad/c118"))
NOMBRE = {"centro": "centro", "cuartel": "cuartel", "tiro": "campo de tiro", "casa": "casa"}


def main(fase):
    clave = json.loads((SCR / f"clave_{fase}.json").read_text())
    resp = json.loads((AQUI / "pruebas" / f"lectura_{fase}.json").read_text())
    por_papel, por_pueblo, errores = {}, {}, []
    ok = 0
    for n, c in sorted(clave.items()):
        k = n.split(".")[0]
        r = resp.get(k, {})
        bien = r.get("papel") == c["papel"]
        ok += bien
        por_papel.setdefault(c["papel"], [0, 0])
        por_pueblo.setdefault(c["pueblo"], [0, 0])
        por_papel[c["papel"]][0] += bien
        por_papel[c["papel"]][1] += 1
        por_pueblo[c["pueblo"]][0] += bien
        por_pueblo[c["pueblo"]][1] += 1
        if not bien:
            errores.append(f"| {k} | {c['pueblo']} | {NOMBRE[c['papel']]} | {NOMBRE.get(r.get('papel'), r.get('papel'))} | {r.get('seguridad', '')} | {r.get('por_que', '')} |")
    seg = [float(r.get("seguridad", 0)) for r in resp.values()]
    L = [f"# Prueba de lectura · {fase}", "", f"**{ok} de {len(clave)} ({100 * ok // len(clave)} %)** · seguridad media {sum(seg) / max(len(seg), 1):.2f} (1 adivina, 3 seguro)", "",
         "| Papel | Aciertos |", "|---|---|"]
    L += [f"| {NOMBRE[p]} | {a} de {t} |" for p, (a, t) in por_papel.items()]
    L += ["", "| Pueblo | Aciertos |", "|---|---|"] + [f"| {p} | {a} de {t} |" for p, (a, t) in por_pueblo.items()]
    L += ["", "Errores:", "", "| Recorte | Pueblo | Era | Dijo | Seguridad (1–3) | Por qué (sus palabras) |", "|---|---|---|---|---|---|"] + errores
    (AQUI / "pruebas" / f"lectura_{fase}.md").write_text("\n".join(L) + "\n")
    print("\n".join(L))


if __name__ == "__main__":
    main(sys.argv[1])
