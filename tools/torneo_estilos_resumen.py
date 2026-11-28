#!/usr/bin/env python3
"""Resumen del torneo de estilos (proceso/35): tablas en Markdown a partir de las líneas JSON
de tools/torneo_estilos.gd. Uso: torneo_estilos_resumen.py NIVEL.jsonl"""
import collections, json, sys

games = [json.loads(l) for l in open(sys.argv[1]) if l.strip().startswith("{")]
if not games:
    print("sin partidas"); sys.exit()
nivel = games[0]["nivel"]
out = []
P = lambda a, b: "%3d %%" % (100 * a // b) if b else "  -  "
med = lambda xs: sorted(xs)[len(xs) // 2] if xs else -1
styles = sorted({s for g in games for s in g["estilos"]})

out.append("# Torneo de estilos, nivel %s\n" % nivel)
out.append("Partidas: %d · al reloj (por Sim.score): %d · minuto mediano: %d\n" % (
    len(games), sum(g["como"] == "puntaje" for g in games), med([g["min"] for g in games])))

# Estilo contra estilo (fila gana a columna)
w = collections.Counter(); n = collections.Counter(); tot_w = collections.Counter(); tot_n = collections.Counter()
for g in games:
    a, b = g["estilos"]
    for i, (x, y) in enumerate([(a, b), (b, a)]):
        if x == y and i == 1:
            continue
        n[(x, y)] += 1; tot_n[x] += 1
        if g["ganador"] == i:
            w[(x, y)] += 1; tot_w[x] += 1
    if a == b and g["ganador"] >= 0:
        pass
out.append("## Estilo contra estilo (victorias de la fila)\n")
out.append("| | " + " | ".join(styles) + " | total |")
out.append("|---" * (len(styles) + 2) + "|")
for x in styles:
    row = []
    for y in styles:
        row.append(("%d/%d" % (w[(x, y)], n[(x, y)])) if n[(x, y)] else "·")
    out.append("| **%s** | %s | %s (%d/%d) |" % (x, " | ".join(row), P(tot_w[x], tot_n[x]).strip(), tot_w[x], tot_n[x]))

# Estilo y pueblo
civs = sorted({c for g in games for c in g["civs"]})
cw = collections.Counter(); cn = collections.Counter()
for g in games:
    for i in range(2):
        k = (g["estilos"][i], g["civs"][i])
        cn[k] += 1
        cw[k] += g["ganador"] == i
out.append("\n## Estilo y pueblo (victorias / partidas)\n")
out.append("| | " + " | ".join(civs) + " |")
out.append("|---" * (len(civs) + 1) + "|")
for x in styles:
    out.append("| **%s** | %s |" % (x, " | ".join(("%d/%d" % (cw[(x, c)], cn[(x, c)])) if cn[(x, c)] else "·" for c in civs)))
pw = collections.Counter(); pn = collections.Counter()
for (x, c), v in cn.items():
    pn[c] += v; pw[c] += cw[(x, c)]
out.append("| **todos** | %s |" % " | ".join("%s" % P(pw[c], pn[c]).strip() for c in civs))

# Formas de ganar
out.append("\n## Cómo se gana (por estilo ganador)\n")
ways = collections.defaultdict(collections.Counter)
for g in games:
    if g["ganador"] >= 0:
        ways[g["estilo_ganador"]][g["decidio"]] += 1
    else:
        ways["(empate)"]["empate"] += 1
for x in sorted(ways):
    out.append("- **%s**: %s" % (x, ", ".join("%s %d" % kv for kv in ways[x].most_common())))

# Remontadas
cb = [g for g in games if g["remontada"]]
out.append("\n## Remontadas (iba atrás en el puntaje al minuto 15 y ganó): %d de %d\n" % (len(cb), len(games)))
cbs = collections.Counter(g["estilo_ganador"] for g in cb)
if cb:
    out.append("Por estilo: " + ", ".join("%s %d" % kv for kv in cbs.most_common()))
    for g in cb[:12]:
        out.append("- %s (%s) sobre %s (%s), min %d, 15': %s → final %s, %s" % (
            g["estilo_ganador"], g["civ_ganadora"], g["estilos"][1 - g["ganador"]], g["civs"][1 - g["ganador"]],
            g["min"], g["puntaje_15"], g["puntaje"], g["decidio"]))

# Plan cumplido y tiempos
out.append("\n## ¿Cada estilo hizo lo que dice? (plan cumplido, edades, medidas)\n")
out.append("| estilo | plan | II · III · IV (mediana, min) | llega a la base rival (mediana) | ejército máx | aldeanos que mató | muralla · torres | centros | sitios (min) |")
out.append("|---|---|---|---|---|---|---|---|---|")
for x in styles:
    js = [g["j%d" % i] for g in games for i in range(2) if g["estilos"][i] == x]
    checks = collections.Counter(); ok = collections.Counter()
    for j in js:
        for k, v in j["plan_cumplido"].items():
            checks[k] += 1; ok[k] += bool(v)
    plan = ", ".join("%s %d/%d" % (k, ok[k], checks[k]) for k in sorted(checks)) or "—"
    ages = []
    for a in range(3):
        v = [j["edad_min"][a] for j in js if j["edad_min"][a] >= 0]
        ages.append("%d (%d %%)" % (med(v), 100 * len(v) // len(js)) if v else "—")
    ll = [j["llega_min"] for j in js if j["llega_min"] >= 0]
    out.append("| %s | %s | %s | %s | %d | %d | %d · %d | %d | %d |" % (
        x, plan, " · ".join(ages), ("%d (%d %%)" % (med(ll), 100 * len(ll) // len(js))) if ll else "nunca",
        med([j["ejercito_max"] for j in js]), med([j["aldeanos_que_mato"] for j in js]),
        med([j["muralla_max"] for j in js]), med([j["torres_max"] for j in js]),
        med([j["centros_max"] for j in js]), med([j["sitios_min"] for j in js])))

# Día a día
if nivel == "dia":
    out.append("\n## Por cruce (día a día)\n")
    out.append("| cruce | partidas | gana el 1.º | gana el 2.º | empates | minuto mediano | cómo |")
    out.append("|---|---|---|---|---|---|---|")
    by = collections.defaultdict(list)
    for g in games:
        by[g["cruce"]].append(g)
    for c in sorted(by):
        gs = by[c]
        a = gs[0]["estilos"][0] if gs[0]["semilla"] % 2 == 0 else gs[0]["estilos"][1]
        names = sorted(set(gs[0]["estilos"]), key=lambda s: s != a)
        a = names[0]; b = names[-1]
        wa = sum(1 for g in gs if g["ganador"] >= 0 and g["estilo_ganador"] == a)
        wb = sum(1 for g in gs if g["ganador"] >= 0 and g["estilo_ganador"] == b) if a != b else 0
        ties = sum(1 for g in gs if g["ganador"] < 0)
        how = collections.Counter(g["decidio"] for g in gs)
        out.append("| %s vs %s | %d | %s %d | %s | %d | %d | %s |" % (a, b, len(gs), a, wa, ("%s %d" % (b, wb)) if a != b else "(espejo)", ties,
            med([g["min"] for g in gs]), ", ".join("%s %d" % kv for kv in how.most_common(4))))
    out.append("\n## El jugador del día a día\n")
    out.append("| jugador | partidas | llega a la IV | trabas por partida: sin recursos · población llena · ociosos (veces / min) | gana a la normal |")
    out.append("|---|---|---|---|---|")
    for x in ["regular", "principiante"]:
        js = [(g, i) for g in games for i in range(2) if g["estilos"][i] == x]
        if not js:
            continue
        iv = sum(1 for g, i in js if g["j%d" % i]["edad_min"][2] >= 0)
        tr = []
        for k in ["sin_recursos", "pob_llena", "ociosos"]:
            ve = sum(g["j%d" % i]["traba"][k][0] for g, i in js) / len(js)
            mi = sum(g["j%d" % i]["traba"][k][1] for g, i in js) / len(js) / 600
            tr.append("%.1f / %.1f" % (ve, mi))
        vn = [(g, i) for g, i in js if "ia_normal" in g["estilos"]]
        wn = sum(1 for g, i in vn if g["ganador"] == i)
        out.append("| %s | %d | %d (%s) | %s | %d de %d |" % (x, len(js), iv, P(iv, len(js)).strip(), " · ".join(tr), wn, len(vn)))

# Experto: dominancia, cruces, duración y edad al final
if nivel == "experto":
    out.append("\n## ¿Hay un estilo dominante? (meta: ninguno pasa el 65 % en total)\n")
    for x in sorted(styles, key=lambda x: -tot_w[x] / max(1, tot_n[x])):
        r = 100 * tot_w[x] // max(1, tot_n[x])
        out.append("- %s: %d %% (%d/%d)%s" % (x, r, tot_w[x], tot_n[x], " **DOMINANTE**" if r > 65 else ""))
    out.append("\n## Diversidad de cruces\n")
    out.append("| cruce | partidas | victorias | más parejo que 70/30 | cómo se decide | minuto mediano |")
    out.append("|---|---|---|---|---|---|")
    by = collections.defaultdict(list)
    for g in games:
        by[tuple(sorted(g["estilos"]))].append(g)
    even = 0
    for k in sorted(by):
        gs = by[k]
        wa = sum(1 for g in gs if g["ganador"] >= 0 and g["estilo_ganador"] == k[0])
        wb = sum(1 for g in gs if g["ganador"] >= 0 and g["estilo_ganador"] == k[1])
        ok = min(wa, wb) * 10 >= 3 * len(gs)
        even += ok
        how = collections.Counter(g["decidio"].split(":")[0] for g in gs)
        out.append("| %s – %s | %d | %d – %d | %s | %s | %d |" % (k[0], k[1], len(gs), wa, wb, "sí" if ok else "no",
            ", ".join("%s %d" % kv for kv in how.most_common(3)), med([g["min"] for g in gs])))
    out.append("\nCruces entre 30/70 y 70/30: %d de %d.\n" % (even, len(by)))
    how = collections.Counter(g["decidio"].split(":")[0] for g in games)
    out.append("Formas de terminar: " + ", ".join("%s %d" % kv for kv in how.most_common()))
    out.append("\n## Duración\n")
    buckets = [(0, 15), (15, 20), (20, 25), (25, 30), (30, 35), (35, 40), (40, 45), (45, 99)]
    out.append("| minuto | " + " | ".join(("%d–%d" % b) if b[1] < 99 else "al reloj (45)" for b in buckets) + " |")
    out.append("|---" * (len(buckets) + 1) + "|")
    out.append("| partidas | " + " | ".join(str(sum(1 for g in games if b[0] <= g["min"] < b[1])) for b in buckets) + " |")
    out.append("\n## Edad al terminar (la más alta de los dos)\n")
    ag = collections.Counter(max(g["edades"]) for g in games)
    agw = collections.Counter(g["edades"][g["ganador"]] for g in games if g["ganador"] >= 0)
    out.append("| edad | partidas que terminan ahí (máx. de los dos) | edad del ganador |")
    out.append("|---|---|---|")
    for a in range(1, 5):
        out.append("| %s | %d | %d |" % (["I", "II", "III", "IV"][a - 1], ag[a], agw[a]))
    more = sum(1 for g in games if g["ganador"] >= 0 and g["edades"][0] != g["edades"][1])
    more_w = sum(1 for g in games if g["ganador"] >= 0 and g["edades"][0] != g["edades"][1] and g["edades"][g["ganador"]] == max(g["edades"]))
    out.append("\nCon edades distintas al final, gana el de más edad: %d de %d." % (more_w, more))
print("\n".join(out))
