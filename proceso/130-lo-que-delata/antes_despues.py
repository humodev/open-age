#!/usr/bin/env python3
"""Antes y después lado a lado (proceso/130):

    antes_despues.py salida.jpg antes.jpg despues.jpg [x0,y0,x1,y1] [ancho]

Con el recorte (en píxeles de la toma de 1400 de ancho) se mira el mismo pedazo en las dos tomas,
sin acercar la cámara: la distancia sigue siendo la del juego. Rótulo «Antes (129)» y «Después
(130)»; baja la calidad hasta quedar bajo 300 KB."""
import io
import sys

from PIL import Image, ImageDraw, ImageFont

out, a, b = sys.argv[1], sys.argv[2], sys.argv[3]
caja = tuple(int(v) for v in sys.argv[4].split(",")) if len(sys.argv) > 4 and sys.argv[4] != "-" else None
ancho = int(sys.argv[5]) if len(sys.argv) > 5 else 1400
ims = []
for f in (a, b):
    im = Image.open(f).convert("RGB")
    if caja:
        im = im.crop(caja)
    w = (ancho - 6) // 2
    ims.append(im.resize((w, int(im.size[1] * w / im.size[0])), Image.LANCZOS))
h = max(i.size[1] for i in ims)
hoja = Image.new("RGB", (ims[0].size[0] * 2 + 6, h), (20, 20, 20))
try:
    font = ImageFont.truetype("/usr/share/fonts/TTF/DejaVuSans-Bold.ttf", 16)
except OSError:
    font = ImageFont.load_default()
d = ImageDraw.Draw(hoja)
for k, (im, rot) in enumerate(zip(ims, ("Antes (129)", "Después (130)"))):
    x = k * (im.size[0] + 6)
    hoja.paste(im, (x, 0))
    tw = d.textlength(rot, font=font)
    d.rectangle([x, 0, x + tw + 12, 24], fill=(0, 0, 0))
    d.text((x + 6, 3), rot, fill=(245, 240, 225), font=font)
q = 88
while True:
    buf = io.BytesIO()
    hoja.save(buf, "JPEG", quality=q, optimize=True)
    if buf.tell() <= 300 * 1024 or q <= 40:
        break
    q -= 4
open(out, "wb").write(buf.getvalue())
print(out, hoja.size, q, buf.tell() // 1024, "KB")
