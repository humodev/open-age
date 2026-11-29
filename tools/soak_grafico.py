"""Curva de la prueba de resistencia (tools/soak.gd; proceso/70-rendimiento-y-red).

    python3 tools/soak_grafico.py proceso/70-rendimiento-y-red/pruebas/soak.csv proceso/70-rendimiento-y-red/img/soak.jpg

Arriba, la memoria (del proceso, estática de Godot y de video) contra los minutos reales; en el
medio, objetos, nodos y recursos; abajo, cuadros por segundo y entidades de la simulación. Las
líneas verticales marcan los eventos (guardar y cargar, fin de una partida).
"""
import csv
import io
import sys

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402
from PIL import Image  # noqa: E402

src, dst = sys.argv[1], sys.argv[2]
filas = list(csv.DictReader(open(src, encoding="utf-8")))
x = [float(f["min_real"]) for f in filas]


def col(k):
    return [float(f[k]) for f in filas]


fig, ax = plt.subplots(3, 1, figsize=(10, 9), sharex=True)
ax[0].plot(x, col("rss_mb"), label="proceso (RSS)")
ax[0].plot(x, col("estatica_mb"), label="estática de Godot")
ax[0].plot(x, col("video_mb"), label="video")
ax[0].set_ylabel("MB")
ax[0].legend(loc="upper left")
ax[0].set_title("Prueba de resistencia: IA contra IA, 8 jugadores")
ax[1].plot(x, col("objetos"), label="objetos")
ax[1].plot(x, [v * 4 for v in col("nodos")], label="nodos × 4")
ax[1].plot(x, [v * 10 for v in col("recursos")], label="recursos × 10")
ax[1].legend(loc="upper left")
ax[2].plot(x, col("fps"), label="cuadros por segundo")
ax2 = ax[2].twinx()
ax2.plot(x, col("activas"), color="gray", alpha=0.6, label="entidades activas")
ax2.set_ylabel("entidades activas")
ax[2].set_ylabel("fps")
ax[2].set_xlabel("minutos reales")
ax[2].legend(loc="upper left")
for f, xi in zip(filas, x):
    if f["evento"]:
        for a in ax:
            a.axvline(xi, color="red", alpha=0.35, linestyle="--")
fig.tight_layout()
buf = io.BytesIO()
fig.savefig(buf, format="png", dpi=90)
Image.open(buf).convert("RGB").save(dst, quality=82)
print("grafico", dst)
