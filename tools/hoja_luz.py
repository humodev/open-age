#!/usr/bin/env python3
"""Hoja de contactos antes/después (proceso/107, luz por bioma).

    python3 tools/hoja_luz.py salida.jpg ancho_celda DIR_A,DIR_B[,DIR_C] nombre1 nombre2 ...
                              [--titulos=Antes,Después] [--recorte=x0,y0,x1,y1] [--kb=300]

Una fila por nombre (DIR/nombre.png), una columna por carpeta, con el nombre escrito en la
celda. --recorte toma esa parte de cada captura (fracciones de 0 a 1: sin la interfaz).
Baja la calidad del JPG hasta que pese menos de --kb.
"""
import io
import sys

from PIL import Image, ImageDraw, ImageFont


def fuente(t):
    for f in ["/usr/share/fonts/TTF/DejaVuSans-Bold.ttf", "/usr/share/fonts/dejavu/DejaVuSans-Bold.ttf",
              "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"]:
        try:
            return ImageFont.truetype(f, t)
        except OSError:
            pass
    return ImageFont.load_default()


def main():
    pos = [a for a in sys.argv[1:] if not a.startswith("--")]
    opt = dict(a[2:].split("=", 1) for a in sys.argv[1:] if a.startswith("--"))
    salida, ancho, dirs, nombres = pos[0], int(pos[1]), pos[2].split(","), pos[3:]
    titulos = opt.get("titulos", ",".join(d.rstrip("/").split("/")[-1] for d in dirs)).split(",")
    rc = [float(v) for v in opt.get("recorte", "0.14,0.09,0.86,0.75").split(",")]
    kb = int(opt.get("kb", 300))
    celdas = []
    for n in nombres:
        fila = []
        for d in dirs:
            im = Image.open(f"{d}/{n}.png").convert("RGB")
            w, h = im.size
            im = im.crop((int(w * rc[0]), int(h * rc[1]), int(w * rc[2]), int(h * rc[3])))
            im = im.resize((ancho, int(im.size[1] * ancho / im.size[0])), Image.LANCZOS)
            fila.append(im)
        celdas.append(fila)
    ch = celdas[0][0].size[1]
    cab = 28
    hoja = Image.new("RGB", (ancho * len(dirs) + 4 * (len(dirs) - 1), cab + (ch + 4) * len(nombres)), (24, 22, 20))
    dr = ImageDraw.Draw(hoja)
    f, fc = fuente(18), fuente(15)
    for j, t in enumerate(titulos):
        dr.text((j * (ancho + 4) + 8, 4), t, fill=(240, 230, 210), font=f)
    for i, fila in enumerate(celdas):
        for j, im in enumerate(fila):
            x, y = j * (ancho + 4), cab + i * (ch + 4)
            hoja.paste(im, (x, y))
            if j == 0:
                etiqueta = nombres[i].split("_", 1)[-1]
                dr.rectangle((x, y, x + 10 + 9 * len(etiqueta), y + 22), fill=(0, 0, 0))
                dr.text((x + 5, y + 3), etiqueta, fill=(255, 255, 255), font=fc)
    for q in range(88, 30, -4):
        b = io.BytesIO()
        hoja.save(b, "JPEG", quality=q, optimize=True, progressive=True)
        if b.tell() <= kb * 1024:
            break
    open(salida, "wb").write(b.getvalue())
    print(f"{salida}: {hoja.size[0]}x{hoja.size[1]}, calidad {q}, {b.tell() // 1024} KB")


if __name__ == "__main__":
    main()
