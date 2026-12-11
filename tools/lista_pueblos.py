#!/usr/bin/env python3
"""Arma docs/lista-pueblos.md: los edificios, hitos y unidades de cada pueblo, con el nombre que ve
el jugador, la edad, el rol común y la descripción histórica de los datos, para buscar imágenes de
referencia. Lo marcado [verificar] en los datos queda marcado. Uso: python3 tools/lista_pueblos.py
"""
import json
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
DATA = RAIZ / "data"
SALIDA = RAIZ / "docs" / "lista-pueblos.md"

JUGABLES = ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]
ROMANOS = {1: "I", 2: "II", 3: "III", 4: "IV"}


def cargar(p):
    return json.loads((DATA / p).read_text(encoding="utf-8"))


BASE_E = cargar("edificios.json")
BASE_U = cargar("unidades.json")


def limpio(s):
    return " ".join(str(s or "").split()).replace("|", "/")


def edificio(civ, k):
    """El edificio `k` como lo ve ese pueblo: lo propio pisa lo común."""
    out = dict(BASE_E.get(k, {}))
    out.update(civ.get("edificios_nuevos", {}).get(k, {}))
    out.update(civ.get("edificios", {}).get(k, {}))
    out["_propio"] = k in civ.get("edificios_nuevos", {}) or k not in BASE_E
    out["_comun"] = BASE_E.get(k, {}).get("nombre", out.get("nombre_comun", ""))
    return out


def unidad(civ, k):
    out = dict(BASE_U.get(k, {}))
    out.update(civ.get("unidades_nuevas", {}).get(k, {}))
    out.update(civ.get("unidades", {}).get(k, {}))
    out["_propio"] = k in civ.get("unidades_nuevas", {}) or k not in BASE_U
    out["_comun"] = BASE_U.get(k, {}).get("nombre", out.get("nombre_comun", ""))
    return out


def fila(clave, d):
    nombre = limpio(d.get("nombre", clave))
    comun = limpio(d.get("_comun", ""))
    rol = "propio" if d.get("_propio") else (comun if comun and comun != nombre else "común")
    edad = ROMANOS.get(int(d.get("edad_min", 1) or 1), "")
    desc = limpio(d.get("desc", ""))
    ver = " ⚠" if "verificar" in (nombre + desc).lower() else ""
    return f"| **{nombre}**{ver} | {rol} | {edad} | {desc} |"


def seccion(clave_civ):
    civ = cargar(f"civs/{clave_civ}.json")
    out = [f"## {civ.get('nombre', clave_civ)}", ""]
    if civ.get("region") or civ.get("descripcion"):
        out += [f"*{limpio(civ.get('region', ''))}* — {limpio(civ.get('descripcion', ''))}", ""]

    out += ["### Edificios", "", "| Nombre | Rol | Edad | Base histórica (de los datos) |", "|---|---|---|---|"]
    vistos = set()
    for k in civ.get("construye", []):
        if k in vistos or k.startswith("_"):
            continue
        vistos.add(k)
        out.append(fila(k, edificio(civ, k)))

    hitos = civ.get("hitos", [])
    if hitos:
        out += ["", "### Hitos (dos a elegir por edad)", "", "| Nombre | Edad | Base histórica |", "|---|---|---|"]
        for i, par in enumerate(hitos):
            for k in par:
                d = edificio(civ, k)
                nombre = limpio(d.get("nombre", k))
                ver = " ⚠" if "verificar" in (nombre + str(d.get("desc", ""))).lower() else ""
                out.append(f"| **{nombre}**{ver} | {ROMANOS.get(i + 2, '')} | {limpio(d.get('desc', ''))} |")

    us = []
    for lista in civ.get("produce", {}).values():
        us += [u for u in lista if u not in us]
    us += [u for u in civ.get("unidades_nuevas", {}) if u not in us]
    us += [u for u in civ.get("unidades", {}) if u not in us]
    out += ["", "### Unidades", "", "| Nombre | Rol | Edad | Base histórica (de los datos) |", "|---|---|---|---|"]
    for k in us:
        out.append(fila(k, unidad(civ, k)))
    out.append("")
    return out


def main():
    rivales = sorted(p.stem for p in (DATA / "civs").glob("*.json") if p.stem not in JUGABLES)
    out = [
        "# Edificios, hitos y unidades por pueblo",
        "",
        "Lista generada desde los datos del juego (`python3 tools/lista_pueblos.py`), para buscar imágenes históricas "
        "de referencia. **Rol:** «propio» si solo lo tiene ese pueblo; si no, el nombre común del rol (Cuartel, Lancero…). "
        "La columna de base histórica es la descripción que el juego usa hoy. ⚠ = marcado [verificar] por los historiadores.",
        "",
        "Pueblos jugables: " + ", ".join(f"[{cargar(f'civs/{c}.json').get('nombre', c)}](#{c})" for c in JUGABLES) + ".",
        "Rivales (solo IA y campañas): " + ", ".join(cargar(f"civs/{c}.json").get("nombre", c) for c in rivales) + ".",
        "",
    ]
    for c in JUGABLES:
        out += [f'<a id="{c}"></a>', ""] + seccion(c)
    out += ["---", "", "# Rivales (solo IA y campañas)", ""]
    for c in rivales:
        try:
            out += seccion(c)
        except Exception as e:  # un rival a medio armar no tumba la lista
            out += [f"## {c}", "", f"(no se pudo leer: {e})", ""]
    SALIDA.write_text("\n".join(out) + "\n", encoding="utf-8")
    print(f"{SALIDA.relative_to(RAIZ)}: {len(JUGABLES)} pueblos y {len(rivales)} rivales")


if __name__ == "__main__":
    main()
