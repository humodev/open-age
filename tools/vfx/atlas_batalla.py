#!/usr/bin/env python3
"""Atlas de los efectos de batalla (proceso/124-efectos-de-batalla). Obra propia, hecha con código:
sin muestras de terceros ni IA. Sale igual cada vez (semillas fijas).

    python3 tools/vfx/atlas_batalla.py            # → assets/vfx/atlas_batalla.png

4 × 4 cuadros de 128 px, en gris con alfa (el color lo pone la partícula):
  fila 0  humo: cuatro bocanadas redondas, con luz de arriba (la pólvora, la columna del incendio)
  fila 1  polvo: cuatro nubes bajas y rotas (la carga, el galope, el choque, la caída, el elefante)
  fila 2  esquirlas: dos de piedra (facetas con luz) y dos astillas de madera (largas, con veta)
  fila 3  agua: dos racimos de gotas y dos abanicos de rocío (el vado)
"""
import math
import os

import numpy as np
from PIL import Image

N = 128
RAIZ = os.path.normpath(os.path.join(os.path.dirname(__file__), "..", ".."))
SALIDA = os.path.join(RAIZ, "assets", "vfx", "atlas_batalla.png")


def ruido(rng, n, octavas=5, base=4):
	"""Ruido fractal suave (suma de rejillas interpoladas), 0..1."""
	total = np.zeros((n, n))
	amp, suma = 1.0, 0.0
	for o in range(octavas):
		g = base * 2 ** o
		r = rng.random((g + 1, g + 1))
		im = Image.fromarray((r * 255).astype(np.uint8)).resize((n, n), Image.BICUBIC)
		total += amp * np.asarray(im, dtype=float) / 255.0
		suma += amp
		amp *= 0.5
	return total / suma


def malla():
	y, x = np.mgrid[0:N, 0:N]
	return (x + 0.5) / N - 0.5, (y + 0.5) / N - 0.5


def bocanada(rng, plana=0.0, rota=0.0):
	"""Bocanada de humo o nube de polvo: lóbulos gaussianos + ruido; luz desde arriba."""
	x, y = malla()
	dens = np.zeros((N, N))
	lob = 7 + int(rng.integers(0, 4))
	for i in range(lob):
		a = rng.random() * math.tau
		r = rng.random() * 0.2
		cx, cy = math.cos(a) * r, math.sin(a) * r * (1.0 - plana * 0.5) + plana * 0.06
		s = 0.1 + rng.random() * 0.07
		dens += np.exp(-((x - cx) ** 2 + ((y - cy) / (1.0 - plana * 0.45)) ** 2) / (2 * s * s))
	n = ruido(rng, N)
	dens = dens * (0.55 + 0.9 * n) - rota * (n < 0.45) * 0.6
	borde = np.clip(1.0 - (np.sqrt(x * x + y * y) / 0.5), 0, 1)
	dens = np.clip(dens * borde ** 0.6, 0, None)
	alfa = np.clip(dens / (dens.max() + 1e-6) * 1.7, 0, 1) ** 0.9
	# Luz de arriba: el gradiente de la densidad hacia arriba aclara; abajo, un punto más oscuro.
	gy = np.gradient(dens, axis=0)
	luz = 0.78 + 0.22 * np.clip(-y * 2.0, -1, 1) - 1.6 * np.clip(gy, -0.15, 0.15)
	luz = np.clip(luz * (0.92 + 0.12 * n), 0.55, 1.0)
	return luz, alfa


def poligono(puntos, x, y):
	"""Máscara de un polígono convexo (puntos en orden)."""
	m = np.ones((N, N), bool)
	k = len(puntos)
	for i in range(k):
		ax, ay = puntos[i]
		bx, by = puntos[(i + 1) % k]
		m &= (bx - ax) * (y - ay) - (by - ay) * (x - ax) >= 0
	return m


def esquirlas_piedra(rng):
	x, y = malla()
	luz = np.zeros((N, N))
	alfa = np.zeros((N, N))
	for j in range(2):
		cx, cy = (rng.random(2) - 0.5) * (0.0 if j == 0 else 0.5)
		r = (0.28 if j == 0 else 0.1) * (0.8 + 0.3 * rng.random())
		k = 5 + int(rng.integers(0, 3))
		ang = sorted(rng.random(k) * math.tau)
		pts = [(cx + math.cos(a) * r * (0.6 + 0.5 * rng.random()), cy + math.sin(a) * r * (0.6 + 0.5 * rng.random())) for a in ang]
		m = poligono(pts, x, y)
		# Facetas: luz por el ángulo desde el centro (arriba a la izquierda, más clara).
		fac = np.floor(((np.arctan2(y - cy, x - cx) + math.pi) / math.tau) * 3.0)
		l = 0.55 + 0.15 * fac + 0.25 * np.clip(-(y - cy) / r - (x - cx) / r, -1, 1) * 0.5
		luz = np.where(m, np.clip(l, 0.4, 1.0), luz)
		alfa = np.where(m, 1.0, alfa)
	return luz, alfa


def astillas_madera(rng):
	x, y = malla()
	luz = np.zeros((N, N))
	alfa = np.zeros((N, N))
	for j in range(2):
		cx, cy = (rng.random(2) - 0.5) * (0.0 if j == 0 else 0.4)
		a = rng.random() * math.pi
		largo = (0.42 if j == 0 else 0.18) * (0.85 + 0.2 * rng.random())
		ancho = (0.06 if j == 0 else 0.03) * (0.8 + 0.3 * rng.random())
		u = (x - cx) * math.cos(a) + (y - cy) * math.sin(a)
		v = -(x - cx) * math.sin(a) + (y - cy) * math.cos(a)
		punta = np.clip(1.0 - np.abs(u) / largo, 0, 1)
		m = (np.abs(u) < largo) & (np.abs(v) < ancho * (0.3 + 0.7 * punta ** 0.5))
		veta = 0.75 + 0.2 * np.sin(v / ancho * 9.0 + u * 30.0)
		luz = np.where(m, np.clip(veta + 0.15 * np.sign(-v), 0.45, 1.0), luz)
		alfa = np.where(m, 1.0, alfa)
	return luz, alfa


def gotas(rng):
	x, y = malla()
	luz = np.zeros((N, N))
	alfa = np.zeros((N, N))
	for j in range(14):
		cx, cy = (rng.random(2) - 0.5) * 0.7
		r = 0.012 + rng.random() * 0.03
		d = np.sqrt((x - cx) ** 2 + ((y - cy) * 0.8) ** 2)
		m = np.clip(1.0 - d / r, 0, 1)
		brillo = 0.75 + 0.25 * np.clip(1.0 - np.sqrt((x - cx + r * 0.3) ** 2 + (y - cy + r * 0.3) ** 2) / (r * 0.6), 0, 1)
		luz = np.maximum(luz, np.where(m > 0, brillo, 0))
		alfa = np.maximum(alfa, np.clip(m * 3.0, 0, 1))
	return luz, alfa


def rocio(rng):
	"""Abanico de agua: trazos que salen del pie hacia arriba y afuera, con gotas en las puntas."""
	x, y = malla()
	alfa = np.zeros((N, N))
	for j in range(11):
		a = -math.pi / 2 + (rng.random() - 0.5) * 2.2
		largo = 0.25 + rng.random() * 0.2
		ox, oy = 0.0, 0.38
		dx, dy = math.cos(a), math.sin(a)
		u = (x - ox) * dx + (y - oy) * dy
		v = -(x - ox) * dy + (y - oy) * dx
		k = np.clip(u / largo, 0, 1)
		ancho = 0.012 + 0.03 * k
		m = (u > 0) & (u < largo) & (np.abs(v) < ancho)
		alfa = np.maximum(alfa, np.where(m, 0.35 + 0.65 * k, 0))
		gx, gy = ox + dx * largo * 1.08, oy + dy * largo * 1.08
		d = np.sqrt((x - gx) ** 2 + (y - gy) ** 2)
		alfa = np.maximum(alfa, np.clip(1.0 - d / 0.03, 0, 1) * 1.5)
	alfa = np.clip(alfa, 0, 1)
	luz = 0.85 + 0.15 * np.clip(-y * 2, -1, 1)
	return luz, alfa


def main():
	rng = np.random.default_rng(124)
	atlas = np.zeros((N * 4, N * 4, 4))
	cuadros = [
		[bocanada(rng) for _ in range(4)],
		[bocanada(rng, plana=0.6, rota=0.6) for _ in range(4)],
		[esquirlas_piedra(rng), esquirlas_piedra(rng), astillas_madera(rng), astillas_madera(rng)],
		[gotas(rng), gotas(rng), rocio(rng), rocio(rng)],
	]
	for fila, cs in enumerate(cuadros):
		for col, (luz, alfa) in enumerate(cs):
			y0, x0 = fila * N, col * N
			atlas[y0:y0 + N, x0:x0 + N, 0] = luz
			atlas[y0:y0 + N, x0:x0 + N, 1] = luz
			atlas[y0:y0 + N, x0:x0 + N, 2] = luz
			atlas[y0:y0 + N, x0:x0 + N, 3] = alfa
	# Un píxel transparente en el borde de cada cuadro: con mipmaps no se mezclan.
	for i in range(4):
		atlas[i * N, :, 3] = 0
		atlas[i * N + N - 1, :, 3] = 0
		atlas[:, i * N, 3] = 0
		atlas[:, i * N + N - 1, 3] = 0
	os.makedirs(os.path.dirname(SALIDA), exist_ok=True)
	Image.fromarray((np.clip(atlas, 0, 1) * 255).astype(np.uint8), "RGBA").save(SALIDA, optimize=True)
	print("atlas:", SALIDA, os.path.getsize(SALIDA) // 1024, "KB")


if __name__ == "__main__":
	main()
