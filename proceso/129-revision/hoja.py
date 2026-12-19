#!/usr/bin/env python3
"""Hoja de contacto: hoja.py salida.jpg columnas ancho_celda img1 [img2 ...] ('-' deja la celda vacía).
Rótulo chico con el nombre del archivo en cada celda; baja la calidad hasta quedar bajo 300 KB."""
import io
import os
import sys

from PIL import Image, ImageDraw, ImageFont

out, cols, cw = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
files = sys.argv[4:]
ims = []
for f in files:
    if f == "-" or not os.path.exists(f):
        ims.append((None, os.path.basename(f)))
        continue
    im = Image.open(f).convert("RGB")
    ims.append((im.resize((cw, int(im.size[1] * cw / im.size[0])), Image.LANCZOS), os.path.basename(f)[:-4]))
ch = max((i.size[1] for i, _ in ims if i is not None), default=cw * 9 // 16)
rows = (len(ims) + cols - 1) // cols
sheet = Image.new("RGB", (cols * cw + (cols - 1) * 4, rows * ch + (rows - 1) * 4), (24, 24, 24))
try:
    font = ImageFont.truetype("/usr/share/fonts/TTF/DejaVuSans.ttf", 13)
except OSError:
    font = ImageFont.load_default()
d = ImageDraw.Draw(sheet)
for k, (im, name) in enumerate(ims):
    x, y = (k % cols) * (cw + 4), (k // cols) * (ch + 4)
    if im is not None:
        sheet.paste(im, (x, y))
        tw = d.textlength(name, font=font)
        d.rectangle([x, y + ch - 18, x + tw + 8, y + ch], fill=(0, 0, 0))
        d.text((x + 4, y + ch - 17), name, fill=(240, 240, 240), font=font)
q = 85
while True:
    b = io.BytesIO()
    sheet.save(b, "JPEG", quality=q, optimize=True)
    if b.tell() <= 300 * 1024 or q <= 40:
        break
    q -= 5
open(out, "wb").write(b.getvalue())
print(out, sheet.size, q, b.tell() // 1024, "KB")
