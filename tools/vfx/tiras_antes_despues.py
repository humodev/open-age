#!/usr/bin/env python3
"""Junta las tiras de tools/efectos_batalla_tiras.gd: «antes» arriba y «después» abajo, en un JPG de
300 KB o menos por escena (proceso/124-efectos-de-batalla).

    python3 tools/vfx/tiras_antes_despues.py [carpeta]   # de fábrica proceso/124-efectos-de-batalla/capturas
"""
import io
import os
import sys

from PIL import Image, ImageDraw

CARPETA = sys.argv[1] if len(sys.argv) > 1 else "proceso/124-efectos-de-batalla/capturas"
CRUDO = os.path.join(CARPETA, "crudo")
TOPE = 300 * 1024


def etiqueta(im, texto):
	d = ImageDraw.Draw(im)
	d.rectangle([0, 0, 8 * len(texto) + 10, 18], fill=(20, 18, 16))
	d.text((5, 3), texto, fill=(240, 232, 214))


def main():
	for f in sorted(os.listdir(CRUDO)):
		if not f.endswith("_antes.png"):
			continue
		esc = f[: -len("_antes.png")]
		desp = os.path.join(CRUDO, esc + "_despues.png")
		if not os.path.exists(desp):
			continue
		a = Image.open(os.path.join(CRUDO, f)).convert("RGB")
		b = Image.open(desp).convert("RGB")
		w = max(a.width, b.width)
		hoja = Image.new("RGB", (w, a.height + b.height + 4), (28, 26, 24))
		hoja.paste(a, (0, 0))
		hoja.paste(b, (0, a.height + 4))
		etiqueta(hoja, "antes")
		d = ImageDraw.Draw(hoja)
		d.rectangle([0, a.height + 4, 74, a.height + 22], fill=(20, 18, 16))
		d.text((5, a.height + 7), "despues", fill=(240, 232, 214))
		q = 85
		while True:
			buf = io.BytesIO()
			hoja.save(buf, "JPEG", quality=q, optimize=True)
			if buf.tell() <= TOPE or q <= 50:
				break
			q -= 5
		ruta = os.path.join(CARPETA, "tira_%s.jpg" % esc)
		open(ruta, "wb").write(buf.getvalue())
		print(ruta, buf.tell() // 1024, "KB", "q", q)


if __name__ == "__main__":
	main()
