#!/usr/bin/env python3
"""--- proceso/103 --- Por qué gana siempre el que va adelante: lee los registros de los torneos
(`--registro`, tools/diversidad.gd) y mide los lazos de bola de nieve.

Uso: python3 tools/remontadas.py a.jsonl[.gz] [b.jsonl ...]

- Peleas en la base de uno (zona base_jN): cuánto gana el que defiende, y si el que ataca es el que
  va adelante o atrás en el puntaje de ese minuto (y el valor que pierde cada lado por pelea).
- El que pierde una pelea: qué parte de su tropa pierde (sin retirada, el 80 % o más).
- La edad en las peleas: cuánto gana el lado de más edad (y en menor número).
- El primero en la II y en la III: cuánto gana la partida.
- El líder al minuto 5, 8, 10, 15 y 20 (puntaje, ejército, aldeanos): cuánto gana.
- Remontadas por forma de terminar; primera pelea; ejército por minuto.
Solo lee; no toca la simulación.
"""
import gzip
import json
import statistics as st
import sys
from collections import Counter, defaultdict


def load(p):
    op = gzip.open if p.endswith(".gz") else open
    return [json.loads(l) for l in op(p, "rt") if l.strip()]


def age_at(j, t):
    a = 1
    for k, s in enumerate(j["edades_s"]):
        if 0 <= s <= t:
            a = k + 2
    return a


def pct(w, n):
    return "%d/%d = %d %%" % (w, n, round(100 * w / n)) if n else "-"


def army(e):
    return sum(e.values()) if isinstance(e, dict) else e


def report(path):
    R = load(path)
    dec = [r for r in R if r["fin"].get("ganador", -1) in (0, 1)]
    print("=== %s (%d partidas, %d decididas)" % (path, len(R), len(dec)))
    # Peleas en la base: quién ataca y quién gana
    agg = defaultdict(lambda: [0, 0, 0, 0])
    lost = []
    agew = [0, 0, 0, 0]
    small = [0, 0]
    for r in dec:
        for f in r["peleas"]:
            g = f["gana"]
            if g not in (0, 1):
                continue
            t = f["tropa"]
            if t[1 - g] >= 5:
                lost.append(f["bajas"][1 - g]["mil"] / t[1 - g])
            if min(t) >= 3 and t[0] != t[1]:
                sm = 0 if t[0] < t[1] else 1
                small[0] += g == sm
                small[1] += 1
            if min(t) >= 3:
                a = [age_at(r["j"][i], f["t0"]) for i in (0, 1)]
                if a[0] != a[1]:
                    hi = 0 if a[0] > a[1] else 1
                    agew[0] += g == hi
                    agew[1] += 1
                    if t[hi] < t[1 - hi]:
                        agew[2] += g == hi
                        agew[3] += 1
            z = f["zona"]
            if not z.startswith("base_j"):
                continue
            m = min(f["t0"] // 60, len(r["j"][0]["puntaje"]) - 1)
            p = [r["j"][i]["puntaje"][m] for i in (0, 1)]
            if p[0] == p[1]:
                continue
            ld = 0 if p[0] > p[1] else 1
            d = int(z[-1])
            a = 1 - d
            k = ("ataca el de adelante" if a == ld else "ataca el de atrás",
                 "antes del 10" if f["t0"] < 600 else ("10 a 20" if f["t0"] < 1200 else "después del 20"))
            s = agg[k]
            s[0] += 1
            s[1] += g == a
            s[2] += f["bajas"][a]["valor"]
            s[3] += f["bajas"][d]["valor"]
    print("Peleas en una base (gana el que ataca; valor perdido por pelea, atacante / defensor):")
    for k in sorted(agg):
        n, w, va, vd = agg[k]
        print("  %-22s %-15s %-18s %5d / %d" % (k[0], k[1], pct(w, n), va // n, vd // n))
    if lost:
        print("El que pierde una pelea pierde (mediana) %.0f %% de la tropa con que empezó; el 80 %% o más en %d %%"
              % (100 * st.median(lost), round(100 * sum(x >= 0.8 for x in lost) / len(lost))))
    print("Gana la pelea el lado en menor número:", pct(*small))
    print("Gana la pelea el lado de más edad:", pct(agew[0], agew[1]), "· en menor número:", pct(agew[2], agew[3]))
    for k, nm in ((0, "II"), (1, "III")):
        n = w = 0
        for r in dec:
            e = [r["j"][i]["edades_s"][k] for i in (0, 1)]
            if max(e) < 0 or e[0] == e[1]:
                continue
            first = 1 if e[0] < 0 else (0 if e[1] < 0 else (0 if e[0] < e[1] else 1))
            n += 1
            w += r["fin"]["ganador"] == first
        print("El primero en la %s gana la partida: %s" % (nm, pct(w, n)))
    for m in (5, 8, 10, 15, 20):
        row = []
        for nm, key, f in (("puntaje", "puntaje", lambda x: x), ("ejército", "ejercito", army), ("aldeanos", "aldeanos", lambda x: x)):
            n = w = 0
            for r in dec:
                v = [r["j"][i][key] for i in (0, 1)]
                if len(v[0]) <= m or len(v[1]) <= m:
                    continue
                a, b = f(v[0][m]), f(v[1][m])
                if a == b:
                    continue
                n += 1
                w += r["fin"]["ganador"] == (0 if a > b else 1)
            row.append("%s %s" % (nm, pct(w, n)))
        print("Líder al minuto %2d gana: %s" % (m, " · ".join(row)))
    c = defaultdict(lambda: [0, 0])
    for r in dec:
        L = r["lider"]
        if L.get("lider_15", -1) in (0, 1):
            c[r["fin"]["como"]][0] += L["remontada"]
            c[r["fin"]["como"]][1] += 1
    print("Remontadas por final:", ", ".join("%s %s" % (k, pct(*v)) for k, v in sorted(c.items())))
    fe = [min([f["t0"] for f in r["peleas"]] or [99999]) for r in R]
    print("Primera pelea (mediana): %d:%02d" % (st.median(fe) // 60, st.median(fe) % 60))
    ar = {m: st.median([army(j["ejercito"][m]) for r in R for j in r["j"] if len(j["ejercito"]) > m]) for m in (3, 4, 5, 6, 8, 10)}
    print("Ejército por minuto (mediana):", ar)
    fr = [j.get("oleadas_frenadas") for r in R for j in r["j"] if "oleadas_frenadas" in j]
    rt = [j.get("retiradas") for r in R for j in r["j"] if "retiradas" in j]
    if fr:
        print("Oleadas frenadas por jugador: %.1f · retiradas: %.1f" % (sum(fr) / len(fr), sum(rt) / len(rt)))
    print()


if __name__ == "__main__":
    for p in sys.argv[1:]:
        report(p)
