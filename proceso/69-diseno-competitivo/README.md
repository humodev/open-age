# 69 · Diseño competitivo: las respuestas C-109 a C-121 (2026-11-29)

> **Pedido:** aplicar las respuestas del autor a C-109 a C-121 (`proceso/CONSULTAS.md`, «página de consultas», 2026-11-29): los tamaños que quedaban (59), los caminos y los árboles (64) y los siete cambios de diseño competitivo que salieron del torneo de expertos (35). Todo número en `data/`, la simulación determinista. Medir con el torneo de estilos (90 partidas, comparado con la etapa 35), el torneo del hito de la IA normal (4 semillas) y una revisión del panel.

## Respuesta → cambio

| Consulta | Respuesta | Qué cambió | Dónde |
|---|---|---|---|
| C-109 | a) lof y mocambo en 3×3 | Nada: ya estaban así | — |
| C-110 | a) maravilla 6×6 | Nada: ya era así | — |
| C-111 | b) casa del arco guaraní 3×3 | *Guyrapa róga* 2×2 → **3×3** | `guaranies.json → edificios.campo_tiro` |
| C-112 | b) mercado neutral 4×4 | Feria 3×3 → **4×4**; el generador lee el tamaño (antes suponía 3×3 en ocho lugares) | `edificios.json → mercado_neutral`, `sim_comercio.gd` |
| C-113 | a) caminos solo incas | Nada (ver «Tropiezos») | — |
| C-114 | a) los árboles así | Nada | — |
| C-115 | a) puesto de vigía y armadura de aldeanos | **Puesto de vigía** (1×1, 60 de madera, flechas, refugio para 3, solo junto a un almacén propio) y **Ropa acolchada** en la II (+2/+1 de armadura y +20 % de vida a los aldeanos). La IA compra la mejora, levanta puestos junto a sus almacenes lejanos y la campana mira los puestos | `edificios.json → puesto_vigia`, `tecnologias.json → armadura_aldeanos`, `reglas.ia_vigias`, `sim_ai._watch_posts` |
| C-116 | a) pico propio en la III y herrería II | La herrería II ya estaba en la III. Un pico por pueblo, con lo que ya había (tabla abajo) | `data/civs/*.json` |
| C-117 | a) la IV más cara, lenta y con menos ventaja | Hito de la IV 1800/1200/400 → **2200/1500/500** y 210 → **270 s**; élite +10 % → **+5 %** de ataque; herrería III de ataque +2 → **+1**; veteranos de la III +5/+5 → **+10/+10 %** de ataque y vida (D-035) | `edades.json`, `tecnologias.json` |
| C-118 | a) torres y fortalezas, y reparar | Torre: piedra 150 → 100, vida 1000 → 1200. Fortaleza: piedra 450 → 350, vida 3500 → 4000 (las propias, la piedra en proporción). Las dos con +3 contra la distancia, el explorador y los montados livianos (`ligero`). Reparar lo propio, +50 % de velocidad | `edificios.json`, `unidades.json → jinete.ligero`, `reglas.reparacion_propia_pct`, `Sim.attack_bonus` |
| C-119 | «solo unidades religiosas» | **Solo la unidad religiosa toma los sitios** (D-034); cualquier unidad rival junto al sitio frena la toma. Unidad nueva por pueblo, que no pelea ni cura; la IA la entrena y la escolta; el tutorial y el Arte de la guerra la dan | `reglas.sitios.captura_solo_religiosos`, `unidades.json → guia`, `reglas.ia_guias`, `sim_mods._sacred`, `sim_ai._guides` |
| C-120 | a) Palmares y el lof | **Palmares:** cada casa a 6 casillas de un mocambo, +3 de fama por minuto (hasta 6); con 4 casas es un mocambo grande y recibe una persona cada 45 s sin fama. La IA pone casas junto al mocambo más chico y la experta se expande con mocambos. **Mapuches:** el lof cuesta 45 % más por cada lof propio | `palmares.json → modulos.mocambo_crece`, `ia_expansion`; `mapuches.json → lof.costo_sube_pct`; `Sim.build_cost` |
| C-121 | b) la corte deja un depósito | Al mudarse, la corte vieja deja un *gotära* (granero) en medio de su huella | `etiopia.json → corte_nueva.funda_corte.deja`, `Sim._move_court` |

### El pico de la III de cada pueblo (C-116)

Lo pedido: «preferir lo que ya hay, movido o reforzado». Nada nuevo. Se mantienen 2 · 3 · 3 saberes por edad (`tests/saberes.gd`): lo que sube a la III cambia de lugar con uno económico o de remedios.

| Pueblo | Pico de la III | Antes |
|---|---|---|
| Tawantinsuyu | *Champi*, la porra de metal: **+2** de ataque al choque | +1 |
| Mapuches | *Kawellu* (remonta propia) **pasa a la III** (300/200): +5 % de vida a los montados y la gente a caballo **5 %** más barata. El *lawen* pasa a la IV | IV, rebaja del 10 % |
| Guaraníes | *U'y hatã* (flecha dura) **pasa a la III** (150/150): +1 a la distancia. El *pohã ñana* pasa a la IV | IV, 200/200 |
| Etiopía | Cota de malla: **+2** de armadura contra el cuerpo a cuerpo al choque | +1 |
| Palmares | *Sanguar*: **25 %** menos daño de la distancia en movimiento | 15 % |
| Ayutthaya | *Ngao* (línea de la III): **150** de vida y **11** de ataque | 130 y 9 |

En los seis, además, la herrería II (ataque y armadura) y el nivel veterano de cada línea, que ya eran de la III.

### La unidad religiosa de cada pueblo (C-119)

Ningún pueblo tenía una unidad religiosa ni un sanador (el sanador del diseño 27, §6, quedó como mejoras). Se sumó una común, `unidades.guia`: no pelea (ataque 0) ni cura, se entrena desde la II donde se entrena el explorador (`junto_a`) y cuesta 50 de alimento y 100 de riqueza. Cada pueblo le da nombre y texto.

Las reglas de los historiadores: nada sagrado como arma, nada que pelee, nombres respetuosos. Además, ya estaban cerradas tres prohibiciones: nada de machi, rewe ni foye en las mecánicas mapuches; nada de opy ni karai en las guaraníes; nada religioso en Palmares (calundu, nganga). Por eso hay dos criterios:

| Pueblo | Unidad | Por qué | Consulta |
|---|---|---|---|
| Etiopía | Monje (*mänäkos*) [verificar] | El monacato de la Iglesia Tewahedo es una institución documentada y no pelea | Q-01 |
| Ayutthaya | Monje (*phra*) [verificar] | El monje theravada del wat; sin imagen del Buda | Q-14 |
| Tawantinsuyu | *Umu* (sacerdote) [verificar] | El sacerdote andino de los cronistas (Cobo) | Q-09 |
| Guaraníes | *Tujá* (anciano) [verificar] | No es el karai: el especialista de lo sagrado no entra en la mecánica hasta la consulta mbyá | Q-07 |
| Mapuches | *Kimche* (sabio) [verificar] | No es la machi: la persona sabia de la comunidad | Q-06 |
| Palmares | *Mais-velho* (ancião) [verificar] | Los más viejos del mocambo, que guardan la memoria; nada religioso | Q-10 |

La figura es de maqueta (`CivMeshes._person`, función `religioso`): bastón alto y manto claro, sin arma ni símbolo. Todo va a una consulta nueva a comunidades, **Q-29** (`docs/diseno/29`), y al autor, **C-124**.

**La IA** (`sim_ai._guides`, `reglas.ia_guias`): con sitios en el mapa y la edad para tomarlos, entrena hasta 2 (de a una) y manda cada una al sitio que no es del equipo: el del grupo que disputa sitios o el más cercano sin tropa rival, con 4 de escolta. Si la tropa rival cerca la supera, vuelve a la capital.

**Misiones:** el tutorial (o6) y el Arte de la guerra (arte-4) piden tomar sitios. Las dos dan el umu al empezar y el texto lo dice. En arte-4 la guía va de sitio en sitio: las medallas pasan de 60/90/150 s a 100/140/210 s. Las campañas no tienen sitios.

## Pasos y medición

1. **Datos y código** de las trece respuestas (tabla de arriba). Primeras pruebas: los 3 saberes que cambiaron de valor (`tests/saberes.gd`), `tests/sitios.gd` con la regla nueva (el guerrero solo no toma; la guía sí; con un rival al lado, nadie) y el tutorial y el Arte de la guerra con la guía.
2. **Torneo de expertos, primera vuelta** (90 partidas, las mismas semillas que las 90 de «después» de la etapa 35): [`datos/experto-1-resumen.md`](datos/experto-1-resumen.md). El hostigador casi no bajó y **la tortuga pasó al 70 %**; el castillo rápido cayó al 23 %.
3. **Diagnóstico del castillo rápido** (una partida contra el boom, minuto a minuto): con un solo centro, en la III el centro investigaba cinco mejoras seguidas y **no entrenó aldeanos del minuto 17 al 22**. Y el estilo juntaba para la IV apenas llegaba a la III, contra lo que dice su descripción («después pelea con lo de la III»). Arreglos: la experta no investiga en un edificio que entrena aldeanos mientras le falten (`sim_ai._keeps_villagers`: la mejora va a un almacén); el castillo rápido junta para la IV desde el minuto 24, pelea en el mapa y en los sitios (la base, recién en la IV) y suma un segundo centro en la III (`estilos_ia.json`). Para que la élite de la III compita: veteranos +10/+10 % (eran +5/+5). Para la tortuga: el bono de torres y fortalezas contra lo liviano, +5 → +3. Dos mediciones dirigidas (`--con=fast_castle,tortuga`, opción nueva de `tools/torneo_estilos.gd`) mostraron que el bono y los veteranos solos no movían nada; se cortaron a la mitad.
4. **Torneo de expertos, final** (las mismas 90): [`datos/experto-2-resumen.md`](datos/experto-2-resumen.md).
5. **Torneo de la IA normal** (`tests/torneo.gd --minutes=30 --seeds=4`, 60 partidas): primero, mapuches 80 % y guaraníes 30 % ([salida](pruebas/torneo_primero.txt)). Medición dirigida de los mapuches (`--civ=mapuches`, 20 partidas): con el lof a +30 % por lof, 80 % ([salida](pruebas/civ_mapuches_lof30.txt)); a +60 %, 35 % ([salida](pruebas/civ_mapuches_lof60.txt)). El lof es la palanca: quedó en **+45 %**. Guaraníes: la *óga de takuára* vuelve a la III y el *pohã ñana* pasa a la IV. El *kawellu*, en la III a su costo de siempre y con la rebaja en 5 %. Torneo final: [salida](pruebas/torneo_final.txt).

El torneo de expertos final se jugó **antes** de los ajustes del paso 5 (lof +30 %, *kawellu* 200/150 con −10 %, *óga* en la IV), que tocan solo a mapuches y guaraníes.

### Torneo de expertos (mismas 90 partidas)

| | Etapa 35 (después) | Primera vuelta | **Final** |
|---|---|---|---|
| hostigador | 60 % | 63 % | **63 %** |
| tortuga | 56 % | 70 % ⚠ | **56 %** |
| boom | 63 % | 63 % | **50 %** |
| rush | 46 % | 40 % | **46 %** |
| control del mapa | 43 % | 40 % | **43 %** |
| castillo rápido | 30 % | 23 % | **40 %** |
| estilo dominante (> 65 %) | ninguno | tortuga | **ninguno** |
| cruces entre 30/70 y 70/30 | 13 de 15 | 11 de 15 | **14 de 15** |
| aldeanos que mata el hostigador (mediana) | 31,5 | 34 | 31,5 |
| partidas con alguien en la IV | 87 | 86 | **83** |
| gana el de más edad (con edades distintas) | 37 de 38 | 45 de 46 | 48 de 50 |
| terminan por sitios · puntaje · conquista · maravilla | 47 · 19 · 18 · 6 | 50 · 23 · 14 · 3 | 46 · 23 · 17 · 3 (+1 rendición) |
| minuto mediano · al reloj | 38 · 19 | 38 · 23 | 38 · 23 |

| Pueblo (expertos) | Etapa 35 | **Final** | aldeanos al minuto 15 (35 → final) |
|---|---|---|---|
| Tawantinsuyu | 63 % | 66 % | 55 → 59 |
| Mapuches | 80 % | 66 % | 74,5 → 67 |
| Etiopía | 46 % | 66 % | 49,5 → 59,5 |
| Guaraníes | 46 % | 46 % | 48 → 50,5 |
| Ayutthaya | 30 % | 30 % | 38 → 42 |
| Palmares | 33 % | 23 % | 25 → 26,5 |

- **Las dos metas de estilo, cumplidas:** ningún estilo pasa el 65 % y el castillo rápido sube de 30 a **40 %**, con 82 de ejército máximo (era 44) y 3–3 contra el boom (era 1–5). Llega a la IV más tarde (minuto 26): pelea en la III.
- **El acoso sigue rindiendo:** 63 %, y el hostigador mata lo mismo (31,5 aldeanos). El puesto tira una flecha (4 de daño a un jinete) y refugia a tres: no lo frena. Lo que falta es la IA que defiende sus campamentos.
- **La IV sigue decidiendo:** gana el de más edad 48 de 50. Llegan un poco menos (87 → 83). El ×2 más estricto (D-035) achica lo que da la IV, no quién llega primero.
- **Palmares entre expertos, 23 %:** el mocambo grande le da fama y gente, pero no temprano (26,5 aldeanos al 15). Ayutthaya, 30 %.

### Torneo de la IA normal (60 partidas, 4 semillas)

| Pueblo | Torneo 61 | Primero (lof +30 %) | **Final** |
|---|---|---|---|
| Ayutthaya | 45 % | 35 % | **30 %** ⚠ |
| Etiopía | 35 % | 65 % | **75 %** ⚠ |
| Guaraníes | 50 % | 30 % | **45 %** |
| Mapuches | 65 % | 80 % | **50 %** |
| Palmares | 50 % | 50 % | **60 %** |
| Tawantinsuyu | 55 % | 40 % | **40 %** |
| partidas con la IV | 51 de 60 | 47 de 60 | 48 de 60 |

**Cuatro de seis entre 35 y 65 %.** Fuera: **Etiopía (75 %)**, que pasó de 35 a 65–75 con el depósito que deja la corte (C-121): el arreglo sirvió y se pasó; y **Ayutthaya (30 %)**.

### `tools/modelo_progreso.py` (D-035)

Lo que compra la IV sobre el poder de la III (tabla 2): de ×1,27–1,49 a ×1,23–1,43 con los élite y la herrería III a la mitad (antes de sumar los veteranos de +10 %, que suben la III). Ninguna línea pasa de ×2 sus comunes en la IV; la más alta, el guerrero de porra inca con el *champi* de +2 (×1,97).

## El panel

Mismo formato que la etapa 35. **V**, veterano competitivo de AoE4; **A**, analista de esports. Voces simuladas a partir de estos datos.

- **A:** «Por primera vez los seis planes quedan entre 40 y 63 %, y 14 de 15 cruces son parejos. El castillo rápido existe: 40 %, y pelea en la III con 80 de ejército.»
- **V:** «Lo del sitio con el monje es lo mejor de la ronda: tomar un sitio ahora es una decisión, hay que llevar a alguien que no pelea y cuidarlo. Pero el hostigador sigue arriba y mata lo mismo: el puesto de vigía no sirve si la IA no deja tropa en los campamentos.»
- **A:** «La IV no cambió: el de más edad gana 48 de 50. Más cara y más lenta, sí, pero el que llega antes ya iba ganando. Eso pide otra herramienta, no otro número.»
- **V:** «Entre IA normales Etiopía se pasó: el depósito de la corte le arregló la comida de más. Y Palmares entre expertos sigue sin escalar.»

### La vara (de 0 a 10)

| Área | Etapa 35 | **Ahora** | Por qué |
|---|---|---|---|
| Diversidad de estrategias | 6 | **7** | Seis planes entre 40 y 63 %, ninguno dominante; el castillo rápido de 30 a 40 % |
| Contadores y contrajuego | 5 | **5** | El acoso sigue sin respuesta medible (63 %, 31,5 aldeanos) |
| Información y scouting | 6 | **6** | El puesto da visión; sin medir |
| Control del mapa | 6 | **7** | Los sitios piden una unidad que no pelea y que se escolta: es una decisión, no solo el ejército más grande. Siguen cerrando la mitad (46) |
| Techo de habilidad | 6 | **6** | Llevar y cuidar la guía suma micro; el acoso rinde de más |
| Ritmo y decisiones | 6 | **6** | Mediana 38, 23 al reloj; la IV sigue siendo el final de casi todas |
| Asimetría | 5 | **5** | Expertos 23–66 %; normal 30–75 % (Etiopía y Ayutthaya afuera) |
| Varianza | 6 | **6** | 20 remontadas de 90, como antes (22) |
| **Promedio** | **5,75** | **6,0** | Meta 6,5: faltan el acoso, la IV y la banda de los pueblos |

## Lo que queda

- **Etiopía, 75 % entre IA normales:** el depósito de la corte (C-121) se pasó. Medir con `--civ=etiopia` que la corte no deje depósito si ya hay uno a pocas casillas.
- **Ayutthaya, 30 %** en los dos torneos.
- **El acoso:** que la IA mande respuesta a los campamentos con puesto; el puesto solo no rinde.
- **La IV:** gana el de más edad 48 de 50. Las opciones de C-117 que no se eligieron (b, c).
- **Palmares entre expertos** (23 %): el mocambo grande no le da gente temprano.
- **C-124:** los nombres de la unidad religiosa, a consulta (Q-29).

## Pruebas (sobre lo fusionado con main, 70 a 72)

| Prueba | Resultado |
|---|---|
| `tests/test_determinism.gd` | OK, **hash 3519689149** (era 3617052205): solo por la feria de 4×4; con 3×3 da el de antes ([salida](pruebas/test_determinism.txt)) |
| `tests/bench.gd` | 9,66 ms por tick de promedio, el peor 72,6 ([salida](pruebas/bench.txt)) |
| `tests/civ_smoke.gd` · `campaign_smoke.gd` | Sin errores ([civ](pruebas/civ_smoke.txt), [campañas](pruebas/campaign_smoke.txt)) |
| `tests/escenarios_caben.gd` | Todas las misiones entran, con la casa del arco de 3×3 ([salida](pruebas/escenarios_caben.txt)) |
| `tests/arte_guerra.gd` | Las cinco ganadas con oro; arte-4 a los 1:29 con las medallas nuevas ([salida](pruebas/arte_guerra.txt)) |
| `tests/tutorial_letra.gd` | Al pie de la letra, victoria a las 9:49 (era 9:31: el umu camina al sitio). Indefenso, derrota con motivo a las 8:19 ([letra](pruebas/tutorial_letra.txt), [indefenso](pruebas/tutorial_indefenso.txt)) |
| `tests/movimiento_qol.gd --estricto` | MOVIMIENTO: OK ([salida](pruebas/movimiento_qol.txt)) |
| `tests/salud_ia.gd` | 3 avisos: sin mercado al minuto 15 (incas, guaraníes, Palmares) y Palmares con recursos parados; antes eran 2 ([salida](pruebas/salud_ia.txt)) |
| `tests/saberes.gd` | OK, con los valores nuevos y 2 · 3 · 3 por edad ([salida](pruebas/saberes.txt)) |
| `tests/respuestas_mecanicas.gd` | OK ([salida](pruebas/respuestas_mecanicas.txt)) |
| `tests/iconos.gd` | OK, después de darle casilla propia al puesto (11 de la grilla militar) y a la guía (9 del centro) ([salida](pruebas/iconos.txt)) |
| `tests/sitios.gd` (la parte de la toma) | OK: el guerrero solo no toma, la guía sí, con un rival al lado nadie |
| Autotest con ventana, Palmares en llano | **AUTOTEST: OK** a la primera vez con las casillas nuevas; antes fallaban 4 controles porque la guía caía en la Q del centro de Palmares ([salida](pruebas/autotest_palmares.txt), [captura](capturas/autotest_palmares.png)) |

## Tropiezos

- **C-113:** el pedido decía «caminos para los otros pueblos (opción a)», pero la respuesta a) del autor es «dejarlo así: caminos solo incas». Se siguió la respuesta escrita: no se tocó nada.
- **Ninguna unidad religiosa:** el ejemplo del pedido era «el karai de los guaraníes», pero el karai, la machi y lo religioso de Palmares estaban fuera de las mecánicas por las reglas de los historiadores. Para esos tres, una persona mayor que guarda la palabra; se consulta (C-124, Q-29).
- **«La guía»:** el primer nombre común chocaba con la Guía del tutorial (la voz de los consejos). Quedó «Anciano del sitio» como nombre común y cada pueblo con el suyo.
- **El hash de `test_determinism` cambió** (3617052205 → **3519689149**). Es solo la feria de 4×4: con 3×3 da el de antes. La prueba usa la capa común con mercados neutrales en el 1 contra 1, y la huella nueva mueve el mapa.
- **`tests/sitios.gd`** completo pasa los 4 GB (144 mapas de hasta 8 jugadores en un proceso), también con la feria de 3×3: no es de esta etapa. La parte nueva (la toma) se corrió aparte: bien.
- `-1 << 30` no compila en GDScript (desplazamiento de un negativo).
- El Arte de la guerra 4 pasó de oro a plata: con una sola guía, tomar tres sitios lleva 89 s. Medallas recalibradas (100/140/210).
- El castillo rápido no se movía con números: hubo que mirar una partida minuto a minuto para ver que su único centro investigaba en lugar de entrenar.
- La sesión se cortó (venció el acceso) con el torneo final ya terminado. Se guardó todo en «WIP proceso 69» y se fusionó main (70 a 72). Conflicto en `CONSULTAS.md`: main había sumado C-122 y C-123, así que la consulta de esta etapa pasó a **C-124**.

## Commits

- `574b69f` «WIP proceso 69»: los cambios y el primer torneo.
- El torneo de expertos final y la fusión con main (70 a 72).
- El commit de este README: ajustes de mapuches y guaraníes, torneo normal, pruebas, autotest y documentos.
