#!/usr/bin/env python3
"""Montaje de escucha (proceso/93): 45 s con los sonidos del juego, una base y una batalla.

Solo archivos de assets/audio/ (los que el juego usa), con los db de data/vista_combate.json y
data/audio.json, paneo simple y semilla fija. Sale un OGG estéreo de menos de 2 MB.
Uso: python3 tools/audio/montaje.py <salida.ogg>
"""
import json
import os
import subprocess
import sys

import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
A = os.path.join(REPO, "assets", "audio")
SR = 48000
LARGO = 45.0


def cargar(rel):
    x = subprocess.run(["ffmpeg", "-v", "error", "-i", os.path.join(A, rel), "-f", "f32le", "-ar", str(SR), "-ac", "2", "-"],
                       capture_output=True, check=True).stdout
    return np.frombuffer(x, np.float32).reshape(-1, 2).copy()


def db(v):
    return 10 ** (v / 20.0)


lienzo = np.zeros((int(LARGO * SR), 2), np.float32)


def poner(rel, t, g_db, pan=0.0, largo=None, fade=0.0):
    x = cargar(rel)
    if largo is not None:  # bucle hasta `largo` segundos
        n = int(largo * SR)
        x = np.tile(x, (n // len(x) + 1, 1))[:n]
    if fade > 0:
        f = int(fade * SR)
        x[:f] *= np.linspace(0, 1, f)[:, None]
        x[-f:] *= np.linspace(1, 0, f)[:, None]
    x = x * db(g_db)
    x[:, 0] *= min(1.0, 1.0 - pan)
    x[:, 1] *= min(1.0, 1.0 + pan)
    i = int(t * SR)
    n = min(len(x), len(lienzo) - i)
    lienzo[i:i + n] += x[:n]


def main():
    rng = np.random.default_rng(93)
    vc = json.load(open(os.path.join(REPO, "data", "vista_combate.json")))["sonido"]
    am = json.load(open(os.path.join(REPO, "data", "audio.json")))["ambiente"]["por_terreno"]
    # Base (0–18 s): el monte, hachas, el martillo de la obra y la azada.
    f, g = am["bosque"]
    poner(f, 0.0, g, 0.0, largo=LARGO, fade=2.0)
    poner(vc["trabajo"]["hacha"]["archivo"], 0.5, vc["trabajo"]["hacha"]["db"], -0.5, largo=16.0, fade=1.0)
    poner(vc["trabajo"]["martillo"]["archivo"], 3.0, vc["trabajo"]["martillo"]["db"], 0.4, largo=13.0, fade=1.0)
    poner(vc["trabajo"]["azada"]["archivo"], 6.0, vc["trabajo"]["azada"]["db"] - 3, 0.1, largo=11.0, fade=1.0)
    poner("mundo/mundo_edificio_terminado.ogg", 15.5, -6.0, 0.3)
    # Batalla (18–45 s): carga, gentío, choques por material, esfuerzo, flechas, galope, barrito, derrumbe.
    poner(vc["pelea"]["archivo"], 18.0, vc["pelea"]["db"], 0.0, largo=26.0, fade=2.5)
    poner(vc["carga"]["archivos"][0], 18.6, vc["carga"]["db"], -0.2)
    poner(vc["galope"]["archivo"], 19.0, vc["galope"]["db"], -0.6, largo=7.0, fade=1.0)
    for t in np.arange(20.0, 42.0, 0.33):
        mat = ["metal", "madera", "cuerpo", "madera"][int(rng.integers(4))]
        fs = vc["golpe"][mat]["archivos"]
        poner(fs[int(rng.integers(len(fs)))], float(t + rng.uniform(-0.1, 0.1)), vc["golpe"][mat]["db"] - 6 + float(rng.uniform(-4, 0)), float(rng.uniform(-0.7, 0.7)))
        if rng.random() < vc["esfuerzo"]["prob"] * 1.5:
            fe = vc["esfuerzo"]["archivos"]
            poner(fe[int(rng.integers(len(fe)))], float(t + 0.05), vc["esfuerzo"]["db"] - 4, float(rng.uniform(-0.6, 0.6)))
    for t in np.arange(22.0, 34.0, 0.7):
        fl = vc["tiro"]["flecha"]["archivos"]
        poner(fl[int(rng.integers(len(fl)))], float(t), vc["tiro"]["flecha"]["db"] - 4, 0.6)
        im = vc["impacto"]["flecha"]["archivos"]
        poner(im[int(rng.integers(len(im)))], float(t + 0.6), vc["impacto"]["flecha"]["db"] - 4, -0.3)
    poner(vc["barrito"]["archivos"][0], 27.5, vc["barrito"]["db"] - 2, 0.5)
    poner(vc["carga"]["archivos"][1], 30.0, vc["carga"]["db"] - 4, 0.3)
    poner(vc["edificio"]["derrumbe"]["archivos"][0], 38.5, vc["edificio"]["derrumbe"]["db"] - 6, -0.2)
    # Nivel de escucha: pico a −1 dBFS.
    pico = float(np.max(np.abs(lienzo)))
    y = lienzo * (0.89 / max(pico, 1e-6))
    y[-int(1.5 * SR):] *= np.linspace(1, 0, int(1.5 * SR))[:, None]
    salida = sys.argv[1]
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "3", salida],
                   input=y.astype(np.float32).tobytes(), check=True)
    print(salida, os.path.getsize(salida) // 1024, "KB")


if __name__ == "__main__":
    main()
