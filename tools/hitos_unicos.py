# proceso/87: los 36 hitos únicos (docs/diseno/31-hitos-unicos.md). Escribe el efecto y el papel
# nuevos de cada hito en data/civs/<pueblo>.json sin tocar el resto del archivo (nombres, arte,
# costo, vida y notas quedan). Se corrió una vez; queda como registro de qué cambió.
#   python3 tools/hitos_unicos.py
import json

ALL = ["choque", "distancia", "linea"]
ROLE = ["efectos", "produce", "guarnicion", "flechas", "ataque", "alcance", "cadencia_ms", "maximo_extra", "renta",
        "tributo_tope_extra", "espinas", "cria_ms", "ganado", "capital_fija", "extrae_min", "extrae_radio", "aura",
        "entrena_pct", "genera", "conversion", "desc", "eje", "estrategia"]
H = {
"tawantinsuyu": {
 "ushnu": dict(eje="economia", estrategia="economia", produce=["aldeano", "explorador"],
   efectos=[{"tipo": "motor_pct", "pct": 25}],
   desc="La plaza del ushnu, donde se repartían los turnos de la mit'a: entrena runa y chaski como un segundo centro, y los turnos rinden más tela en los talleres."),
 "pukara_mayor": dict(eje="militar", estrategia="militar", produce=["awqa", "hondero", "guerrero"], entrena_pct=50, guarnicion=10, flechas=3, ataque=6, alcance=7500, cadencia_ms=2000,
   efectos=[{"tipo": "costo_unidad_pct", "tipos": ["awqa", "hondero"], "pct": -15}],
   desc="Fortaleza de frontera que tira andanadas: se levanta adelante y de ahí sale la leva, más rápida y más barata. Presión en el mapa desde la II."),
 "qorikancha": dict(eje="economia", estrategia="economia", aura={"radio": 14000, "recoleccion_pct": 25, "recursos": ["alimento"]},
   efectos=[{"tipo": "costo_edificio_pct", "tipos": ["anden"], "pct": -50}],
   desc="Desde el Qorikancha salían los ceques que ordenaban tierras y aguas del Cusco: las chacras y andenes cerca rinden mucho más y los andenes cuestan la mitad."),
 "kallanka_real": dict(eje="militar", estrategia="militar", produce=["guerrero", "hondero", "lancero", "boleador", "galgueros"], entrena_pct=50,
   efectos=[{"tipo": "camino_pct", "pct": 20}, {"tipo": "regen_tropa", "n": 2, "espera_ms": 8000}],
   desc="El gran galpón donde se alojaba el ejército en el qhapaq ñan: entrena toda la tropa inca más rápido, la tropa marcha más rápido por los caminos y sana sola fuera de combate."),
 "aqllawasi": dict(eje="economia", estrategia="economia", maximo_extra={"taller_tejido": 2}, conversion={"de": "mita", "consume_min": 60, "da": {"riqueza": 55}, "piso_pct": 33},
   efectos=[],
   desc="La casa de las tejedoras del cumbi fino: es un gran taller que vuelve los turnos de mit'a en riqueza, y permite dos talleres de tejido más."),
 "vilcabamba": dict(eje="militar", estrategia="defensa", produce=["jinete", "arcabucero", "jinete_manco"], guarnicion=12, flechas=3, ataque=7, alcance=7500, cadencia_ms=2000,
   efectos=[{"tipo": "costo_unidad_pct", "tipos": ["jinete", "arcabucero", "jinete_manco"], "pct": -30}, {"tipo": "vida_pct", "funciones": ALL, "pct": 15}],
   desc="El reducto de Manco y sus hijos en la selva alta: caballos y arcabuces tomados al invasor salen más baratos, y la tropa que lo defiende aguanta más."),
},
"mapuches": {
 "rewe_malon": dict(eje="militar", estrategia="militar", produce=["infanteria_montada", "guerrero"], entrena_pct=30,
   efectos=[{"tipo": "velocidad_pct", "funciones": ["choque"], "pct": 10}, {"tipo": "arreo_extra", "n": 2}],
   desc="El toqui convoca el malón: el weichafe montado sale de acá más rápido, el choque corre más y se arrean más cabezas del rival."),
 "rewe_lonko": dict(eje="economia", estrategia="economia", cria_ms=35000, maximo_extra={"corral": 1},
   efectos=[{"tipo": "corral_pct", "pct": 25}],
   desc="El campo de la rogativa del lof: el ganado se cría más rápido, cada corral guarda más cabezas y se puede tener un corral más. Kulliñ para comprar la guerra."),
 "rewe_caballeria": dict(eje="militar", estrategia="militar", produce=["jinete", "infanteria_montada"], entrena_pct=40, genera={"unidad": "jinete", "cada_ms": 55000},
   efectos=[{"tipo": "vida_pct", "funciones": ["choque"], "pct": 15}],
   desc="El corral de la remonta: entrena kona montados más rápido y cada tanto suma un caballo con jinete sin costo. La gente de choque cerca aguanta más."),
 "rewe_monte": dict(eje="economia", estrategia="mapa", renta={"alimento": 70},
   efectos=[{"tipo": "relevo_pct", "pct": 50}, {"tipo": "emboscada_pct", "pct": 20}],
   desc="El pewenal: los piñones del invierno llegan solos al lof, la tropa sana más en el relevo y la emboscada pega más. Para pelear en el monte y no en el llano."),
 "parlamento": dict(eje="economia", estrategia="economia", produce=["comerciante"], renta={"riqueza": 40}, maximo_extra={"corral": 1},
   efectos=[{"tipo": "mercado_venta_pct", "pct": 25}, {"tipo": "comercio_pct", "pct": 25}],
   desc="El parlamento de frontera, con agasajos y feria: entrena conchavadores, cobra por los tratos, vende mejor en el mercado y el comercio rinde más."),
 "weichan": dict(eje="militar", estrategia="militar",
   efectos=[{"tipo": "entrena_tipo_pct", "tipos": ["lof", "corral", "cuartel"], "pct": 40}, {"tipo": "asedio_pct", "pct": 30}],
   desc="El gran alzamiento: los lof, los corrales y el cuartel entrenan mucho más rápido y los incendiarios queman más los fuertes y las ciudades."),
},
"guaranies": {
 "karai_palabra": dict(eje="economia", estrategia="economia", aura={"radio": 12000, "recoleccion_pct": 20, "recursos": ["alimento", "madera"]},
   efectos=[{"tipo": "potiro_extra", "n": 4}, {"tipo": "cantidad_pct", "tipos": ["granja"], "pct": 20}],
   desc="La palabra del karai convoca el trabajo colectivo: cada constructor suma más al potirõ, las rozas duran más y cerca de la casa se junta más alimento y madera."),
 "aty_guasu": dict(eje="militar", estrategia="militar", produce=["hondero", "guerrero"], genera={"unidad": "hondero", "cada_ms": 40000},
   efectos=[{"tipo": "emboscada_pct", "pct": 15}],
   desc="La gran asamblea de las aldeas: los aliados mandan arqueros sin costo cada tanto y la emboscada pega más. Para apretar temprano con arcos."),
 "mision": dict(eje="economia", estrategia="economia", produce=["arcabucero", "lancero", "caballeria_mision"], guarnicion=12, flechas=3, ataque=6, alcance=7000, cadencia_ms=2000,
   ganado={"inicial": 2, "max": 6, "max_pradera": 6, "riqueza_por_cabeza": 5, "cria_ms": 50000, "_doc": "C-67 a: ganado vacuno de la vía misión (las estancias de las reducciones). Mismo motor que los corrales mapuches, sin kawiñ."},
   efectos=[{"tipo": "comercio_pct", "pct": 25}],
   desc="Base fija con talleres, estancia de ganado vacuno y milicias con armas de fuego, a cambio de convocatorias. Abre la vía misión: yerbales plantados en las rozas agotadas y la yerba que se vende río abajo."),
 "monte": dict(eje="militar", estrategia="mapa", produce=["kaaguygua", "hondero"], entrena_pct=30,
   efectos=[{"tipo": "emboscada_pct", "pct": 30}, {"tipo": "regen_monte", "n": 2, "espera_ms": 6000}],
   desc="Seguir libres en el monte: entrena a los ka'aguygua, la emboscada pega mucho más y la tropa junto al monte sana sola. Abre la vía del monte."),
 "tava": dict(eje="economia", estrategia="defensa", produce=["aldeano"], guarnicion=15, flechas=4, ataque=7, alcance=7500, cadencia_ms=2000, aura={"radio": 12000, "recoleccion_pct": 20},
   efectos=[{"tipo": "edificio_flechas", "n": 1}],
   desc="Pueblo defendido por su propio ejército: entrena ava, aloja y tira andanadas, junta más cerca y todos los edificios que tiran suman una flecha."),
 "yvy_marane": dict(eje="militar", estrategia="militar",
   efectos=[{"tipo": "costo_unidad_pct", "tipos": ["guerrero", "hondero", "lancero"], "pct": -25}, {"tipo": "entrena_tipo_pct", "tipos": ["cuartel", "campo_tiro"], "pct": 30}],
   desc="Esta tierra tiene dueño: todo el pueblo en armas. Guerreros, arqueros y lanceros cuestan mucho menos y salen más rápido del cuartel y del campo de tiro."),
},
"etiopia": {
 "iglesia": dict(eje="economia", estrategia="economia",
   efectos=[{"tipo": "renta_pct", "tipos": ["gult"], "pct": 30}],
   desc="La comunidad de la iglesia y sus tierras: los gult rinden más y aloja más población. No da combate."),
 "remonta": dict(eje="militar", estrategia="militar", produce=["guerrero", "jinete"], entrena_pct=40,
   efectos=[{"tipo": "costo_unidad_pct", "tipos": ["guerrero", "jinete"], "pct": -15}, {"tipo": "vida_pct", "funciones": ["choque"], "pct": 10}],
   desc="Caballos como tributo: los jinetes nobles salen de acá más rápido y más baratos, y aguantan más. Caballería desde la II."),
 "monasterio": dict(eje="economia", estrategia="economia", renta={"riqueza": 40},
   efectos=[{"tipo": "costo_tec_pct", "edad_min": 3, "pct": 25}],
   desc="Las tierras del monasterio y sus escribas: rinde riqueza sin aldeanos y las mejoras de la III cuestan menos."),
 "amba": dict(eje="militar", estrategia="defensa", guarnicion=15, flechas=4, ataque=7, alcance=8000, cadencia_ms=2000,
   efectos=[{"tipo": "altura_pct", "pct": 40}, {"tipo": "armadura", "funciones": ALL, "n": 1}],
   desc="Meseta fortificada (como Wähni): refugio y andanadas. La tropa que pelea desde la altura recibe mucho menos daño, y cerca de la amba tiene más armadura."),
 "gondar": dict(eje="economia", estrategia="economia", capital_fija=True, extrae_min=24, extrae_radio=16000, guarnicion=20, flechas=5, ataque=8, alcance=8000, cadencia_ms=2000,
   aura={"radio": 12000, "recoleccion_pct": 15, "produccion_pct": 25},
   efectos=[],
   desc="La corte se asienta: el recinto de Gondar es la capital fija, extrae más riqueza de la arcilla y alrededor sus talleres entrenan más rápido."),
 "alianza": dict(eje="militar", estrategia="militar", produce=["arcabucero", "catapulta"], genera={"unidad": "arcabucero", "cada_ms": 40000},
   efectos=[{"tipo": "costo_unidad_pct", "tipos": ["arcabucero"], "pct": -15}],
   desc="Mosquetes por comercio y alianza: entrena mosqueteros y piezas, cada tanto llega un mosquetero sin costo y los demás cuestan menos."),
},
"palmares": {
 "quilombo_central": dict(eje="economia", estrategia="economia", renta={"fama": 20},
   efectos=[{"tipo": "acogida_pct", "pct": -10}],
   desc="El Macaco, el mocambo del rey: la fama llega sola y recibir a quienes llegan cuesta menos fama. Más gente, más rápido."),
 "mocambo_guerra": dict(eje="militar", estrategia="militar", produce=["guerrero", "hondero", "zagaieiro"], entrena_pct=50,
   efectos=[{"tipo": "saqueo_pct", "pct": 50}],
   desc="Gente de guerra entrenada en la sierra: sale más rápido y las entradas contra edificios rinden mucha más fama."),
 "ferraria": dict(eje="economia", estrategia="economia", produce=["arcabucero"],
   efectos=[{"tipo": "oficios_pct", "pct": 40}, {"tipo": "costo_tec_pct", "edad_min": 3, "pct": 25}],
   desc="La forja de los mocambos: hoces, azadas y armas propias. Los oficios rinden más riqueza y las mejoras de la III cuestan menos."),
 "cerca_real": dict(eje="militar", estrategia="defensa", guarnicion=15, flechas=4, ataque=7, alcance=7500, cadencia_ms=2000, espinas=6,
   efectos=[{"tipo": "espinas_pct", "pct": 50}, {"tipo": "armadura", "funciones": ALL, "n": 1}],
   desc="Tres anillos de cerca con estrepes: aloja y tira andanadas, las espinas de las cercas lastiman más y la tropa cerca tiene más armadura."),
 "pacto_cucau": dict(eje="economia", estrategia="economia",
   efectos=[{"tipo": "tasa", "recurso": "*", "pct": 25}],
   desc="El pacto de Gana Zumba: tierras y paz, a cambio de cerrar la puerta a quienes llegan. Todo se junta mucho más rápido, pero la acogida va a la mitad y los ingenios liberan la mitad de la gente. Cierra la Cerca do Outeiro da Barriga."),
 "guerra_zumbi": dict(eje="militar", estrategia="militar", produce=["capitao_mocambo", "guerrero"], genera={"unidad": "capitao_mocambo", "cada_ms": 70000},
   efectos=[{"tipo": "ataque", "funciones": ALL, "n": 2}, {"tipo": "vida_pct", "funciones": ALL, "pct": 10}],
   desc="Rechazar el pacto: toda la gente en armas. Cada tanto un capitão de mocambo se suma sin costo, y la tropa cerca pega y aguanta más."),
},
"ayutthaya": {
 "wat": dict(eje="economia", estrategia="economia", aura={"radio": 14000, "recoleccion_pct": 30, "recursos": ["alimento"]},
   efectos=[{"tipo": "suai_pct", "pct": 25}],
   desc="El templo mayor y sus tierras: los arrozales alrededor rinden mucho más y el suai que cobran los elefantes del rey sube."),
 "kraal_real": dict(eje="militar", estrategia="militar", produce=["chang_suek"], entrena_pct=60,
   efectos=[{"tipo": "costo_unidad_pct", "tipos": ["chang_suek"], "pct": -25}, {"tipo": "vida_pct", "funciones": ["choque"], "pct": 15}],
   desc="El corral real de los elefantes: los chang suek salen más rápido, más baratos y con más vida. Elefantes de guerra desde la II."),
 "puerto_real": dict(eje="economia", estrategia="economia", produce=["comerciante"], renta={"riqueza": 60}, maximo_extra={"elefante_rey": 1},
   efectos=[{"tipo": "comercio_pct", "pct": 30}],
   desc="El Phra Khlang, el almacén real que vende a los barcos de cada monzón: entrena cargadores, cobra renta, el comercio rinde más y permite un elefante del rey más."),
 "fortaleza_rio": dict(eje="militar", estrategia="defensa", guarnicion=15, flechas=4, ataque=7, alcance=8000, cadencia_ms=2000,
   efectos=[{"tipo": "armadura_rio", "funciones": ALL, "n": 2, "radio": 3}, {"tipo": "edificio_alcance", "n": 1000}, {"tipo": "vida_pct", "funciones": ALL, "pct": 10}],
   desc="Murallas sobre el río: aloja y tira andanadas, los edificios que tiran llegan más lejos y la tropa junto al agua tiene más armadura; cerca de la fortaleza, más vida."),
 "junco_tributo": dict(eje="economia", estrategia="economia", tributo_tope_extra=4, renta={"riqueza": 80},
   efectos=[],
   desc="La misión de tributo a China: el comercio del junco deja riqueza todos los minutos y cada elefante del rey cobra más suai."),
 "guardia_extranjera": dict(eje="militar", estrategia="militar", produce=["compania_japonesa", "arcabucero", "chang_suek"], entrena_pct=50,
   efectos=[{"tipo": "costo_unidad_pct", "tipos": ["compania_japonesa", "arcabucero"], "pct": -20}],
   desc="Compañías de todas las naciones al servicio del rey: japoneses y portugueses salen de acá más rápido y más baratos."),
},
}
# Etiopía: la remonta baja a la II y el monasterio sube a la III (el monasterio no es militar: C-69).
ORDER = {"etiopia": [["iglesia", "remonta"], ["monasterio", "amba"], ["gondar", "alianza"]]}


def find_close(s, j, op, cl):
    depth = 0
    k = j
    ins = esc = False
    while True:
        c = s[k]
        if ins:
            if esc:
                esc = False
            elif c == "\\":
                esc = True
            elif c == '"':
                ins = False
        elif c == '"':
            ins = True
        elif c == op:
            depth += 1
        elif c == cl:
            depth -= 1
            if depth == 0:
                return k + 1
        k += 1


for civ, defs in H.items():
    p = "data/civs/%s.json" % civ
    s = open(p).read()
    data = json.loads(s)
    base = s.index('"edificios_nuevos"')
    for key, new in defs.items():
        old = data["edificios_nuevos"][key]
        d = {k: v for k, v in old.items() if k not in ROLE}
        d.update(new)
        d["_doc_p87"] = "proceso/87 (docs/diseno/31-hitos-unicos.md): efecto y papel propios."
        i = s.index('"%s": {' % key, base)
        j = s.index("{", i)
        k = find_close(s, j, "{", "}")
        s = s[:j] + json.dumps(d, ensure_ascii=False) + s[k:]
    if civ in ORDER:
        i = s.index('"hitos": [', base)
        j = s.index("[", i)
        k = find_close(s, j, "[", "]")
        s = s[:j] + json.dumps(ORDER[civ]) + s[k:]
    json.loads(s)
    open(p, "w").write(s)
    print("ok", civ)
