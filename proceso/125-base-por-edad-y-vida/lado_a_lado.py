#!/usr/bin/env python3
"""Junta dos capturas lado a lado (edad I | edad IV) en un JPG de 300 KB o menos.

    python3 proceso/125-base-por-edad-y-vida/lado_a_lado.py <a.jpg> <b.jpg> <salida.jpg> [rótulo a] [rótulo b]
"""
import io
import sys

from PIL import Image, ImageDraw, ImageFont


def main():
    a, b, sal = sys.argv[1:4]
    ra = sys.argv[4] if len(sys.argv) > 4 else "I"
    rb = sys.argv[5] if len(sys.argv) > 5 else "IV"
    ia = Image.open(a).convert("RGB")
    ib = Image.open(b).convert("RGB").resize(ia.size)
    w, h = ia.size
    out = Image.new("RGB", (w * 2 + 6, h), (20, 18, 16))
    out.paste(ia, (0, 0))
    out.paste(ib, (w + 6, 0))
    d = ImageDraw.Draw(out)
    try:
        f = ImageFont.truetype("/usr/share/fonts/TTF/DejaVuSans-Bold.ttf", max(18, h // 22))
    except OSError:
        f = ImageFont.load_default()
    for x, t in ((14, ra), (w + 20, rb)):
        d.text((x, 10), t, fill=(250, 244, 230), font=f, stroke_width=3, stroke_fill=(20, 18, 16))
    ancho = 1600
    out = out.resize((ancho, int(out.height * ancho / out.width)), Image.LANCZOS)
    for q in range(85, 30, -5):
        buf = io.BytesIO()
        out.save(buf, "JPEG", quality=q, optimize=True)
        if buf.tell() <= 300 * 1024:
            break
    open(sal, "wb").write(buf.getvalue())
    print(sal, buf.tell() // 1024, "KB, calidad", q)


main()
