#!/usr/bin/env python3
"""La prueba de lectura a ciegas de proceso/118, otra vez, con los estandartes de tela (sin el mástil).

    python3 proceso/121-estandartes-y-emblema/lectura.py capturas     las 24 tomas (como 118 «despues»)
    python3 proceso/121-estandartes-y-emblema/lectura.py recortes     24 recortes en grises, barajados
    python3 proceso/121-estandartes-y-emblema/lectura.py puntaje      pruebas/lectura.json → lectura.md
    python3 proceso/121-estandartes-y-emblema/lectura.py hoja         la hoja en grises (img/hoja_lectura_grises.jpg)

Las mismas tomas que `proceso/118-siluetas/capturas.py despues` (base completa en la edad IV, semilla
112, `--equipo_neutro`, cámara de juego, los campos de tiro nuevos con `--como`), con el lanzador de esta
etapa. Los recortes, la escala de grises y el puntaje son los de 118 (hoja.py y puntaje.py); la clave
queda en el scratchpad para que la prueba sea a ciegas.
"""
import json
import os
import random
import subprocess
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
R = AQUI.parents[1]
SCR = Path(os.environ.get("SCR121", "/tmp/claude-1000/-home-humodev--01-Projects-open-age/481c6f08-db17-4268-bf0b-14788944cecc/scratchpad/c121"))
os.environ["SCR118"] = str(SCR / "l118")
sys.path.insert(0, str(R / "proceso" / "118-siluetas"))
import capturas as C118  # noqa: E402
import hoja as H118  # noqa: E402

FASE = "despues"


def capturas():
    for papel in C118.PAPELES:
        for civ in C118.PUEBLOS:
            d = H118.SCR / FASE
            d.mkdir(parents=True, exist_ok=True)
            png = d / f"{papel}_{civ}.png"
            if png.exists():
                continue
            tipo = C118.PAPELES[papel].get(civ, papel)
            extra = []
            if (papel, civ) in C118.COMO:
                tipo, como = C118.COMO[(papel, civ)]
                extra = [f"--como={como}"]
            cmd = [str(AQUI / "lanzar.sh"), "240", "godot", "--path", str(R), "--", f"--civ={civ}", "--terreno=llano",
                   "--seed=112", "--nofog", "--mute", f"--shot={png}", "--shot-at=5", "--demo=base_completa",
                   "--equipo_neutro", f"--tipos={tipo}", C118.CAM] + extra
            r = subprocess.run(cmd, capture_output=True, text=True, cwd=R)
            print(papel, civ, "OK" if png.exists() else "FALLÓ " + r.stderr[-400:], flush=True)


def recortes():
    d = SCR / "prueba_121"
    d.mkdir(parents=True, exist_ok=True)
    items = [(p, c) for p in H118.PAPELES for c, _ in H118.PUEBLOS]
    random.Random(121).shuffle(items)
    clave = {}
    for i, (p, c) in enumerate(items):
        n = f"{i + 1:02d}.png"
        H118.gris(H118.recorte(FASE, p, c)).save(d / n)
        clave[n] = {"papel": p, "pueblo": c}
    (SCR / "clave_121.json").write_text(json.dumps(clave, ensure_ascii=False, indent=1))
    print(d, len(items), "recortes")


def puntaje():
    clave = json.loads((SCR / "clave_121.json").read_text())
    resp = json.loads((AQUI / "pruebas" / "lectura.json").read_text())
    nombre = {"centro": "centro", "cuartel": "cuartel", "tiro": "campo de tiro", "casa": "casa"}
    ok, por, err = 0, {}, []
    for n, c in sorted(clave.items()):
        k = n.split(".")[0]
        r = resp.get(k, {})
        bien = r.get("papel") == c["papel"]
        ok += bien
        por.setdefault(c["papel"], [0, 0])
        por[c["papel"]][0] += bien
        por[c["papel"]][1] += 1
        if not bien:
            err.append(f"| {k} | {c['pueblo']} | {nombre[c['papel']]} | {nombre.get(r.get('papel'), r.get('papel'))} | {r.get('seguridad', '')} | {r.get('por_que', '')} |")
    seg = [float(r.get("seguridad", 0)) for r in resp.values()]
    cen = [r for n, r in resp.items() if clave.get(n + ".png", {}).get("papel") == "centro"]
    L = ["# Prueba de lectura · proceso 121 (estandartes de tela, sin mástil)", "",
         f"**{ok} de {len(clave)} ({100 * ok // len(clave)} %)** · seguridad media {sum(seg) / max(len(seg), 1):.2f} (1 adivina, 3 seguro)", "",
         "| Papel | Aciertos |", "|---|---|"] + [f"| {nombre[p]} | {a} de {t} |" for p, (a, t) in por.items()]
    L += ["", "Los centros, en sus palabras:", ""] + [f"- {r.get('por_que', '')} (seguridad {r.get('seguridad', '')})" for r in cen]
    L += ["", "Errores:", "", "| Recorte | Pueblo | Era | Dijo | Seguridad (1–3) | Por qué (sus palabras) |", "|---|---|---|---|---|---|"] + err
    (AQUI / "pruebas" / "lectura.md").write_text("\n".join(L) + "\n")
    print("\n".join(L))


def hoja():
    H118.AQUI = AQUI  # guarda en proceso/121/img
    H118.NOMBRES[FASE] = H118.NOMBRES["despues"]
    H118.hoja(FASE, gris_=True, papeles=("centro", "cuartel", "tiro"))
    src = AQUI / "img" / f"hoja_{FASE}_grises.jpg"
    if src.exists():
        src.rename(AQUI / "img" / "hoja_lectura_grises.jpg")


if __name__ == "__main__":
    {"capturas": capturas, "recortes": recortes, "puntaje": puntaje, "hoja": hoja}[sys.argv[1]]()
