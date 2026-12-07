#!/usr/bin/env python3
"""Arma piezas.json: el arte en gouache de la unidad que toma los sitios (C-119, D-034) en los seis
pueblos, con la receta de proceso/42 y tools/arte_gouache.py (proceso/81-arte-y-detalle).

    python3 proceso/81-arte-y-detalle/guias/armar_piezas.py
    $PY tools/arte_gouache.py proceso/81-arte-y-detalle/guias          (FLUX local, ComfyUI aislado)

Reglas de los historiadores (proceso/69, proceso/81): no pelea ni cura; respetuosa; nada sagrado
como espectáculo ni como objeto en la mano (sin cruces, libros, cuentas, maracas, kultrun, rewe,
yvyra'i, imágenes del Buda ni amuletos); donde proceso/69 eligió a una persona mayor en lugar del
especialista de lo sagrado (kimche, tujá, mais-velho), es una persona mayor común y corriente.
FLUX no entiende las negaciones («no cross» dibuja una cruz): los pedidos solo describen lo que hay.
Sin zona roja: la unidad no lleva prenda del equipo en el retrato (el fondo del retrato ya es del
color del jugador, data/retratos.json → fondo.modo); en el 3D lleva solo una faja apagada.
"""
import os
import sys

D = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(D, "..", "..", "..", "tools"))
from arte_gouache import FONDO, Juego, U  # noqa: E402

# El encuadre de las unidades sin «el arma o la herramienta junto al cuerpo» (sacaría armas).
ENC = (f"Waist-up portrait of one single person: the head, shoulders and hands fill the frame, three-quarter view, "
       f"isolated on a {FONDO}.")

VIEJO = ("an elderly {quien} of about sixty-five, with a kind, calm and dignified expression, a weathered face with deep "
         "wrinkles around the eyes and mouth, {rasgos}, slightly stooped adult shoulders")

PIEZAS = [
    ("tawantinsuyu", "Umu (sacerdote andino) [verificar]", 11,
     "An Andean elder of the Inca empire who keeps the shrines of the community: he wears a plain long undyed brown wool "
     "tunic (unku) reaching the knees and a plain cream cotton mantle knotted on one shoulder, plain leather sandals, and "
     "leans on a plain straight wooden walking staff.",
     VIEJO.format(quien="Native American Quechua man from the Peruvian Andes",
                  rasgos="a very broad flat face wide across the cheekbones, a large hooked aquiline nose, dark eyes, "
                         "copper-brown skin, short straight grey hair cut at the level of the ears under a plain narrow "
                         "brown woven headband")),
    ("mapuches", "Kimche (sabia) [verificar]", 13,
     "A wise elder woman of the Mapuche community, respected for her knowledge and good counsel: she wears a plain long "
     "black wool dress (küpam) pinned at the shoulders, a plain dark grey wool shawl over her shoulders and a plain woven "
     "wool belt, and leans on a plain straight wooden walking staff.",
     VIEJO.format(quien="Mapuche woman from Araucanía in southern Chile",
                  rasgos="a broad round face, high cheekbones, dark eyes, light copper-brown skin, long grey hair parted "
                         "in the middle in two braids wrapped with plain dark wool ribbons")),
    ("guaranies", "Tujá (anciano) [verificar]", 17,
     "A Guaraní grandfather who keeps the memory of his village, resting in the shade: he wears a plain undyed cotton "
     "tunic (tipoy) and holds his empty hands together in front of him.",
     VIEJO.format(quien="Guaraní man from the subtropical forests of the Paraná river in Paraguay",
                  rasgos="a broad face, high rounded cheekbones, dark almond-shaped eyes, warm golden-brown skin, short "
                         "straight grey hair")),
    ("etiopia", "Monje (mänäkos) [verificar]", 19,
     "An elderly monk of a highland monastery: he wears a plain long yellow-ochre cotton robe, a plain round cotton cap "
     "of the same yellow-ochre color and a plain white cotton shawl (netela) over his shoulders, and leans on a plain "
     "straight wooden walking staff.",
     VIEJO.format(quien="Ethiopian Amhara man from the northern Ethiopian highlands",
                  rasgos="an oval face, high cheekbones, large dark eyes, warm medium-brown skin, a short white beard")),
    ("palmares", "Mais-velho (ancião) [verificar]", 23,
     "An elder of the mocambo who keeps the memory of the community, standing at ease: he wears a plain undyed cotton "
     "shirt and plain undyed cotton trousers, barefoot, and leans on a plain straight wooden walking stick.",
     VIEJO.format(quien="Afro-Brazilian man of Central African Kongo and Mbundu descent, from the quilombo of Palmares in "
                        "northeastern Brazil",
                  rasgos="a broad face, a wide flat nose, dark eyes, deep dark brown skin, full lips, short tightly curled "
                         "grey hair and a short grey beard")),
    ("ayutthaya", "Monje (phra) [verificar]", 29,
     "A Theravada Buddhist monk of the kingdom of Ayutthaya, standing calmly: his head is shaved, he wears the plain "
     "saffron-ochre monastic robe wrapped around the body and over the left shoulder, leaving the right shoulder bare, "
     "and his empty hands rest together in front of him.",
     "a Siamese Thai man from central Thailand of about fifty, with a calm and kind expression, a broad face, high "
     "cheekbones, dark almond-shaped eyes, warm light-brown skin, a cleanly shaved head, a lean adult body"),
]

NATURAL = "Natural undyed cotton, wool, wood and leather tones; muted earthy colors."
j = Juego(D, "guias", "", "", "", NATURAL, "")
for civ, nombre, semilla, que, cara in PIEZAS:
    j.add(U, f"guia_{civ}", f"{nombre} · {civ}", f"{que} The figure is {cara}. {NATURAL} {ENC}", semilla=semilla,
          nota="Sin zona roja; nada sagrado en la mano. A consulta (C-124, Q-29).")
j.escribir()
