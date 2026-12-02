#!/usr/bin/env python3
"""--- trailer (proceso/75) --- Graba y edita el tráiler a partir de data/trailer.json.

Pasos (tools/trailer.sh los corre todos):
  vista    [ids]  tres capturas por toma (sin grabar), para armar las claves; hoja en SALIDA/vistas
  grabar   [ids]  cada toma de juego con el Movie Maker de Godot (PNG + WAV a 30 fps, tiempo fijo),
                  pasada enseguida a SALIDA/tomas/<id>.mp4 (casi sin pérdida) y los PNG borrados
  carteles        los carteles (papel pintado, fajas y estandartes de assets/ui) y los rótulos
  montar          une todo: fundidos, rótulos, música, sonidos del juego y el grado de color;
                  saca trailer_1080p.mp4, trailer_redes.mp4 y trailer_cuadrado.mp4
  hoja            la hoja de contactos y las tres fotos del README (proceso/75-trailer/img)

SALIDA es /home/humodev/_01_Projects/raices-trailer (o $TRAILER_SALIDA): fuera del repositorio.
Godot corre de a uno, con tope de memoria (systemd-run) y con el tiempo fijo del Movie Maker,
así que la toma sale igual aunque la máquina vaya lenta.
"""
import json
import math
import os
import shutil
import subprocess
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
SALIDA = Path(os.environ.get("TRAILER_SALIDA", "/home/humodev/_01_Projects/raices-trailer"))
TMP = SALIDA / "tmp"
DATOS = json.loads((RAIZ / "data/trailer.json").read_text())
W, H, FPS = DATOS["ancho"], DATOS["alto"], DATOS["fps"]
TOMAS = DATOS["tomas"]
GODOT = os.environ.get("GODOT", "godot")
TOPE = ["systemd-run", "--user", "--scope", "-q", "-p", "MemoryMax=6G", "-p", "MemorySwapMax=1G", "timeout", "3600"]

FUENTE_TITULO = [
    "/usr/share/fonts/noto/NotoSerifDisplay-SemiBold.ttf",
    "/usr/share/fonts/noto/NotoSerif-SemiBold.ttf",
    str(RAIZ / "assets/fonts/FiraSans-Bold.ttf"),
]
FUENTE_TEXTO = str(RAIZ / "assets/fonts/FiraSans-SemiBold.ttf")
PUEBLOS = ["tawantinsuyu", "mapuches", "guaranies", "etiopia", "palmares", "ayutthaya"]
CREMA = (243, 228, 196)
ORO = (214, 176, 96)


def sh(cmd, **kw):
    print("+", " ".join(str(c) for c in cmd)[:300], flush=True)
    return subprocess.run([str(c) for c in cmd], check=True, **kw)


def toma(i):
    return next(t for t in TOMAS if t["id"] == i)


def ids_de(arg, solo_juego=True):
    ids = [t["id"] for t in TOMAS if not solo_juego or "args" in t]
    if arg:
        pedidos = arg.split(",")
        ids = [i for i in ids if i in pedidos]
    return ids


def memoria_libre_gb():
    for linea in open("/proc/meminfo"):
        if linea.startswith("MemAvailable:"):
            return int(linea.split()[1]) / 1024 / 1024
    return 0


def esperar_memoria():
    """Sin vigilancia: si no hay 8 GB libres, espera hasta media hora antes de rendirse."""
    import time
    for _ in range(180):
        libre = memoria_libre_gb()
        if libre >= 8:
            return
        print(f"Solo hay {libre:.1f} GB libres; espero (hacen falta 8)…", flush=True)
        time.sleep(10)
    sys.exit("No se liberó memoria en media hora; cerrá algo y repetí.")


def godot(args, movie=None):
    esperar_memoria()
    cmd = TOPE + [GODOT, "--path", str(RAIZ), "--resolution", f"{W}x{H}"]
    if movie:
        cmd += ["--write-movie", movie, "--fixed-fps", str(FPS)]
    cmd += ["--"] + args + [f"--ventana={W}x{H}"]
    sh(cmd, stdout=subprocess.DEVNULL)


# ---------------------------------------------------------------- vista

def vista(arg):
    d = SALIDA / "vistas"
    d.mkdir(parents=True, exist_ok=True)
    for i in ids_de(arg):
        godot([f"--cine={i}", f"--vista={d / i}.png"])
    filas = []
    for i in ids_de(arg):
        fs = [d / f"{i}_{k}.png" for k in range(3)]
        if all(f.exists() for f in fs):
            filas.append(fs)
    hoja(filas, d / "vistas.jpg", 3)
    print("hoja:", d / "vistas.jpg")


# ---------------------------------------------------------------- grabar

def grabar(arg):
    (SALIDA / "tomas").mkdir(parents=True, exist_ok=True)
    for i in ids_de(arg):
        t = toma(i)
        d = TMP / i
        shutil.rmtree(d, ignore_errors=True)
        d.mkdir(parents=True)
        uso = shutil.disk_usage(SALIDA)
        if uso.free < 25 * 1024**3:
            sys.exit("Queda poco disco para los cuadros PNG.")
        godot([f"--cine={i}"], movie=str(d / "f.png"))
        entrada, dur = float(t.get("entrada", 1.0)), float(t["dur"])
        sh(["ffmpeg", "-v", "error", "-y", "-framerate", FPS, "-i", d / "f%08d.png", "-i", d / "f.wav",
            "-ss", entrada, "-t", dur, "-c:v", "libx264", "-preset", "slow", "-crf", "12", "-pix_fmt", "yuv420p",
            "-c:a", "pcm_s16le", "-ar", "48000", "-ac", "2", SALIDA / "tomas" / f"{i}.mkv"])
        shutil.rmtree(d)


# ---------------------------------------------------------------- carteles

def fuente(tam, titulo=True):
    from PIL import ImageFont
    for f in (FUENTE_TITULO if titulo else [FUENTE_TEXTO]):
        if Path(f).exists():
            return ImageFont.truetype(f, tam)
    return ImageFont.load_default()


def papel(w, h):
    """El papel pintado de la interfaz (proceso/68), en mosaico, con una viñeta suave."""
    from PIL import Image, ImageDraw, ImageFilter
    sup = Image.open(RAIZ / "assets/ui/hud/superficie.webp").convert("RGB")
    im = Image.new("RGB", (w, h))
    for y in range(0, h, sup.height):
        for x in range(0, w, sup.width):
            im.paste(sup, (x, y))
    vin = Image.new("L", (w, h), 0)
    ImageDraw.Draw(vin).ellipse((-w * 0.25, -h * 0.35, w * 1.25, h * 1.35), fill=255)
    vin = vin.filter(ImageFilter.GaussianBlur(h // 5))
    oscuro = Image.new("RGB", (w, h), (12, 8, 5))
    return Image.composite(im, oscuro, vin)


def faja(pueblo, ancho, alto):
    """Una tira de la faja tejida del pueblo (o la común) de `alto` px, repetida a lo ancho."""
    from PIL import Image
    p = RAIZ / "assets/ui/hud" / (pueblo or "neutro") / "faja.png"
    f = Image.open(p).convert("RGB")
    k = alto / f.height
    f = f.resize((max(1, round(f.width * k)), alto), Image.LANCZOS)
    out = Image.new("RGB", (ancho, alto))
    for x in range(0, ancho, f.width):
        out.paste(f, (x, 0))
    return out


def texto_centrado(dr, y, txt, fnt, col, w, sombra=True):
    bb = dr.textbbox((0, 0), txt, font=fnt)
    x = (w - (bb[2] - bb[0])) // 2 - bb[0]
    if sombra:
        dr.text((x + 3, y + 4), txt, font=fnt, fill=(0, 0, 0))
    dr.text((x, y), txt, font=fnt, fill=col)
    return bb[3] - bb[1]


def cartel(t):
    from PIL import Image, ImageDraw
    c = t["cartel"]
    im = papel(W, H)
    banda = 34
    if c.get("fajas"):
        # Las seis fajas, una al lado de la otra, arriba y abajo.
        seg = W // len(PUEBLOS)
        for k, p in enumerate(PUEBLOS):
            im.paste(faja(p, seg + 1, banda), (k * seg, 0))
            im.paste(faja(p, seg + 1, banda), (k * seg, H - banda))
    else:
        f = faja(c.get("faja"), W, banda)
        im.paste(f, (0, 0))
        im.paste(f, (0, H - banda))
    dr = ImageDraw.Draw(im)
    if c.get("estandartes"):
        alto_e = 330
        ems = []
        for p in PUEBLOS:
            e = Image.open(RAIZ / "assets/ui/emblemas" / f"{p}.png").convert("RGBA")
            ems.append(e.resize((round(e.width * alto_e / e.height), alto_e), Image.LANCZOS))
        sep = 34
        total = sum(e.width for e in ems) + sep * (len(ems) - 1)
        x = (W - total) // 2
        for e in ems:
            im.paste(e, (x, 150), e)
            x += e.width + sep
        y = 560
        y += texto_centrado(dr, y, c["titulo"], fuente(96), CREMA, W) + 50
        texto_centrado(dr, y, c.get("sub", ""), fuente(54), ORO, W)
    elif c.get("creditos"):
        y = 300
        y += texto_centrado(dr, y, c["titulo"], fuente(220), CREMA, W) + 80
        texto_centrado(dr, y, c.get("sub", ""), fuente(50), ORO, W)
        mus = "Música: " + " · ".join(m["credito"] for m in DATOS["musica"])
        texto_centrado(dr, H - 150, mus, fuente(26, False), (190, 170, 140), W, False)
        texto_centrado(dr, H - 110, "Imágenes grabadas del juego en desarrollo", fuente(26, False), (190, 170, 140), W, False)
    else:
        bb = dr.textbbox((0, 0), c["titulo"], font=fuente(110))
        texto_centrado(dr, (H - (bb[3] - bb[1])) // 2 - 30, c["titulo"], fuente(110), CREMA, W)
        if c.get("sub"):
            texto_centrado(dr, H // 2 + 80, c["sub"], fuente(50), ORO, W)
    return im


def rotulo(r):
    """Placa del nombre abajo a la izquierda: papel, faja del pueblo arriba y el nombre."""
    from PIL import Image, ImageDraw
    fnt = fuente(58)
    tmp = ImageDraw.Draw(Image.new("RGB", (10, 10)))
    bb = tmp.textbbox((0, 0), r["texto"], font=fnt)
    pw, ph = bb[2] - bb[0] + 96, 128
    placa = papel(pw, ph).convert("RGBA")
    placa.paste(faja(r.get("pueblo"), pw, 14), (0, 0))
    placa.paste(faja(r.get("pueblo"), pw, 6), (0, ph - 6))
    dr = ImageDraw.Draw(placa)
    dr.text((48 - bb[0] + 2, 30 - bb[1] + 3), r["texto"], font=fnt, fill=(0, 0, 0))
    dr.text((48 - bb[0], 30 - bb[1]), r["texto"], font=fnt, fill=CREMA)
    out = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sombra = Image.new("RGBA", (pw, ph), (0, 0, 0, 110))
    out.paste(sombra, (86, H - 120 - ph + 6))
    out.paste(placa, (80, H - 120 - ph))
    return out


def carteles(_arg=None):
    d = SALIDA / "carteles"
    d.mkdir(parents=True, exist_ok=True)
    for t in TOMAS:
        if "cartel" in t:
            cartel(t).save(d / f"{t['id']}.png")
        if "rotulo" in t:
            rotulo(t["rotulo"]).save(d / f"rotulo_{t['id']}.png")
    print("carteles en", d)


# ---------------------------------------------------------------- montar

def comienzos():
    """Dónde empieza cada toma en el tráiler (con los fundidos encimados)."""
    t0, out = 0.0, {}
    for j, t in enumerate(TOMAS):
        if j > 0:
            t0 -= float(t.get("fundido", DATOS["fundido"]))
        out[t["id"]] = t0
        t0 += float(t["dur"])
    return out


def momento(v):
    """Segundos del tráiler: un número, o «toma:<id>» (el comienzo de esa toma)."""
    if isinstance(v, str) and v.startswith("toma:"):
        return comienzos()[v[5:]]
    return float(v)


def montar(_arg=None):
    tomas_d, cart_d = SALIDA / "tomas", SALIDA / "carteles"
    entradas, filtros = [], []
    durs, fundidos = [], []
    for t in TOMAS:
        k = entradas.count("-i")  # índice de la próxima entrada de ffmpeg
        dur = float(t["dur"])
        if "cartel" in t:
            entradas += ["-loop", "1", "-framerate", FPS, "-t", dur, "-i", cart_d / f"{t['id']}.png"]
            filtros.append(f"[{k}:v]format=yuv420p,setsar=1,fps={FPS}[v{len(durs)}]")
            # Un cartel no tiene sonido propio: silencio del mismo largo.
            filtros.append(f"anullsrc=r=48000:cl=stereo,atrim=0:{dur}[a{len(durs)}]")
        else:
            entradas += ["-i", tomas_d / f"{t['id']}.mkv"]
            v = f"[{k}:v]setsar=1,fps={FPS},trim=0:{dur},setpts=PTS-STARTPTS"
            if "rotulo" in t:
                entradas += ["-loop", "1", "-framerate", FPS, "-t", dur, "-i", cart_d / f"rotulo_{t['id']}.png"]
                # El rótulo entra y sale con un fundido (alfa) y queda casi toda la toma.
                filtros.append(f"[{k + 1}:v]format=rgba,fade=t=in:st=0.5:d=0.5:alpha=1,fade=t=out:st={dur - 0.9:.2f}:d=0.5:alpha=1[r{len(durs)}]")
                filtros.append(f"{v}[b{len(durs)}];[b{len(durs)}][r{len(durs)}]overlay=0:0,format=yuv420p[v{len(durs)}]")
            else:
                filtros.append(f"{v},format=yuv420p[v{len(durs)}]")
            filtros.append(f"[{k}:a]atrim=0:{dur},asetpts=PTS-STARTPTS,aresample=48000[a{len(durs)}]")
        durs.append(dur)
        fundidos.append(float(t.get("fundido", DATOS["fundido"])))
    # Fundidos encadenados (video y sonido del juego).
    cur_v, cur_a, largo = "[v0]", "[a0]", durs[0]
    for j in range(1, len(durs)):
        fd = fundidos[j]
        off = largo - fd
        filtros.append(f"{cur_v}[v{j}]xfade=transition=fade:duration={fd}:offset={off:.3f}[x{j}]")
        filtros.append(f"{cur_a}[a{j}]acrossfade=d={fd}[y{j}]")
        cur_v, cur_a = f"[x{j}]", f"[y{j}]"
        largo = off + durs[j]
    # Grado de color, fundido desde y hacia negro.
    filtros.append(f"{cur_v}{DATOS['grado']},fade=t=in:st=0:d=0.8,fade=t=out:st={largo - 1.2:.2f}:d=1.2[vid]")
    # Música: cada pista en su lugar, con fundidos, sobre los sonidos del juego.
    k0 = entradas.count("-i")
    mus = []
    for m, pista in enumerate(DATOS["musica"]):
        entradas += ["-stream_loop", "-1", "-i", RAIZ / pista["archivo"]]
        desde = momento(pista["desde"])
        hasta = min(momento(pista["hasta"]) + float(pista.get("fundido", 2.0)) / 2, largo)
        dm = hasta - desde
        fd = float(pista.get("fundido", 2.0))
        filtros.append(
            f"[{k0 + m}:a]aresample=48000,aformat=channel_layouts=stereo,atrim={pista['inicio']}:{float(pista['inicio']) + dm:.3f},asetpts=PTS-STARTPTS,"
            f"volume={pista['db']}dB,afade=t=in:st=0:d={fd},afade=t=out:st={dm - fd:.3f}:d={fd},"
            f"adelay={int(max(0.0, desde - float(pista.get('fundido', 2.0)) / 2) * 1000)}:all=1[m{m}]")
        mus.append(f"[m{m}]")
    filtros.append(f"{cur_a}volume={DATOS['sfx_db']}dB[sfx]")
    filtros.append(f"[sfx]{''.join(mus)}amix=inputs={len(mus) + 1}:normalize=0:duration=first,"
                   f"afade=t=out:st={largo - 2.0:.2f}:d=2.0,loudnorm=I=-15:TP=-1.5:LRA=11[aud]")
    grafo = SALIDA / "montaje.txt"
    grafo.write_text(";\n".join(filtros))
    final = SALIDA / "trailer_1080p.mp4"
    sh(["ffmpeg", "-v", "error", "-stats", "-y"] + entradas + ["-/filter_complex", grafo, "-map", "[vid]", "-map", "[aud]",
        "-c:v", "libx264", "-preset", "slow", "-crf", "18", "-maxrate", "16M", "-bufsize", "32M", "-profile:v", "high", "-pix_fmt", "yuv420p",
        "-r", FPS, "-g", FPS * 2, "-c:a", "aac", "-b:a", "256k", "-ar", "48000", "-movflags", "+faststart", "-t", f"{largo:.3f}", final])
    # Para redes: 720p, menos peso.
    sh(["ffmpeg", "-v", "error", "-y", "-i", final, "-vf", "scale=1280:720:flags=lanczos", "-c:v", "libx264", "-preset", "slow",
        "-crf", "23", "-maxrate", "3M", "-bufsize", "6M", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "160k",
        "-movflags", "+faststart", SALIDA / "trailer_redes.mp4"])
    # Cuadrado 1080×1080: el centro de la imagen (los carteles y rótulos quedan dentro).
    sh(["ffmpeg", "-v", "error", "-y", "-i", final, "-vf", "crop=1080:1080:420:0", "-c:v", "libx264", "-preset", "slow",
        "-crf", "21", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", SALIDA / "trailer_cuadrado.mp4"])
    print(f"largo: {largo:.1f} s")


# ---------------------------------------------------------------- hoja de contactos

def hoja(filas, destino, cols, ancho=480, calidad=80):
    from PIL import Image
    ims = [f for fila in filas for f in fila]
    if not ims:
        return
    h = round(ancho * H / W)
    n = len(ims)
    rows = math.ceil(n / cols)
    out = Image.new("RGB", (cols * ancho + (cols - 1) * 4, rows * h + (rows - 1) * 4), (20, 16, 12))
    for k, f in enumerate(ims):
        im = Image.open(f).convert("RGB").resize((ancho, h), Image.LANCZOS)
        out.paste(im, ((k % cols) * (ancho + 4), (k // cols) * (h + 4)))
    out.save(destino, quality=calidad, optimize=True)


def hoja_final(_arg=None):
    final = SALIDA / "trailer_1080p.mp4"
    img = RAIZ / "proceso/75-trailer/img"
    img.mkdir(parents=True, exist_ok=True)
    d = TMP / "hoja"
    shutil.rmtree(d, ignore_errors=True)
    d.mkdir(parents=True)
    # Un cuadro por toma, en el medio de cada una (con los fundidos ya puestos).
    t0, fotos = 0.0, []
    for j, t in enumerate(TOMAS):
        if j > 0:
            t0 -= float(t.get("fundido", DATOS["fundido"]))
        medio = t0 + float(t["dur"]) / 2
        f = d / f"{j:02d}_{t['id']}.png"
        sh(["ffmpeg", "-v", "error", "-y", "-ss", f"{medio:.2f}", "-i", final, "-frames:v", "1", f])
        fotos.append(f)
        t0 += float(t["dur"])
    destino = img / "hoja.jpg"
    for q, a in [(78, 320), (70, 300), (60, 280), (50, 260)]:
        hoja([fotos], destino, 5, ancho=a, calidad=q)
        if destino.stat().st_size <= 300 * 1024:
            break
    print("hoja:", destino, destino.stat().st_size // 1024, "KB")
    from PIL import Image
    for nombre in DATOS.get("fotos", []):
        f = next(x for x in fotos if x.stem.endswith("_" + nombre))
        Image.open(f).convert("RGB").resize((1600, 900), Image.LANCZOS).save(img / f"{nombre}.jpg", quality=84, optimize=True)
    shutil.rmtree(d)


if __name__ == "__main__":
    paso = sys.argv[1] if len(sys.argv) > 1 else ""
    arg = sys.argv[2] if len(sys.argv) > 2 else ""
    {"vista": vista, "grabar": grabar, "carteles": carteles, "montar": montar, "hoja": hoja_final}[paso](arg)
