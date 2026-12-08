#!/usr/bin/env python3
"""Resumen de tools/infra_temprana.gd (proceso/86): promedio por pueblo y minuto.
Uso: python3 tools/infra_temprana_resumen.py salida.txt [salida2.txt ...]"""
import json
import sys
from collections import defaultdict

rows = []
for path in sys.argv[1:]:
    for line in open(path, encoding="utf-8"):
        if line.startswith("FILA "):
            rows.append(json.loads(line[5:]))

acc = defaultdict(list)
for r in rows:
    acc[(r["civ"], r["min"])].append(r)

print("| Pueblo | Min | Aldeanos | Juntado | Casas (A+M) | Depósitos (A+M) | Centros (A+M) | Infra total | Militar (pob) | Expansión (min, partidas) |")
print("|---|---|---|---|---|---|---|---|---|---|")
for (civ, m) in sorted(acc):
    rs = acc[(civ, m)]
    n = len(rs)

    def avg(f):
        return sum(f(r) for r in rs) / n

    def g(cat):
        return avg(lambda r: r["gasto"].get(cat + ":alimento", 0) + r["gasto"].get(cat + ":madera", 0))

    casas, dep, cen = g("casa"), g("deposito"), g("centro")
    exp = [r["expansion_s"] for r in rs if r["expansion_s"] >= 0]
    exp_txt = "%.1f (%d de %d)" % (sum(exp) / len(exp) / 60, len(exp), n) if exp else "— (0 de %d)" % n
    print("| %s | %d | %.1f | %.0f | %.0f | %.0f | %.0f | %.0f | %.1f | %s |" % (
        civ, m, avg(lambda r: r["aldeanos"]), avg(lambda r: r["juntado"]), casas, dep, cen, casas + dep + cen,
        avg(lambda r: r["militar"]), exp_txt))
