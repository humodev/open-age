#!/usr/bin/env python3
"""Aleteo de una bandada que levanta vuelo (proceso/125-base-por-edad-y-vida), sintetizado.

    python3 tools/audio/aleteo.py

Sale assets/audio/ambiente/aleteo_<n>.ogg (2 variantes): cada pájaro es una ráfaga de golpes de ala
(ruido filtrado de ~35 ms, a 11–16 golpes por segundo, que se espacian al subir) y la bandada suma
6–9 pájaros desfasados. Sin fuentes de afuera: licencia del proyecto. Azar con semilla fija.
"""
import os
import subprocess
import wave

import numpy as np

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SAL = os.path.join(REPO, "assets", "audio", "ambiente")
SR = 44100


def pasabanda(x, lo, hi):
    f = np.fft.rfft(x)
    fr = np.fft.rfftfreq(len(x), 1.0 / SR)
    g = np.exp(-0.5 * ((np.log(np.maximum(fr, 1.0)) - np.log(np.sqrt(lo * hi))) / (np.log(hi / lo) / 2.0)) ** 2)
    return np.fft.irfft(f * g, len(x))


def golpe(rng, dur):
    n = int(dur * SR)
    t = np.arange(n) / SR
    env = (t / (dur * 0.25)) * np.exp(-t / (dur * 0.3))
    env /= env.max()
    return pasabanda(rng.standard_normal(n), 350, 2600) * env


def bandada(semilla):
    rng = np.random.default_rng(semilla)
    total = 2.2
    out = np.zeros(int(total * SR))
    for p in range(rng.integers(6, 10)):
        t = rng.uniform(0.0, 0.35)
        frec = rng.uniform(11, 16)
        fuerza = rng.uniform(0.5, 1.0)
        while t < total - 0.1:
            g = golpe(rng, rng.uniform(0.028, 0.042)) * fuerza * max(0.0, 1.0 - t / (total * 0.85))
            i = int(t * SR)
            out[i:i + len(g)] += g[: len(out) - i]
            t += 1.0 / frec
            frec *= 0.985  # se espacian al subir
    out = out / np.max(np.abs(out)) * 0.7
    fade = np.ones_like(out)
    fade[-int(0.3 * SR):] = np.linspace(1, 0, int(0.3 * SR))
    return out * fade


def main():
    os.makedirs(SAL, exist_ok=True)
    for k in (1, 2):
        x = bandada(40 + k)
        tmp = os.path.join(SAL, "_aleteo_%d.wav" % k)
        with wave.open(tmp, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes((x * 32767).astype(np.int16).tobytes())
        dst = os.path.join(SAL, "aleteo_%d.ogg" % k)
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp, "-c:a", "libvorbis", "-q:a", "4", dst], check=True)
        os.remove(tmp)
        print(dst)


main()
