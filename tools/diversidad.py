#!/usr/bin/env python3
"""Métricas de diversidad estratégica e informe (proceso/96, docs/diseno/32 §3.1 N1).

Lee los registros por partida de tools/diversidad.gd (los escriben tools/torneo_estilos.gd y
tests/torneo.gd con --registro=f.jsonl) y escribe un informe en Markdown con tablas y gráficos PNG.

  python3 tools/diversidad.py REGISTROS.jsonl [MÁS.jsonl ...] --salida=CARPETA [--titulo="..."]

Sale: CARPETA/informe.md, CARPETA/metricas.json y CARPETA/*.png (matplotlib si está; si no, sin
gráficos). Las definiciones de cada métrica están en proceso/96-medir-diversidad/README.md.
"""
import collections, json, math, os, sys

ROMAN = ["I", "II", "III", "IV"]


def load(paths):
    out = []
    for p in paths:
        for l in open(p):
            l = l.strip()
            if l.startswith("{"):
                out.append(json.loads(l))
    return out


def med(xs):
    xs = sorted(xs)
    return xs[len(xs) // 2] if xs else None


def q(xs, f):
    xs = sorted(xs)
    return xs[min(len(xs) - 1, int(f * len(xs)))] if xs else None


def mmss(s):
    return "—" if s is None or s < 0 else "%d:%02d" % (s // 60, s % 60)


def pct(a, b):
    return "%d %% (%d/%d)" % (round(100 * a / b), a, b) if b else "— (0/0)"


def entropy(counter, k):
    """Entropía de Shannon normalizada por log(k) (k: categorías posibles observadas)."""
    n = sum(counter.values())
    if n == 0 or k <= 1:
        return 0.0
    h = -sum(c / n * math.log(c / n) for c in counter.values() if c)
    return h / math.log(k)


def hitos_info():
    est, pares = {}, {}
    d = "data/civs"
    for f in sorted(os.listdir(d)):
        if not f.endswith(".json"):
            continue
        c = json.load(open(os.path.join(d, f)))
        if "hitos" not in c:
            continue
        civ = f[:-5]
        pares[civ] = [list(p) for p in c["hitos"]]
        for p in c["hitos"]:
            for h in p:
                est[(civ, h)] = c.get("edificios_nuevos", {}).get(h, {}).get("estrategia", "?")
    return est, pares


def reloj(como):
    return como in ("reloj", "puntaje", "tiempo", "")


def metrics(games, cfg):
    est, pares = hitos_info()
    M = {"partidas": len(games)}
    decided = [g for g in games if g["fin"]["ganador"] >= 0]
    M["decididas"] = len(decided)
    # --- planes ---
    players = []  # (g, pid, gano)
    for g in games:
        for pid in range(2):
            players.append((g, pid, g["fin"]["ganador"] == pid))

    def hitos_plan(g, pid):
        civ = g["j"][pid]["civ"]
        return "-".join(est.get((civ, h), "?")[:3] for h in g["j"][pid]["hitos"]) or "sin_hitos"

    def end_kind(g):
        return "reloj" if reloj(g["fin"]["como"]) else g["fin"]["como"]

    keys = {
        "plan": lambda g, pid: g["j"][pid]["plan"]["clave"],
        "doc": lambda g, pid: "%s|%s|%s" % (g["j"][pid]["estilo"], hitos_plan(g, pid), end_kind(g)),
    }
    M["ide"] = {}
    for name, fk in keys.items():
        allk = {fk(g, pid) for g, pid, _ in players}
        win = collections.Counter(fk(g, g["fin"]["ganador"]) for g in decided)
        M["ide"][name] = {"valor": round(entropy(win, len(allk)), 3), "categorias": len(allk),
                          "ganadoras": len(win), "top": win.most_common(8)}
    # Partes del plan por separado (apertura, edad, mezcla): ¿cuál se concentra?
    M["ide_partes"] = {}
    for part in ("apertura", "edad", "mezcla"):
        allk = {g["j"][pid]["plan"][part] for g, pid, _ in players}
        win = collections.Counter(g["j"][g["fin"]["ganador"]]["plan"][part] for g in decided)
        jug = collections.Counter(g["j"][pid]["plan"][part] for g, pid, _ in players)
        M["ide_partes"][part] = {"valor": round(entropy(win, len(allk)), 3), "jugados": dict(jug), "ganados": dict(win)}
    # --- planes ganadores por pueblo ---
    by_civ = collections.defaultdict(lambda: collections.defaultdict(lambda: [0, 0]))
    by_civ_est = collections.defaultdict(lambda: collections.defaultdict(lambda: [0, 0]))
    for g, pid, won in players:
        if g["fin"]["ganador"] < 0:
            continue
        c = g["j"][pid]["civ"]
        for d, k in ((by_civ, g["j"][pid]["plan"]["clave"]), (by_civ_est, g["j"][pid]["estilo"])):
            d[c][k][1] += 1
            d[c][k][0] += 1 if won else 0
    min_n = cfg.get("min_partidas_plan", 8)
    M["min_n"] = min_n
    M["planes_por_pueblo"] = {}
    for c in sorted(by_civ):
        wins = {k: v for k, v in by_civ[c].items() if v[0]}
        viables_est = [k for k, v in by_civ_est[c].items() if v[1] >= min_n and v[0] * 100 >= 40 * v[1]]
        M["planes_por_pueblo"][c] = {"planes_que_ganan": len(wins), "planes_jugados": len(by_civ[c]),
                                     "estilos_40": viables_est, "top": sorted(wins.items(), key=lambda kv: -kv[1][0])[:3]}
    # --- hitos ---
    reach, pick = collections.Counter(), collections.Counter()
    for g, pid, _ in players:
        civ = g["j"][pid]["civ"]
        for i, h in enumerate(g["j"][pid]["hitos"]):
            reach[(civ, i)] += 1
            pick[(civ, h)] += 1
    rows, spreads = [], []
    for civ, ps in pares.items():
        for i, p in enumerate(ps):
            n = reach[(civ, i)]
            if not n:
                continue
            a = pick[(civ, p[0])]
            spreads.append(abs(2 * a - n) / n)
            rows.append((civ, ROMAN[i + 1], p[0], a, p[1], n - a, n))
    M["hitos"] = {"filas": rows, "dispersion_media": round(sum(spreads) / len(spreads), 3) if spreads else None,
                  "opciones_bajo_25": sum(1 for r in rows if min(r[3], r[5]) * 4 < r[6])}
    # --- duración y finales ---
    dur = [g["fin"]["s"] for g in games]
    M["duracion"] = {"mediana": med(dur), "q1": q(dur, .25), "q3": q(dur, .75), "min": min(dur), "max": max(dur)}
    ends = collections.Counter(end_kind(g) for g in games)
    M["finales"] = dict(ends)
    M["final_dominante_pct"] = round(100 * ends.most_common(1)[0][1] / len(games)) if games else 0
    # --- remontadas y predictores ---
    lid = [g for g in decided if g["lider"]["lider_15"] >= 0 and g["fin"]["s"] >= 900]
    M["remontadas"] = [sum(1 for g in lid if g["lider"]["remontada"]), len(lid)]
    M["cambios_lider_mediana"] = med([g["lider"]["cambios"] for g in games])

    def pred(f):
        ok = tot = 0
        for g in decided:
            a, b = f(g, 0), f(g, 1)
            if a == b:
                continue
            tot += 1
            ok += 1 if (a > b) == (g["fin"]["ganador"] == 0) else 0
        return [ok, tot]

    M["predictores"] = {
        "mas_ejercito_max": pred(lambda g, p: g["j"][p]["ejercito_max"]),
        "mas_edad_al_final": pred(lambda g, p: g["fin"]["edades"][p]),
        "mas_aldeanos_muertos": pred(lambda g, p: g["j"][p]["aldeanos_que_mato"]),
        "mas_sitios": pred(lambda g, p: g["j"][p]["sitios_s"]),
        "mas_aldeanos_max": pred(lambda g, p: g["j"][p]["aldeanos_max"]),
        "mas_expansiones": pred(lambda g, p: len(g["j"][p]["expansiones"])),
    }
    # --- ritmo 1v1 ---
    ages = [[], [], []]
    for g, pid, _ in players:
        for k in range(3):
            if g["j"][pid]["edades_s"][k] >= 0:
                ages[k].append(g["j"][pid]["edades_s"][k])
    first_sk, first_big, decisive = [], [], []
    for g in games:
        f = [p for p in g["peleas"] if sum(b["mil"] for b in p["bajas"]) > 0]
        if f:
            first_sk.append(f[0]["t0"])
        big = [p for p in g["peleas"] if p["tipo"] == "pelea_grande"]
        if big:
            first_big.append(big[0]["t0"])
        if g["fin"]["ganador"] >= 0 and g["peleas"]:
            w = g["fin"]["ganador"]
            # La que decide: la de más valor perdido por el perdedor entre las que ganó el ganador.
            won = [p for p in g["peleas"] if p["gana"] == w and p["tipo"] != "escaramuza"]
            if won:
                decisive.append(max(won, key=lambda p: p["bajas"][1 - w]["valor"])["t0"])
    ref = cfg.get("aoe4", {})
    M["ritmo"] = []
    for name, xs, rk, n_of in (("Edad II", ages[0], "edad_ii", 2 * len(games)), ("Edad III", ages[1], "edad_iii", 2 * len(games)),
                               ("Edad IV", ages[2], "edad_iv", 2 * len(games)), ("Primera escaramuza", first_sk, "primera_escaramuza", len(games)),
                               ("Primera pelea grande", first_big, "primera_pelea_grande", len(games)),
                               ("Pelea que decide", decisive, "pelea_decisiva", len(decided)), ("Duración", dur, "duracion", len(games))):
        M["ritmo"].append({"que": name, "n": len(xs), "de": n_of, "mediana": med(xs), "q1": q(xs, .25), "q3": q(xs, .75),
                           "aoe4": ref.get(rk)})
    # --- peleas ---
    tipos = collections.Counter(p["tipo"] for g in games for p in g["peleas"])
    zonas = collections.Counter(p["zona"] for g in games for p in g["peleas"] if p["tipo"] != "escaramuza")
    M["peleas"] = {"por_partida": round(sum(len(g["peleas"]) for g in games) / max(1, len(games)), 1), "tipos": dict(tipos), "zonas": dict(zonas),
                   "incursiones_por_jugador": round(sum(g["j"][p]["incursiones"] for g in games for p in range(2)) / max(1, 2 * len(games)), 2),
                   "aldeanos_en_incursiones_por_jugador": round(sum(g["j"][p]["aldeanos_en_incursiones"] for g in games for p in range(2)) / max(1, 2 * len(games)), 1)}
    M["expansiones_por_jugador"] = round(sum(len(g["j"][p]["expansiones"]) for g in games for p in range(2)) / max(1, 2 * len(games)), 2)
    M["maravillas"] = {"empezadas": sum(1 for g in games for p in range(2) if g["j"][p]["maravilla"]["inicio_s"] >= 0),
                       "terminadas": sum(1 for g in games for p in range(2) if g["j"][p]["maravilla"]["terminada_s"] >= 0)}
    # --- por terreno: ¿cambia el plan que gana? ---
    by_t = collections.defaultdict(collections.Counter)
    for g in decided:
        by_t[g["terreno"]][g["j"][g["fin"]["ganador"]]["plan"]["apertura"]] += 1
    M["por_terreno"] = {t: dict(c) for t, c in sorted(by_t.items())}
    return M


def charts(games, M, out, cfg_med):
    try:
        import matplotlib
        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
    except ImportError:
        return []
    plt.rcParams.update({"font.size": 10, "axes.spines.top": False, "axes.spines.right": False,
                         "axes.grid": True, "grid.alpha": .25, "grid.linewidth": .6})
    ink, accent, ref_c = "#2b2b2b", "#2f6f9f", "#d08a2e"
    made = []
    # 1. Duración
    fig, ax = plt.subplots(figsize=(6, 3))
    dur = [g["fin"]["s"] / 60 for g in games]
    ax.hist(dur, bins=range(0, int(max(dur)) + 5, 5), color=accent, edgecolor="white")
    ax.axvline(cfg_med / 60, color=ref_c, lw=2, ls="--", label="AoE4 mediana (~37)")
    ax.set_xlabel("minutos"); ax.set_ylabel("partidas"); ax.set_title("Duración de las partidas", loc="left", color=ink)
    ax.legend(frameon=False)
    fig.tight_layout(); fig.savefig(os.path.join(out, "duracion.png"), dpi=110); plt.close(fig); made.append("duracion.png")
    # 2. Ritmo contra el AoE4
    rows = [r for r in M["ritmo"] if r["mediana"] is not None or r["aoe4"]]
    fig, ax = plt.subplots(figsize=(7, 3.4))
    for i, r in enumerate(rows):
        y = len(rows) - 1 - i
        if r["aoe4"]:
            a, b = r["aoe4"]
            ax.plot([a / 60, b / 60], [y + .15, y + .15], color=ref_c, lw=6, solid_capstyle="butt", label="AoE4" if i == 0 else None)
        if r["mediana"] is not None:
            ax.plot([r["q1"] / 60, r["q3"] / 60], [y - .15, y - .15], color=accent, lw=6, solid_capstyle="butt", label="Raíces (Q1–Q3)" if i == 0 else None)
            ax.plot([r["mediana"] / 60], [y - .15], "o", color=ink, ms=4)
    ax.set_yticks(range(len(rows))); ax.set_yticklabels([r["que"] for r in reversed(rows)])
    ax.set_xlabel("minuto"); ax.set_title("Ritmo 1v1: Raíces contra el AoE4", loc="left", color=ink)
    ax.legend(frameon=False, loc="lower right", bbox_to_anchor=(1, 1), ncol=2, fontsize=8)
    fig.tight_layout(); fig.savefig(os.path.join(out, "ritmo.png"), dpi=110); plt.close(fig); made.append("ritmo.png")
    # 3. Ejército por clase (promedio de todos los jugadores, minuto a minuto)
    clases = sorted({k for g in games for p in range(2) for m in g["j"][p]["ejercito"] for k in m})
    T = max(len(g["j"][0]["ejercito"]) for g in games)
    if clases and T:
        series = {k: [0.0] * T for k in clases}
        alive = [0] * T
        for g in games:
            for p in range(2):
                for t, m in enumerate(g["j"][p]["ejercito"]):
                    alive[t] += 1
                    for k, v in m.items():
                        series[k][t] += v
        xs = list(range(1, T + 1))
        ys = [[series[k][t] / max(1, alive[t]) for t in range(T)] for k in clases]
        fig, ax = plt.subplots(figsize=(7, 3.2))
        pal = ["#2f6f9f", "#d08a2e", "#4f9a5b", "#a2475e", "#7a63a8", "#7d7d7d", "#c4b03a"]
        ax.stackplot(xs, ys, labels=clases, colors=pal[:len(clases)], alpha=.9)
        ax.set_xlabel("minuto"); ax.set_ylabel("soldados (media por jugador)")
        ax.set_title("Ejército por clase a lo largo de la partida", loc="left", color=ink)
        ax.legend(frameon=False, fontsize=8, ncol=min(4, len(clases)), loc="upper left")
        fig.tight_layout(); fig.savefig(os.path.join(out, "ejercito.png"), dpi=110); plt.close(fig); made.append("ejercito.png")
    # 4. Peleas: cuándo y de qué tamaño
    fig, ax = plt.subplots(figsize=(7, 3))
    cols = {"escaramuza": "#9ab", "pelea": accent, "pelea_grande": "#a2475e", "incursion": ref_c}
    for tp, c in cols.items():
        pts = [(p["t0"] / 60, sum(p["tropa"]) + sum(b["mil"] + b["civ"] for b in p["bajas"])) for g in games for p in g["peleas"] if p["tipo"] == tp]
        if pts:
            ax.scatter([a for a, _ in pts], [b for _, b in pts], s=12, color=c, alpha=.7, label=tp)
    ax.set_xlabel("minuto"); ax.set_ylabel("tamaño (tropa + bajas)"); ax.set_yscale("log")
    ax.set_title("Peleas: cuándo y de qué tamaño", loc="left", color=ink); ax.legend(frameon=False, fontsize=8)
    fig.tight_layout(); fig.savefig(os.path.join(out, "peleas.png"), dpi=110); plt.close(fig); made.append("peleas.png")
    return made


def report(games, M, made, titulo):
    L = ["# %s\n" % titulo]
    terr = collections.Counter(g["terreno"] for g in games)
    fuentes = collections.Counter(g["fuente"] for g in games)
    L.append("Partidas: **%d** (%s) · terrenos: %s · decididas: %d\n" % (
        len(games), ", ".join("%s %d" % kv for kv in fuentes.items()), ", ".join("%s %d" % kv for kv in sorted(terr.items())), M["decididas"]))
    L.append("## Tablero\n")
    L.append("| Métrica | Valor | Meta (diseno/32) |\n|---|---|---|")
    ide = M["ide"]
    L.append("| IDE por plan (apertura/edad/mezcla) | **%.2f** (%d ganadores en %d planes jugados) | más alto es mejor |" % (ide["plan"]["valor"], ide["plan"]["ganadoras"], ide["plan"]["categorias"]))
    L.append("| IDE del diseño (estilo × hitos × final) | **%.2f** (%d de %d) | más alto es mejor |" % (ide["doc"]["valor"], ide["doc"]["ganadoras"], ide["doc"]["categorias"]))
    pr = M["predictores"]
    L.append("| Gana el de más ejército máximo | %s | ≤ 80 %% (hoy 161/180) |" % pct(*pr["mas_ejercito_max"]))
    L.append("| Gana el de más edad (terminan en edades distintas) | %s | bajar de 48/50 |" % pct(*pr["mas_edad_al_final"]))
    L.append("| Remontadas (atrás en el puntaje al minuto 15 y gana) | %s | subir de 19–25 %% |" % pct(*M["remontadas"]))
    L.append("| Final más común | %d %% | ninguno > 45 %% |" % M["final_dominante_pct"])
    d = M["duracion"]
    L.append("| Duración: mediana (Q1–Q3) | %s (%s–%s) | AoE4 ~37:00 |" % (mmss(d["mediana"]), mmss(d["q1"]), mmss(d["q3"])))
    L.append("| Dispersión de hitos (0 = mitad y mitad, 1 = siempre el mismo) | %s · opciones < 25 %%: %d | más bajo es mejor |" % (M["hitos"]["dispersion_media"], M["hitos"]["opciones_bajo_25"]))
    L.append("| Cambios de líder por partida (mediana) | %s | |" % M["cambios_lider_mediana"])
    L.append("")
    L.append("## Ritmo 1v1 contra el AoE4\n")
    L.append("| Momento | Raíces: mediana (Q1–Q3) | cuántas | AoE4 |\n|---|---|---|---|")
    for r in M["ritmo"]:
        a = r["aoe4"]
        L.append("| %s | %s (%s–%s) | %d de %d | %s |" % (r["que"], mmss(r["mediana"]), mmss(r["q1"]), mmss(r["q3"]), r["n"], r["de"],
                                                     "%s–%s" % (mmss(a[0]), mmss(a[1])) if a else "—"))
    L.append("")
    for f, cap in (("ritmo.png", "Ritmo"), ("duracion.png", "Duración"), ("ejercito.png", "Ejército por clase"), ("peleas.png", "Peleas")):
        if f in made:
            L.append("![%s](%s)\n" % (cap, f))
    L.append("## Cómo terminan\n")
    L.append("| Final | Partidas |\n|---|---|")
    for k, v in sorted(M["finales"].items(), key=lambda kv: -kv[1]):
        L.append("| %s | %s |" % (k, pct(v, len(games))))
    L.append("\n## Qué predice al ganador\n")
    L.append("| El que tiene más… | gana |\n|---|---|")
    for k, v in M["predictores"].items():
        L.append("| %s | %s |" % (k.replace("_", " "), pct(*v)))
    L.append("\n## Planes ganadores\n")
    L.append("Partes del plan (jugados → ganados, y su entropía normalizada entre los ganadores):\n")
    L.append("| Parte | IDE | jugados | ganados |\n|---|---|---|---|")
    for part, v in M["ide_partes"].items():
        L.append("| %s | %.2f | %s | %s |" % (part, v["valor"], ", ".join("%s %d" % kv for kv in sorted(v["jugados"].items(), key=lambda kv: -kv[1])),
                                             ", ".join("%s %d" % kv for kv in sorted(v["ganados"].items(), key=lambda kv: -kv[1]))))
    L.append("\nLos planes que más ganan: " + ", ".join("`%s` %d" % kv for kv in ide["plan"]["top"]) + "\n")
    L.append("| Pueblo | Planes que ganan / jugados | Estilos ≥ 40 %% (≥ %s partidas) | Los que más ganan |\n|---|---|---|---|" % M["min_n"])
    for c, v in M["planes_por_pueblo"].items():
        L.append("| %s | %d / %d | %s | %s |" % (c, v["planes_que_ganan"], v["planes_jugados"], ", ".join(v["estilos_40"]) or "—",
                                             ", ".join("`%s` %d/%d" % (k, w[0], w[1]) for k, w in v["top"])))
    if M["por_terreno"]:
        L.append("\n**Apertura del ganador por terreno:** " + " · ".join("%s: %s" % (t, ", ".join("%s %d" % kv for kv in sorted(c.items(), key=lambda kv: -kv[1]))) for t, c in M["por_terreno"].items()) + "\n")
    L.append("## Hitos elegidos\n")
    L.append("| Pueblo | Edad | Opción A | elegida | Opción B | elegida |\n|---|---|---|---|---|---|")
    for civ, age, a, na, b, nb, n in M["hitos"]["filas"]:
        L.append("| %s | %s | %s | %s | %s | %s |" % (civ, age, a, pct(na, n), b, pct(nb, n)))
    p = M["peleas"]
    L.append("\n## Peleas, incursiones, expansiones y maravillas\n")
    L.append("- Racimos de muertes por partida: %s · por tipo: %s" % (p["por_partida"], ", ".join("%s %d" % kv for kv in sorted(p["tipos"].items()))))
    L.append("- Dónde (sin escaramuzas): %s" % ", ".join("%s %d" % kv for kv in sorted(p["zonas"].items())))
    L.append("- Incursiones por jugador: %s · aldeanos muertos en ellas por jugador: %s" % (p["incursiones_por_jugador"], p["aldeanos_en_incursiones_por_jugador"]))
    L.append("- Expansiones (centros nuevos) por jugador: %s" % M["expansiones_por_jugador"])
    L.append("- Maravillas: %d empezadas, %d terminadas" % (M["maravillas"]["empezadas"], M["maravillas"]["terminadas"]))
    return "\n".join(L) + "\n"


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    opt = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--") and "=" in a)
    if not args:
        print(__doc__); sys.exit(1)
    out = opt.get("salida", ".")
    os.makedirs(out, exist_ok=True)
    cfg = json.load(open("data/diversidad.json"))
    games = load(args)
    if not games:
        print("sin partidas"); sys.exit(1)
    M = metrics(games, cfg)
    made = charts(games, M, out, cfg.get("aoe4", {}).get("duracion_mediana", 2220))
    md = report(games, M, made, opt.get("titulo", "Diversidad estratégica"))
    open(os.path.join(out, "informe.md"), "w").write(md)
    json.dump(M, open(os.path.join(out, "metricas.json"), "w"), ensure_ascii=False, indent=1, default=str)
    print(md)


if __name__ == "__main__":
    main()
