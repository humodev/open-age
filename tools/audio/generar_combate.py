#!/usr/bin/env python3
"""Sonidos de combate, de los edificios, del trabajo y de la selección por tipo (proceso/72-combate-y-niebla).

Uso:  python3 tools/audio/generar_combate.py [--solo=combate|elegir]
Sale: assets/audio/combate/*.ogg     golpes por material, tiros, impactos, edificios, derrumbe y bucles de trabajo
      assets/audio/civ/<civ>/<civ>_elegir_{distancia,montado,asedio}.ogg   elegir por tipo de tropa
      assets/audio/ui/ui_elegir_{distancia,montado,asedio}.ogg             los genéricos
      tools/audio/medidas_combate.json

Todo sintetizado (obra propia, CC0) con tools/audio/dsp.py e instrumentos.py; semillas fijas, sale igual.
Elegir por tipo sigue las reglas de 4h (proceso/24-tras-la-segunda-ronda/4h-sonido-con-respeto.md): los
mismos instrumentos que los clics de elegir de cada pueblo (generar_respuesta.py), sin kebero ni ching en los
clics, sin mbaraka, takuapu, begena ni berimbau. No hay voces: un golpe o dos notas sueltas, sin imitar toques.
"""
from __future__ import annotations

import json
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import instrumentos as ins  # noqa: E402
from dsp import (SR, bandpass, expdecay, export, fade, highpass, lowpass, modal, noise, place, reverb,  # noqa: E402
                 silence, trim_tail)
from generar_sonidos import BATI, MIM, PAL, TRU_F0, D5, E5, _pg  # noqa: E402

KULL = 247.0  # kull-kull (4h): ya no está en generar_sonidos desde C-53 a

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
COMBATE = os.path.join(RAIZ, "assets", "audio", "combate")
CIV = os.path.join(RAIZ, "assets", "audio", "civ")
UI = os.path.join(RAIZ, "assets", "audio", "ui")

# Sonoridad: los golpes del mundo, cortos, se ajustan por pico (export); los bucles, por LUFS.
NIVEL = {"golpe": -20.0, "tiro": -21.0, "impacto": -22.0, "edificio": -20.0, "derrumbe": -16.0,
         "trabajo": -24.0, "elegir": -22.0}


def _env(n: int, tau: float, att: float = 0.001) -> np.ndarray:
    return expdecay(n, tau, att)


def _ruido(dur: float, seed: int, lo: float, hi: float, tau: float, att: float = 0.001) -> np.ndarray:
    x = bandpass(noise(dur, seed), lo, hi, 2)
    return x * _env(len(x), tau, att)


def _corto(x: np.ndarray, fout: float = 0.04) -> np.ndarray:
    x = fade(x, 0.0, fout)
    try:
        return trim_tail(x)
    except ValueError:  # lo que queda es más corto que el fundido de trim_tail
        return trim_tail(x, fout=0.01)


# ---------------------------------------------------------------- golpes por material

def golpe_metal(seed: int, f: float) -> np.ndarray:
    """Hoja contra hoja o contra un escudo con borde de metal: modos inarmónicos altos y un chasquido."""
    d = 0.5
    modos = [(f, 1.0, 0.09), (f * 2.76, 0.6, 0.06), (f * 5.4, 0.35, 0.035), (f * 8.9, 0.2, 0.02), (f * 1.52, 0.3, 0.12)]
    x = modal(d, modos, seed)
    x += _ruido(d, seed + 1, 2500, 9000, 0.006) * 0.8
    x += _ruido(d, seed + 2, 300, 1200, 0.02) * 0.35  # el cuerpo del golpe
    return _corto(reverb(x, 0.12, 0.18, seed=seed + 3))


def golpe_madera(seed: int, f: float) -> np.ndarray:
    """Macana, maza o asta contra asta o escudo de cuero y madera: seco, medio grave."""
    d = 0.3
    x = modal(d, [(f, 1.0, 0.04), (f * 2.3, 0.5, 0.02), (f * 4.1, 0.2, 0.01)], seed)
    x += _ruido(d, seed + 1, 800, 4000, 0.008) * 0.6
    x += lowpass(noise(d, seed + 2), 300, 2) * _env(int(d * SR), 0.03) * 0.5
    return _corto(reverb(x, 0.1, 0.15, seed=seed + 3))


def golpe_cuerpo(seed: int) -> np.ndarray:
    """Golpe sordo contra ropa acolchada (el algodón del unku, el cuero): sin nada que sangre."""
    d = 0.3
    x = lowpass(noise(d, seed), 420, 2) * _env(int(d * SR), 0.045, 0.002)
    x += modal(d, [(95, 0.6, 0.05), (170, 0.3, 0.03)], seed + 1)
    x += _ruido(d, seed + 2, 1200, 3500, 0.01) * 0.25  # el roce de la tela
    return _corto(x)


def golpe_piedra(seed: int, f: float) -> np.ndarray:
    """Contra la piedra: un toc duro y la gravilla que se suelta."""
    d = 0.45
    x = modal(d, [(f, 1.0, 0.025), (f * 2.9, 0.4, 0.015), (f * 6.3, 0.2, 0.008)], seed)
    x += _ruido(d, seed + 1, 1500, 7000, 0.012) * 0.7
    grava = silence(d)
    r = np.random.default_rng(seed + 2)
    for i in range(9):
        g = _ruido(0.03, seed + 10 + i, 2500, 9000, 0.004) * r.uniform(0.15, 0.4)
        grava = place(grava, g, 0.04 + r.uniform(0, 0.3))
    return _corto(reverb(x + grava, 0.12, 0.2, seed=seed + 3))


# ---------------------------------------------------------------- tiros

def tiro_jabalina(seed: int) -> np.ndarray:
    """El brazo y el asta que cortan el aire: un soplo grave que pasa."""
    d = 0.45
    n = int(d * SR)
    t = np.arange(n) / SR
    env = np.exp(-((t - 0.12) / 0.07) ** 2)
    x = bandpass(noise(d, seed), 250, 1500, 2) * env
    x += _ruido(d, seed + 1, 600, 2500, 0.02) * 0.2
    return _corto(x)


def tiro_honda(seed: int) -> np.ndarray:
    """La honda que gira dos veces y suelta: zumbido que sube y un chasquido."""
    d = 0.5
    n = int(d * SR)
    t = np.arange(n) / SR
    giro = 0.5 + 0.5 * np.sin(2 * np.pi * (5 + 10 * t) * t)
    env = np.clip(t / 0.25, 0, 1) * np.exp(-np.clip(t - 0.3, 0, None) / 0.04)
    x = bandpass(noise(d, seed), 400, 2200, 2) * giro * env
    x = place(x, _ruido(0.05, seed + 1, 2000, 8000, 0.004) * 0.6, 0.3)
    return _corto(x)


def tiro_arcabuz(seed: int) -> np.ndarray:
    """Arcabuz de mecha: el chispazo de la cazoleta y el estampido, con eco de campo abierto."""
    d = 1.4
    x = silence(d)
    x = place(x, _ruido(0.06, seed, 3000, 9000, 0.008) * 0.3, 0.0)  # la cazoleta
    bang = lowpass(noise(0.6, seed + 1), 2200, 2) * _env(int(0.6 * SR), 0.06, 0.0005)
    bang += modal(0.6, [(62, 1.2, 0.12), (110, 0.6, 0.06)], seed + 2)
    x = place(x, bang, 0.035)
    return _corto(reverb(x, 0.35, 0.6, seed=seed + 3, damp_hz=3000), 0.2)


def tiro_asedio(seed: int) -> np.ndarray:
    """Brazo del mangonel (de tracción o de contrapeso) que golpea el tope: crujido de madera y golpe grave."""
    d = 1.0
    x = silence(d)
    cruje = silence(0.25)
    r = np.random.default_rng(seed)
    for i in range(10):
        cruje = place(cruje, modal(0.04, [(r.uniform(350, 700), 0.5, 0.01)], seed + 10 + i), i * 0.022)
    x = place(x, cruje * 0.5, 0.0)
    x = place(x, modal(0.6, [(70, 1.0, 0.12), (150, 0.5, 0.06), (320, 0.3, 0.03)], seed + 1), 0.25)
    x = place(x, _ruido(0.4, seed + 2, 200, 1500, 0.08) * 0.5, 0.25)
    return _corto(reverb(x, 0.2, 0.35, seed=seed + 3), 0.15)


# ---------------------------------------------------------------- impactos

def impacto_piedra(seed: int) -> np.ndarray:
    d = 0.35
    x = lowpass(noise(d, seed), 900, 2) * _env(int(d * SR), 0.03)
    x += modal(d, [(140, 0.6, 0.04), (420, 0.3, 0.015)], seed + 1)
    x += _ruido(d, seed + 2, 2000, 6000, 0.015) * 0.3
    return _corto(x)


def impacto_bala(seed: int) -> np.ndarray:
    d = 0.25
    x = _ruido(d, seed, 1500, 8000, 0.006) * 0.9
    x += lowpass(noise(d, seed + 1), 500, 2) * _env(int(d * SR), 0.02) * 0.5
    return _corto(x)


def impacto_asedio(seed: int) -> np.ndarray:
    """La piedra grande cae: golpe que retumba y tierra que llueve."""
    d = 1.6
    x = silence(d)
    golpe = lowpass(noise(0.8, seed), 350, 2) * _env(int(0.8 * SR), 0.12, 0.002) * 1.4
    golpe += modal(0.8, [(48, 1.0, 0.2), (90, 0.5, 0.1)], seed + 1)
    x = place(x, golpe, 0.0)
    r = np.random.default_rng(seed + 2)
    for i in range(22):
        g = _ruido(0.05, seed + 20 + i, 1200, 6000, 0.008) * r.uniform(0.08, 0.3)
        x = place(x, g, 0.08 + r.uniform(0, 0.9) ** 1.6)
    return _corto(reverb(x, 0.25, 0.5, seed=seed + 3, damp_hz=3500), 0.25)


# ---------------------------------------------------------------- edificios

def edificio_madera(seed: int) -> np.ndarray:
    """Golpe contra postes y paja: madera grande que retumba, la paja que se sacude."""
    d = 0.6
    x = modal(d, [(110, 1.0, 0.08), (240, 0.5, 0.04), (520, 0.25, 0.02)], seed)
    x += _ruido(d, seed + 1, 1500, 6000, 0.08, 0.01) * 0.25
    return _corto(reverb(x, 0.15, 0.3, seed=seed + 2))


def edificio_piedra(seed: int) -> np.ndarray:
    d = 0.6
    x = modal(d, [(85, 0.8, 0.05), (300, 0.4, 0.02)], seed)
    x += lowpass(noise(d, seed + 1), 700, 2) * _env(int(d * SR), 0.05) * 0.7
    r = np.random.default_rng(seed + 2)
    for i in range(10):
        x = place(x, _ruido(0.03, seed + 10 + i, 2500, 8000, 0.004) * r.uniform(0.1, 0.3), 0.05 + r.uniform(0, 0.35))
    return _corto(reverb(x, 0.15, 0.3, seed=seed + 3))


def derrumbe(seed: int) -> np.ndarray:
    """Se viene abajo: crujido, un rugido grave que crece y cae, piedras y vigas que golpean."""
    d = 3.2
    n = int(d * SR)
    t = np.arange(n) / SR
    env = np.clip(t / 0.35, 0, 1) * np.exp(-np.clip(t - 0.5, 0, None) / 0.8)
    x = lowpass(noise(d, seed), 260, 3) * env * 1.4
    r = np.random.default_rng(seed + 1)
    for i in range(30):
        at = 0.15 + r.uniform(0, 1.0) ** 1.4 * 2.2
        if r.uniform() < 0.5:
            g = modal(0.3, [(r.uniform(70, 200), 0.7, 0.05), (r.uniform(300, 700), 0.3, 0.02)], seed + 40 + i)
        else:
            g = _ruido(0.12, seed + 40 + i, 900, 6000, 0.02)
        x = place(x, g * r.uniform(0.2, 0.7), at)
    return _corto(reverb(x, 0.3, 0.7, seed=seed + 2, damp_hz=3000), 0.5)


# ---------------------------------------------------------------- bucles de trabajo

def _bucle(dur: float, golpes: list[tuple[float, np.ndarray]]) -> np.ndarray:
    """Pone cada golpe en su momento y suma la cola que pasa del final al principio: el bucle no salta."""
    n = int(dur * SR)
    buf = np.zeros(n * 2)
    for at, g in golpes:
        i = int(at * SR)
        buf[i:i + len(g)] += g[:max(0, len(buf) - i)]
    out = buf[:n] + buf[n:]
    return out


def _plegar(x: np.ndarray, dur: float) -> np.ndarray:
    """La cola de la reverberación que pasa del largo del bucle vuelve al principio."""
    n = int(dur * SR)
    out = x[:n].copy()
    resto = x[n:]
    while len(resto):
        k = min(n, len(resto))
        out[:k] += resto[:k]
        resto = resto[k:]
    return out


def _tiempos(dur: float, seed: int, base: float, jitter: float, voces: int) -> list[float]:
    """Varios aldeanos que trabajan a su ritmo: golpes con período parecido y desfasados."""
    r = np.random.default_rng(seed)
    ts = []
    for v in range(voces):
        per = base * r.uniform(0.9, 1.12)
        t = r.uniform(0, per)
        while t < dur:
            ts.append(t)
            t += per * r.uniform(1 - jitter, 1 + jitter)
    return sorted(ts)


def trabajo_hacha(seed: int) -> np.ndarray:
    dur = 6.0
    r = np.random.default_rng(seed)
    golpes = []
    for i, at in enumerate(_tiempos(dur, seed, 1.1, 0.12, 3)):
        g = modal(0.25, [(r.uniform(190, 260), 1.0, 0.03), (r.uniform(600, 800), 0.4, 0.012)], seed + 100 + i)
        g += _ruido(0.25, seed + 300 + i, 1200, 5000, 0.01) * 0.6
        golpes.append((at, g * r.uniform(0.5, 1.0)))
    return _plegar(reverb(_bucle(dur, golpes), 0.2, 0.4, seed=seed + 1), dur)


def trabajo_pico(seed: int) -> np.ndarray:
    dur = 6.0
    r = np.random.default_rng(seed)
    golpes = []
    for i, at in enumerate(_tiempos(dur, seed, 1.3, 0.1, 3)):
        g = golpe_piedra(seed + 100 + i, r.uniform(900, 1400)) * r.uniform(0.4, 0.9)
        golpes.append((at, g))
    return _plegar(reverb(_bucle(dur, golpes), 0.15, 0.35, seed=seed + 1), dur)


def trabajo_azada(seed: int) -> np.ndarray:
    """La azada (o la taclla) que entra en la tierra y la arrastra, y el roce de las plantas."""
    dur = 6.0
    r = np.random.default_rng(seed)
    golpes = []
    for i, at in enumerate(_tiempos(dur, seed, 1.6, 0.15, 2)):
        g = lowpass(noise(0.4, seed + 100 + i), 700, 2) * _env(int(0.4 * SR), 0.05, 0.004)
        raspa = bandpass(noise(0.35, seed + 200 + i), 900, 3500, 2) * np.hanning(int(0.35 * SR)) * 0.25
        g = place(g, raspa, 0.06)
        golpes.append((at, g * r.uniform(0.6, 1.0)))
    hojas = bandpass(noise(dur, seed + 7), 2000, 7000, 2) * 0.03
    return _bucle(dur, golpes) + hojas


def trabajo_martillo(seed: int) -> np.ndarray:
    dur = 6.0
    r = np.random.default_rng(seed)
    golpes = []
    for i, at in enumerate(_tiempos(dur, seed, 0.75, 0.1, 3)):
        f = r.uniform(380, 520)
        g = modal(0.2, [(f, 1.0, 0.025), (f * 2.4, 0.4, 0.01)], seed + 100 + i)
        g += _ruido(0.2, seed + 300 + i, 1500, 6000, 0.006) * 0.5
        golpes.append((at, g * r.uniform(0.45, 1.0)))
    return _plegar(reverb(_bucle(dur, golpes), 0.2, 0.35, seed=seed + 1), dur)


COMBATE_SONIDOS = {
    "golpe_metal_1": ("golpe", lambda: golpe_metal(7000, 1450)),
    "golpe_metal_2": ("golpe", lambda: golpe_metal(7010, 1720)),
    "golpe_metal_3": ("golpe", lambda: golpe_metal(7020, 1280)),
    "golpe_madera_1": ("golpe", lambda: golpe_madera(7100, 330)),
    "golpe_madera_2": ("golpe", lambda: golpe_madera(7110, 410)),
    "golpe_cuerpo_1": ("golpe", lambda: golpe_cuerpo(7200)),
    "golpe_piedra_1": ("golpe", lambda: golpe_piedra(7300, 1100)),
    "golpe_piedra_2": ("golpe", lambda: golpe_piedra(7310, 1300)),
    "tiro_jabalina_1": ("tiro", lambda: tiro_jabalina(7400)),
    "tiro_jabalina_2": ("tiro", lambda: tiro_jabalina(7410)),
    "tiro_honda_2": ("tiro", lambda: tiro_honda(7420)),
    "tiro_arcabuz_1": ("tiro", lambda: tiro_arcabuz(7430)),
    "tiro_arcabuz_2": ("tiro", lambda: tiro_arcabuz(7440)),
    "tiro_asedio_1": ("tiro", lambda: tiro_asedio(7450)),
    "impacto_piedra_1": ("impacto", lambda: impacto_piedra(7500)),
    "impacto_piedra_2": ("impacto", lambda: impacto_piedra(7510)),
    "impacto_bala_1": ("impacto", lambda: impacto_bala(7520)),
    "impacto_bala_2": ("impacto", lambda: impacto_bala(7530)),
    "impacto_asedio_1": ("derrumbe", lambda: impacto_asedio(7540)),
    "impacto_asedio_2": ("derrumbe", lambda: impacto_asedio(7550)),
    "edificio_madera_1": ("edificio", lambda: edificio_madera(7600)),
    "edificio_madera_2": ("edificio", lambda: edificio_madera(7610)),
    "edificio_piedra_1": ("edificio", lambda: edificio_piedra(7620)),
    "edificio_piedra_2": ("edificio", lambda: edificio_piedra(7630)),
    "derrumbe_2": ("derrumbe", lambda: derrumbe(7700)),
    "trabajo_hacha_loop": ("trabajo", lambda: trabajo_hacha(7800)),
    "trabajo_pico_loop": ("trabajo", lambda: trabajo_pico(7810)),
    "trabajo_azada_loop": ("trabajo", lambda: trabajo_azada(7820)),
    "trabajo_martillo_loop": ("trabajo", lambda: trabajo_martillo(7830)),
}


# ---------------------------------------------------------------- elegir por tipo de tropa
# distancia: una nota alta y corta (lo liviano); montado: dos golpes seguidos (el paso del animal);
# asedio: grave y largo (la madera pesada). Los mismos instrumentos que elegir_tropa de cada pueblo.

def _dos(a: np.ndarray, b: np.ndarray, sep: float, dur: float = 0.5) -> np.ndarray:
    buf = silence(dur)
    buf = place(buf, a, 0.0)
    return place(buf, b, sep)


def _toc(f: float, dur: float, seed: int, vel: float = 1.0) -> np.ndarray:
    x = modal(dur, [(f, 1.0, 0.05), (f * 2.7, 0.4, 0.025), (f * 5.1, 0.15, 0.012)], seed)
    clic = bandpass(noise(dur, seed + 1), 1500, 6000, 2) * expdecay(len(x), 0.004) * 0.3
    return (x + clic) * vel


GENERICOS = {
    "ui_elegir_distancia": lambda: _corto(_toc(1150, 0.12, 30, 0.7)),
    "ui_elegir_montado": lambda: _corto(_dos(_toc(560, 0.1, 31, 0.8), _toc(560, 0.12, 32, 0.7), 0.075, 0.3)),
    "ui_elegir_asedio": lambda: _corto(_toc(120, 0.4, 33, 1.0), 0.1),
}

ELEGIR = {
    "tawantinsuyu": {
        "distancia": lambda: _corto(ins.quena(E5 * 1.5, 0.1, seed=3601, vel=0.75)),
        "montado": lambda: _corto(_dos(ins.siku(D5, 0.08, seed=3602, vel=0.75), ins.siku(D5, 0.12, seed=3603, vel=0.7), 0.08)),
        "asedio": lambda: _corto(ins.wankara(0.4, seed=3604, vel=0.85), 0.1),
    },
    "mapuches": {
        "distancia": lambda: _corto(ins.kull_kull(KULL * 2, 0.08, seed=3611, vel=0.65)),
        "montado": lambda: _corto(_dos(ins.kakelkultrun(0.12, seed=3612, vel=0.6, centro=False), ins.kakelkultrun(0.14, seed=3613, vel=0.55, centro=False), 0.08)),
        "asedio": lambda: _corto(ins.trutruka(TRU_F0, 3, 0.3, seed=3614, vel=0.7), 0.1),
    },
    "guaranies": {
        "distancia": lambda: _corto(ins.mimby(MIM["A5"], 0.09, seed=3621, vel=0.6)),
        "montado": lambda: _corto(_dos(ins.angu_apu(False, 0.1, seed=3622, vel=0.75), ins.angu_apu(False, 0.13, seed=3623, vel=0.7), 0.08)),
        "asedio": lambda: _corto(ins.angu_apu(True, 0.45, seed=3624, vel=0.95), 0.1),
    },
    "etiopia": {
        "distancia": lambda: _corto(ins.krar(BATI["A"] * 2, 0.14, seed=3631, vel=0.7)),
        "montado": lambda: _corto(_dos(ins.krar(BATI["D5"], 0.09, seed=3632, vel=0.75), ins.krar(BATI["D5"], 0.13, seed=3633, vel=0.7), 0.075)),
        "asedio": lambda: _corto(ins.masenqo([(0.0, BATI["A3"] / 2 * 2)], 0.35, seed=3634, vel=0.8), 0.1),
    },
    "palmares": {
        "distancia": lambda: _corto(ins.kisanji(PAL["C5"], 0.18, seed=3641, vel=0.7)),
        "montado": lambda: _corto(_dos(ins.ngongi(False, 0.1, seed=3642, vel=0.6), ins.ngongi(False, 0.13, seed=3643, vel=0.55), 0.08)),
        "asedio": lambda: _corto(ins.marimba(PAL["G3"] / 2 * 2, 0.45, seed=3644, vel=0.85), 0.1),
    },
    "ayutthaya": {
        "distancia": lambda: _corto(ins.ranat(_pg(11), 0.12, seed=3651, vel=0.75)),
        "montado": lambda: _corto(_dos(ins.ranat(_pg(7), 0.08, seed=3652, vel=0.75), ins.ranat(_pg(7), 0.11, seed=3653, vel=0.7), 0.075)),
        "asedio": lambda: _corto(ins.khong(_pg(0) / 2, 0.45, seed=3654, vel=0.8), 0.12),
    },
}


def main(argv: list[str]) -> None:
    solo = ""
    for a in argv:
        if a.startswith("--solo="):
            solo = a.split("=", 1)[1]
    filas = []
    if solo in ("", "combate"):
        for nombre, (clase, fn) in COMBATE_SONIDOS.items():
            filas.append(export(fn(), os.path.join(COMBATE, f"{nombre}.ogg"), NIVEL[clase]))
    if solo in ("", "elegir"):
        for nombre, fn in GENERICOS.items():
            filas.append(export(fn(), os.path.join(UI, f"{nombre}.ogg"), NIVEL["elegir"]))
        for civ, sons in ELEGIR.items():
            for tipo, fn in sons.items():
                filas.append(export(fn(), os.path.join(CIV, civ, f"{civ}_elegir_{tipo}.ogg"), NIVEL["elegir"]))
    for f in filas:
        f["archivo"] = os.path.relpath(f["archivo"], RAIZ)
        f["bytes"] = os.path.getsize(os.path.join(RAIZ, f["archivo"]))
        print(f)
    with open(os.path.join(os.path.dirname(__file__), "medidas_combate.json"), "w", encoding="utf-8") as fh:
        json.dump(sorted(filas, key=lambda f: f["archivo"]), fh, ensure_ascii=False, indent=1)
    print("total:", sum(f["bytes"] for f in filas), "bytes en", len(filas), "archivos")


if __name__ == "__main__":
    main(sys.argv[1:])
