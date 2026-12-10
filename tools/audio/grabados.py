#!/usr/bin/env python3
"""Sonidos grabados del juego (proceso/93-materiales-y-sonido).

De las bajadas crudas (fuera de git, /home/humodev/_01_Projects/raices_assets/audio/: OpenGameArt
CC0 y Wikimedia Commons CC0/CC BY, ver oga_bajar.py y commons_bajar.py) salen los OGG del juego en
assets/audio/grabado/: golpes por material, tiros, esfuerzo, el grito de carga y el gentío de la
pelea (hechos con gruñidos y gritos SIN palabras, superpuestos), derrumbe, galope, barrito, los
bucles de trabajo y los ambientes por bioma.

Mezcla: cada archivo se lleva a la sonoridad de su categoría (LUFS integrados, ITU-R BS.1770 con
el ebur128 de ffmpeg; los cortos se miden repetidos, porque el filtro necesita 400 ms) y con el
pico bajo −1 dBFS. Las medidas quedan en tools/audio/medidas_grabados.json y la lista de fuentes
en data/fuentes_assets.json (tipo "audio"). Semillas fijas: sale igual cada vez.
"""
import json
import os
import re
import subprocess
import tempfile

import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CRUDO = "/home/humodev/_01_Projects/raices_assets/audio/"
SAL = os.path.join(REPO, "assets", "audio", "grabado")
SR = 48000

# Sonoridad meta por categoría (LUFS), la de los sintetizados de proceso/72 de la misma categoría
# (tools/audio/medidas_combate.json: golpes −20 a −21, trabajo −24, derrumbe −15 a −17), así se
# pueden mezclar en la misma lista con el mismo db.
META = {"golpe": -20.5, "tiro": -22.0, "esfuerzo": -21.0, "carga": -18.0, "pelea": -24.0,
        "derrumbe": -16.0, "galope": -22.0, "barrito": -16.0, "trabajo": -24.0, "ambiente": -28.0}


def cargar(rel, mono=True):
    p = os.path.join(CRUDO, rel)
    cmd = ["ffmpeg", "-v", "error", "-i", p, "-f", "f32le", "-ar", str(SR), "-ac", "1" if mono else "2", "-"]
    x = np.frombuffer(subprocess.run(cmd, capture_output=True, check=True).stdout, np.float32).copy()
    return x if mono else x.reshape(-1, 2)


def golpe_fuerte(x, antes=0.03, despues=0.55):
    """El golpe más fuerte de una grabación con varios (ventana alrededor del pico)."""
    env = np.convolve(np.abs(x), np.ones(240) / 240, mode="same")
    i = int(np.argmax(env))
    a = max(0, i - int(antes * SR))
    return fundir(x[a:i + int(despues * SR)], 0.002, 0.06)


def recortar(x, umbral_db=-45.0):
    """Saca el silencio de las puntas."""
    lin = 10 ** (umbral_db / 20) * max(np.max(np.abs(x)), 1e-6)
    idx = np.where(np.abs(x) > lin)[0]
    if len(idx) == 0:
        return x
    return x[max(0, idx[0] - 200):idx[-1] + 2000]


def fundir(x, ent=0.005, sal=0.05):
    x = x.copy()
    n1, n2 = int(ent * SR), int(sal * SR)
    if n1 > 0:
        x[:n1] *= np.linspace(0, 1, n1)[:, None] if x.ndim == 2 else np.linspace(0, 1, n1)
    if n2 > 0 and n2 < len(x):
        x[-n2:] *= np.linspace(1, 0, n2)[:, None] if x.ndim == 2 else np.linspace(1, 0, n2)
    return x


def tono(x, r):
    """Cambia la altura (y el largo) por remuestreo: r > 1 más agudo."""
    n = int(len(x) / r)
    t = np.linspace(0, len(x) - 1, n)
    if x.ndim == 2:
        return np.stack([np.interp(t, np.arange(len(x)), x[:, c]) for c in range(2)], axis=1).astype(np.float32)
    return np.interp(t, np.arange(len(x)), x).astype(np.float32)


def paso_bajo(x, fc):
    """Filtro de un polo (lejanía)."""
    a = np.exp(-2 * np.pi * fc / SR)
    y = np.empty_like(x)
    acc = 0.0
    # vectorizado por bloques no hace falta: los bucles son cortos (≤ 20 s)
    for i in range(len(x)):
        acc = (1 - a) * x[i] + a * acc
        y[i] = acc
    return y


def sala(x, mezcla=0.25):
    """Una reverberación barata (ecos densos y apagados): da aire al gentío."""
    y = x.copy()
    rng = np.random.default_rng(3)
    for k in range(10):
        d = int(rng.uniform(0.02, 0.18) * SR)
        g = mezcla * (0.75 ** k)
        y[d:] += x[:-d] * g
    return y


def capas(largo_s, eventos):
    """Mezcla [(señal, t_s, ganancia)] en un lienzo de largo_s."""
    out = np.zeros(int(largo_s * SR), np.float32)
    for s, t, g in eventos:
        i = int(t * SR)
        if i >= len(out):
            continue
        n = min(len(s), len(out) - i)
        out[i:i + n] += s[:n] * g
    return out


def bucle(x, xf=0.4):
    """Bucle sin salto: la cola se funde con el principio."""
    n = int(xf * SR)
    cab, cola = x[:n].copy(), x[-n:].copy()
    w = np.linspace(0, 1, n)
    if x.ndim == 2:
        w = w[:, None]
    y = x[n:].copy()
    y[-n:] = cola * (1 - w) + cab * w
    return y


def lufs(wav):
    out = subprocess.run(["ffmpeg", "-v", "info", "-nostats", "-stream_loop", "6", "-i", wav, "-af", "ebur128=peak=true", "-f", "null", "-"],
                         capture_output=True, text=True).stderr
    m = re.findall(r"I:\s+(-?[\d.]+) LUFS", out)
    return float(m[-1]) if m else -70.0


def guardar(nombre, x, cat, estereo=False, calidad=3):
    os.makedirs(SAL, exist_ok=True)
    x = np.asarray(x, np.float32)
    with tempfile.TemporaryDirectory() as td:
        w = os.path.join(td, "a.wav")
        ch = 2 if x.ndim == 2 else 1
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", str(ch), "-i", "-", w],
                       input=x.tobytes(), check=True)
        medida = lufs(w)
        g = 10 ** ((META[cat] - medida) / 20)
        y = x * g
        pico = np.max(np.abs(y))
        if pico > 0.89:  # −1 dBFS: hasta 8 dB de más se redondean (tanh) y el resto se baja entero
            if pico > 0.89 * 2.5:
                y = y * (0.89 * 2.5 / pico)
            y = 0.89 * np.tanh(y / 0.89)
        dest = os.path.join(SAL, nombre + ".ogg")
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", str(ch), "-i", "-",
                        "-c:a", "libvorbis", "-q:a", str(calidad), dest], input=y.astype(np.float32).tobytes(), check=True)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", dest, w], check=True)
        final = lufs(w)
    r = {"archivo": os.path.relpath(dest, REPO), "categoria": cat, "meta_lufs": META[cat], "lufs": round(final, 1),
         "pico_dbfs": round(float(20 * np.log10(max(np.max(np.abs(y)), 1e-6))), 1), "duracion_s": round(len(y) / SR, 2),
         "bytes": os.path.getsize(dest)}
    print(nombre, r["lufs"], "LUFS", r["bytes"] // 1024, "KB")
    return r


Y = "oga/male-gruntyelling-sounds/x/yelling sounds/"


def main():
    rng = np.random.default_rng(93)
    med = []
    # --- golpes por material ---
    for i, n in enumerate([1, 3, 6, 8]):
        med.append(guardar("golpe_metal_%d" % (i + 1), golpe_fuerte(cargar("oga/20-sword-sound-effects-attacks-and-clashes/x/sword_clash.%d.ogg" % n)), "golpe"))
    for i, f in enumerate(["Axe Spear Haft on Haft.wav", "Spear Spear Haft on Haft.wav", "Mace Spear Haft.wav"]):
        med.append(guardar("golpe_madera_%d" % (i + 1), golpe_fuerte(cargar("oga/medieval-sound-effects-weapon-impacts/x/" + f)), "golpe"))
    for i, f in enumerate(["oga/3-melee-sounds/x/melee sounds/melee sound.wav", "oga/100-cc0-sfx/x/hit_03.ogg", "oga/100-cc0-sfx/x/hit_04.ogg"]):
        med.append(guardar("golpe_cuerpo_%d" % (i + 1), fundir(recortar(cargar(f)), 0.002, 0.05), "golpe"))
    # --- tiros: el silbido de la flecha ---
    for i, n in enumerate([7, 9, 3]):
        med.append(guardar("tiro_flecha_%d" % (i + 1), fundir(recortar(cargar("oga/swishes-sound-pack/x/swishes/swish-%d.wav" % n)), 0.002, 0.03), "tiro"))
    # --- esfuerzo: gruñidos sin palabras ---
    for i, n in enumerate([1, 2, 3, 4, 5, 6]):
        med.append(guardar("esfuerzo_%d" % (i + 1), fundir(recortar(cargar(Y + "3grunt%d.wav" % n)), 0.003, 0.08), "esfuerzo"))
    gritos = [recortar(cargar(Y + "%syell%d.wav" % (p, k))) for p, k in
              [("1", 1), ("1", 3), ("1", 5), ("1", 7), ("1", 9), ("1", 11), ("2", 1), ("2", 3), ("2", 5), ("3", 2), ("3", 4), ("3", 6), ("", 2), ("", 4), ("", 6)]]
    gru = [recortar(cargar(Y + "3grunt%d.wav" % n)) for n in range(1, 7)]
    # --- grito de carga: una tropa (14 voces superpuestas, alturas corridas), sin palabras ---
    for v in range(2):
        ev = []
        for k in range(14):
            s = tono(gritos[int(rng.integers(len(gritos)))], float(rng.uniform(0.86, 1.12)))
            ev.append((s, float(rng.uniform(0.0, 0.35)), float(rng.uniform(0.35, 0.7))))
        x = sala(capas(2.4, ev), 0.3)
        med.append(guardar("carga_%d" % (v + 1), fundir(x, 0.01, 0.5), "carga"))
    # --- gentío de la pelea en bucle (16 s): gritos y gruñidos lejos y choques sueltos ---
    choques = [golpe_fuerte(cargar("oga/20-sword-sound-effects-attacks-and-clashes/x/sword_clash.%d.ogg" % n)) for n in range(1, 11)]
    madera = [golpe_fuerte(cargar("oga/medieval-sound-effects-weapon-impacts/x/" + f)) for f in
              ["Axe Spear Haft on Haft.wav", "Spear Spear Haft on Haft.wav", "Mace Spear Haft.wav", "Dagger Axe Blade on Haft.wav"]]
    ev = []
    for k in range(70):
        s = tono((gritos + gru)[int(rng.integers(len(gritos) + len(gru)))], float(rng.uniform(0.8, 1.15)))
        ev.append((s, float(rng.uniform(0, 16.5)), float(rng.uniform(0.15, 0.45))))
    for k in range(55):
        s = tono((choques + madera)[int(rng.integers(len(choques) + len(madera)))], float(rng.uniform(0.85, 1.1)))
        ev.append((s, float(rng.uniform(0, 16.5)), float(rng.uniform(0.1, 0.3))))
    x = paso_bajo(sala(capas(17.0, ev), 0.45), 2600.0)
    med.append(guardar("pelea_bucle", bucle(x, 1.0), "pelea"))
    # --- derrumbe: astillas, caída y polvo de madera, con el crepitar del fuego al final ---
    for v, (a, b, c) in enumerate([("crack01", "wood_falling_01", "wood_breaking_01"), ("crack03", "wood_falling_05", "wood_breaking_02")]):
        cr = cargar("oga/35-wooden-crackshitsdestructions/x/wood_impact/%s.mp3.flac" % a)
        ca = cargar("oga/100-cc0-metal-and-wood-sfx/x/%s.ogg" % b)
        ro = cargar("oga/100-cc0-metal-and-wood-sfx/x/%s.ogg" % c)
        fu = cargar("oga/fire-crackling/fire-1_0.ogg")
        x = capas(3.6, [(cr, 0.0, 1.0), (ro, 0.15, 0.9), (ca, 0.5, 0.9), (fundir(fu, 0.3, 0.8), 0.9, 0.35)])
        med.append(guardar("derrumbe_%d" % (v + 1), fundir(x, 0.002, 0.6), "derrumbe"))
    # --- galope: el trote grabado, apurado (de trote a galope corto), en bucle ---
    tr = cargar("oga/horse-trotting/Trot.ogg")
    med.append(guardar("galope_bucle", bucle(tono(tr, 1.3), 0.3), "galope"))
    # --- barrito del elefante ---
    med.append(guardar("barrito_1", fundir(recortar(cargar("commons/Elephant voice - trumpeting.ogg")), 0.005, 0.15), "barrito"))
    med.append(guardar("barrito_2", fundir(tono(recortar(cargar("commons/Elephant voice - trumpeting.ogg")), 0.9), 0.005, 0.15), "barrito"))
    # --- bucles de trabajo (6 s): hachazos, martillo y serrucho, azada, pico ---
    ch = cargar("oga/tree-chop-fall-thud/chop-tree-fall.ogg")
    hach = golpe_fuerte(ch[: int(1.2 * SR)], 0.01, 0.35)
    ev = [(tono(hach, float(rng.uniform(0.95, 1.05))), t, float(rng.uniform(0.8, 1.0))) for t in np.arange(0.1, 6.0, 1.15) + rng.uniform(-0.08, 0.08, 6)]
    med.append(guardar("trabajo_hacha_bucle", bucle(capas(6.3, ev), 0.3), "trabajo"))
    mart = [cargar("oga/100-cc0-metal-and-wood-sfx/x/wood_hammer_0%d.ogg" % n) for n in (1, 2)] + [cargar("oga/100-cc0-metal-and-wood-sfx/x/wood_hit_0%d.ogg" % n) for n in (1, 3)]
    serr = fundir(cargar("oga/saw-or-wood-impact/saw_-_starninjas_0.ogg")[: int(2.2 * SR)], 0.05, 0.3)
    ev = [(mart[int(rng.integers(len(mart)))], t, float(rng.uniform(0.6, 1.0))) for t in np.arange(0.05, 3.2, 0.42)]
    ev.append((serr, 3.5, 0.55))
    med.append(guardar("trabajo_martillo_bucle", bucle(capas(6.3, ev), 0.3), "trabajo"))
    pala = recortar(cargar("oga/shovel-sound/shovel_0.ogg"))
    ev = [(tono(pala, float(rng.uniform(0.92, 1.06))), t, float(rng.uniform(0.7, 1.0))) for t in np.arange(0.1, 6.0, 1.35)]
    med.append(guardar("trabajo_azada_bucle", bucle(capas(6.3, ev), 0.3), "trabajo"))
    roca = recortar(cargar("oga/breaking-rock/rock_break_0.ogg"))
    ev = [(tono(roca, float(rng.uniform(0.9, 1.1))), t, float(rng.uniform(0.7, 1.0))) for t in np.arange(0.1, 6.0, 0.95)]
    med.append(guardar("trabajo_pico_bucle", bucle(capas(6.3, ev), 0.3), "trabajo"))
    # --- ambientes por bioma (estéreo) ---
    med.append(guardar("ambiente_monte_loop", bucle(cargar("oga/ambient-bird-sounds/birds-isaiah658_0.ogg", mono=False), 2.0), "ambiente", estereo=True, calidad=2))
    med.append(guardar("ambiente_ranas_loop", bucle(cargar("commons/Night Chorus of Frogs and Toads in Niger Delta.ogg", mono=False), 2.0), "ambiente", estereo=True, calidad=2))
    grillos = os.path.join(CRUDO, "oga/crickets-ambient-noise-loopable")
    if os.path.isdir(grillos):
        fs = [f for f in os.listdir(grillos) if f.lower().endswith((".ogg", ".wav", ".mp3", ".flac"))]
        if fs:
            med.append(guardar("ambiente_sabana_loop", bucle(cargar("oga/crickets-ambient-noise-loopable/" + fs[0], mono=False)[: 30 * SR], 2.0), "ambiente", estereo=True, calidad=2))
    json.dump(med, open(os.path.join(REPO, "tools", "audio", "medidas_grabados.json"), "w"), ensure_ascii=False, indent=1)
    print(sum(m["bytes"] for m in med) // 1024, "KB en total")


if __name__ == "__main__":
    main()
